"""Summarize drift JSON files: per eps, mean / median / max of D/eps over windows, split by window label, and the
log-log slopes of mean D, median D and max D against eps. (For comparison only: the abstract recursion gives a linear mean under (A), (B), (S), (I), (AC) and its spacing threshold, and a square-root worst case under Theorem 1's spacing; neither is claimed for this system.)"""
import numpy as np, json, glob, sys
files = sys.argv[1:]; W = []
for f in files:
    for rec in json.load(open(f)):
        for w in rec["windows"]: W.append(dict(w, seed=rec["seed"]))
EPS = np.logspace(-6, -2, 9)
def stats(ws, name):
    if not ws: return
    D = np.array([w["D"] for w in ws]); R = D/EPS
    print(f"{name}: {len(ws)} windows")
    print("   eps        " + " ".join(f"{e:8.0e}" for e in EPS))
    for lab, v in [("mean D/eps", R.mean(0)), ("median D/eps", np.median(R, 0)), ("max D/eps", R.max(0)),
                   ("share D/eps>1", (R > 1).mean(0))]:
        print(f"   {lab:12s} " + " ".join(f"{x:8.3g}" for x in v))
    for lab, v in [("mean D", D.mean(0)), ("median D", np.median(D, 0)), ("max D", D.max(0))]:
        s = np.polyfit(np.log(EPS), np.log(v), 1)[0]; s_hi = np.polyfit(np.log(EPS[4:]), np.log(v[4:]), 1)[0]
        print(f"   slope of {lab:9s} vs eps: all eps {s:.2f}, eps >= 1e-4 {s_hi:.2f}")
stats(W, "all windows")
stats([w for w in W if w["contact_change"]], "windows where nut-peg contact changes")
stats([w for w in W if not w["contact_change"]], "windows with no nut-peg contact change")
stats([w for w in W if -6 <= w["rel"] <= 0], "windows starting 0-6 steps before first nut-peg contact")
