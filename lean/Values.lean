import LastSeat.Basic

example : Safe { seats := 5, booked := 3 } := by
  unfold Safe
  decide

example : ¬ Safe { seats := 5, booked := 6 } := by
  unfold Safe
  decide
