# ==============================================
# DAY 08 - PYTHON (Exercism) Card Games
# ==============================================

"""Functions for tracking poker hands and assorted card tasks."""


def get_rounds(number: int) -> list[int]:
    """Create a list containing the current and next two round numbers."""
    return [number, number + 1, number + 2]


def concatenate_rounds(rounds_1: list[int], rounds_2: list[int]) -> list[int]:
    """Concatenate two lists of round numbers."""
    return rounds_1 + rounds_2


def list_contains_round(rounds: list[int], number: int) -> bool:
    """Check if the list of rounds contains the specified number."""
    return number in rounds


def card_average(hand: list[int]) -> float:
    """Calculate and return the average card value from the list."""
    return sum(hand) / len(hand)


def approx_average_is_average(hand: list[int]) -> bool:
    """Return whether first-last average or middle card equals true average."""
    first_last_avg = (hand[0] + hand[-1]) / 2
    median = hand[len(hand) // 2]
    return card_average(hand) in (first_last_avg, median)


def average_even_is_average_odd(hand: list[int]) -> bool:
    """Return whether even-indexed and odd-indexed averages are equal."""
    even_cards = hand[::2]
    odd_cards = hand[1::2]
    if not even_cards or not odd_cards:
        return False
    return card_average(even_cards) == card_average(odd_cards)


def maybe_double_last(hand: list[int]) -> list[int]:
    """Multiply a Jack card value (11) in the last position by 2."""
    if hand and hand[-1] == 11:
        hand[-1] *= 2
    return hand


# ==========================================
# DAY 08 - PYTHON (Exercism) ⬆️
# ==========================================
# Topic: Card Games (Lists, Indexing, Step Slicing & Mutability)
# Math & Origin: Mutable dynamic array of contiguous object references.
#   Index lookup (hand[i]) and len(hand) run in O(1); slicing, '+'
#   concatenation, sum(), and linear membership ('x in list') run in
#   O(n). Step slices (xs[start:stop:step]) partition sequences by
#   index parity without explicit loops.
# Key Gotchas:
#   - Repeating sum()/len() instead of composing card_average() breaks
#     Pattern #1 DRY helper reuse.
#   - Redundant 'return hand' inside the 'if' branch of maybe_double_last,
#     hardcoding '22' instead of 'hand[-1] *= 2', and skipping the
#     'if hand' empty-list guard before indexing hand[-1].
#   - Over-engineering fixed small lists with a comprehension
#     ([(number + val) for val in range(0, 3)]) instead of a direct
#     literal ([number, number + 1, number + 2]).
#   - Float index crash: len(hand) / 2 yields float -> TypeError on
#     indexing; always use floor division (len(hand) // 2).
#   - ZeroDivisionError on 0- or 1-card hands in step-slice averages
#     unless guarded with 'if not even_cards or not odd_cards:'.
#   - Side-effect mutation: rounds_1.extend(rounds_2) mutates the
#     caller's list in place; prefer rounds_1 + rounds_2 when callers
#     still rely on the original list.
#   - Missing type hints (list[int], int, float, bool) and ruff spacing
#     slips (spaces around '/' and '//', no space before ':', space
#     after ',', 2 blank lines around defs, zero trailing spaces).
# Mastery Rules:
#   - Guard empty lists before negative/tail indexing or division.
#   - Use step slicing (xs[::2], xs[1::2]) + helper composition instead
#     of manual loops or duplicated math.
#   - Prefer non-mutating '+' when callers expect pure outputs; when
#     mutating in place (hand[-1] *= 2), keep one clean return at end.
#   - Annotate element types (list[int]) so Pylance checks every index
#     and arithmetic operation.
# When to Use: Batch row collections, positional sampling/splitting,
#   in-place record patching, and ordered ETL staging buffers.