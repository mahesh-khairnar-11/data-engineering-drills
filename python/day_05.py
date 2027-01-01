# ==============================================
# DAY 05 - PYTHON (Exercism) Black Jack
# ==============================================

"""Functions to help play and score a game of blackjack."""

from typing import Final

TEN_CARDS: Final[frozenset[str]] = frozenset({"10", "J", "Q", "K"})


def value_of_card(card: str) -> int:
    """Determine the scoring value of a card."""
    if card in TEN_CARDS:
        return 10
    if card == "A":
        return 1
    return int(card)


def higher_card(card_one: str, card_two: str) -> str | tuple[str, str]:
    """Determine which card has a higher value in the hand."""
    val_one = value_of_card(card_one)
    val_two = value_of_card(card_two)

    if val_one > val_two:
        return card_one
    if val_two > val_one:
        return card_two
    return card_one, card_two


def value_of_ace(card_one: str, card_two: str) -> int:
    """Calculate the most advantageous value for an upcoming ace card."""
    if "A" in (card_one, card_two):
        return 1

    total = value_of_card(card_one) + value_of_card(card_two)
    return 11 if total <= 10 else 1


def is_blackjack(card_one: str, card_two: str) -> bool:
    """Determine if the hand is a 'natural' or 'blackjack'."""
    return (card_one == "A" and card_two in TEN_CARDS) or (
        card_two == "A" and card_one in TEN_CARDS
    )


def can_split_pairs(card_one: str, card_two: str) -> bool:
    """Determine if a player can split their hand into two hands."""
    return value_of_card(card_one) == value_of_card(card_two)


def can_double_down(card_one: str, card_two: str) -> bool:
    """Determine if a blackjack player can place a double down bet."""
    total = value_of_card(card_one) + value_of_card(card_two)
    return 9 <= total <= 11


# ==========================================
# DAY 05 - PYTHON (Exercism) ⬆️
# ==========================================
# Topic: Black Jack (Comparisons, Membership, Chained Ranges & Ternaries)
# Math & Origin: Order relations (a <= x <= b), set membership (x in S),
#   and piecewise conditional expressions. Chained comparisons evaluate
#   the middle operand once and short-circuit left-to-right; hash-based
#   'frozenset' resolves membership in O(1) average time.
# Key Gotchas:
#   - Loose '!=' checks ('card_one != card_two and "A" in pair') falsely
#     match non-ten pairs like ("A", "2"); test exact membership against
#     TEN_CARDS ("10", "J", "Q", "K").
#   - Ending a function on a conditional 'if' leaves an implicit 'None'
#     fall-through that breaks Pylance in downstream callers.
#   - Delete dead/duplicate constants (NUMBERED_CARD, FACE_CARDS) and
#     unused locals (ruff F841) once logic switches to membership.
#   - Avoid Pattern #3 regressions ('if cond: return True / return False')
#     and one-line 'if cond: return 1' statements (ruff E701).
#   - Ternaries ('a if cond else b') evaluate '<cond>' first, require a
#     mandatory 'else', and lose readability when wrapped across lines.
#   - Interval vs. discrete float edge: '9 <= 9.5 <= 11' is True, while
#     '9.5 in (9, 10, 11)' is False.
# Mastery Rules:
#   - Use 'Final[frozenset[T]]' for immutable O(1) lookup constants
#     (UPPER_CASE for humans, Final for Pylance, frozenset for Python).
#   - Place cheap short-circuit guards ('if "A" in (a, b): return 1')
#     before helper calls to skip unnecessary work.
#   - Use chained comparisons ('low <= x <= high') for contiguous numeric
#     intervals and 'in' for discrete sets or strings.
#   - Reserve ternaries for short single-line returns; annotate multi-type
#     returns ('str | tuple[str, str]') and end every non-None function
#     with an unconditional fallback 'return'.
# When to Use: Rule engines, discrete category/code validation, numeric
#   SLA/interval checks, tie-breaking comparators, and lookup-driven
#   scoring or routing pipelines.