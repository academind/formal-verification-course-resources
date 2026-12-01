method Book(booked: nat, seats: nat) returns (newBooked: nat, ok: bool)
  requires booked <= seats
  ensures newBooked <= seats
  ensures ok ==> newBooked == booked + 1
  ensures !ok ==> newBooked == booked
{
  if booked <= seats {
    newBooked, ok := booked + 1, true;
  } else {
    newBooked, ok := booked, false;
  }
}

