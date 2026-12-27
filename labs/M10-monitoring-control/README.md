# Module 10 labs

Status: not yet run or assembled on z/OS. Replace `DSN1`, `DSN.V13R1`, `YOURHLQ` and `SMF.DUMP.INPUT`.

Use a test subsystem. M10J10 is submitted held and is for the instructor only.

## Lab A: display commands

1. Run M10J01. For each command, note the message ID of the first reply line.
2. Run M10J05. Explain every line marked `**`. A mark means "review", not "error".
3. Run M10J11. Compare its output with the thread display in M10J01.

## Lab B: controlling a database

| Step | Action | Expect |
|---|---|---|
| 1 | Run M10J02 (M10S01) | Objects created |
| 2 | Run M10J07, then M10J02 with MEMBER=M10S02 | Both statements fail: resource unavailable |
| 3 | Run M10J08, then M10J02 with MEMBER=M10S02 | Read works, insert fails |
| 4 | Run M10J09, then M10J02 with MEMBER=M10S02 | Both work |

## Lab C: cancel a thread

1. Submit M10J06.
2. Run M10J01 and find the thread by job name. Note its token.
3. From a console or DB2I: `-DSN1 CANCEL THREAD(token)`.
4. When is the job affected? Check its output and the MSTR log.

M10R03 waits outside Db2, so think about when a cancel takes effect.

## Lab D: accounting trace

1. Run M10J03. Note the trace number and the constraint shown by DISPLAY TRACE.
2. After SMF data is switched or available, run M10J04.
3. If a Db2 performance reporter is installed, format the accounting record and compare class 1, 2 and 3 times.

## Lab E: attachments and DDF (instructor led)

| Area | Commands |
|---|---|
| CICS | `DSNC DISPLAY PLAN`, `DSNC DISPLAY STATISTICS`, `CEMT INQUIRE DB2CONN` |
| IMS | `/DISPLAY SUBSYS DSN1`, `/DISPLAY OASN SUBSYS DSN1` |
| IRLM | `F irlmproc,STATUS,ALLD` |
| DDF | Release M10J10 |

## Lab F: resource limit facility

Run M10J02 with MEMBER=M10S03, then compare with the `-DISPLAY RLIMIT` output from M10J01.

## Cleanup

Run M10J09, then M10J02 with MEMBER=M10S04. Delete `YOURHLQ.COURSE.SMFDB2`.

## Members

| Member | Purpose |
|---|---|
| M10J01 | Display commands |
| M10J02 | Run SQL members M10S01 to S04 |
| M10J03 | Accounting trace (M10R01) |
| M10J04 | Unload SMF 100-102 |
| M10J05 | Health check (M10R02) |
| M10J06 | Long-running thread (M10R03) |
| M10J07 to J09 | Stop, start RO, start RW |
| M10J10 | Suspend and resume DDF |
| M10J11 | Assemble and run M10A01 (command through IFI) |
