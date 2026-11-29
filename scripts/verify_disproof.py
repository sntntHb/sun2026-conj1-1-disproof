#!/usr/bin/env python3
"""Exact-integer verification of the disproof of Sun (2026), arXiv:2505.02767v4,
Conjecture 1.1(i), second part, for every m >= 4.

    P_n^{(m)}(q) = sum_{k=0}^{n} C(n+k, k)^m q^k

The conjecture asserts that P_{n-1} P_{n+1} - P_n^2 has nonnegative coefficients
for every n >= 1.  We show that its q^2-coefficient C_m(n, 2) is negative for a
suitable n whenever m >= 4.

Only Python integers (arbitrary precision) are used; no floating point at all.
Exit status is 0 iff every check passes.
"""
from math import comb
import sys

FAILURES = []


def check(label, cond):
    print(("PASS  " if cond else "FAIL  ") + label)
    if not cond:
        FAILURES.append(label)


# ---------------------------------------------------------------- definitions
def P(n, m):
    """Coefficient list of P_n^{(m)}(q)."""
    return [comb(n + k, k) ** m for k in range(n + 1)]


def polymul(a, b):
    r = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            r[i + j] += x * y
    return r


def delta(n, m):
    """Coefficient list of P_{n+1} P_{n-1} - P_n^2 (n >= 1)."""
    A = polymul(P(n + 1, m), P(n - 1, m))
    B = polymul(P(n, m), P(n, m))
    B += [0] * (len(A) - len(B))
    return [x - y for x, y in zip(A, B)]


def C2(m, n):
    """Closed form of the q^2-coefficient, valid for n >= 3."""
    return (comb(n + 3, 2) ** m + (n * (n + 2)) ** m + comb(n + 1, 2) ** m
            - (n + 1) ** (2 * m) - 2 * comb(n + 2, 2) ** m)


# ------------------------------------------------- 1. closed form = true coeff
ok = all(delta(n, m)[2] == C2(m, n) for m in range(1, 13) for n in range(3, 41))
check("closed form C_m(n,2) equals the q^2-coefficient (1<=m<=12, 3<=n<=40)", ok)

# ------------------------------------------------- 2. explicit counterexamples
check("m=4, n=23: C = -2999950", C2(4, 23) == -2999950)
check("m=4: q^2-coefficient > 0 for n = 1..22 (direct polynomial product)",
      all(delta(n, 4)[2] > 0 for n in range(1, 23)))
check("m=5, n=8: C = -15290100", C2(5, 8) == -15290100)
check("m=5, n=7: C = -499140 (first negative n for m=5)", C2(5, 7) == -499140)
check("m=5: q^2-coefficient > 0 for n = 1..6", all(delta(n, 5)[2] > 0 for n in range(1, 7)))
check("m=6, n=5: C = -16768024", C2(6, 5) == -16768024)
check("m=6: q^2-coefficient > 0 for n = 1..4", all(delta(n, 6)[2] > 0 for n in range(1, 5)))
check("m=7, n=4: C = -47674410", C2(7, 4) == -47674410)
check("m=7: q^2-coefficient > 0 for n = 1..3", all(delta(n, 7)[2] > 0 for n in range(1, 4)))

# ------------------------------------------------- 3. all m >= 8 via n = 4
# C_m(4,2) = 21^m + 24^m + 10^m - 25^m - 2*15^m
check("C_m(4,2) = 21^m+24^m+10^m-25^m-2*15^m (m=1..60)",
      all(C2(m, 4) == 21**m + 24**m + 10**m - 25**m - 2 * 15**m for m in range(1, 61)))
check("base case: 21^8 + 24^8 < 25^8", 21**8 + 24**8 < 25**8)
check("10^m < 2*15^m (m=1..500)", all(10**m < 2 * 15**m for m in range(1, 501)))
check("induction step valid: 21^m+24^m<25^m => 21^(m+1)+24^(m+1)<25^(m+1) (m=8..500)",
      all(21**(m + 1) + 24**(m + 1) <= 24 * (21**m + 24**m) < 24 * 25**m < 25**(m + 1)
          for m in range(8, 501)))
check("C_m(4,2) < 0 for 8 <= m <= 500", all(C2(m, 4) < 0 for m in range(8, 501)))

# ------------------------------------------------- 4. asymptotics in N = n + 1
# 2^m * C_m(n,2) = (N^2+3N+2)^m + (N^2-N)^m - 2(N^2+N)^m + 2^m[(N^2-1)^m - N^(2m)]
def ppow(p, e):
    r = [1]
    for _ in range(e):
        r = polymul(r, p)
    return r


def padd(*ps):
    L = max(len(p) for p in ps)
    return [sum(p[i] if i < len(p) else 0 for p in ps) for i in range(L)]


def pscale(c, p):
    return [c * x for x in p]


def asym_poly(m):
    """Integer coefficients (index = power of N) of 2^m * C_m(N-1, 2)."""
    t1 = ppow([2, 3, 1], m)
    t2 = ppow([0, -1, 1], m)
    t3 = pscale(-2, ppow([0, 1, 1], m))
    t4 = pscale(2**m, ppow([-1, 0, 1], m))
    t5 = [0] * (2 * m) + [-(2**m)]
    return padd(t1, t2, t3, t4, t5)


ok_id = ok_lead = True
for m in range(2, 21):
    poly = asym_poly(m)
    # identity check against the closed form at many points
    for n in range(3, 40):
        N = n + 1
        if sum(c * N**i for i, c in enumerate(poly)) != 2**m * C2(m, n):
            ok_id = False
    # N^{2m} and N^{2m-1} vanish; N^{2m-2} coefficient = 2m(2m-1) - m 2^m
    if poly[2 * m] != 0 or poly[2 * m - 1] != 0 or poly[2 * m - 2] != 2 * m * (2 * m - 1) - m * 2**m:
        ok_lead = False
check("polynomial identity 2^m C_m = (N^2+3N+2)^m+(N^2-N)^m-2(N^2+N)^m+2^m((N^2-1)^m-N^{2m}) (m=2..20)", ok_id)
check("leading term: [N^{2m}]=[N^{2m-1}]=0, [N^{2m-2}] = 2m(2m-1) - m*2^m (m=2..20)", ok_lead)
check("2m(2m-1) - m*2^m < 0 for 4 <= m <= 200, > 0 for m = 2, 3",
      all(2 * m * (2 * m - 1) - m * 2**m < 0 for m in range(4, 201))
      and all(2 * m * (2 * m - 1) - m * 2**m > 0 for m in (2, 3)))

# ------------------------------------------------- 5. supplementary: m = 2, 3
neg = [(m, n, i) for m in (2, 3) for n in range(1, 61)
       for i, c in enumerate(delta(n, m)) if c < 0]
check("m=2,3: no negative coefficient in P_{n+1}P_{n-1}-P_n^2 for 1<=n<=60 (numerical only)",
      not neg)

print()
if FAILURES:
    print(f"{len(FAILURES)} check(s) FAILED")
    sys.exit(1)
print("ALL CHECKS PASSED")
