def eitc (credit investmentIncome : Nat) : Nat :=
  if investmentIncome ≤ 11950 then credit else 0

#eval (eitc 8046 11950, eitc 8046 11951)

theorem over_limit_loses_all (credit income : Nat) (h : 11950 < income) :
    eitc credit income = 0 := by
  unfold eitc
  split <;> omega
