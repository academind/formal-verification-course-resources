import LastSeat.Basic

theorem book_safe_goals (v : Venue) (h : Safe v) : Safe (book v) := by
  trace_state
  unfold Safe book at *
  trace_state
  split
  trace_state
  all_goals simp_all
  trace_state
  all_goals omega

theorem bookMany_safe_goals (n : Nat) (v : Venue) (h : Safe v) : Safe (bookMany n v) := by
  induction n generalizing v with
  | zero =>
    trace_state
    simp only [bookMany]
    trace_state
    exact h
  | succ n ih =>
    trace_state
    simp only [bookMany]
    trace_state
    exact ih (book v) (book_safe v h)

theorem bookMany_safe_fixed_ih_goals (n : Nat) (v : Venue) (h : Safe v) : Safe (bookMany n v) := by
  induction n with
  | zero => exact h
  | succ n ih =>
    trace_state
    exact bookMany_safe (n + 1) v h
