import Mathlib

/-!
# Disproof of Sun's q-log-convexity conjecture for `m ≥ 4`

Z.-W. Sun (arXiv:2505.02767v4, Conjecture 1.1(i)) conjectured that for every integer
`m ≥ 2` the polynomial sequence `P_n^{(m)}(q) = ∑_{k=0}^n C(n+k,k)^m q^k` is `q`-log-convex,
i.e. `P_{n-1}P_{n+1} - P_n^2` has nonnegative coefficients for all `n ≥ 1`.

We show the `q^2`-coefficient of `P_{n+1}P_{n-1} - P_n^2` equals the closed form `Cm m n`
for `n ≥ 3` (`coeff_two_eq`) and that it is negative for a suitable `n` whenever `m ≥ 4`
(`not_qlogconvex`). All proofs are complete and checked by the Lean kernel;
only the standard axioms `propext`, `Classical.choice`, `Quot.sound` are used.
-/

open Polynomial Finset

namespace SunConj

/-- `P n m = ∑_{k=0}^{n} C(n+k,k)^m q^k ∈ ℤ[q]`. -/
noncomputable def P (n m : ℕ) : ℤ[X] :=
  ∑ k ∈ range (n + 1), C (((n + k).choose k : ℤ) ^ m) * X ^ k

lemma coeff_P (n m k : ℕ) (hk : k ≤ n) :
    (P n m).coeff k = ((n + k).choose k : ℤ) ^ m := by
  unfold P
  rw [finsetSum_coeff]
  simp only [coeff_C_mul, coeff_X_pow]
  rw [Finset.sum_eq_single k]
  · simp
  · intro b _ hb; simp [Ne.symm hb]
  · intro h; exact absurd (Finset.mem_range.mpr (Nat.lt_succ_of_le hk)) h

/-- The coefficient `C_m(n,2)` in closed form. -/
def Cm (m n : ℕ) : ℤ :=
  ((n + 3).choose 2 : ℤ) ^ m + ((n * (n + 2) : ℕ) : ℤ) ^ m + ((n + 1).choose 2 : ℤ) ^ m
    - ((n + 1 : ℕ) : ℤ) ^ (2 * m) - 2 * ((n + 2).choose 2 : ℤ) ^ m

lemma coeff_two_mul (f g : ℤ[X]) :
    (f * g).coeff 2 = f.coeff 0 * g.coeff 2 + f.coeff 1 * g.coeff 1 + f.coeff 2 * g.coeff 0 := by
  rw [coeff_mul]
  rw [show (2 : ℕ) = 1 + 1 from rfl, Finset.Nat.antidiagonal_succ, Finset.sum_cons,
    Finset.Nat.antidiagonal_succ, Finset.sum_map, Finset.sum_cons]
  simp
  ring

/-- For `n ≥ 3`, the `q^2`-coefficient of `P_{n+1} P_{n-1} - P_n^2` is `C_m(n,2)`. -/
theorem coeff_two_eq (m n : ℕ) (hn : 3 ≤ n) :
    (P (n + 1) m * P (n - 1) m - P n m ^ 2).coeff 2 = Cm m n := by
  obtain ⟨t, rfl⟩ : ∃ t, n = t + 3 := ⟨n - 3, by omega⟩
  rw [coeff_sub, sq, coeff_two_mul, coeff_two_mul]
  have h1 : t + 3 - 1 = t + 2 := by omega
  rw [h1]
  have a0 : (P (t+3+1) m).coeff 0 = 1 := by rw [coeff_P _ _ 0 (by omega)]; simp
  have a1 : (P (t+3+1) m).coeff 1 = ((t:ℤ)+5) ^ m := by
    rw [coeff_P _ _ 1 (by omega)]; simp; ring_nf
  have a2 : (P (t+3+1) m).coeff 2 = ((t+6).choose 2 : ℤ) ^ m := by
    rw [coeff_P _ _ 2 (by omega)]
  have b0 : (P (t+2) m).coeff 0 = 1 := by rw [coeff_P _ _ 0 (by omega)]; simp
  have b1 : (P (t+2) m).coeff 1 = ((t:ℤ)+3) ^ m := by
    rw [coeff_P _ _ 1 (by omega)]; simp; ring_nf
  have b2 : (P (t+2) m).coeff 2 = ((t+4).choose 2 : ℤ) ^ m := by
    rw [coeff_P _ _ 2 (by omega)]
  have c0 : (P (t+3) m).coeff 0 = 1 := by rw [coeff_P _ _ 0 (by omega)]; simp
  have c1 : (P (t+3) m).coeff 1 = ((t:ℤ)+4) ^ m := by
    rw [coeff_P _ _ 1 (by omega)]; simp; ring_nf
  have c2 : (P (t+3) m).coeff 2 = ((t+5).choose 2 : ℤ) ^ m := by
    rw [coeff_P _ _ 2 (by omega)]
  rw [a0, a1, a2, b0, b1, b2, c0, c1, c2]
  unfold Cm
  have e : (((t + 3) * (t + 3 + 2) : ℕ) : ℤ) ^ m = ((t:ℤ)+5) ^ m * ((t:ℤ)+3) ^ m := by
    rw [← mul_pow]; push_cast; ring_nf
  have f : (((t + 3 + 1 : ℕ)) : ℤ) ^ (2 * m) = ((t:ℤ)+4) ^ m * ((t:ℤ)+4) ^ m := by
    rw [← mul_pow, ← sq, ← pow_mul, mul_comm 2 m]; push_cast; ring_nf
  rw [e, f]
  have g1 : t + 3 + 3 = t + 6 := by omega
  have g2 : t + 3 + 1 = t + 4 := by omega
  have g3 : t + 3 + 2 = t + 5 := by omega
  rw [g1, g2, g3]
  ring

