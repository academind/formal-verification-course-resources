use vstd::prelude::*;

verus! {

fn book(booked: u32, seats: u32) -> (result: (u32, bool))
    requires
        booked <= seats,
    ensures
        result.0 <= seats,
        result.1 ==> result.0 == booked + 1,
        !result.1 ==> result.0 == booked,
{
    if booked <= seats {
        (booked + 1, true)
    } else {
        (booked, false)
    }
}

fn main() {
}

} // verus!
