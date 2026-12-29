
import math

PARTITION_CHUNK_SIZE = 10
MIN_FULL_PARTITIONS = 5
MAX_LEFTOVER_TAIL = 4.0


def calculate_effective_mb(raw_mb: float, overhead_pct: float) -> float:
    """Return batch size in MB after applying metadata overhead."""
    return raw_mb * (1 + overhead_pct)


def count_full_partitions(raw_mb: float, overhead_pct: float) -> int:
    """Return the whole number of full partitions filled by the batch."""
    total_mb = calculate_effective_mb(raw_mb, overhead_pct)
    return int(total_mb // PARTITION_CHUNK_SIZE)


def calculate_leftover_mb(raw_mb: float, overhead_pct: float) -> float:
    """Return the remaining partial-partition tail size in MB."""
    total_mb = calculate_effective_mb(raw_mb, overhead_pct)
    return total_mb % PARTITION_CHUNK_SIZE


def is_batch_blocked(
    schema_valid: bool, is_corrupted: bool, manual_override: bool
) -> bool:
    """Return True if bad data/schema blocks the batch without override."""
    return (is_corrupted or not schema_valid) and not manual_override


def can_dispatch_batch(
    raw_mb: float,
    overhead_pct: float,
    schema_valid: bool,
    is_corrupted: bool,
    manual_override: bool,
) -> bool:
    """Return True if batch passes safety, partition, and tail limits."""
    return (
        not is_batch_blocked(schema_valid, is_corrupted, manual_override)
        and count_full_partitions(raw_mb, overhead_pct) >= MIN_FULL_PARTITIONS
        and calculate_leftover_mb(raw_mb, overhead_pct) <= MAX_LEFTOVER_TAIL
    )


if __name__ == "__main__":
    # 1. Float-division type trap: value 12 AND strict int type
    partitions_127 = count_full_partitions(127.5, 0.0)
    assert partitions_127 == 12, "127.5 MB (0%): expected 12 partitions"
    assert type(partitions_127) is int, "127.5 MB: expected strict int"

    # 2. Float-modulo drift trap: 153.2 % 10 -> 3.1999999999999993
    leftover_153 = calculate_leftover_mb(153.2, 0.0)
    assert math.isclose(leftover_153, 3.2), "153.2 MB: expected 3.2 MB"

    # 3. Overhead calculation: 100.0 MB + 25% -> 125.0 MB, 12 full, 5.0 tail
    assert math.isclose(
        calculate_effective_mb(100.0, 0.25), 125.0
    ), "100.0 MB (25%): expected 125.0 MB effective"
    assert count_full_partitions(100.0, 0.25) == 12, (
        "100.0 MB (25%): expected 12 partitions"
    )
    assert math.isclose(
        calculate_leftover_mb(100.0, 0.25), 5.0
    ), "100.0 MB (25%): expected 5.0 MB leftover"

    # 4. Precedence & safety-block truth table
    assert is_batch_blocked(True, True, True) is False, (
        "Corrupted with override: expected False"
    )
    assert is_batch_blocked(True, True, False) is True, (
        "Corrupted without override: expected True"
    )
    assert is_batch_blocked(False, False, False) is True, (
        "Invalid schema without override: expected True"
    )
    assert is_batch_blocked(True, False, False) is False, (
        "Healthy batch: expected False"
    )

    # 5. Dispatch exact boundary, rejections, and override approval
    assert can_dispatch_batch(54.0, 0.0, True, False, False) is True, (
        "54.0 MB exact boundary: expected True"
    )
    assert can_dispatch_batch(100.0, 0.25, True, False, False) is False, (
        "5.0 MB tail over limit: expected False"
    )
    assert can_dispatch_batch(42.0, 0.0, True, False, False) is False, (
        "4 partitions below minimum: expected False"
    )
    assert can_dispatch_batch(54.0, 0.0, True, True, False) is False, (
        "Blocked batch: expected False"
    )
    assert can_dispatch_batch(54.0, 0.0, True, True, True) is True, (
        "Overridden corrupted batch on boundary: expected True"
    )

    print("All tests passed!")
