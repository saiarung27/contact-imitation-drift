# sim5: grazing in MuJoCo (soft-constraint contact) (Dec 18, 2026)

Run with MuJoCo 4.2.0 (see `requirements-engines.txt`). Historical rerun on Dec 19, 2026 in a clean copy, on the code and saved outputs as they then stood (MuJoCo 4.2.0, Python 3.13): `mj_threshold.log`, `mj_graze.log` and `mj_onset.log` identical except printed run times, and `mj_threshold.json` and `mj_graze.json` identical (logs compared without numpy's RuntimeWarning lines). That December 19, 2026 rerun is historical evidence, not a claim about the current reproduce script, which does not rerun sim5. `mj_onset.py` reads `mj_threshold.json`, so run it after `mj_threshold.py`.

Setup (`mj1d.py`): one body under PD control taps toward a wall placed so that its free apex would pass the wall by h. D(h) = largest change in position caused by the wall. a = acceleration away from the wall at the free apex (18.8 here), k = contact stiffness per unit mass.

- **Dead zone (`mj_threshold.py`, `mj_threshold.log`):** below a depth h* MuJoCo applies exactly zero contact force and D = 0. h*/(a/k) = 0.9992 at k = 1e8, 0.72 at 1e6, 0.62 at 1e4, 0.63 at 1e6 with damping. Cause: MuJoCo's constraint force is zero whenever the free acceleration already exceeds its reference acceleration aref = -b v - k r.
- **Onset (`mj_onset.py`, `mj_onset.log`):** just above h* at k = 1e8, D/(h - h*)^1.5 ranges over 1.32e6 to 2.04e6 across the sampled offsets h = h*(1+0.001) to h*(1+0.1) (1.32, 1.55, 1.93, 2.04, 1.94, all x1e6), continuous; that is the same order as Drake's c k = 0.022 x 1e8 = 2.2e6 (`sim6/`), not a single shared constant.
- **Large margins (`mj_graze.py`, `mj_graze.log`):** above a/k at stiff contact k = 1e8, D has an intermediate square-root range with local slope 0.50 to 0.55. At the largest margins tried the slope rises to 0.71, with and without damping (`mj_graze.log`: k1e8_b0 and k1e8_b2000 both end at 0.71). The value 0.74 occurs only at k = 1e6 (k1e6_b0 and k1e6_b200), where no intermediate square-root range is claimed, and neither range is claimed at k = 1e4. With MuJoCo's default contact settings there is no force below about 1 mm in this tap.

Meaning for Theorem 1, in these MuJoCo taps: soft contact caps the measured deviation at the
crossover rather than removing the intermediate square-root range. Local scaling reading only,
with constants omitted: the rigid velocity jump is proportional to sqrt(a h). If that velocity
difference persisted for a short local time tau_loc to where the deviation is read, with no
restoring feedback in between, it would give D proportional to tau_loc sqrt(a h). Here tau_loc is
that local propagation time, not the event spacing tau used elsewhere. At the crossover h ~ a/k
that reading gives D proportional to tau_loc a/sqrt(k), and with eps comparable to h a gain D/eps
proportional to tau_loc sqrt(k). This is a crossover scaling estimate in these runs, not a bound
for a general loop or reading time. Below the crossover the measured gain falls off.
