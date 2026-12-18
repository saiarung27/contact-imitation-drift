# Candidate cards (2026-12-18)

## A. Real sixth-order singularities of the 3RR planar pentad (SELECT)
- Question: over real planar four-bars OPQR, how many of the 72 complex pentads (third leg S-T, length r3) giving a multiplicity-6 assembly can be real?
- Source: Wampler, Husty, Hauenstein, "Sixth-order singularities of the 3RR planar pentad mechanism", Adv. Math. Robotics, SPAR 39, Springer 2026, 155-163, Sec 5:
  "It is unknown at this time what the maximum number of real solutions can be ... only that it will be an even number less than or equal to 72."
- Known: 72 nonsingular complex solutions for general four-bar (1920-path 4-homogeneous homotopy; 72-path parameter homotopy, 36 with reflection symmetry); solutions come in reflection pairs.
- Contribution: certified witness four-bar with many real solutions; ideally all 72 real (settles max = 72). Upper-bound proof below 72 would be hard.
- First experiment (cap: 1 day laptop): reproduce 72/32/8/1536 counts on random complex parameters with HomotopyContinuation.jl from eqs (7)-(8);
  falsifier: counts don't match -> stop, recheck formulation. Then sample 10^4 real four-bars, histogram real counts, hill-climb.
- Verification: interval Newton/Krawczyk certificate per real root (independent script, exact rationals); record the real definition used (S,T real; q3=r3^2 > 0 or any real).
- Risks: narrow audience; original authors may pursue it; "real" must match physical meaning.

## B. PSPACE-hardness of k x k square reconfiguration, k = 2..7, simple grid polygons
- Source: Abrahamsen, Buchin, Buchin, Kleist, Löffler, Schlipf, Schulz, Stade, SoCG 2025 (LIPIcs 332:1, arXiv 2412.21017), Discussion.
- Known: PSPACE-complete for 8x8 (labeled and unlabeled), trivial for k=1; 8 enters via 4x4 reference centres on spacing-8 lattice (Lemma 6).
- First step: read full arXiv version; isolate every use of k=8; try k=4; write a brute-force simulator of gadgets on a fine grid for k=2,3,4.
- Fallback: hardness for some k<8. Risk: author group active; proof craft heavy; continuous motion makes exhaustive checks only partial evidence.

## C. TC(B_k(Theta_3)) for large k (PARK, stretch)
- Source: Knudsen, "Farber's conjecture and beyond", arXiv 2402.03022v2 (26 Jun 2024), Sec 5 Problem 3; Sec 4.2: no indecomposable unordered maximal torus blocks the usual lower-bound method.
- First step: compute cohomology rings of B_k(Theta_3) (Swiatkowski model) for small k and zero-divisor cup lengths over several fields.
