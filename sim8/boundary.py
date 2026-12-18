"""Find the jam/insert boundary in start offset x0 (tilt fixed) by bisection, then look at outcomes at x0* +- delta."""
import numpy as np, json, sys, time
from mjslot import Slot, B
mu = float(sys.argv[1]); th_deg = float(sys.argv[2]); T = int(sys.argv[3]) if len(sys.argv) > 3 else 80
S = Slot(C=0.005, mu=mu); z0 = B + 0.02; th0 = np.radians(th_deg)
def depth(x0, T=T):
    Q, _ = S.run(x0, z0, th0, T=T); return Q[-1, 1] - B, np.degrees(Q[-1, 2]), Q
jam = lambda x0: depth(x0)[0] > -0.5
lo, hi = -0.025, 0.025
print("ends:", depth(lo)[:2], depth(hi)[:2])
assert jam(lo) != jam(hi)
jlo = jam(lo)
for it in range(60):
    mid = 0.5*(lo + hi)
    if jam(mid) == jlo: lo = mid
    else: hi = mid
xs = 0.5*(lo + hi); print(f"boundary x0* = {xs:.15f} (bracket width {hi-lo:.1e})", flush=True)
rec = dict(mu=mu, th_deg=th_deg, T=T, xstar=xs, rows=[])
for dl in [1e-3, 1e-4, 1e-5, 1e-6, 1e-7, 1e-8, 1e-9, 1e-10, 1e-11, 1e-12]:
    a = depth(xs - dl); b = depth(xs + dl)
    dev = np.sqrt(((a[2][:, :2]-b[2][:, :2])**2).sum(1) + B**2*(np.radians(a[2][:, 2]-b[2][:, 2]))**2*0 + (B*(a[2][:, 2]-b[2][:, 2]))**2).max()
    rec['rows'].append(dict(delta=dl, minus=a[:2], plus=b[:2], maxdev=float(dev)))
    print(f"delta {dl:.0e}: x0*-delta -> depth {a[0]:+.4f} tilt {a[1]:+.2f} | x0*+delta -> depth {b[0]:+.4f} tilt {b[1]:+.2f} | max dev {dev:.3e}", flush=True)
json.dump(rec, open(f"boundary_mu{mu}_th{th_deg}_T{T}.json", "w"), indent=1)
