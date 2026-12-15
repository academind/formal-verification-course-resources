module BookingBug where

{-@ data Venue = Venue { seats :: Nat, booked :: {b:Nat | b <= seats} } @-}
data Venue = Venue { seats :: Int, booked :: Int }

book :: Venue -> Venue
book (Venue s b) = Venue s (b + 1)
