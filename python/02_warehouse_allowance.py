DAILY_WAREHOUSE_ALLOWANCE = 200
COST_PER_ETL_JOB = 12
COST_PER_ADHOC_QUERY = 3


def calculate_base_allowance(etl_job_count):
    """Return remaining allowance after subtracting scheduled ETL job costs."""
    return DAILY_WAREHOUSE_ALLOWANCE - (COST_PER_ETL_JOB * etl_job_count)


def calculate_remaining_allowance(etl_job_count, adhoc_query_count):
    """Return final daily allowance after subtracting ETL and ad-hoc query costs."""
    return calculate_base_allowance(etl_job_count) - (
        COST_PER_ADHOC_QUERY * adhoc_query_count
    )


if __name__ == "__main__":
    assert calculate_remaining_allowance(5, 2) == 134, "Normal (5 jobs, 2 queries): expected 134"
    assert calculate_remaining_allowance(15, 6) == 2, "Tightest positive edge (15 jobs, 6 queries): expected 2"
    assert calculate_remaining_allowance(15, 7) == -1, "Tightest breach edge (15 jobs, 7 queries): expected -1"
    assert calculate_remaining_allowance(20, 1) == -43, "Heavy breach (20 jobs, 1 query): expected -43"
    print("All tests passed!")