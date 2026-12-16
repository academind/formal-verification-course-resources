structure Venue where
  seats : Nat
  booked : Nat

def book (v : Venue) : Venue :=
  if v.booked < v.seats then { v with booked := v.booked + 1 } else v

def Safe (v : Venue) : Prop :=
  v.booked ≤ v.seats

theorem book_safe (v : Venue) (h : Safe v) : Safe (book v) := by
  sorry

def bookMany : Nat → Venue → Venue
  | 0, v => v
  | n + 1, v => bookMany n (book v)

theorem bookMany_safe (n : Nat) (v : Venue) (h : Safe v) : Safe (bookMany n v) := by
  sorry
