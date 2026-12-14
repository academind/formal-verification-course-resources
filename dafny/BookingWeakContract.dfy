method Book(booked: nat, seats: nat) returns (newBooked: nat, ok: bool)
  requires booked <= seats
  ensures newBooked <= seats
{
  newBooked, ok := booked, false;
}
