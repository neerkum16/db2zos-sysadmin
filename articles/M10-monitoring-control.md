# Module 10: Db2 Monitoring and Control

Labs: [labs/M10-monitoring-control](../labs/M10-monitoring-control/README.md)

## 1. Db2 commands

A Db2 command can be entered from a z/OS console or SDSF (with the command prefix, `-DSN1`), a DSN session, the DB2I Db2 Commands panel, a CICS or IMS terminal, or a program through the instrumentation facility interface (IFI).

In DB2I, choose the Db2 Commands option and type the command as `-DISPLAY THREAD(*)`. The subsystem comes from DB2I Defaults.

Authority depends on the command. Display commands need the DISPLAY privilege, SYSOPR or higher. Cancelling a thread needs SYSOPR or higher.

## 2. Controlling the subsystem and IRLM

`-START DB2` and `-STOP DB2` are covered in Module 09. IRLM is controlled with z/OS commands against its started task.

| Command | Purpose |
|---|---|
| `S irlmproc` / `P irlmproc` | Start or stop IRLM |
| `F irlmproc,STATUS,ALLD` | Subsystems and IRLMs in the group |
| `F irlmproc,STATUS,STOR` | Storage use |
| `F irlmproc,SET,TIMEOUT=n,ssid` | Change the lock timeout |
| `F irlmproc,SET,DEADLOCK=n` | Change the deadlock detection interval |
| `F irlmproc,ABEND,NODUMP` | Force IRLM down. Db2 ends too |

## 3. Controlling the attachments

| Attachment | Control |
|---|---|
| TSO | `DSN SYSTEM(ssid)` starts a session, `END` ends it. `-DISPLAY THREAD` shows the connections |
| CICS | `DSNC STRT`, `DSNC STOP`, `DSNC DISPLAY`, `DSNC MODIFY`, `DSNC DISCONNECT`; `CEMT INQUIRE/SET DB2CONN` |
| IMS | `/START SUBSYS`, `/STOP SUBSYS`, `/DISPLAY SUBSYS`, `/DISPLAY OASN SUBSYS`, `/CHANGE SUBSYS ssid RESET`, `/TRACE` |

For indoubt work the coordinator (CICS or IMS) holds the decision. See Module 09.

## 4. Distributed Data Facility

| Command | Effect |
|---|---|
| `-START DDF` | Start DDF, or resume after suspend |
| `-STOP DDF MODE(QUIESCE)` | Let current work finish, then stop. Default |
| `-STOP DDF MODE(FORCE)` | End distributed work now |
| `-STOP DDF MODE(SUSPEND)` | Suspend server threads, for example around DDL that needs the objects |
| `-DISPLAY DDF DETAIL` | Status, location, addresses, ports and thread counts |
| `-DISPLAY LOCATION(*)` | Connections by remote location |

## 5. Logging

| Command | Effect |
|---|---|
| `-DISPLAY LOG` | Active log, checkpoint settings, offload status |
| `-ARCHIVE LOG` | Switch and offload the active log. `MODE(QUIESCE)` seeks a consistent point |
| `-SET LOG` | Change checkpoint frequency, or `SUSPEND` and `RESUME` logging |

`SUSPEND` stops all update activity. See Module 07.

## 6. Buffer pools

`-DISPLAY BUFFERPOOL(BP0) DETAIL` shows sizes, thresholds and I/O counts. The interval form, `DETAIL(INTERVAL)`, covers activity since the previous display.

`-ALTER BUFFERPOOL` changes `VPSIZE`, `VPSIZEMIN`, `VPSIZEMAX`, `VPSEQT`, `DWQT`, `VDWQT`, `PGSTEAL`, `PGFIX` and `AUTOSIZE`. Check real storage before making a pool larger. Some changes, such as `PGFIX`, take effect only when the pool is next allocated. Tuning is in Module 12.

## 7. Data sharing

