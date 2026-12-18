"""Functions for calculating steps in exchanging currency."""


def exchange_money(budget, exchange_rate):
    """Return the estimated value of the exchanged currency."""
    return budget / exchange_rate


def get_change(budget, exchanging_value):
    """Return the starting currency left after an exchange."""
    return budget - exchanging_value


def get_value_of_bills(denomination, number_of_bills):
    """Return the total whole value of the bills as an integer."""
    return int(denomination * number_of_bills)


def get_number_of_bills(amount, denomination):
    """Return the whole number of bills obtainable as an integer."""
    return int(amount // denomination)


def get_leftover_of_bills(amount, denomination):
    """Return the leftover amount that cannot form a whole bill."""
    return amount % denomination


def exchangeable_value(budget, exchange_rate, spread, denomination):
    """Return the maximum whole-bill value after applying the spread."""
    actual_rate = exchange_rate * (1 + spread / 100)
    exchanged_amount = exchange_money(budget, actual_rate)
    number_of_bills = get_number_of_bills(exchanged_amount, denomination)
    return get_value_of_bills(denomination, number_of_bills)