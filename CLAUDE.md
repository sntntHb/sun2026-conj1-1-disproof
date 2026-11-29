# CLAUDE.md — sun2026-conj1-1-disproof

Disproof of Z.-W. Sun, arXiv:2505.02767v4, Conjecture 1.1(i) (second part) for all m ≥ 4.

## Rules for any change in this repository
- Every number, counterexample or identity written in `paper/` or `README.md` must first
  be checked by `scripts/verify_disproof.py` using exact Python integers (no floats).
  Add a `check(...)` line for any new claim and keep the script passing.
- Lean (`lean/`): never use `sorry`, `admit`, `axiom` declarations or `native_decide`.
  `lake build` must finish without errors. Check axioms with a temporary file *outside*
  the repository, e.g.
  `printf 'import SunConj\n#print axioms SunConj.not_qlogconvex\n' > /tmp/Ax.lean && lake env lean /tmp/Ax.lean`;
  only `propext`, `Classical.choice`, `Quot.sound` are acceptable. Never commit `#print axioms`.
- Toolchain is pinned: `leanprover/lean4:v4.36.0`, Mathlib `v4.36.0`. Use `lake exe cache get`.
- Do not create accounts or submit to Zenodo / arXiv / OEIS from automation; prepare text in `docs/`.

## Commands
- `python3 scripts/verify_disproof.py`
- `cd lean && lake exe cache get && lake build`
- `cd paper && latexmk -pdf main.tex`
