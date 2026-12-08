# Verified SPDZ2k Dishonest-Majority MPC Modulo 2^(k+s) in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-spdz2k/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-spdz2k/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *SPDZ2k: Efficient MPC mod 2^k for Dishonest Majority* by Ronald Cramer, Ivan Damgard, Daniel Escudero, Peter Scholl, and Chaoping Xing (Advances in Cryptology --- CRYPTO 2018, Part II, LNCS 10992, pp. 769--798), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **SPDZ2k** (12 machine-checked declarations across 4 modules, kernel trust level 0):

- **Exact Homomorphic MAC Linearity Over `ZMod (2^(k+s))` (`RingLiftedLinearMACInvariant.lean`)**: Proves additive and scalar-multiplication MAC closure modulo `2^{k+s}`.
- **Exact `2^v` Valuation Cancellation Law (`ZeroDivisorUpperBitForgingBound.lean`)**: Proves `dx = 2^v * u` with `v < k` still constrains at least `s + 1` bits of `alpha` in `Z_{2^{k+s}}`.
- **Exact Ring Beaver Triple Identity (`BeaverTripleRingMultiplication.lean`)**: Proves `a * b + (x - a) * b + (y - b) * a + (x - a) * (y - b) = x * y` over arbitrary commutative rings.
- **`s = 0` Modulo `2^k` `50%` Zero-Divisor Forgery Counterexample (`SPDZ2kSoundnessExtractor.lean`)**: Machine-checks `(4 : ZMod 8) ≠ 0 ∧ (2 : ZMod 8) * 4 = 0`.

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| Cramer et al.'s CRYPTO'18 `Z_{2^{k+s}}` additive MAC homomorphic invariant: given secret MAC key `alpha` and authenticated shares `(x_i, m_i)` satisfying `(∑ m_i) ≡ alpha * (∑ x_i) (mod 2^{k+s})`, linear combinations `(x + y, m_x + m_y)` and public scalar products `(c * x, c * m_x)` preserve exact MAC validity modulo `2^{k+s}` while keeping the `k`-bit payload `(x + y) mod 2^k` native to CPU integer arithmetic. | `add_shares_preserves_ring_mac`, `public_scalar_preserves_ring_mac`, `sub_shares_preserves_ring_mac` | [`RingLiftedLinearMACInvariant.lean`](VerifiedSPDZ2k/RingLiftedLinearMACInvariant.lean) |
| SPDZ2k's core Lemma 1 zero-divisor cancellation insight: if an adversary shifts an opened `k`-bit payload by `dx ≠ 0 (mod 2^k)` (`so `dx = 2^v * u` with `0 ≤ v < k` and odd `u`), then `alpha * dx ≡ dm (mod 2^{k+s})` uniquely determines `alpha mod 2^{s + (k - v)}`, leaving at least `s` secret bits of `alpha` guessed (`forging probability `≤ 2^{-s}`). | `unannihilated_key_bits_exceed_security_param_s`, `opening_batch_difference_cancels_honest_mac`, `margin_survives_honest_opening` | [`ZeroDivisorUpperBitForgingBound.lean`](VerifiedSPDZ2k/ZeroDivisorUpperBitForgingBound.lean) |
| SPDZ2k's Beaver triple identity over commutative ring `Z_{2^{k+s}}`: given `(a, b, c)` with `c = a * b`, opened masked differences `eps = x - a` and `delta = y - b` reconstruct `c + eps * b + delta * a + eps * delta = x * y` identically over `ZMod (2^(k+s))`. | `beaver_opened_masks_recover_inputs`, `beaver_triple_factors_as_masked_product`, `beaver_triple_reconstructs_exact_ring_product` | [`BeaverTripleRingMultiplication.lean`](VerifiedSPDZ2k/BeaverTripleRingMultiplication.lean) |
| Two CRYPTO'18 counterexamples: (1) **Unpadded Modulo `2^k` (`s = 0`) Zero-Divisor MAC Forgery** (`dx = 2^{k-1}` and `dm = 0` succeeds with probability `1/2` whenever `alpha` is even, e.g., `2 * 4 ≡ 0 (mod 8)`), and (2) **Truncating Upper `s` Bits Before MAC Check Allows Undetected `2^k`-Multiple Shifts That Corrupt Subsequent Multiplications.** | `unpadded_mod_2k_even_key_annihilates_nonzero_msb_shift`, `upper_bit_corruption_leaks_into_beaver_product_if_unchecked`, `crypto18_zero_divisor_and_upper_bit_counterexamples` | [`SPDZ2kSoundnessExtractor.lean`](VerifiedSPDZ2k/SPDZ2kSoundnessExtractor.lean) |

Total machine-checked declarations audited: **12** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why Standard Field SPDZ (`GF(p)`) Fails Directly on `Z_{2^k}` Without the `s`-Bit Ring Lift ([`SPDZ2kSoundnessExtractor.lean`](VerifiedSPDZ2k/SPDZ2kSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: In field SPDZ over prime `p`, `dx ≠ 0` is invertible, so `alpha = dm * dx^{-1}` has a unique solution (`1/p` forgery probability). In `Z_{2^k}`, `dx = 2^{k-1}` annihilates every even `alpha`, giving `1/2` forgery probability!
   - **Our Solution**: Lifting the MAC modulus to `2^{k+s}` while keeping payloads of interest modulo `2^k` ensures `v = v_2(dx) < k`, leaving at least `k + s - v > s` unannihilated bits of `alpha`.
2. **Why `eps` and `delta` Must Be Opened With Random Upper `s`-Bit Masks ([`BeaverTripleRingMultiplication.lean`](VerifiedSPDZ2k/BeaverTripleRingMultiplication.lean))**:
   - **Open Problem During Verification**: Consistency in the upper `s` bits keeps MAC verification linear modulo `2^{k+s}`.

## Scope

This repository mechanizes CRYPTO'18 SPDZ2k `Z_{2^{k+s}}` linear MAC invariants, zero-divisor `2^v`-valuation security margin, ring Beaver triple reconstruction, and `s = 0` modulo `2^k` zero-divisor forgery counterexamples.

## Axiom Audit

[`VerifiedSPDZ2k/Audit/Axioms.lean`](VerifiedSPDZ2k/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedSPDZ2k/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_spdz2k,
  author       = {Xu, Hao},
  title        = {{Verified SPDZ2k}: A {Lean~4} Formalization of Ring-Lifted Information-Theoretic MAC Authentication Modulo `2^{k+s}` (`m = α · x mod 2^{k+s}` With `s`-Bit Upper-Mask Statistical Soundness `2^{-s + log(s+1)}` Despite Zero Divisors in `Z_{2^{k+s}}`), Single-Value Opening Batch Check `Z = R - α · X ≡ 0 (mod 2^{k+s})`, Beaver Multiplication Triple Linear Reconstruction Modulo `2^{k+s}`, and Naive Modulo `2^k` Zero-Divisor Forgery Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-spdz2k}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *SPDZ2k: Efficient MPC mod 2^k for Dishonest Majority* by Ronald Cramer, Ivan Damgard, Daniel Escudero, Peter Scholl, and Chaoping Xing (Advances in Cryptology --- CRYPTO 2018, Part II, LNCS 10992, pp. 769--798). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
