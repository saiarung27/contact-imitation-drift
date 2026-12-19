"""Figures for main.tex, from saved outputs only. Run: python3 paper/make_figures.py"""
import json
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

plt.rcParams.update({"font.size": 9, "axes.spines.top": False, "axes.spines.right": False})

# Fig 1: grazing schematic (constant-acceleration model of Lemma 1)
t = np.linspace(-1, 1, 400)
a = 1.0
fig, axes = plt.subplots(1, 2, figsize=(6.2, 2.4), gridspec_kw={"width_ratios": [1.3, 1]})
axes[0].plot(t, -a * t**2 / 2, label="exact graze, $h=0$")
h, E = 0.04, 0.0
ti = -np.sqrt(2 * h / a)          # impact time, free apex would be h
vi = np.sqrt(2 * a * h)           # speed into the wall
x = np.where(t < ti, h - a * t**2 / 2,
             -E * vi * (t - ti) - a * (t - ti)**2 / 2)  # Newton impact, leaves at once
axes[0].plot(t, x, label="$h>0$: impact, $E=0$")
axes[0].axhline(0, color="k", lw=1)
axes[0].text(0.55, 0.012, "wall", fontsize=8)
axes[0].set_xlabel("time"); axes[0].set_ylabel("gap $x(t)$")
axes[0].legend(frameon=False, fontsize=8)
h = np.logspace(-6, -1, 100)
axes[1].loglog(h, np.sqrt(2 * a * h), label="$(1+E)\\sqrt{2ah}$, $E=0$")
axes[1].loglog(h, h, "--", color="gray", label="linear in $h$")
axes[1].set_xlabel("apex height $h$"); axes[1].set_ylabel("velocity jump")
axes[1].legend(frameon=False, fontsize=8)
fig.tight_layout(); fig.savefig("paper/fig_graze.pdf"); plt.close(fig)

# Fig 2: margin map (sim2) + exponent halving (sim2 two walls)
mm = json.load(open("sim2/margin_map.json"))
tw = json.load(open("sim2/two_walls.json"))
fig, axes = plt.subplots(1, 2, figsize=(6.2, 2.4))
for eps in ["1e-03", "1e-04", "1e-05"]:
    rows = mm[f"E0.0_eps{eps}"]
    m = [r["m"] for r in rows]; y = [r["dx_max"] for r in rows]  # already Dx/eps
    axes[0].loglog(np.abs(m), y, "o-", ms=3, label=f"$\\varepsilon=10^{{-{int(eps[-1])}}}$")
axes[0].set_xlabel("margin $|m|$"); axes[0].set_ylabel(r"max $D_x/\varepsilon$")
axes[0].legend(frameon=False, fontsize=8)
taps = np.arange(1, 6)
axes[1].plot(taps, tw["graze_E0.0_tapd1.0"]["alpha_max"], "o-", label="two walls, 1.0 s")
axes[1].plot(taps, tw["graze_E0.0_tapd4.0"]["alpha_max"], "s-", label="two walls, 4.0 s")
axes[1].plot(taps, 0.5**taps, "--", color="gray", label="halving $2^{-k}$")
axes[1].set_xlabel("tap"); axes[1].set_ylabel("worst-case exponent")
axes[1].set_xticks(taps); axes[1].legend(frameon=False, fontsize=8)
fig.tight_layout(); fig.savefig("paper/fig_sims.pdf"); plt.close(fig)
print("wrote paper/fig_graze.pdf paper/fig_sims.pdf")
