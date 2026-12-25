# ==============================================
# DAY 04 - PYTHON (Exercism) Meltdown Mitigation 
# ==============================================

"""Functions to prevent a nuclear meltdown."""

def is_criticality_balanced(
    temperature: int | float, neutrons_emitted: int | float
) -> bool:
    """Verify criticality is balanced."""
    return (
        temperature < 800
        and neutrons_emitted > 500
        and (temperature * neutrons_emitted) < 500_000
    )


def reactor_efficiency(
    voltage: int | float,
    current: int | float,
    theoretical_max_power: int | float,
) -> str:
    """Assess reactor efficiency zone."""
    generated_power = voltage * current
    percentage_value = (generated_power / theoretical_max_power) * 100

    if percentage_value >= 80:
        return "green"
    if percentage_value >= 60:
        return "orange"
    if percentage_value >= 30:
        return "red"
    return "black"


def fail_safe(
    temperature: int | float,
    neutrons_produced_per_second: int | float,
    threshold: int | float,
) -> str:
    """Assess and return status code for the reactor."""
    criticality = temperature * neutrons_produced_per_second

    if criticality < 0.9 * threshold:
        return "LOW"
    if criticality <= 1.1 * threshold:
        return "NORMAL"
    return "DANGER"

# ==========================================
# DAY 04 - PYTHON (Exercism) ⬆️
# ==========================================
# Topic: Meltdown Mitigation (Conditionals, Early Returns & Boundaries)
# Math & Origin: Piecewise functions (partitioning a continuous domain
#   into mutually exclusive intervals) and Boolean short-circuit logic.
#   In Python, an early 'return' acts as a control-flow barrier: every
#   line below it implicitly operates on the remaining complement domain.
# Key Gotchas:
#   - Using 'elif'/'else' after a 'return' triggers Pylint R1705
#     (no-else-return); early return already exits the function.
#   - Redundant upper bounds ('80 > x >= 60' after 'x >= 80') and dead
#     checks ('<= 0.1' before '<= 1.1') add noise without changing logic.
#   - Off-by-one boundary traps: '<' vs '<=' and '>' vs '>=' flip exact
#     threshold edges (e.g., 80%, 60%, 30%, 90%, 110%).
#   - Wrapping boolean checks in 'if/else: return False' instead of
#     returning the boolean expression directly.
# Mastery Rules:
#   - Return boolean expressions directly for Yes/No predicates.
#   - Flatten 'if ...: return' ladders into plain 'if' + final fallback
#     'return'; use 'elif'/'else' only when code continues past the block.
#   - Order numeric thresholds monotonically (top-down or bottom-up) so
#     each branch tests only a single boundary.
# When to Use: SLA/latency tiering, data-quality validation gates,
#   anomaly severity routing, and pipeline fail-safe guards.