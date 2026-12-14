MAX_WINDOW = 60
PENALTY_PER_FAILED_RETRY = 5


def calculate_base_buffer(elapsed_minutes):
    """Return remaining SLA minutes from MAX_WINDOW after elapsed_minutes."""
    return MAX_WINDOW - elapsed_minutes


def calculate_final_buffer(elapsed_minutes, retry_counts):
    """Return final SLA buffer after subtracting retry penalties from base buffer."""
    return calculate_base_buffer(elapsed_minutes) - (
        retry_counts * PENALTY_PER_FAILED_RETRY
    )


if __name__ == "__main__":
    assert calculate_final_buffer(25, 2) == 25, "Normal run (25m, 2 retries): expected 25"
    assert calculate_final_buffer(60, 0) == 0, "Boundary run (60m, 0 retries): expected 0"
    assert calculate_final_buffer(50, 3) == -5, "SLA breach (50m, 3 retries): expected -5"
    print("All tests passed!")
