# Disproof of Sun's q-log-convexity conjecture for all m ≥ 4

[![CI](https://github.com/sntntHb/sun2026-conj1-1-disproof/actions/workflows/ci.yml/badge.svg)](https://github.com/sntntHb/sun2026-conj1-1-disproof/actions/workflows/ci.yml)
[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24647197.svg)](https://doi.org/10.5281/zenodo.24647197)

Z.-W. Sun, *A family of polynomials and related congruences and series*,
[arXiv:2505.02767v4](https://arxiv.org/abs/2505.02767v4) (10 Feb 2026), Conjecture 1.1(i), second part:

> For each integer m ≥ 2 the sequence P_n^{(m)}(q) = Σ_{k=0}^{n} C(n+k, k)^m q^k (n ≥ 0) is q-log-convex,
> i.e. every coefficient of P_{n-1}P_{n+1} − P_n² is nonnegative for every n ≥ 1.

**This repository shows that the conjecture is false for every m ≥ 4.**

## Result

For n ≥ 3 the coefficient of q² in P_{n+1}P_{n-1} − P_n² is

```
C_m(n,2) = C(n+3,2)^m + (n(n+2))^m + C(n+1,2)^m − (n+1)^(2m) − 2·C(n+2,2)^m
```

| m | n | C_m(n,2) | first negative n? |
|---|---|---|---|
| 4 | 23 | −2 999 950 | yes (positive for n = 1,…,22) |
| 5 | 7 | −499 140 | yes |
| 5 | 8 | −15 290 100 | no (n = 7 is already negative) |
| 6 | 5 | −16 768 024 | yes |
| 7 | 4 | −47 674 410 | yes |
| ≥ 8 | 4 | 21^m + 24^m + 10^m − 25^m − 2·15^m < 0 | — |

For m ≥ 8: 21^8 + 24^8 = 147 898 173 537 < 152 587 890 625 = 25^8, and
21^(m+1) + 24^(m+1) ≤ 24(21^m + 24^m) < 24·25^m < 25^(m+1); also 10^m < 2·15^m.

**Asymptotics** (N = n + 1, fixed m ≥ 2):

```
C_m(n,2) = −m (1 − (2m−1)/2^(m−1)) N^(2m−2) + O_m(N^(2m−3))
```

so C_m(n,2) → −∞ for every m ≥ 4 (infinitely many counterexamples). The leading
coefficient is positive for m = 2, 3. **The cases m = 2 and m = 3 remain open**
(no negative coefficient was found for 1 ≤ n ≤ 60, which is numerical evidence only).

## Contents

| Path | Contents |
|---|---|
| `scripts/verify_disproof.py` | Exact integer verification (no floating point). Exit code 0 iff all checks pass. |
| `lean/` | Lean 4 + Mathlib formal proof (`lake build`). |
| `paper/main.tex`, `paper/main.pdf` | Paper. |
| `docs/submission_guide.md` | Checklist and text for Zenodo / arXiv. |

## Reproduce

```bash
python3 scripts/verify_disproof.py          # ALL CHECKS PASSED

cd lean
lake exe cache get                          # download prebuilt Mathlib
lake build                                  # Build completed successfully
```

Toolchain: `leanprover/lean4:v4.36.0`, Mathlib tag `v4.36.0`.

## Formal statements (namespace `SunConj`)

| Lean name | Statement |
|---|---|
| `coeff_two_eq` | for n ≥ 3: `(P (n+1) m * P (n-1) m - P n m ^ 2).coeff 2 = Cm m n` (with `P n m : ℤ[X]`) |
| `not_qlogconvex` | `∀ m ≥ 4, ∃ n ≥ 1, (P (n+1) m * P (n-1) m - P n m ^ 2).coeff 2 < 0` |
| `Cm_four_neg` | `∀ m ≥ 8, Cm m 4 < 0` |
| `explicit_values`, `m5_n7` | the table values |
| `m4_positive_below` | `∀ n ∈ [3, 22], 0 < Cm 4 n` |

No `sorry`, `admit`, `axiom` declarations or `native_decide`.
`#print axioms` (run from a temporary file outside the repository) reports for every theorem
only `propext`, `Classical.choice`, `Quot.sound` (the purely computational ones
`explicit_values`, `m5_n7` use only `propext`).
The asymptotic statement is proved on paper and checked by exact polynomial arithmetic for
2 ≤ m ≤ 20; it is not formalized.

## 日本語概要

Sun (2026) の予想 1.1(i) 後半「すべての m ≥ 2 で Σ C(n+k,k)^m q^k が q-対数凸」は、
m ≥ 4 のすべてで偽です。P_{n+1}P_{n−1} − P_n² の q² の係数が上表の n で負になります。
Lean 4 で m ≥ 4 全体の反証を `sorry` なしで形式証明しています。m = 2, 3 は未解決です。

## Citation

Archived on Zenodo: concept DOI [10.5281/zenodo.24647197](https://doi.org/10.5281/zenodo.24647197)
(always resolves to the latest version); v1.0.1: [10.5281/zenodo.24647198](https://doi.org/10.5281/zenodo.24647198).

## License

Code: MIT. Paper text: CC BY 4.0.
