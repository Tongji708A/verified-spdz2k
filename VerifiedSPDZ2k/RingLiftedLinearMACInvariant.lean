import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.Ring

namespace VerifiedSPDZ2k.RingLiftedLinearMACInvariant

/-- SPDZ2k linear MAC check on the ring `ZMod (2^(k+s))`: `m = α · x`. -/
def validMAC (k s : ℕ) (alpha x m : ZMod (2 ^ (k + s))) : Prop :=
  m = alpha * x

/-- Adding authenticated shares preserves the ring MAC (`m_x + m_y = α · (x + y)`). -/
theorem add_shares_preserves_ring_mac
    {k s : ℕ} {alpha x y mx my : ZMod (2 ^ (k + s))}
    (hx : validMAC k s alpha x mx) (hy : validMAC k s alpha y my) :
    validMAC k s alpha (x + y) (mx + my) := by
  unfold validMAC at *
  rw [hx, hy]
  ring

/-- Public scalar multiplication preserves the ring MAC (`c · m = α · (c · x)`). -/
theorem public_scalar_preserves_ring_mac
    {k s : ℕ} {alpha x mx : ZMod (2 ^ (k + s))} (c : ZMod (2 ^ (k + s)))
    (hx : validMAC k s alpha x mx) :
    validMAC k s alpha (c * x) (c * mx) := by
  unfold validMAC at *
  rw [hx]
  ring

/-- Subtracting authenticated shares preserves the ring MAC (`m_x - m_y = α · (x - y)`). -/
theorem sub_shares_preserves_ring_mac
    {k s : ℕ} {alpha x y mx my : ZMod (2 ^ (k + s))}
    (hx : validMAC k s alpha x mx) (hy : validMAC k s alpha y my) :
    validMAC k s alpha (x - y) (mx - my) := by
  unfold validMAC at *
  rw [hx, hy]
  ring

end VerifiedSPDZ2k.RingLiftedLinearMACInvariant
