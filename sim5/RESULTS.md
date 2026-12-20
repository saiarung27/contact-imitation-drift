# sim5: grazing in MuJoCo (soft-constraint contact) (Dec 18, 2026)

Run with MuJoCo 4.2.0 (see `requirements-engines.txt`). Rerun Dec 19 in a clean copy (MuJoCo 4.2.0, Python 3.13): `mj_threshold.log`, `mj_graze.log` and `mj_onset.log` identical, and `mj_threshold.json` and `mj_graze.json` identical (logs compared without numpy's RuntimeWarning lines). `mj_onset.py` reads `mj_threshold.json`, so run it after `mj_threshold.py`.

Setup (`mj1d.py`): one body under PD control taps toward a wall placed so that its free apex would pass the wall by h. D(h) = largest change in position caused by the wall. a = acceleration away from the wall at the free apex (18.8 here), k = contact stiffness per unit mass.

- **Dead zone (`mj_threshold.py`, `mj_threshold.log`):** below a depth h* MuJoCo applies exactly zero contact force and D = 0. h*/(a/k) = 0.9992 at k = 1e8, 0.72 at 1e6, 0.62 at 1e4, 0.63 at 1e6 with damping. Cause: MuJoCo's constraint force is zero whenever the free acceleration already exceeds its reference acceleration aref = -b v - k r.
- **Onset (`mj_onset.py`, `mj_onset.log`):** just above h*, D is about 2e6 (h - h*)^1.5 (k = 1e8), continuous, the same constant as Drake's (`sim6/`).
- **Large margins (`mj_graze.py`, `mj_graze.log`):** for h much larger than a/k with stiff contact, D follows the square-root law (local slope 0.50 to 0.55). With MuJoCo's default contact settings there is no force below about 1 mm in this tap.

Meaning for Theorem 1: a compliant engine caps the effect rather than removing it. At the crossover eps ~ a/k, D is of order sqrt(a/k), so D/eps is of order sqrt(k/a) at that scale; below the crossover the gain falls off.