| Command | Effect |
|---|---|
| `-DISPLAY GROUP DETAIL` | Members, status, function level |
| `-DISPLAY GROUPBUFFERPOOL(*)` | Group buffer pool status |
| `-ALTER GROUPBUFFERPOOL` | Castout thresholds, checkpoint interval |
| `D XCF,STR` | Coupling facility structures |

Many display and start or stop commands accept `SCOPE(GROUP)` or act on the whole group. Check each command.

## 8. Utilities

| Command | Effect |
|---|---|
| `-DISPLAY UTILITY(*)` | Utility ID, phase, progress, status |
| `-TERM UTILITY(uid)` | End it and give up restart. Objects can be left restricted |
| `-ALTER UTILITY` | Change some parameters of a running online REORG |

Before `-TERM`, decide whether restarting the utility is the better choice.

## 9. Resource Limit Facility

RLF limits processor use of SQL, and can control bind operations and parallelism. Limits are in tables `DSNRLSTxx` (by authorization ID, plan or package) and `DSNRLMTxx` (by client information). Installation job `DSNTIJSG` has the DDL.

| Command | Effect |
|---|---|
| `-START RLIMIT ID=xx` | Start, or switch to another table set |
| `-DISPLAY RLIMIT` | Status and active tables |
| `-STOP RLIMIT` | Remove all limits |

`RLF` and `RLFTBL` subsystem parameters control automatic start. Limits are in service units.

## 10. Databases

| Command | Effect |
|---|---|
| `-DISPLAY DATABASE(db) SPACENAM(*)` | Status of table and index spaces |
| `... RESTRICT` or `ADVISORY` | Only objects in such a state |
| `... USE`, `LOCKS`, `CLAIMERS` | Who is using them |
| `-START DATABASE(db) SPACENAM(x) ACCESS(RW, RO, UT or FORCE)` | Make available |
| `-STOP DATABASE(db) SPACENAM(x)` | Make unavailable and close |

Use `LIMIT` on displays, because the default output is cut off. `ACCESS(FORCE)` clears restrictive states without fixing the data. Do not use it as a shortcut.

## 11. Threads

`-DISPLAY THREAD(*)` shows connection name, correlation ID, authorization ID, plan, ASID and token. An asterisk in the status column means the thread is executing in Db2. `TYPE` selects `ACTIVE`, `INACTIVE`, `INDOUBT`, `POSTPONED`, `PROC` or `SYSTEM`. `LOCATION(*)` and `DETAIL` add distributed information.

`-CANCEL THREAD(token)` schedules the thread to end.

- A thread outside Db2 ends at once from Db2's side. Without it being active in Db2, no dump is produced.
- Cancel the thread before cancelling the job or purging the transaction.
- A cancelled distributed thread can become indoubt (`DSNL450I`).
- `NOBACKOUT` leaves data inconsistent.
- `FORCE` is accepted only after a normal cancel, and can affect the whole subsystem.
- Backout of a large unit of work takes time. Cancelling again does not speed it up.

## 12. Procedures and functions

| Command | Effect |
|---|---|
| `-DISPLAY PROCEDURE(schema.name)` | Status, active and queued calls, WLM environment |
| `-STOP PROCEDURE(schema.name) ACTION(QUEUE)` | New calls wait |
| `-STOP PROCEDURE(schema.name) ACTION(REJECT)` | New calls fail |
| `-START PROCEDURE(schema.name)` | Resume |
| `-DISPLAY/STOP/START FUNCTION SPECIFIC(schema.name)` | The same for external user-defined functions |

To load a new version of an external program, refresh the WLM application environment with `VARY WLM,APPLENV=name,REFRESH`.

## 13. Traces

| Type | Answers | Usual destination |
|---|---|---|
| Statistics (`STAT`) | What the subsystem as a whole is doing, at intervals | SMF |
| Accounting (`ACCTG`) | What each thread or package used | SMF |
| Audit (`AUDIT`) | Who did what | SMF |
| Performance (`PERFM`) | Detailed events, for short investigations | GTF or SMF |
| Monitor (`MONITOR`) | Data for online monitors | An IFI buffer (`OPn`) |
| Global (`GLOBAL`) | Internal flow, mainly for IBM service | As IBM service directs |

