"""Functions to prevent a nuclear meltdown."""

def is_criticality_balanced(temperature: int | float, neutrons_emitted: int | float) -> bool:
    """Verify criticality is balanced."""
    return (temperature < 800 and neutrons_emitted > 500 and (temperature * neutrons_emitted) < 500000)

def reactor_efficiency(voltage: int | float, current: int | float, theoretical_max_power:  int | float) -> str:
    """Assess reactor efficiency zone."""
    generated_power = voltage * current
    percentage_value = (generated_power / theoretical_max_power) * 100 
    if percentage_value >= 80:
        return 'green'
    if percentage_value >= 60 :
        return 'orange'
    if percentage_value >= 30:
        return 'red'
    return 'black'


def fail_safe(temperature: int | float, neutrons_produced_per_second: int | float, threshold: int | float) -> str:
    """Assess and return status code for the reactor."""
    criticality = temperature * neutrons_produced_per_second
    
    if criticality < (0.9 * threshold):
        return 'LOW'
    if criticality <= (1.1 * threshold):
        return 'NORMAL'
    return 'DANGER'