lemma key_ge8 (m : ℕ) (hm : 8 ≤ m) : (21:ℤ) ^ m + 24 ^ m < 25 ^ m := by
  induction m, hm using Nat.le_induction with
  | base => norm_num
  | succ k hk ih =>
    have h21 : (0:ℤ) ≤ 21 ^ k := by positivity
    calc (21:ℤ) ^ (k+1) + 24 ^ (k+1) = 21 * 21 ^ k + 24 * 24 ^ k := by ring
      _ ≤ 24 * (21 ^ k + 24 ^ k) := by nlinarith
      _ < 24 * 25 ^ k := by linarith
      _ ≤ 25 ^ (k+1) := by rw [pow_succ]; nlinarith [pow_pos (by norm_num : (0:ℤ) < 25) k]

lemma Cm_four_neg (m : ℕ) (hm : 8 ≤ m) : Cm m 4 < 0 := by
  have h := key_ge8 m hm
  have h2 : (10:ℤ) ^ m ≤ 15 ^ m := pow_le_pow_left₀ (by norm_num) (by norm_num) m
  have h3 : (0:ℤ) < 15 ^ m := by positivity
  unfold Cm
  norm_num [Nat.choose]
  have h5 : (5:ℤ) ^ (2 * m) = 25 ^ m := by rw [pow_mul]; norm_num
  rw [h5]
  linarith

/-- **Main theorem.** For every `m ≥ 4` the sequence `(P_n^{(m)}(q))_n` is not
`q`-log-convex: some `q^2`-coefficient of `P_{n+1}P_{n-1} - P_n^2` is negative. -/
theorem not_qlogconvex (m : ℕ) (hm : 4 ≤ m) :
    ∃ n, 1 ≤ n ∧ (P (n + 1) m * P (n - 1) m - P n m ^ 2).coeff 2 < 0 := by
  rcases (show m = 4 ∨ m = 5 ∨ m = 6 ∨ m = 7 ∨ 8 ≤ m by omega) with h | h | h | h | h
  · subst h; refine ⟨23, by norm_num, ?_⟩; rw [coeff_two_eq _ _ (by norm_num)]
    unfold Cm; norm_num [Nat.choose]
  · subst h; refine ⟨8, by norm_num, ?_⟩; rw [coeff_two_eq _ _ (by norm_num)]
    unfold Cm; norm_num [Nat.choose]
  · subst h; refine ⟨5, by norm_num, ?_⟩; rw [coeff_two_eq _ _ (by norm_num)]
    unfold Cm; norm_num [Nat.choose]
  · subst h; refine ⟨4, by norm_num, ?_⟩; rw [coeff_two_eq _ _ (by norm_num)]
    unfold Cm; norm_num [Nat.choose]
  · exact ⟨4, by norm_num, by rw [coeff_two_eq _ _ (by norm_num)]; exact Cm_four_neg m h⟩

/-- `m = 5`: the first negative value occurs already at `n = 7`. -/
theorem m5_n7 : Cm 5 7 = -499140 := by unfold Cm; norm_num [Nat.choose]

/-- Explicit values used in the paper. -/
theorem explicit_values :
    Cm 4 23 = -2999950 ∧ Cm 5 8 = -15290100 ∧ Cm 6 5 = -16768024 ∧ Cm 7 4 = -47674410 := by
  unfold Cm; norm_num [Nat.choose]

/-- `m = 4`: the closed form is positive for `3 ≤ n ≤ 22`, so `n = 23` is the first
counterexample among `n ≥ 3`. -/
theorem m4_positive_below : ∀ n ∈ Finset.Icc 3 22, 0 < Cm 4 n := by
  unfold Cm; decide

end SunConj
