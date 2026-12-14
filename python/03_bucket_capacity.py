BUCKET_SOFT_LIMIT_GB = 500
CORE_LOGS_RESERVE_GB = 45
RAW_FEED_SIZE_GB = 18
BACKUP_SNAPSHOT_SIZE_GB = 4


def calculate_base_space():
    """Return usable bucket space in GB after subtracting core log reserves."""
    return BUCKET_SOFT_LIMIT_GB - CORE_LOGS_RESERVE_GB


def calculate_space_after_raw_feeds(active_feed_count):
    """Return remaining GB after subtracting raw data for active vendor feeds."""
    return calculate_base_space() - (RAW_FEED_SIZE_GB * active_feed_count)


def calculate_final_free_space(active_feed_count):
    """Return final free GB after subtracting raw feeds and backup snapshots."""
    return calculate_space_after_raw_feeds(active_feed_count) - (
        BACKUP_SNAPSHOT_SIZE_GB * active_feed_count
    )


if __name__ == "__main__":
    assert calculate_final_free_space(0) == 455, "Zero feeds (0 feeds): expected 455"
    assert calculate_final_free_space(15) == 125, "Normal load (15 feeds): expected 125"
    assert calculate_final_free_space(20) == 15, "Tight positive edge (20 feeds): expected 15"
    assert calculate_final_free_space(21) == -7, "Tight breach edge (21 feeds): expected -7"
    assert calculate_final_free_space(25) == -95, "Heavy breach (25 feeds): expected -95"
    print("All tests passed!")