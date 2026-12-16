# ==========================================
# DAY 02 - PYTHON (Exercism)
# ==========================================
# Topic: Ghost Gobble Arcade Game (Boolean Logic & Direct Returns)
# Math & Origin: George Boole's 1854 Boolean algebra (AND, OR, NOT).
#   In Python, bool is a subclass of int with only True and False.
# Key Gotchas:
#   - Precedence runs: not -> and -> or; wrap mixed/negated groups in ().
#   - Never write == True / == False (C0121) or not x == False (== runs first).
#   - Skip if expr: return True else: return False (R1703/R1705).
#   - 'not' is an operator, not a function: write 'not helper(...)', not 'not(helper(...))'.
# Mastery Rules:
#   - Frame the function as a Yes/No question and hunt only for the True condition.
#   - Return the boolean expression directly and compose helper booleans.
# When to Use: Data-quality gates, validation checks, and feature flags.

# ==========================================
# 2. BASELINE SYNTAX (Boolean Direct Returns)
# ==========================================

# def check_both(cond_a, cond_b):
#     """Return True only when both conditions are True (AND)."""
#     return cond_a and cond_b
#
#
# def check_either(cond_a, cond_b):
#     """Return True when at least one condition is True (OR)."""
#     return cond_a or cond_b
#
#
# def check_without(blocker, trigger):
#     """Return True when trigger is True and blocker is False (NOT + AND)."""
#     return not blocker and trigger
#
#
# def check_composed(primary_ready, blocker, trigger):
#     """Compose a boolean helper instead of repeating its logic."""
#     return primary_ready and not check_without(blocker, trigger)
#
#
# if __name__ == "__main__":
#     # 1. AND: mixed input catches an accidental 'or'
#     assert check_both(True, True) is True, "AND (T, T): expected True"
#     assert check_both(True, False) is False, "AND (T, F): expected False"
#
#     # 2. OR: mixed input catches an accidental 'and'
#     assert check_either(False, True) is True, "OR (F, T): expected True"
#     assert check_either(False, False) is False, "OR (F, F): expected False"
#
#     # 3. NOT + AND: verify blocker flips the result
#     assert check_without(False, True) is True, "Unblocked trigger: expected True"
#     assert check_without(True, True) is False, "Blocked trigger: expected False"
#     assert check_without(False, False) is False, "No trigger: expected False"
#
#     # 4. Composed: verify both primary flag and helper failure block True
#     assert check_composed(True, True, True) is True, "Ready + safe: expected True"
#     assert check_composed(True, False, True) is False, "Ready + helper fails: expected False"
#     assert check_composed(False, True, True) is False, "Not ready: expected False"
#
#     print("All tests passed!")

# ==========================================
# 3. DELIBERATE VARIATIONS
# ==========================================
# 🚨 Variation 1: On-Call Pager Gate
# Your team is wiring up an automated alert system for failed pipeline runs.
#  Build two reusable boolean functions:

# Rule 1 (Critical Failure): A failed job counts as critical only 
# when it runs in the production environment and at least one of 
# these is true: it missed its SLA deadline, or it triggered a data-loss flag.

# Rule 2 (Send Page): The system should wake up the on-call engineer 
# only when the failure is critical and a scheduled maintenance 
# window is not currently active.

# =========================================
# 🔐 Variation 2: PII Data Export Gate
# Your security team needs an automated gatekeeper before 
# letting analysts download query results from the warehouse.
#  Build two reusable boolean functions:

# Rule 1 (Restricted Request): An export request is flagged 
# as restricted when the requested table contains customer PII 
# and the requester is not a compliance officer.

# Rule 2 (Approve Export): The warehouse approves the download 
# only when the requester holds a valid API token and either the 
# request is not restricted, or the requester provides a signed manager override.
# ===============================================================================
# ==========================================
# 3. DELIBERATE VARIATIONS
# ==========================================


def critical_failure(production_environment, missed_deadline, data_loss_flag):
    """Return True if a production job missed its SLA or flagged data loss."""
    return production_environment and (missed_deadline or data_loss_flag)


def send_page(
    production_environment,
    missed_deadline,
    data_loss_flag,
    maintenance_window,
):
    """Return True when a critical failure occurs outside maintenance."""
    return (
        critical_failure(
            production_environment,
            missed_deadline,
            data_loss_flag,
        )
        and not maintenance_window
    )


def restricted_request(customer_pii, compliance_officer):
    """Return True when PII is requested by a non-compliance user."""
    return customer_pii and not compliance_officer


def approve_export(
    api_token,
    customer_pii,
    compliance_officer,
    signed_override,
):
    """Return True if token is valid and request is unrestricted or overridden."""
    return api_token and (
        not restricted_request(customer_pii, compliance_officer)
        or signed_override
    )


if __name__ == "__main__":
    # Variation 1: On-Call Pager Gate
    assert send_page(True, True, False, False) is True, (
        "Prod + missed SLA + no maintenance: expected True"
    )
    assert send_page(True, False, True, False) is True, (
        "Prod + data loss + no maintenance: expected True"
    )
    assert send_page(True, False, True, True) is False, (
        "Active maintenance window: expected False"
    )
    assert send_page(False, True, True, False) is False, (
        "Non-production failure: expected False"
    )
    assert send_page(True, False, False, False) is False, (
        "Prod with no failure flags: expected False"
    )

    # Variation 2: PII Data Export Gate
    assert approve_export(True, True, False, False) is False, (
        "Unauthorized PII request: expected False"
    )
    assert approve_export(True, False, False, False) is True, (
        "Non-PII request with valid token: expected True"
    )
    assert approve_export(True, True, True, False) is True, (
        "Compliance officer accessing PII: expected True"
    )
    assert approve_export(True, True, False, True) is True, (
        "Manager override on PII request: expected True"
    )
    assert approve_export(False, True, True, True) is False, (
        "Missing API token overrides everything: expected False"
    )

    print("All tests passed!")














