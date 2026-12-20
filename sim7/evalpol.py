"""Success rate of a trained policy on held-out seeds (2000+). Historical MLP count from this script has no saved output in this repository and is not verified here."""
import numpy as np, sys, policy as P, expert as E, collect as C
r = P.Runner(sys.argv[1]); N = int(sys.argv[2]); succ = 0
for i in range(N):
    env = E.make_env(seed=2000 + i, horizon=300); o = env.reset(); r.reset(); ok = False
    for t in range(300):
        o, _, _, _ = env.step(r(C.obs_vec(o)))
        if env._check_success(): ok = True
    ok = ok and bool(env._check_success()); succ += ok; env.close(); del env
    print(i, ok, flush=True)
print("success rate", succ/N)
