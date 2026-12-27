# Module 12 labs

Status: not yet run or assembled on z/OS. Replace `DSN1`, `DSN.V13R1` and `YOURHLQ`.

Use a test subsystem. `BP7` must be unused. If it is not, pick another pool and change the members. M12J06 and M12J07 are submitted held. Record the current `VPSIZE` of BP7 first and restore it afterwards. You need a `PLAN_TABLE` (see sample member `DSNTESC`).

## Lab A: access paths

| Step | Action |
|---|---|
| 1 | Run M12J01 (M12S01), then M12J02 |
| 2 | Run M12J01 with MEMBER=M12S02. Note the access type of both queries |
| 3 | Run M12J01 with MEMBER=M12S03, then M12J02 |
| 4 | Run M12S02 again and compare |

## Lab B: buffer pool size

1. Release M12J06 (small pool).
2. Run M12J05 to reset the interval.
3. Run M12J03, then M12J05 and M12J04. Record getpages, reads, hit ratio and elapsed time.
4. Release M12J07 (large pool).
5. Repeat step 3 twice. Why does the second run differ from the first?

M12J04 reports totals. M12J05 reports the interval since the previous interval display. Use the interval figures to compare runs.

## Lab C: accounting

Run M10J03 (Module 10) as a pattern: start an accounting trace for plan `DSNREXX`, run M12J03, stop the trace, and compare class 1, 2 and 3 times before and after the indexes.

## Lab D: command from assembler

Run M12J08. Change `PARM` to another display command.

## Lab E: paper exercise

Write a service level objective for the M12J03 workload: transaction, volume, response time target, percentile and measurement source.

## Cleanup

Restore BP7. Run M12J01 with MEMBER=M12S04.

## Members

| Member | Purpose |
|---|---|
| M12J01 | Run SQL members M12S01 to S04 |
| M12J02 | RUNSTATS |
| M12J03 | Workload (M12R01) |
| M12J04 | Buffer pool summary (M12R02) |
| M12J05 | Interval display |
| M12J06, J07 | Shrink and enlarge BP7 |
| M12J08 | Assemble and run M12A01 |
