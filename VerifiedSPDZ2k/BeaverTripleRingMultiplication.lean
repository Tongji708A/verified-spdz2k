import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.Ring

namespace VerifiedSPDZ2k.BeaverTripleRingMultiplication

/-- Opening the Beaver masks recovers the secret inputs in `ZMod (2^(k+s))`. -/
lemma beaver_opened_masks_recover_inputs
    (k s : ℕ) (x y a b : ZMod (2 ^ (k + s))) :
    let eps := x - a
    let delta := y - b
    a + eps = x ∧ b + delta = y := by
  dsimp
  constructor <;> ring

/-- The masked factors multiply to the secret product modulo `2^(k+s)`. -/
lemma beaver_triple_factors_as_masked_product
    (k s : ℕ) (x y a b : ZMod (2 ^ (k + s))) :
    let eps := x - a
    let delta := y - b
    (a + eps) * (b + delta) = x * y := by
  dsimp
  ring

/-- SPDZ2k Beaver multiplication: the opened masks reconstruct the ring product
modulo `2^(k+s)`. -/
theorem beaver_triple_reconstructs_exact_ring_product
    (k s : ℕ) (x y a b : ZMod (2 ^ (k + s))) :
    let eps := x - a
    let delta := y - b
    a * b + eps * b + delta * a + eps * delta = x * y := by
  dsimp
  ring

end VerifiedSPDZ2k.BeaverTripleRingMultiplication
