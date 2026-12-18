"""Rigid 2D peg (x, y, theta) among straight walls n_i . c <= d_i, with Newton restitution and Coulomb friction.
Vectorised over runs. Written Dec 18, 2026 for the contact-imitation study.

Model
- Peg: rectangle, half-width A, half-length B, mass 1, inertia (A^2+B^2)/3. Corners r_k = (+-A, +-B) in body frame.
- Control: force KP(u - p) - KD v on the centre (u from the expert), compliant wrist torque -KTH th - DTH w.
- Contacts: every (wall, corner) pair. A convex polygon against a half-plane touches first at a corner, so this is exact
  for straight walls.
- Within a substep the applied accelerations are held constant (as in the 1D and point-peg simulators). Motion inside a
  substep is then exact: p quadratic in time, theta quadratic in time.
- Impacts (event-located on the true gap g(s) = d - n . c(s), which is not polynomial because of rotation): bracket by
  a vertex search with Newton on g', then bisection to ~1e-20 s. Impulse: Newton restitution E on the normal, Coulomb
  friction mu (stick if the sticking impulse is inside the cone, else slide with the cone-edge impulse).
- Persistent contact (after a plastic impact, or when a run rests against a wall): velocity-level projected
  Gauss-Seidel over the remaining substep time, normal impulse >= 0 with complementarity, friction impulse in the cone
  (stick if possible). The impulse is spread as a constant force over the interval. A contact is released when its
  normal impulse is zero. Gaps of held contacts are projected back to zero after each interval.
- Every operation is a continuous function of the state except at true events, by design (the point-peg simulator
  showed what a single rounding-dependent branch does to the average-case statistics).
"""
import numpy as np

DT, SUB = 0.05, 10
KP, KD = 40.0, 10.0
KTH, DTH = 20.0, 6.0
A, B = 0.15, 0.40
MASS = 1.0
INER = MASS*(A*A + B*B)/3.0
RB = np.array([[A, -B], [-A, -B], [A, B], [-A, B]])      # corners: bottom-right, bottom-left, top-right, top-left
TOL0, TOL1 = 1e-12, 1e-12
STATS = dict(dropped_time=0, penetration_fix=0, painleve=0, max_iters=0)

def rot(th):
    c, s = np.cos(th), np.sin(th)
    return c, s

def corners_world(th):
    """R(th) r_k for all runs: (n, 4, 2)."""
    c, s = rot(th)
    x = c[:, None]*RB[None, :, 0] - s[:, None]*RB[None, :, 1]
    y = s[:, None]*RB[None, :, 0] + c[:, None]*RB[None, :, 1]
    return np.stack([x, y], -1)

def perp(r):
    return np.stack([-r[..., 1], r[..., 0]], -1)

class Walls:
    def __init__(self, N, d):
        N = np.asarray(N, float); N = N/np.linalg.norm(N, axis=1, keepdims=True)
        self.N = N; self.d = np.asarray(d, float); self.T = perp(N)      # tangent t = J n
        self.K = len(self.d)

def gaps(W, p, th):
    c = p[:, None, :] + corners_world(th)                      # (n,4,2)
    return W.d[None, :, None] - np.einsum('kd,nqd->nkq', W.N, c)    # (n,K,4)

def gap_s(W, p, v, a, th, w, al, s, i, q):
    """True gap of pair (wall i, corner q) at times s (n,), plus g' and g''. i, q are (n,) int arrays."""
    ps = p + v*s[:, None] + 0.5*a*(s*s)[:, None]
    ths = th + w*s + 0.5*al*s*s; om = w + al*s
    c, sn = rot(ths); r = RB[q]
    rw = np.stack([c*r[:, 0] - sn*r[:, 1], sn*r[:, 0] + c*r[:, 1]], -1)
    rp = perp(rw); Ni = W.N[i]
    g = W.d[i] - np.einsum('nd,nd->n', Ni, ps + rw)
    g1 = -np.einsum('nd,nd->n', Ni, v + a*s[:, None] + om[:, None]*rp)
    g2 = -np.einsum('nd,nd->n', Ni, a + al[:, None]*rp - (om*om)[:, None]*rw)
    return g, g1, g2

