module lastSeatFixed {
  pure val CUSTOMERS = Set("alice", "bob", "carol")
  pure val SEATS = 1

  var phase: str -> str
  var booked: Set[str]

  action init = all {
    phase' = CUSTOMERS.mapBy(_ => "book"),
    booked' = Set(),
  }

  action book(c) = all {
    phase.get(c) == "book",
    booked' = if (booked.size() < SEATS) booked.union(Set(c)) else booked,
    phase' = phase.set(c, "done"),
  }

  action step = nondet c = CUSTOMERS.oneOf() book(c)

  invariant noOverbooking = booked.size() <= SEATS
}
