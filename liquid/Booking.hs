module Booking where

{-@ data Venue = Venue { seats :: Nat, booked :: {b:Nat | b <= seats} } @-}
data Venue = Venue { seats :: Int, booked :: Int }

book :: Venue -> Venue
book (Venue s b) = if b < s then Venue s (b + 1) else Venue s b
