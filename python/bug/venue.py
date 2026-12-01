class Venue:
    def __init__(self, seats: int) -> None:
        self.seats = seats
        self.booked: set[str] = set()

    def book(self, customer: str) -> bool:
        if len(self.booked) < self.seats:
            self.booked.add(customer)
            return True
        return False

    def book_group(self, customers: list[str]) -> bool:
        if len(self.booked) < self.seats:
            self.booked.update(customers)
            return True
        return False

    def cancel(self, customer: str) -> None:
        self.booked.discard(customer)
