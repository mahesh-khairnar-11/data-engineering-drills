# ==============================================
# DAY 07 - PYTHON (Exercism) Little Sister's Essay
# ==============================================

"""Functions to help edit essay homework using string manipulation."""


def capitalize_title(title: str) -> str:
    """Convert the first letter of each word in the title to uppercase."""
    return title.title()


def check_sentence_ending(sentence: str) -> bool:
    """Check the ending of the sentence to verify that a period is present."""
    return sentence.endswith(".")


def clean_up_spacing(sentence: str) -> str:
    """Trim any leading or trailing whitespace from the sentence."""
    return sentence.strip()


def replace_word_choice(sentence: str, old_word: str, new_word: str) -> str:
    """Replace a word in the provided sentence with a new one."""
    return sentence.replace(old_word, new_word)


# ==========================================
# DAY 07 - PYTHON (Exercism) ⬆️
# ==========================================
# Topic: Little Sister's Essay (String Methods & Immutable Transformations)
# Math & Origin: Pure transformations on immutable Unicode sequences
#   (f: str -> str or str -> bool). Every string method returns a new
#   object and never mutates the original string in place.
# Key Gotchas:
#   - Quoting parameter names inside method calls
#     (sentence.replace("old_word", "new_word")) searches for literal
#     text instead of the variable values—pass variables unquoted.
#   - Calling sentence.strip() without returning or reassigning it
#     silently discards the cleaned string (str is immutable).
#   - str.strip() only trims outer edges (spaces, tabs, newlines), NOT
#     extra spaces inside the string.
#   - str.replace(old, new) replaces every matching substring, including
#     partial matches inside larger words (pass count=1 to limit).
#   - str.title() capitalizes after any non-letter, including apostrophes
#     ("don't" -> "Don'T").
#   - Prefer sentence.endswith(".") over sentence[-1] == "." so empty
#     strings ("") return False instead of raising IndexError.
# Mastery Rules:
#   - Return pure string-method expressions directly with full type
#     annotations (str -> str / str -> bool).
#   - Always bind or return string-method outputs—never assume in-place
#     mutation.
#   - Keep parameter names unquoted when passing them to methods.
# When to Use: Trimming dirty whitespace from ingested CSV/JSON fields,
#   standardizing text casing, validating suffixes/delimiters, and
#   deterministic text cleanup in ETL pipelines.