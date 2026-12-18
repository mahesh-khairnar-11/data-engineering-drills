 # 1. Revision On Previous Concepts - Word Problems 
 # =================================================
 # =================================================

# 📦 Problem 1: Warehouse Batch SLA Gate (sla_gate.py)
# Fixed system rules: the SLA limit is 60 minutes, and each retry adds 8 minutes.
# Write three composed functions:
# ⏱️ calculate_total_minutes(base_minutes, retry_count): Returns total runtime 
# (base_minutes plus total retry minutes).
# 🚨 is_sla_breached(base_minutes, retry_count): Composes the first function
#  and returns True if total runtime is strictly greater than the SLA limit.
# ✅ can_publish_table(base_minutes, retry_count, is_prod, has_override): 
# Composes the second function and returns True only when is_prod is True AND
#  either the SLA is not breached OR has_override is True.

SLA = 60 
RETRY_TIME = 8 

def calculate_total_minutes(base_minutes,retry_count):
    return base_minutes + (retry_count*RETRY_TIME)

def is_sla_breached(base_minutes,retry_count):
    return calculate_total_minutes(base_minutes,retry_count) > SLA

def can_publish_table(base_minutes, retry_count, is_prod, has_override):
    return is_prod and (not is_sla_breached(base_minutes,retry_count)  or has_override)

if __name__ == "__main__":
    assert can_publish_table(30,5,False,False) == False, "Cannot Publish: because is_prod False"
    assert can_publish_table(20,2,True,False) == True, "Can Publish: because SLA is not Breach"
    assert can_publish_table(40,5,True,True) == True, "Can Publish: because has override is True"
    print("All test passed")


# 💾 Problem 2: Ingestion Memory Guard (memory_guard.py)
# Fixed system rules: max batch memory is 500 MB, and required safety buffer is 50 MB.
# Write three composed functions:
# 🧮 calculate_remaining_mb(used_mb): Returns unused memory left below the max limit.
# 🛡️ has_safe_headroom(used_mb): Composes the first function and returns True when remaining
#  memory is greater than or equal to the safety buffer.
# # 🔔 should_trigger_alert(used_mb, is_peak_hours, is_auto_scale_on): Composes
#  the second function and returns True only when auto-scale is off AND either it is peak hours
#  OR the batch does not have safe headroom.

MAX_BATCH_MEMORY = 500 
REQUIRED_SAFETLY_BUFFER = 50 

def calculate_remaining_mb(used_mb):
    return MAX_BATCH_MEMORY - used_mb

def has_safe_headroom(used_md):
    return calculate_remaining_mb(used_md) >=  REQUIRED_SAFETLY_BUFFER

def should_trigger_alert(used_mb, is_peak_hours, is_auto_scale_on):
    return not is_auto_scale_on and (not has_safe_headroom(used_mb) or is_peak_hours)

if __name__ == "__main__":
    assert should_trigger_alert(550,False,False) == True, "Alert Sent: because no space "
    assert should_trigger_alert(400,True,False) == True, "Alert Sent: peak hours"
    assert should_trigger_alert(550,False,True) == False, "No Alert: auto scale is ON"
    print("All test passed")

# ========================================================
# Correction for abvoe scripts ⬇️
# ========================================================
# SLA GATE --(1)--
SLA = 60
RETRY_TIME = 8


# FIX: Two blank lines between top-level defs + space after comma (PEP 8)
def calculate_total_minutes(base_minutes, retry_count):
    # ADDED: Line-1 docstring
    """Return total runtime including retry overhead."""
    # FIX: Spaces around * operator (PEP 8)
    return base_minutes + (retry_count * RETRY_TIME)


def is_sla_breached(base_minutes, retry_count):
    # ADDED: Line-1 docstring
    """Return True if total runtime strictly exceeds the SLA limit."""
    # FIX: Space after comma (PEP 8)
    return calculate_total_minutes(base_minutes, retry_count) > SLA


def can_publish_table(base_minutes, retry_count, is_prod, has_override):
    # ADDED: Line-1 docstring
    """Return True if prod table meets SLA or has an override."""
    # FIX: Single space around 'or' + wrapped to stay <= 79 chars
    return is_prod and (
        not is_sla_breached(base_minutes, retry_count) or has_override
    )


if __name__ == "__main__":
    # ADDED: Exact 60-min boundary (44 + 2*8 = 60 -> NOT breached -> True)
    assert can_publish_table(44, 2, True, False) is True, (
        "Boundary 60 min (prod, no override): expected True"
    )
    # ADDED: Breached SLA (45 + 2*8 = 61) without override -> False
    assert can_publish_table(45, 2, True, False) is False, (
        "Breached 61 min (prod, no override): expected False"
    )
    # FIX: Use 'is False'/'is True' instead of ==, plus spaces after commas
    assert can_publish_table(30, 5, False, False) is False, (
        "Non-prod environment: expected False"
    )
    assert can_publish_table(20, 2, True, False) is True, (
        "Prod within SLA (36 min): expected True"
    )
    assert can_publish_table(40, 5, True, True) is True, (
        "Breached SLA with override: expected True"
    )
    print("All tests passed!")
