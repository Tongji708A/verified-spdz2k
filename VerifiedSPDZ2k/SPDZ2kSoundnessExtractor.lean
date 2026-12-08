import Mathlib.Data.ZMod.Basic

namespace VerifiedSPDZ2k.SPDZ2kSoundnessExtractor

/-- CRYPTO'18 counterexample with security parameter `s = 0`: working modulo
`2^k` (here `k = 3`, so `ZMod 8`), a nonzero most-significant-bit shift is a
zero divisor. The even MAC keys `2` and `6` both annihilate the nonzero shift
`4`, so a forged MAC tag checks. -/
theorem unpadded_mod_2k_even_key_annihilates_nonzero_msb_shift :
    (4 : ZMod 8) ≠ 0 ∧ (2 : ZMod 8) * 4 = 0 ∧ (6 : ZMod 8) * 4 = 0 := by
  decide

/-- CRYPTO'18 counterexample with `k = 2` and `s = 2`: the payload lives modulo
`2^k = 4`, inside the MAC ring `ZMod (2^(k+s)) = ZMod 16`. Replacing `x = 1` by
`x' = 1 + 4 = 5` leaves the payload unchanged (`5 % 4 = 1`), but the Beaver
product against `y = 3` changes in the full ring. -/
theorem upper_bit_corruption_leaks_into_beaver_product_if_unchecked :
    5 % 4 = 1 ∧ ((5 : ZMod 16) * 3) ≠ ((1 : ZMod 16) * 3) := by
  decide

/-- Both CRYPTO'18 failures hold at once: an even key annihilates a nonzero
shift modulo `2^k`, and an upper-bit shift that is invisible modulo `2^k`
still changes the Beaver product in `ZMod (2^(k+s))`. -/
theorem crypto18_zero_divisor_and_upper_bit_counterexamples :
    ((4 : ZMod 8) ≠ 0 ∧ (2 : ZMod 8) * 4 = 0 ∧ (6 : ZMod 8) * 4 = 0) ∧
      (5 % 4 = 1 ∧ ((5 : ZMod 16) * 3) ≠ ((1 : ZMod 16) * 3)) := by
  decide

end VerifiedSPDZ2k.SPDZ2kSoundnessExtractor
