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
