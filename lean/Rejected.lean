import LastSeat.Basic

theorem book_always_succeeds (v : Venue) : (book v).booked = v.booked + 1 := by
  unfold book
  split <;> simp

#print axioms book_always_succeeds
