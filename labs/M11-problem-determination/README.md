# Module 11 labs

Status: not yet run or assembled on z/OS. Replace `DSN1`, `DSN.V13R1`, `YOURHLQ` and `CATPFX`.

Use a test subsystem. The stand-alone utilities read data sets directly, so stop the database first. If the data set name ends in `J0001` and not `I0001`, change the JCL.

## Lab A: read pages

| Step | Action |
|---|---|
| 1 | Run M11J01 (M11S01), then M11J01 with MEMBER=M11S02 |
| 2 | Run M11J02 to stop the database |
| 3 | Run M11J03 and M11J04 (DSN1PRNT) |
| 4 | Run M11J05 (DSN1COPY CHECK) |
| 5 | Run M11J12 (page headers from the copy) |
| 6 | Run M11J06 to start the database |

In the M11J03 output find: the header page, the space map page, a data page, a row header, the ID map, and what became of rows 2 and 3. Match the RIDs from step 1 to page numbers and ID map entries.

## Lab B: versions

1. Run M11J01 with MEMBER=M11S03, then M11S02 again.
2. Repeat steps 2, 3 and 6 of Lab A.
3. Find the system page holding version information. Compare rows written before and after the ALTER.

## Lab C: check and dump

Run M11J07 and M11J08. M11J08 only dumps. Never add REPAIR change statements without IBM or instructor direction.

## Lab D: message and log diagnosis

1. Save an MSTR job log to `YOURHLQ.COURSE.DB2LOG` and run M11J11.
2. Look up each flagged message. Record cause and action.
3. Run M11J09. Check for failed log data sets and waiting offloads.

## Lab E: scenarios (paper exercise)

For each, state the messages expected, first action, and what must not be done.

1. Active logs are full.
2. One BSDS copy has an I/O error.
3. The two BSDS copies have different timestamps.
4. A table space is in LPL.

## Lab F: dump (instructor)

Release M11J10 against a test dump.

## Cleanup

Run M11J06, then M11J01 with MEMBER=M11S04. Delete `YOURHLQ.COURSE.TSCOPY`.

## Members

| Member | Purpose |
|---|---|
| M11J01 | Run SQL members M11S01 to S04 |
| M11J02, J06 | Stop and start the database |
| M11J03, J04 | DSN1PRNT table space and index |
| M11J05 | DSN1COPY with CHECK |
| M11J07 | CHECK INDEX and REPORT |
| M11J08 | REPAIR DUMP |
| M11J09 | Log map and log status |
| M11J10 | Format a dump with IPCS |
| M11J11 | Message triage (M11R01) |
| M11J12 | Assemble and run M11A01 |
