method CountBooked(seats: array<bool>) returns (count: nat)
  ensures count <= seats.Length
{
  count := 0;
  var i := 0;
  while i < seats.Length
    invariant 0 <= i <= seats.Length
    invariant count <= seats.Length
  {
    if seats[i] {
      count := count + 1;
    }
    i := i + 1;
  }
}
