# sim6: grazing in Drake (compliant point contact) (Dec 18, 2026)

Run with Drake 1.60 (see `requirements-engines.txt`). Historical rerun on 2026-12-19 in a clean copy, on the code and saved outputs as they then stood (Drake 1.60.0, Python 3.13): all five `drake_graze` sweeps identical, with logs identical except printed run times and json identical. That December 19, 2026 rerun is historical evidence, not a claim about the current reproduce script, which does not rerun sim6. `drake1d.py` imports `mj1d.py` from `../sim5` for the shared constants and the MuJoCo comparison.

Same tap as `sim5/`. Drake has no exactly rigid contact mode; this uses its continuous point contact with Hunt-Crossley damping.

- **Self-checks (`drake_selftest.py`, `drake_contacttest.py`):** free flight agrees with MuJoCo to 9e-15; static penetration matches KP x 0.01 / (KP + k) for k = 1e4, 1e6, 1e8.
- **Grazing law (`drake_graze.py k d`, outputs `drake_graze_k*_d*.json` and `.log`):** local slope 1.50 for h much smaller than a/k (D = c k h^1.5 with c = 0.022 in this tap; impulse ~ k h^1.5 a^-0.5, the soft-impact normal form of Ma et al. 2008, credited), at stiff contact k = 1e8, an intermediate square-root range above a/k, with local slope 0.50 to 0.55 rising to 0.71 at the largest margins tried without damping and 0.68 with damping d = 0.5 (`drake_graze_k1e8_d0.log`, `drake_graze_k1e8_d0.5.log`). The value 0.74 occurs only at k = 1e6 without damping (`drake_graze_k1e6_d0.log`; the damped k = 1e6 sweep reaches 0.73 and ends at 0.70), where no intermediate square-root range is claimed, and neither range is claimed at k = 1e4. There is an overshoot near a/k and no dead zone. Damping d = 0.5 in the units of the sweep changes the largest-margin slope from 0.71 to 0.68 at k = 1e8 and leaves the intermediate range in place; it is not claimed to change nothing in general.

MuJoCo behaves like Drake shifted by a/k. Soft contact caps the square-root effect; it does not remove it.
