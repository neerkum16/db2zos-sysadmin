# Module 07: Db2 Logging

Labs: [labs/M07-logging](../labs/M07-logging/README.md)

## 1. Logging architecture

| Component | Role |
|---|---|
| Log output buffer | Holds log records before they are written. Size set by `OUTBUFF` |
| Active log | VSAM linear data sets, written first. One or two copies (`TWOACTV`) |
| Archive log | Sequential data sets on disk or tape, produced by offload. One or two copies (`TWOARCH`) |
| Bootstrap data set (BSDS) | Inventory of log data sets and RBA ranges, checkpoint queue, conditional restart records |

Every record is located by its relative byte address (RBA). In data sharing, members also use the log record sequence number (LRSN) to order records across logs. Db2 13 displays both in 10-byte format.

The three main record types are unit of recovery, checkpoint, and database page set control records.

## 2. Log processing

### Writing

Changes are recorded in the log buffer and written to the active log before the changed page may be written to disk (write-ahead logging). A commit waits until its log records are on disk.

### Offload

When an active log data set fills, Db2 switches to the next one and offloads the full one to an archive log. If applications fill the remaining active logs before offload finishes, they are suspended. To avoid this:

- Allocate enough active log space to absorb bursts.
- Keep offload fast, for example by archiving to disk.
- Watch large batch jobs, frequent inserts and large LOB logging.

### Reading

Rollback, restart and recovery read the log from the output buffer first, then the active log, then the archive log. Reading from the archive is the slowest.

## 3. Units of recovery

A unit of recovery (UR) is the work a process does on recoverable data between two points of consistency. It starts at the first change and ends at commit or rollback. Each log record of a UR carries its identifier (URID), and undo and redo information lets Db2 back out or reapply the change.

| State at failure | Meaning | Action at restart |
|---|---|---|
| In-flight | Phase 1 not complete | Backed out |
| Indoubt | Phase 1 complete, decision from coordinator not yet received | Held, with locks, until resolved |
| In-commit | Commit decided, phase 2 not complete | Completed |
| In-abort | Rollback in progress | Backout completed |

Long URs without commits lengthen restart and recovery. Two parameters warn about them:

| Parameter | Warns when | Message |
|---|---|---|
| `URCHKTH` | A UR spans the set number of checkpoints | DSNR035I |
| `URLGWTH` | A UR writes the set number of log records without commit | DSNJ031I |

## 4. Two-phase commit

One system is the coordinator (IMS, CICS, RRS or a Db2 requester) and the others are participants.

| Phase | Coordinator | Participant |
|---|---|---|
| 1 | Asks participants to prepare | Logs that phase 1 is complete and votes |
| 1 ends | Logs the commit decision | Is indoubt until it hears the decision |
| 2 | Tells participants to commit | Logs the start of phase 2, commits, replies |

Once the coordinator has logged the decision, the changes are committed, even if a failure delays phase 2.

Indoubt URs are normally resolved automatically when the connection is restored. Use `-DISPLAY THREAD(*) TYPE(INDOUBT)` to list them. `-RECOVER INDOUBT` forces a decision; use it only after confirming the coordinator's decision, or the systems become inconsistent.

## 5. Active log parameters

| Parameter | Macro | Controls |
|---|---|---|
| `TWOACTV` | DSN6LOGP | Single or dual active logging |
| `TWOARCH` | DSN6LOGP | Single or dual archive logging |
| `OUTBUFF` | DSN6LOGP | Log output buffer size. Db2 13 default 102400 KB, maximum 400000 KB |
| `MAXARCH` | DSN6LOGP | Archive volumes recorded in the BSDS. Recording wraps when exceeded |

Active log data sets are listed in the BSDS, not in the parameter module. With dual logging, place the two copies on separate volumes. To size the space, estimate log volume per day and how long you want to keep it on disk, then double it for dual logging.

Watch `QJSTWTB` in statistics (IFCID 1). It counts waits because the output buffer was full.

## 6. Checkpoints

A checkpoint records Db2's status in the log and registers its RBA in the BSDS. Restart reads from there, so frequent checkpoints shorten restart at the cost of some overhead.

| `CHKTYPE` | Trigger | Parameters |
|---|---|---|
| `SINGLE` | Minutes or number of log records | `CHKFREQ` |
| `BOTH` | Whichever comes first | `CHKFREQ` (records), `CHKMINS` (minutes) |