Db2 records are SMF types 100 (statistics), 101 (accounting) and 102 (other trace data). `SMFSTAT` and `SMFACCT` control what starts with Db2. SMF must also be set to collect these types.

### Trace classes

A class is a set of instrumentation records (IFCIDs).

| Trace | Class | Content |
|---|---|---|
| Accounting | 1 | Total elapsed and CPU time for the thread |
| Accounting | 2 | Time spent in Db2 |
| Accounting | 3 | Waits in Db2 (I/O, locks, log and more) |
| Accounting | 7 and 8 | Classes 2 and 3 by package |
| Statistics | 1 | System, database and parameter data |
| Statistics | 3, 4, 5, 6 | Deadlocks and timeouts, exceptional conditions, data sharing, storage |

When `SMFSTAT` is `YES`, classes 1, 3, 4, 5 and 6 start. A `START TRACE(STAT)` command without `CLASS` starts class 1 only.

Reading accounting times: class 1 minus class 2 is time outside Db2 (application). Class 2 minus CPU and class 3 waits is unaccounted time, often a sign of CPU constraint or paging. Large class 3 values show where to look.

### Controlling traces

```
-DSN1 START TRACE(ACCTG) CLASS(1,2,3,7,8) DEST(SMF)
-DSN1 START TRACE(STAT) CLASS(1,3,4,5,6) DEST(SMF)
-DSN1 DISPLAY TRACE(*)
-DSN1 MODIFY TRACE(PERFM) CLASS(30) IFCID(63) TNO(5)
-DSN1 STOP TRACE(ACCTG) TNO(4)
```

- Limit performance traces by plan, authorization ID and IFCID, and stop them quickly. They are expensive.
- Stop by trace number. `-STOP TRACE(*)` can also stop traces that monitoring products and auditors depend on.
- Accounting data can be incomplete for threads already running when a trace starts.
- Format SMF data with a product such as IBM OMEGAMON for Db2 Performance Expert.

## 14. A routine health check

1. Restricted or advisory objects.
2. Stopped utilities.
3. Indoubt and postponed-abort threads.
4. Log offload status and waiting messages (`DISPLAY LOG`, console).
5. DDF status.

Member `M10R02` automates the first three.

## 15. Review questions

1. Which accounting classes give time in Db2 and waits in Db2?
2. Why cancel the Db2 thread before the job?
3. What does `-STOP DDF MODE(SUSPEND)` do?

Answers: 2 and 3 (7 and 8 by package); so Db2 ends the thread at a predictable point; suspends DDF server threads until `-START DDF`.

## References

Used for this article (page text read):

- [CANCEL THREAD (Db2 12)](https://www.ibm.com/docs/SSEPEK_12.0.0/comref/src/tpc/db2z_cmd_cancelthread.html)

Consulted as search excerpts only:

- [START TRACE](https://ibm.com/docs/en/SSEPEK_13.0.0/comref/src/tpc/db2z_cmd_starttrace.html)
- [Statistics trace (Db2 12)](https://www.ibm.com/support/knowledgecenter/en/SSEPEK_12.0.0/perf/src/tpc/db2z_statisticstrace.html)
- [Db2 commands](https://www.ibm.com/docs/SSEPEK_13.0.0/comref/src/tpc/db2z_commanddescriptions.html)
- [Starting and stopping resource limit tables](https://ibm.com/docs/SSEPEK_13.0.0/perf/src/tpc/db2z_startstopresourcelimittable.html)

Most command tables (IRLM, CICS, IMS, DDF, buffer pools, data sharing, utilities, databases, procedures, functions), the accounting class descriptions and the reading of accounting times are general knowledge. Check them against the IBM Command Reference for your level.
