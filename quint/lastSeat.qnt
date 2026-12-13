module lastSeat {
  pure val CUSTOMERS = Set("alice", "bob")
  pure val SEATS = 1

  var phase: str -> str
  var booked: Set[str]
  var sawFree: str -> bool

  action init = all {
    phase' = CUSTOMERS.mapBy(_ => "check"),
    booked' = Set(),
    sawFree' = CUSTOMERS.mapBy(_ => false),
  }

  action check(c) = all {
    phase.get(c) == "check",
    sawFree' = sawFree.set(c, booked.size() < SEATS),
    phase' = phase.set(c, "book"),
    booked' = booked,
  }

  action book(c) = all {
    phase.get(c) == "book",
    booked' = if (sawFree.get(c)) booked.union(Set(c)) else booked,
    phase' = phase.set(c, "done"),
    sawFree' = sawFree,
  }

  action step = nondet c = CUSTOMERS.oneOf() any { check(c), book(c) }

  invariant noOverbooking = booked.size() <= SEATS
}
