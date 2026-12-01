from hypothesis import given
from hypothesis import strategies as st

from venue import Venue

customers = st.text(alphabet="abcdef", min_size=1, max_size=3)


def test_one_group_booking():
    venue = Venue(seats=10)
    assert venue.book_group(["alice", "bob"])
    assert venue.booked == {"alice", "bob"}


@given(
    seats=st.integers(min_value=0, max_value=5),
    groups=st.lists(st.lists(customers, min_size=1, max_size=4)),
)
def test_never_overbooked(seats, groups):
    venue = Venue(seats)
    for group in groups:
        venue.book_group(group)
    assert len(venue.booked) <= venue.seats