def first_event(W, p, v, a, th, w, al, rem, flag):
    """Earliest s in [0, rem] at which some non-held pair enters its wall. Returns s (n,), wall (n,), corner (n,),
    and a mask of pairs that should be held (on the wall, tangent, accelerating in)."""
    n = p.shape[0]; K = W.K
    best = np.full(n, np.inf); bw = np.zeros(n, int); bq = np.zeros(n, int)
    to_hold = np.zeros((n, K, 4), bool)
    for i in range(K):
        for q in range(4):
            ii = np.full(n, i); qq = np.full(n, q)
            z = np.zeros(n)
            g0, g1, g2 = gap_s(W, p, v, a, th, w, al, z, ii, qq)
            free = ~flag[:, i, q] & (rem > 0)
            s_ev = np.full(n, np.inf)
            on = free & (g0 <= TOL0)
            off = free & (g0 > TOL0)
            # --- on the wall, not held
            if on.any():
                s_ev[on & (g1 < -TOL1)] = 0.0                                      # entering now
                hold = on & (np.abs(g1) <= TOL1) & (g2 < 0)                        # pressed in: hold it
                to_hold[hold, i, q] = True
                back = on & (g1 > TOL1) & (g2 < 0)                                 # leaves, may come back
                if back.any():
                    sb = np.where(back, -2*g1/np.where(g2 < 0, g2, -1.0), np.inf)
                    cand = back & (sb <= rem)
                    if cand.any():
                        # true minimum after the maximum: bracket the downward crossing in [s_peak, rem]
                        s_ev[cand] = _root_bracket(W, p, v, a, th, w, al, ii, qq, cand,
                                                   lo=np.where(cand, -g1/np.where(g2 < 0, g2, -1.0), 0.0),
                                                   hi=rem, n=n)
            # --- off the wall
            if off.any():
                s = np.where(g2 > 0, np.clip(-g1/np.where(g2 > 0, 2*g2, 1.0), 0, rem), rem)
                for _ in range(4):                                                  # Newton on g' for the minimum
                    gg, gp, gpp = gap_s(W, p, v, a, th, w, al, s, ii, qq)
                    step = np.where(gpp > 0, gp/np.where(gpp > 0, gpp, 1.0), 0.0)
                    s = np.clip(s - step, 0, rem)
                gmin, _, _ = gap_s(W, p, v, a, th, w, al, s, ii, qq)
                gend, _, _ = gap_s(W, p, v, a, th, w, al, rem, ii, qq)
                hit = off & ((gmin < 0) | (gend < 0))
                if hit.any():
                    hi = np.where(gmin < 0, s, rem)
                    s_ev[hit] = _root_bracket(W, p, v, a, th, w, al, ii, qq, hit, lo=np.zeros(n), hi=hi, n=n)
            better = s_ev < best
            best = np.where(better, s_ev, best); bw = np.where(better, i, bw); bq = np.where(better, q, bq)
    return best, bw, bq, to_hold

def _root_bracket(W, p, v, a, th, w, al, ii, qq, mask, lo, hi, n):
    lo = np.array(lo, float).copy(); hi = np.array(hi, float).copy() if np.ndim(hi) else np.full(n, float(hi))
    hi = np.where(np.isfinite(hi), hi, 0.0)
    for _ in range(64):
        mid = 0.5*(lo + hi)
        gm, _, _ = gap_s(W, p, v, a, th, w, al, mid, ii, qq)
        neg = gm < 0
        hi = np.where(neg, mid, hi); lo = np.where(neg, lo, mid)
    return hi[mask]                                       # first time known to be at or past the wall

