"""Fast checks of the load-bearing pieces: Lemma 1 (square-root jump), Lemma 2, the anti-concentration
integral behind Theorem 2, the exact simulator's shallow-impact fix, and the proof-check regression log.
Run from the repo root:  python3 -m pytest -q
"""
import math
import pathlib
import subprocess
import sys

import numpy as np
import sympy as sp

ROOT = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "sim2"))

import exact_sim as S  # noqa: E402
import exact_sim_v1_buggy as S1  # noqa: E402


def test_lemma1_square_root_jump():
    """Wall at x = 0, free flight x = h - a t^2/2 with apex at t = 0. Hit vs free run after the impact:
    v gap = -(1+E) sqrt(2 a h), x gap = -(1+E)(sqrt(2 a h) s + 2h)."""
    a, h, E, s = sp.symbols("a h E s", positive=True)
    tau = sp.sqrt(2 * h / a)                    # impact at t = -tau
    x_free = h - a * s ** 2 / 2
    v_free = -a * s
    v_imp = a * tau                             # speed at impact
    assert sp.simplify(v_imp - sp.sqrt(2 * a * h)) == 0
    T = s + tau                                 # time since impact
    x_hit = -E * v_imp * T - a * T ** 2 / 2
    v_hit = -E * v_imp - a * T
    assert sp.simplify(v_hit - v_free + (1 + E) * sp.sqrt(2 * a * h)) == 0
    assert sp.simplify(sp.expand(x_hit - x_free) + (1 + E) * (sp.sqrt(2 * a * h) * s + 2 * h)) == 0


def _G(m, D):
    return np.minimum(np.sqrt(D), D / np.sqrt(np.abs(m)))


def test_lemma2_holder_bound():
    rng = np.random.default_rng(0)
    n = 200_000
    m = rng.choice([-1, 1], n) * 10.0 ** rng.uniform(-8, 0, n)
    D = 10.0 ** rng.uniform(-8, 0, n)
    h1 = m + D * rng.uniform(-1, 1, n)
    h2 = m + D * rng.uniform(-1, 1, n)
    lhs = np.abs(np.sqrt(np.maximum(h1, 0)) - np.sqrt(np.maximum(h2, 0)))
    ratio = np.max(lhs / _G(m, D))
    assert ratio <= 2.0            # proved constant
    assert ratio <= math.sqrt(2) + 1e-9   # observed constant (PROOF_1D.md)


def test_anticoncentration_integral():
    """E[G(m, D)] <= kappa D for m uniform-density p on [-M, M], kappa = 4 p sqrt(M) + 1/sqrt(M)."""
    Dl, M = sp.symbols("D M", positive=True)
    m = sp.symbols("m", positive=True)
    # D <= M: int_{-M}^{M} min(sqrt D, D/sqrt|m|) dm
    I = 2 * (sp.integrate(sp.sqrt(Dl), (m, 0, Dl)) + sp.integrate(Dl / sp.sqrt(m), (m, Dl, M)))
    assert sp.simplify(I - (4 * Dl * sp.sqrt(M) - 2 * Dl ** sp.Rational(3, 2))) == 0
    rng = np.random.default_rng(1)
    worst = 0.0
    for _ in range(2000):
        Mv = 10.0 ** rng.uniform(-4, 1)
        Dv = 10.0 ** rng.uniform(-6, 2)
        p = 1.0 / (2 * Mv)
        grid = np.linspace(-Mv, Mv, 20000)   # even count: m = 0 is not a node
        # np.trapezoid is numpy >= 2.0; np.trapz is the same rule on older
        # numpy. Choose lazily so the deprecated alias is not touched on
        # numpy >= 2.0 (getattr's default would be evaluated eagerly).
        trapezoid = np.trapezoid if hasattr(np, 'trapezoid') else np.trapz
        EG = trapezoid(_G(grid, Dv), grid) * p
        kappa = 4 * p * math.sqrt(Mv) + 1 / math.sqrt(Mv)
        worst = max(worst, EG / (kappa * Dv))
    assert worst <= 1.0


def _shallow_hit(module, pen):
    """One control step that starts below the wall and whose first-substep parabola peaks pen above it."""
    d, acc = 1e-6, -10.0
    v = math.sqrt(2 * abs(acc) * (d + pen))
    x = module.W - d
    u = x + (acc + module.KD * v) / module.KP   # makes KP (u - x) - KD v == acc at the start
    _, _, impact = module.physics(np.array([x]), np.array([v]), np.array([u]), 0.0)
    return bool(impact[0])


def test_shallow_impact_detected_by_fixed_simulator():
    for pen in (1e-12, 1e-9, 1e-7):
        assert _shallow_hit(S, pen), pen


def test_v1_simulator_bug_is_real():
    """Regression evidence for the Dec 18 fix: v1 misses the same shallow impacts."""
    assert not _shallow_hit(S1, 1e-9)


def test_no_wall_effect_far_from_wall():
    x = np.full(5, 0.2); v = np.linspace(-0.1, 0.1, 5); u = np.full(5, 0.3)
    a = S.physics(x, v, u, 0.5, wall=True)
    b = S.physics(x, v, u, 0.5, wall=False)
    assert np.allclose(a[0], b[0]) and np.allclose(a[1], b[1]) and not a[2].any()


def test_tighten_checks_regression():
    out = subprocess.run([sys.executable, "tighten_checks.py"], cwd=ROOT / "proof",
                         capture_output=True, text=True, check=True).stdout
    assert out == (ROOT / "proof" / "tighten_checks.log").read_text()
