# Module 08 labs

Status: not yet run on z/OS. Replace `DSN1`, `DSN.V13R1` and `YOURHLQ`. Test systems only.

| Step | Member | Purpose |
|---|---|---|
| 1 | M08S01 run by M08J01 | Create the objects and three rows |
| 2 | M08J02 | Full image copy, then QUIESCE |
| 3 | M08S02 run by M08J01 | Change data |
| 4 | M08J03 | Incremental copy, COPYTOCOPY, MERGECOPY |
| 5 | M08J04 | REPORT RECOVERY and TABLESPACESET |
| 6 | M08S03 run by M08J01 | List SYSCOPY. Note the quiesce point |
| 7 | M08S04 run by M08J01 | Delete the rows by mistake |
| 8 | M08J05 | Recover to the quiesce point, rebuild indexes |
| 9 | M08J06 | Recover to current, then full copy |
| 10 | M08J07 | MODIFY RECOVERY |
| 11 | M08J08 | DISPLAY UTILITY |
| 12 | M08J09 | Print an image copy with DSN1PRNT |
| 13 | M08R01 run by M08J10 | Report copy history for a database |
| 14 | M08A01 run by M08J11 | Count the pages in an image copy |
| 15 | M08S05 run by M08J01 | Cleanup |

For SQL steps, submit M08J01 with `SET MEMBER=` changed to the SQL member.

Authority: create objects in a test database, and COPY, RECOVER and REPORT on it (DBADM on `CRSEDB08` covers the utilities).

## Questions

1. After step 6, what are the `ICTYPE` values, and which row is the quiesce point?
2. Before step 8, put the `START_RBA` of the `Q` row in M08J05. After it, which rows exist? Are the rows added in step 3 there?
3. After step 8, what would have happened to the index without REBUILD INDEX?
4. After step 9, did the rows change? Why?
5. In step 14, run against a full copy and an incremental copy. Compare the counts.

## Notes

- Steps 12 and 14 need a copy data set name from the step 6 output.
- M08J11 needs an existing load library `YOURHLQ.COURSE.LOAD`.
- M08A01 counts logical records. It does not handle tape copies with block sizes above 32760.