def impulse_at(W, v, w, th, i, q, E, mu):
    """Newton + Coulomb impact for runs with pair (i[n], q[n]) (only rows given). Returns new v, w."""
    rw = corners_world(th)[np.arange(len(th)), q]; rp = perp(rw)
    Ni = W.N[i]; Ti = W.T[i]
    vc = v + w[:, None]*rp
    vn = np.einsum('nd,nd->n', Ni, vc); vt = np.einsum('nd,nd->n', Ti, vc)
    Kmat = np.eye(2)[None]/MASS + np.einsum('ni,nj->nij', rp, rp)/INER
    target = (-(1 + E)*vn)[:, None]*Ni + (-vt)[:, None]*Ti
    P = np.linalg.solve(Kmat, target[..., None])[..., 0]
    Pn = -np.einsum('nd,nd->n', Ni, P); Pt = np.einsum('nd,nd->n', Ti, P)
    slide = (np.abs(Pt) > mu*Pn) | (Pn < 0)
    if slide.any():
        sg = np.sign(vt); dirv = -Ni - (mu*sg)[:, None]*Ti           # impulse direction per unit normal impulse
        den = -np.einsum('nd,nd->n', Ni, np.einsum('nij,nj->ni', Kmat, dirv))   # N.K(N + mu s t)
        STATS['painleve'] += int((slide & (den <= 0)).sum())
        Pn2 = (1 + E)*vn/np.where(den > 0, den, 1.0)
        P = np.where(slide[:, None], Pn2[:, None]*dirv, P)
    v = v + P/MASS; w = w + np.einsum('nd,nd->n', rp, P)/INER
    vn2 = np.einsum('nd,nd->n', Ni, v + w[:, None]*rp)
    return v, w, vn2

def pgs_hold(W, v, w, a, al, th, flag, dt, mu, iters=30):
    """Velocity-level projected Gauss-Seidel for held pairs over time dt. Returns constraint accelerations and Pn."""
    n = v.shape[0]; rw = corners_world(th); rp = perp(rw)
    vp = v + a*dt[:, None]; wp = w + al*dt
    Pn = np.zeros((n, W.K, 4)); Pt = np.zeros((n, W.K, 4))
    Kn = np.zeros((n, W.K, 4)); Kt = np.zeros((n, W.K, 4))
    for i in range(W.K):
        for q in range(4):
            r = rp[:, q]
            Kn[:, i, q] = 1/MASS + (r @ W.N[i])**2/INER
            Kt[:, i, q] = 1/MASS + (r @ W.T[i])**2/INER
    for _ in range(iters):
        for i in range(W.K):
            for q in range(4):
                m = flag[:, i, q]
                if not m.any(): continue
                r = rp[:, q]; Ni = W.N[i]; Ti = W.T[i]
                vc = vp + wp[:, None]*r
                vn = vc @ Ni
                newn = np.maximum(Pn[:, i, q] + vn/Kn[:, i, q], 0.0)
                dn = np.where(m, newn - Pn[:, i, q], 0.0); Pn[:, i, q] += dn
                D = (-dn)[:, None]*Ni
                vp = vp + D/MASS; wp = wp + np.einsum('nd,nd->n', r, D)/INER
                vc = vp + wp[:, None]*r
                vt = vc @ Ti
                newt = np.clip(Pt[:, i, q] - vt/Kt[:, i, q], -mu*Pn[:, i, q], mu*Pn[:, i, q])
                dt_ = np.where(m, newt - Pt[:, i, q], 0.0); Pt[:, i, q] += dt_
                D = dt_[:, None]*Ti
                vp = vp + D/MASS; wp = wp + np.einsum('nd,nd->n', r, D)/INER
    safe = np.where(dt > 0, dt, 1.0)
    ac = (vp - (v + a*dt[:, None]))/safe[:, None]; alc = (wp - (w + al*dt))/safe
    return ac, alc, Pn

def project_held(W, p, th, flag, sweeps=3):
    for _ in range(sweeps):
        g = gaps(W, p, th); rp = perp(corners_world(th))
        for i in range(W.K):
            for q in range(4):
                m = flag[:, i, q]
                if not m.any(): continue
                r = rp[:, q]; Kn = 1/MASS + (r @ W.N[i])**2/INER
                lam = np.where(m, g[:, i, q]/Kn, 0.0)
                D = lam[:, None]*W.N[i]
                p = p + D/MASS; th = th + np.einsum('nd,nd->n', r, D)/INER
                g = gaps(W, p, th); rp = perp(corners_world(th))
    return p, th

