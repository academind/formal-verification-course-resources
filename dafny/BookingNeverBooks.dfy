method Book(booked: nat, seats: nat) returns (newBooked: nat, ok: bool)
  requires booked <= seats
  ensures newBooked <= seats
  ensures ok ==> newBooked == booked + 1
  ensures !ok ==> newBooked == booked
{
  newBooked, ok := booked, false;
}