# ==================================================================================
# Memory Gaurd --(2)--
MAX_BATCH_MEMORY = 500
# FIX: Corrected typo (SAFETLY -> SAFETY)
REQUIRED_SAFETY_BUFFER = 50


# FIX: Two blank lines before top-level defs (PEP 8)
def calculate_remaining_mb(used_mb):
    # ADDED: Line-1 docstring
    """Return unused memory remaining below the max batch limit."""
    return MAX_BATCH_MEMORY - used_mb


# FIX: Corrected parameter typo (used_md -> used_mb)
def has_safe_headroom(used_mb):
    # ADDED: Line-1 docstring
    """Return True if remaining memory meets the safety buffer."""
    # FIX: Single space after >= and updated constant/parameter names
    return calculate_remaining_mb(used_mb) >= REQUIRED_SAFETY_BUFFER


def should_trigger_alert(used_mb, is_peak_hours, is_auto_scale_on):
    # ADDED: Line-1 docstring
    """Return True if auto-scale is off and peak or low headroom."""
    # FIX: Wrapped line to stay <= 79 chars
    return not is_auto_scale_on and (
        not has_safe_headroom(used_mb) or is_peak_hours
    )


if __name__ == "__main__":
    # ADDED: Exact boundary (500 - 450 = 50 MB -> safe headroom -> False)
    assert should_trigger_alert(450, False, False) is False, (
        "Boundary 450 MB off-peak (auto-scale off): expected False"
    )
    # ADDED: Just past boundary (500 - 451 = 49 MB -> unsafe -> True)
    assert should_trigger_alert(451, False, False) is True, (
        "Unsafe 451 MB off-peak (auto-scale off): expected True"
    )
    # FIX: Use 'is True'/'is False' instead of ==, plus spaces after commas
    assert should_trigger_alert(550, False, False) is True, (
        "Over max memory off-peak (auto-scale off): expected True"
    )
    assert should_trigger_alert(400, True, False) is True, (
        "Safe memory during peak hours (auto-scale off): expected True"
    )
    assert should_trigger_alert(550, False, True) is False, (
        "Over max memory with auto-scale ON: expected False"
    )
    print("All tests passed!")

# ==========================================
# DAY 03 - PYTHON (Exercism)
# ==========================================
# Topic: Currency Exchange (Numbers, Arithmetic & Type Safety)
# Math & Origin: Euclidean division (a = b*q + r) and IEEE 754 binary
#   floating-point arithmetic. In Python, int has arbitrary precision;
#   float uses 64-bit binary approximations.
# Key Gotchas:
#   - '/' always returns float; '//' returns float if either input is
#     float (127.5 // 5 -> 25.0).
#   - 25.0 == 25 is True; check both value and 'type(x) is int' in assert.
#   - Binary floats leave tiny offsets (153.2 % 10 -> 3.1999999999999993);
#     compare floats with math.isclose(), not ==.
#   - Avoid overwriting input parameters (assign 'actual_rate' instead).
# Mastery Rules:
#   - Use '/' for exact ratios, '//' for whole counts, '%' for remainders.
#   - Wrap int(...) explicitly whenever an integer return type is required.
#   - Compose arithmetic helpers instead of repeating formulas.
# When to Use: Batching, pagination, currency/unit math, and SLA metrics.

import math

PERCENT_DIVISOR = 100


# 1. Division Operators
true_div = 127.5 / 5          # 25.5   (always returns float)
floor_div = 127.5 // 5        # 25.0   (returns float if either operand is float)
whole_int = int(127.5 // 5)   # 25     (explicit int cast guarantees int)
remainder = 127.5 % 20        # 7.5    (modulo gives leftover)


# 2. Percentage Adjustment Without Overwriting Parameters
def apply_spread(exchange_rate, spread):
    """Return effective rate after adding percentage spread."""
    actual_rate = exchange_rate * (1 + spread / PERCENT_DIVISOR)
    return actual_rate


# 3. Composing Arithmetic Helpers
def calculate_whole_value(amount, denomination):
    """Return total whole-unit value by composing floor division and product."""
    count = int(amount // denomination)
    return int(denomination * count)


# 4. Type-Safe & Float-Safe Verification
if __name__ == "__main__":
    # Value + exact type check (catches 25.0 vs 25)
    bills = int(127.5 // 5)
    assert bills == 25 and type(bills) is int, "Expected int 25"

    # Float-safe comparison (catches binary offsets like 153.2 % 10)
    leftover = 153.2 % 10
    assert math.isclose(leftover, 3.2), "Expected approx 3.2"

    print("All tests passed!")
# 