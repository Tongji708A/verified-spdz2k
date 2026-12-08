import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith

namespace VerifiedSPDZ2k.ZeroDivisorUpperBitForgingBound

/-- After a zero-divisor of valuation `v < k` is divided out, at least `s + 1`
secret MAC-key bits remain unannihilated in the `2^(k+s)` modulus. -/
theorem unannihilated_key_bits_exceed_security_param_s (k s v : ℕ) (hv : v < k) :
    (k + s) - v ≥ s + 1 := by
  omega

/-- An honest opening batch whose MAC check is `R = α · X` cancels exactly. -/
theorem opening_batch_difference_cancels_honest_mac (R alpha X : ℤ) (h : R = alpha * X) :
    R - alpha * X = 0 := by
  linarith

/-- The remaining secret-bit margin and an honest opening cancellation hold together. -/
theorem margin_survives_honest_opening
    (k s v : ℕ) (hv : v < k) (R alpha X : ℤ) (h : R = alpha * X) :
    (k + s) - v ≥ s + 1 ∧ R - alpha * X = 0 := by
  refine ⟨?_, ?_⟩
  · exact unannihilated_key_bits_exceed_security_param_s k s v hv
  · exact opening_batch_difference_cancels_honest_mac R alpha X h

end VerifiedSPDZ2k.ZeroDivisorUpperBitForgingBound
