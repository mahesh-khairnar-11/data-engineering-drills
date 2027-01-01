import math

COMPACT_PARQUET_FILE_SIZE: float = 128.0  # MB
COMPRESSION_FACTOR: float = 0.25  # 25% of raw size
MIN_FULL_FILES: int = 2
DUP_BREACH_THRESHOLD: float = 5.0  # percent


def calculate_compacted_mb(
    raw_mb: float,
    metadata_overhead_mb: float = 0.0,
) -> float | None:
    if raw_mb < 0.0 or metadata_overhead_mb < 0.0:
        return None
    return (raw_mb * COMPRESSION_FACTOR) + metadata_overhead_mb


def count_full_files(
    raw_mb: float,
    metadata_overhead_mb: float = 0.0,
) -> int | None:
    compacted_mb = calculate_compacted_mb(raw_mb, metadata_overhead_mb)
    if compacted_mb is None:
        return None
    return int(compacted_mb // COMPACT_PARQUET_FILE_SIZE)


def calculate_tail_mb(
    raw_mb: float,
    metadata_overhead_mb: float = 0.0,
) -> float | None:
    compacted_mb = calculate_compacted_mb(raw_mb, metadata_overhead_mb)
    if compacted_mb is None:
        return None
    return compacted_mb % COMPACT_PARQUET_FILE_SIZE


def classify_batch_health(
    duplicate_pct: float | None,
    schema_valid: bool,
) -> str:
    if (
        not schema_valid
        or duplicate_pct is None
        or duplicate_pct < 0.0
        or duplicate_pct > 100.0
    ):
        return "INVALID"
    if duplicate_pct > DUP_BREACH_THRESHOLD:
        return "QUARANTINE"
    if duplicate_pct >= 2.0:
        return "WARNING"
    return "HEALTHY"


def can_upload_batch(
    raw_mb: float,
    metadata_overhead_mb: float,
    duplicate_pct: float | None,
    schema_valid: bool,
    force_flush: bool = False,
) -> bool:
    compacted_mb = calculate_compacted_mb(raw_mb, metadata_overhead_mb)
    full_files = count_full_files(raw_mb, metadata_overhead_mb)
    health = classify_batch_health(duplicate_pct, schema_valid)

    if compacted_mb is None or full_files is None:
        return False
    if health in ("INVALID", "QUARANTINE"):
        return False

    return full_files >= MIN_FULL_FILES or (force_flush and compacted_mb > 0.0)


if __name__ == "__main__":
    # 1. calculate_compacted_mb
    assert calculate_compacted_mb(1024.0) == 256.0
    assert calculate_compacted_mb(512.0, 4.5) == 132.5
    assert calculate_compacted_mb(0.0, 0.0) == 0.0
    assert calculate_compacted_mb(-1.0, 0.0) is None
    assert calculate_compacted_mb(100.0, -0.5) is None

    # 2. count_full_files (exact boundaries + strict int contract)
    full_count = count_full_files(1024.0)
    assert full_count == 2
    assert type(full_count) is int
    assert count_full_files(512.0) == 1
    assert count_full_files(500.0) == 0
    assert count_full_files(-1.0) is None

    # 3. calculate_tail_mb (exact boundary + float precision via isclose)
    assert calculate_tail_mb(512.0) == 0.0
    assert calculate_tail_mb(600.0) == 22.0
    assert calculate_tail_mb(-1.0) is None
    tail_mb = calculate_tail_mb(512.4)
    assert tail_mb is not None
    assert math.isclose(tail_mb, 0.1)

    # 4. classify_batch_health (boundaries + invalid cases)
    assert classify_batch_health(0.0, True) == "HEALTHY"
    assert classify_batch_health(1.99, True) == "HEALTHY"
    assert classify_batch_health(2.0, True) == "WARNING"
    assert classify_batch_health(5.0, True) == "WARNING"
    assert classify_batch_health(5.01, True) == "QUARANTINE"
    assert classify_batch_health(100.0, True) == "QUARANTINE"
    assert classify_batch_health(-0.1, True) == "INVALID"
    assert classify_batch_health(100.1, True) == "INVALID"
    assert classify_batch_health(None, True) == "INVALID"
    assert classify_batch_health(1.0, False) == "INVALID"

    # 5. can_upload_batch (standard gate, force_flush, and safety overrides)
    assert can_upload_batch(1024.0, 0.0, 1.0, True) is True
    assert can_upload_batch(1024.0, 0.0, 5.0, True) is True
    assert can_upload_batch(1024.0, 0.0, 5.1, True, True) is False
    assert can_upload_batch(1024.0, 0.0, None, True, True) is False
    assert can_upload_batch(1024.0, 0.0, 1.0, False, True) is False
    assert can_upload_batch(-1.0, 0.0, 1.0, True, True) is False
    assert can_upload_batch(512.0, 0.0, 1.0, True, False) is False
    assert can_upload_batch(512.0, 0.0, 1.0, True, True) is True
    assert can_upload_batch(0.0, 0.0, 0.0, True, True) is False
    assert can_upload_batch(1.0, 0.0, 0.0, True, True) is True

FACE_CARDS = {"J":10,"K":10,"Q":10}
NUMBERED_CARD =  ['2','3','4','5','6','7','8','9','10']

def value_of_card(card):
    if card in FACE_CARDS:
        return card
    if 'A' :
        return 1 
    if card in NUMBERED_CARD:
        return int(card)

print(value_of_card("3"))   