def FermatsLastTheorem : Prop := ∀ a b c n : Nat, n ≥ 3 → a^n + b^n ≠ c^n

theorem misstated_fermat_is_false : ¬ FermatsLastTheorem := by
  intro h
  exact h 0 0 0 3 (by decide) (by decide)

#print axioms misstated_fermat_is_false
