# Module 07 labs

Status: not yet run on z/OS. Replace `DSN1`, `DSN.V13R1`, `YOURHLQ`, `CATPFX` and `VOL001`. Test systems only.

| Lab | Member | Purpose | Needs |
|---|---|---|---|
| 1 Display log status | M07J01 | Log, archive and indoubt displays | DISPLAY |
| 2 Print log map | M07J02 | Read the BSDS | Read access to BSDS |
| 3 Generate log records | M07S01 run by M07J03 | Commit and rollback | Create objects in a test database |
| 4 Read the log | M07J04 | DSN1LOGP for the lab table space | Read access to BSDS and logs |
| 5 Checkpoint and archive | M07J05 | Force both | SYSOPR or higher |
| 6 Add an active log | M07J06 | Define, format, add | SYSADM, data set authority |
| 7 Log display from REXX | M07R01 run by M07J07 | Filter the display | DISPLAY |
| 8 IFI command from assembler | M07A01 run by M07J08 | `-DISPLAY LOG` through IFI | CAF, DISPLAY |
| 9 Cleanup | M07S02 run by M07J03 with MEMBER=M07S02 | Drop lab objects | Owner |

## Steps and questions

1. Run lab 1. Note the current active log data sets, how full they are, and the checkpoint frequency.
2. Run lab 2. Find the active log RBA ranges and the last checkpoints. How far apart are they?
3. Run lab 3. Note the DBID and PSID printed by the last query.
   DSN1LOGP takes the PSID as its OBID value.
4. Edit M07J04 with those hex values and the BSDS name, then run it. Find the insert, update and rollback records. Which URID was backed out?
5. Run lab 5, then lab 1 again. What changed in the current active log and the BSDS?

## Suspend and resume (instructor only, console)

`-DSN1 SET LOG SUSPEND`, then immediately `-DSN1 SET LOG RESUME`. All updates stop in between. Do not submit these from a batch job.

## Lab 6 notes

M07J06 adds one data set per log copy. To remove them later use `-SET LOG REMOVELOG(name),COPY(n)` (function level 500), check `-DISPLAY LOG DETAIL`, and delete the data set only after Db2 has removed it. For single logging, omit the copy 2 statements.

## DSNTEP2 and M07A01

M07J08 needs an existing load library `YOURHLQ.COURSE.LOAD`. M07J03 assumes the DSNTEP2 program and plan from the sample jobs. M07A01 uses plan `DSNTEP13`; change it to match your site. Its output area layout (2-byte length including 4 bytes of prefix, 2 bytes of zeros, command text) is from general knowledge.
