If a row that had the newest time drops out of the source, the set's LOAD_DATETIME moves to an earlier time than the set already in the sat. ma_sat always treats the rows with the highest LOAD_DATETIME as the current set, so it keeps comparing against the old set and inserts again on every run.

Walk-through with your claim
Run 1 loads both rows. LOAD_DATETIME is the latest source time of the set, 09:45:05:

# RESERVE_HEAD	HASHDIFF	LOAD_DATETIME	SOURCE_LOAD_DATETIME	DBT_RUN_TS

R1	''	E5FC	09:45:05	09:45:05	15-Dec
R2	INDEMNITY	974A	09:45:05	09:44:37	15-Dec
Then the source changes: the '' row (from the payment pivot view) stops coming, for example because that payment line was deleted. Only INDEMNITY is left, so the union now gives LOAD_DATETIME = max(09:44:37) = 09:44:37. That is earlier than before.

Run 2:

The stage has 1 row (INDEMNITY), so source_count = 1.
In the sat, the rows with the highest LOAD_DATETIME are R1 and R2 (09:45:05), so latest_count = 2.
The counts differ (1 ≠ 2), so it inserts R3:
| R3 | INDEMNITY | 974A | 09:44:37 | 09:44:37 | 16-Dec |

Inserting this row is correct, because the set did shrink. Its timestamp, though, is older than R1 and R2.

Run 3 and every run after it:

ma_sat again picks the set with the highest LOAD_DATETIME. That is still R1 + R2 at 09:45:05, not R3.
latest_count = 2 and source_count = 1, so the counts differ again.
It inserts another copy of R3 (same hashdiff and times, new DBT_RUN_TS).
This is the same B1 duplicate pattern you started with. Also, anyone reading "the latest set" from the sat still sees the old 2-row set with '' in it, which is wrong.

When it happens
LOAD_DATETIME has to go backwards for this to happen. That needs one of these:

A row that held the newest time disappears from the source while older rows of the same claim remain.
The source sends the newest row again with an older REC_REFRESH_AT, for example during a reload or backfill.
If the source time only ever moves forward and reserve lines are never removed, this never happens. If rows are removed, the source time going forward is not enough.

Ways to handle it
Option	What changes	Effect
A. Keep as is (current build)	Nothing	Works while source times only move forward. A validation check (your B1 query) catches it if it happens.
B. LOAD_DATETIME = run time	In the union, LOAD_DATETIME = DBT_RUN_TS. SOURCE_LOAD_DATETIME still holds the source time.	Each run's time is later than the last, so the current set is always the newest one inserted. This closes the gap. An unchanged re-run inserts nothing, because ma_sat ignores differences in time alone. The cost: after a full refresh, every history row gets the same LOAD_DATETIME (the refresh run), and the real times survive only in SOURCE_LOAD_DATETIME.
C. Never go below the sat's latest time	The union would read the sat to get its current max time.	Not possible in plain dbt: the union feeds the sat, so reading the sat from the union creates a circular reference. I don't recommend it.
