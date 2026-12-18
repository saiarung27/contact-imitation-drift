"""Is the one-wall 'no chaining' result tied to the overdamped controller? Same coupling test as close_coupling.py
with a lightly damped closed loop (KD = 1, FB_V = 0: poles of s^2 + s + 72, damping ratio about 0.06).
A positive h2/dev1 means an overshoot on tap 1 throws the learner TOWARD the wall on tap 2.
"""
import exact_sim as S
S.KD = 1.0; S.FB_V = 0.0
import close_coupling as C
C.main(Es=(0.0,), spacings=(0.3, 0.5, 0.7, 1.0))
