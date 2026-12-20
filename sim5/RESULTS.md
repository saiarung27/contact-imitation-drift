# sim5: grazing in MuJoCo (soft-constraint contact) (Dec 18, 2026)

Run with MuJoCo 4.2.0 (see `requirements-engines.txt`). Rerun Dec 19 in a clean copy (MuJoCo 4.2.0, Python 3.13): `mj_threshold.log`, `mj_graze.log` and `mj_onset.log` identical, and `mj_threshold.json` and `mj_graze.json` identical (logs compared without numpy's RuntimeWarning lines). `mj_onset.py` reads `mj_threshold.json`, so run it after `mj_threshold.py`.

Setup (`mj1d.py`): one body under PD control taps toward a wall placed so that its free apex would pass the wall by h. D(h) = largest change in position caused by the wall. a = acceleration away from the wall at the free apex (18.8 here), k = contact stiffness per unit mass.

- **Dead zone (`mj_threshold.py`, `mj_threshold.log`):** below a depth h* MuJoCo applies exactly zero contact force and D = 0. h*/(a/k) = 0.9992 at k = 1e8, 0.72 at 1e6, 0.62 at 1e4, 0.63 at 1e6 with damping. Cause: MuJoCo's constraint force is zero whenever the free acceleration already exceeds its reference acceleration aref = -b v - k r.
- **Onset (`mj_onset.py`, `mj_onset.log`):** just above h*, D is about 2e6 (h - h*)^1.5 (k = 1e8), continuous, the same constant as Drake's (`sim6/`).
- **Large margins (`mj_graze.py`, `mj_graze.log`):** above a/k at stiff contact k = 1e8, D has an intermediate square-root range with local slope 0.50 to 0.55. At the largest margins tried the slope rises to 0.71, with and without damping (`mj_graze.log`: k1e8_b0 and k1e8_b2000 both end at 0.71). The value 0.74 occurs only at k = 1e6 (k1e6_b0 and k1e6_b200), where no intermediate square-root range is claimed, and neither range is claimed at k = 1e4. With MuJoCo's default contact settings there is no force below about 1 mm in this tap.

Meaning for Theorem 1: a compliant engine caps the effect rather than removing it. The velocity jump at a graze is of order sqrt(a h). Propagated over a time tau, it gives a position deviation of order tau sqrt(a h). At the crossover h ~ a/k the deviation is of order tau a/sqrt(k). With eps of order h, the gain D/eps at that scale is of order tau sqrt(k), and a cancels. Below the crossover the gain falls off.
