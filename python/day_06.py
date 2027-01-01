# ==============================================
# DAY 06 - PYTHON (Exercism) Little Sister's Vocabulary
# ==============================================

"""Functions for creating, transforming, and adding prefixes to strings."""

import string


def add_prefix_un(word: str) -> str:
    """Take the given word and add the 'un' prefix."""
    return "un" + word


def make_word_groups(vocab_words: list[str]) -> str:
    """Transform a list containing a prefix and words."""
    if not vocab_words:
        return ""
    prefix = vocab_words[0]
    separator = " :: " + prefix
    return separator.join(vocab_words)


def remove_suffix_ness(word: str) -> str:
    """Remove the 'ness' suffix from the word while adjusting spelling."""
    root = word.removesuffix("ness")
    if root.endswith("i"):
        return root[:-1] + "y"
    return root


def adjective_to_verb(sentence: str, index: int) -> str:
    """Extract the adjective at index and convert it to a verb."""
    adjective = sentence.split()[index]
    return adjective.rstrip(string.punctuation) + "en"


# ==========================================
# DAY 06 - PYTHON (Exercism) ⬆️
# ==========================================
# Topic: Little Sister's Vocabulary (Strings, Immutability, Slicing, join/split)
# Math & Origin: Immutable ordered sequences of Unicode code points
#   (numeric IDs mapped via ord()/chr(); Python has no separate 'char'
#   or 'rune' type). Because strings are immutable, repeated '+' in a
#   loop copies previous bytes each step (O(n^2)), while sep.join()
#   pre-computes total length once in O(n) and inserts sep between the
#   n - 1 adjacent element boundaries.
# Key Gotchas:
#   - len() and indexing count Unicode code points, not visual glyphs
#     (combining marks and compound emojis span multiple code points).
#   - rstrip(chars) strips a *set* of characters, NOT a literal suffix—
#     use removesuffix('ness') for exact affixes and rstrip(punctuation)
#     for trailing punctuation.
#   - sep.join(iterable) inserts sep only between items (n - 1 times),
#     leaving index 0 untouched; guard empty lists ('if not vocab_words:')
#     before indexing vocab_words[0].
#   - str.split() (default sep=None) collapses runs of whitespace and
#     strips edges, whereas split(' ') yields empty strings on double
#     spaces.
#   - Avoid O(n^2) '+' concatenation inside loops; prefer ''.join() or
#     f-strings.
# Mastery Rules:
#   - Guard empty sequences before positional indexing ([0]).
#   - Prefer removesuffix()/removeprefix() and endswith()/