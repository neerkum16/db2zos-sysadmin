# Module 09 labs

Status: not yet run on z/OS. Replace `DSN1`, `DSN.V13R1`, `YOURHLQ` and `CATPFX`.

**Use a dedicated test subsystem.** These labs stop Db2 and change the BSDS. Jobs M09J07, M09J08 and M09J09 are submitted held (`TYPRUN=HOLD`). Release them only with an instructor.

## Lab A: restart after a forced stop

| Step | Action |
|---|---|
| 1 | Run M09J01 (M09S01 creates the table) |
| 2 | Submit M09J02. M09R01 inserts rows and waits without commit |
| 3 | Run M09J03 and M09J10. Note the thread and log status |
| 4 | Instructor: `-DSN1 STOP DB2 MODE(FORCE)`, wait for DSN3100I |
| 5 | Submit M09J11. It waits for Db2 |
| 6 | Instructor: `-DSN1 START DB2` |
| 7 | Read the MSTR job log. Find the restart messages and UR counts |
| 8 | Run M09J04 and M09J05 |
| 9 | Run M09J01 with MEMBER=M09S02. How many rows exist, and why? |

A forced stop may let the insert job be rolled back before Db2 ends. Compare the messages with your expectation.

## Lab B: system-level backup

Run M09J06 only if copy pools for the database volumes are defined and DFSMShsm is set up. Record the data complete LRSN from DSNU1614I, then find the backup in the M09J05 output.

## Lab C: system point-in-time recovery (instructor only)

1. Set the log point in M09J07 and release it with Db2 stopped.
2. Start Db2.
3. Release M09J08 to run RESTORE SYSTEM.
4. Stop and start Db2, then verify.

If you decide not to proceed after step 1, run M09J09 to cancel the record before starting Db2.

## Cleanup

Run M09J01 with MEMBER=M09S03.

## Members

| Member | Purpose |
|---|---|
| M09J01 | Run SQL members M09S01, S02, S03 |
| M09J02 | Run M09R01 (open unit of recovery) |
| M09J03 | Display thread, database and log |
| M09J04 | DSN1LOGP summary |
| M09J05 | Print log map |
| M09J06 | BACKUP SYSTEM DATA ONLY |
| M09J07 | CRESTART SYSPITR |
| M09J08 | RESTORE SYSTEM |
| M09J09 | CRESTART CANCEL |
| M09J10 | Display postponed work |
| M09J11 | Assemble and run M09A01 |

## Questions

1. Which URs did restart report, and in which state?
2. What would differ with `LBACKOUT=YES` and a very large open UR?
3. Why must M09J07 run while Db2 is stopped?