def physics(state, u, W, E, mu, use_walls=True):
    p, th, v, w, flag = [x.copy() for x in state]
    n = p.shape[0]; h = DT/SUB
    imp = np.zeros(n, bool)
    for _ in range(SUB):
        a = (KP*(u - p) - KD*v)/MASS; al = (-KTH*th - DTH*w)/INER
        rem = np.full(n, h)
        for it in range(300):
            act = rem > 0
            if not act.any(): break
            STATS['max_iters'] = max(STATS['max_iters'], it)
            at, alt = a.copy(), al.copy()
            if use_walls:
                if flag.any():
                    ac, alc, Pn = pgs_hold(W, v, w, a, al, th, flag & act[:, None, None], rem, mu)
                    at = at + ac; alt = alt + alc
                    flag = flag & ((Pn > 0) | ~act[:, None, None])
                s, bw, bq, hold = first_event(W, p, v, at, th, w, alt, rem, flag)
                if hold.any():                                  # newly pressed pairs: hold and redo this interval
                    flag = flag | hold
                    continue
            else:
                s = np.full(n, np.inf); bw = bq = np.zeros(n, int)
            dt_ = np.where(act, np.where(np.isfinite(s), np.minimum(s, rem), rem), 0.0)
            p = p + v*dt_[:, None] + 0.5*at*(dt_*dt_)[:, None]
            th = th + w*dt_ + 0.5*alt*dt_*dt_
            v = v + at*dt_[:, None]; w = w + alt*dt_
            rem = rem - dt_
            if use_walls:
                if flag.any(): p, th = project_held(W, p, th, flag)
                hit = act & np.isfinite(s) & (s <= rem + dt_)
                if hit.any():
                    idx = np.where(hit)[0]
                    g = gaps(W, p[idx], th[idx])[np.arange(len(idx)), bw[idx], bq[idx]]
                    p[idx] += W.N[bw[idx]]*g[:, None]                     # exactly on the wall (translation)
                    v2, w2, vn2 = impulse_at(W, v[idx], w[idx], th[idx], bw[idx], bq[idx], E, mu)
                    v[idx] = v2; w[idx] = w2; imp[idx] = True
                    plastic = (E == 0) | (np.abs(vn2) < 1e-7)
                    flag[idx[plastic], bw[idx[plastic]], bq[idx[plastic]]] = True
        else:
            STATS['dropped_time'] += int((rem > 0).sum())
        if use_walls:
            g = gaps(W, p, th)
            bad = (g < -1e-10) & ~flag
            if bad.any():
                STATS['penetration_fix'] += int(bad.any((1, 2)).sum())
    return (p, th, v, w, flag), imp

def init_state(n):
    return (np.zeros((n, 2)), np.zeros(n), np.zeros((n, 2)), np.zeros(n), None)

def traj(amps, ref, W, E, mu, T, eps=0.0, rng=None, use_walls=True, noise_until=None, theta_noise=False):
    """ref(step, amps, p, v) -> u (n,2). Returns positions (T,n,2), angles (T,n), impacts (T,n)."""
    n = amps.shape[0]
    st = (np.zeros((n, 2)), np.zeros(n), np.zeros((n, 2)), np.zeros(n), np.zeros((n, W.K, 4), bool))
    P = []; TH = []; I = []
    for k in range(T):
        u = ref(k, amps, st[0], st[2])
        if eps and (noise_until is None or k < noise_until):
            u = u + eps*rng.standard_normal((n, 2))
        st, imp = physics(st, u, W, E, mu, use_walls)
        P.append(st[0].copy()); TH.append(st[1].copy()); I.append(imp)
    return np.array(P), np.array(TH), np.array(I)
