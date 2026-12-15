import LastSeat.Basic

example : Safe { seats := 5, booked := 6 } := by
  unfold Safe
  decide