The time interval is limited to 1 to 5 minutes, with a default of 3.

### Checkpoint records

A checkpoint is a set of records between a begin checkpoint and an end checkpoint record. They summarize the active URs and the state of open page sets, including exception states. Restart uses them to rebuild its current status.

## 7. Logging commands

### -SET LOG

```
-SET LOG LOGLOAD(500000)
-SET LOG BOTH,CHKTIME(3),LOGLOAD(1000000)
-SET LOG CHKTIME(0)
-SET LOG SUSPEND
-SET LOG RESUME
-SET LOG NEWLOG(dsname),COPY(1)
-SET LOG REMOVELOG(dsname),COPY(1)
```

- `LOGLOAD(0)` or `CHKTIME(0)` takes a checkpoint now without changing the frequency.
- Changed frequencies revert to the subsystem parameter values at restart.
- `SUSPEND` stops logging and all update activity, for example around a volume-level copy. Keep it short. Issue `RESUME` from the console or an installation SYSADM ID.
- `NEWLOG` adds an active log without recycling Db2. Define the data set first and preferably format it with `DSNJLOGF`. `REMOVELOG` requires function level 500.

### -DISPLAY

| Command | Shows |
|---|---|
| `-DISPLAY LOG` | Current active log data sets and how full they are, offload status, checkpoint frequency, last checkpoint |
| `-DISPLAY LOG DETAIL` | Also active logs pending removal |
| `-DISPLAY ARCHIVE` | Archive data sets in use for reading |
| `-DISPLAY THREAD(*) TYPE(INDOUBT)` | Indoubt threads |

### -ARCHIVE LOG

Truncates the current active log, switches to the next and starts the offload.

| Option | Effect |
|---|---|
| `MODE(QUIESCE)` | Waits for users to reach a commit point first, creating a subsystem-wide point of consistency |
| `TIME(nnn)` | Longest quiesce, in seconds |
| `WAIT(YES)` or `WAIT(NO)` | Whether the command waits for the quiesce to finish |
| `SCOPE(MEMBER)` or `SCOPE(GROUP)` | Data sharing scope |
| `CANCEL OFFLOAD` | Restarts a stuck or failed offload |

If the quiesce cannot complete in time, message DSNJ317I is issued and no archive is created. A quiesce can cause lock timeouts, so schedule it in a quiet period.

## 8. Log utilities

| Utility | Purpose |
|---|---|
| DSNJU004 (print log map) | Lists the BSDS contents |
| DSNJU003 (change log inventory) | Changes the BSDS. With dual BSDS, update both in one run |
| DSNJLOGF | Preformats active log data sets |
| DSN1LOGP | Prints or summarizes log records |

## 9. Review questions

1. What state is a participant in after voting and before hearing the decision?
2. What does `-SET LOG CHKTIME(0)` do?
3. What happens when applications catch up with offload?

Answers: indoubt; takes an immediate checkpoint; they are suspended.

## References

Used for this article:

- [-SET LOG command](https://www.ibm.com/docs/en/SSEPEK_13.0.0/comref/src/tpc/db2z_cmd_setlog.html)
- [-DISPLAY LOG command](https://www.ibm.com/support/knowledgecenter/en/SSEPEK_13.0.0/comref/src/tpc/db2z_cmd_displaylog.html)
- [-ARCHIVE LOG command (Db2 12)](https://www.ibm.com/docs/en/SSEPEK_12.0.0/comref/src/tpc/db2z_cmd_archivelog.html)
- [Two-phase commit process](https://ibm.com/docs/en/SSEPEK_13.0.0/admin/src/tpc/db2z_twophasecommit.html)
- [Active log data sets storage requirements](https://ibm.com/docs/en/SSEPEK_13.0.0/inst/src/tpc/db2z_activelogdsstgreqs.html)
- [Instrumentation facility communications area](https://ibm.com/docs/SSEPEK_13.0.0/perf/src/tpc/db2z_ifca.html)

Also consulted as search excerpts: log contents and 10-byte RBA, log read performance, log write performance, checkpoint parameters, TWOACTV and TWOARCH, MAXARCH, Db2 13 parameter default changes.

The UR state table, write-ahead logging, checkpoint record contents and URCHKTH and URLGWTH behaviour include general knowledge. Check defaults and message numbers against the documentation for your level.
