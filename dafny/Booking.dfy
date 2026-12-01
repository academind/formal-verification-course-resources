method Book(booked: nat, seats: nat) returns (newBooked: nat, ok: bool)
  requires booked <= seats
  ensures newBooked <= seats
  ensures ok ==> newBooked == booked + 1
  ensures !ok ==> newBooked == booked
{
  if booked < seats {
    newBooked, ok := booked + 1, true;
  } else {
    newBooked, ok := booked, false;
  }
}

method CountBooked(seats: array<bool>) returns (count: nat)
  ensures count <= seats.Length
{
  count := 0;
  var i := 0;
  while i < seats.Length
    invariant 0 <= i <= seats.Length
    invariant count <= i
  {
    if seats[i] {
      count := count + 1;
    }
    i := i + 1;
  }
}
