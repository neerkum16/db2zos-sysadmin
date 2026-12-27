# Module 09: Db2 System Recovery

Labs: [labs/M09-system-recovery](../labs/M09-system-recovery/README.md)

## 1. Command format and starting Db2

A Db2 command starts with the command prefix (here `-DSN1`), followed by the verb, object and keywords. From DSN, type `-` followed by the verb.

```
-DSN1 START DB2
-DSN1 START DB2 PARM(DSNZPxxx)
-DSN1 START DB2 ACCESS(MAINT)
```

| Option | Effect |
|---|---|
| `PARM` | Subsystem parameter module to use |
| `ACCESS(*)` | General access. Default |
| `ACCESS(MAINT)` | Only installation SYSADM and SYSOPR |
| `LIGHT(YES)` or `LIGHT(NOINDOUBTS)` | Data sharing: restart a member mainly to release retained locks |

## 2. Stopping Db2

| Command | Effect |
|---|---|
| `-STOP DB2 MODE(QUIESCE)` | Running programs complete. No new ones start. Default |
| `-STOP DB2 MODE(FORCE)` | Running programs and utilities are ended. Probably leaves indoubt work |

Wait for `DSN3100I` (ready for START) before starting again.

## 3. Integrity after termination

| Ending | State | At restart |
|---|---|---|
| Normal (QUIESCE) | Connections ended, work committed or backed out | Little to do |
| Abnormal, or FORCE | URs may be in-flight, indoubt, in-commit or in-abort, and changed pages may not be on disk | Log is used to redo and undo |

## 4. Restart processing

| Phase | Work |
|---|---|
| 1 Log initialization | Find the current end of the log and check the log data sets |
| 2 Current status rebuild | From the last checkpoint, classify outstanding URs and find page sets needing recovery |
| 3 Forward log recovery | Redo changes, including for indoubt URs, and lock their data |
| 4 Backward log recovery | Back out in-flight and in-abort URs |

### In-doubt resolution

The coordinator normally resolves indoubt work when it reconnects. Until then the data stays locked. `-DISPLAY THREAD(*) TYPE(INDOUBT)` lists it. `-RECOVER INDOUBT ... ACTION(COMMIT|ABORT)` decides it manually. Use the coordinator's decision.

## 5. Deferred restart

Restart processing can be skipped for chosen objects, for example when a data set is unavailable. It is set on panel `DSNTIPS` (`RESTART` or `DEFER`, with object names or `ALL`).

| Work on a deferred object | Effect |
|---|---|
| Committed URs | Changes not yet on disk are not applied at restart. They are applied later |
| In-flight URs | Not backed out at restart. Backed out later |

The object is unavailable until it is started or recovered. To defer everything, use `DEFER` with `ALL` and start with `ACCESS(MAINT)`.

## 6. Delaying backout of long-running work

| Parameter | Controls |
|---|---|
| `LBACKOUT` | `AUTO` (default), `YES`, `LIGHT`, `LIGHTAUTO` or `NO` |
| `BACKODUR` | How far the backward scan reads before postponing |

A UR whose backout is postponed becomes **postponed-abort**. Its data is inconsistent and unavailable (restart-pending). In data sharing, retained locks block access.

- With `AUTO`, backout starts when Db2 accepts new work.
- With `YES`, it starts when you issue `-RECOVER POSTPONED`.

The gain is earlier availability of everything else. The cost is that the affected objects stay unavailable longer, and with `YES` someone has to issue the command.

## 7. Conditional restart

A conditional restart control record (CRCR) in the BSDS changes what the next restart does. Create it with `DSNJU003 CRESTART` while Db2 is stopped.

| Keyword | Meaning |
|---|---|
| `CREATE`, `CANCEL` | Make a record, or deactivate the active one |
| `ENDRBA`, `ENDLRSN` | Truncate the log at this point. `ENDRBA` ends in `000` |
| `STARTRBA` | Earliest log used in restart |
| `FORWARD=NO` | Skip forward recovery |
| `BACKOUT=NO` | Skip backout |
| `SYSPITR`, `SYSPITRT` | Truncation point for system point-in-time recovery, as a log point or UTC time |

A **cold start** sets `STARTRBA` equal to `ENDRBA`: no log records are processed.

### Implications and integrity

Any skipped change leaves objects inconsistent. The safe actions on them are recovery to an earlier consistent point, total replacement, or drop. A cold start is a last resort.

Before a conditional restart:

1. Back up the BSDS and logs.
2. Print the log map (DSNJU004) and a DSN1LOGP summary.
3. Record the URs and objects that will be affected.
4. Plan how each object will be made consistent, including the catalog and directory.

Restart asks the operator to confirm (`DSNJ245I` truncation, `DSNJ246I` cold start).

## 8. BACKUP SYSTEM

Takes volume-level copies through DFSMShsm without stopping updates.

| Form | Copies |
|---|---|
| `BACKUP SYSTEM FULL` | Database and log copy pools |
| `BACKUP SYSTEM DATA ONLY` | Database copy pool |

- The data sets must be SMS-managed and the copy pools defined first.
- Needs SYSCTRL or SYSADM.
- History is recorded in the BSDS. DSNJU004 reports it.
- Message `DSNU1614I` gives the data complete LRSN.
- COPY-pending states are not reset.

## 9. RESTORE SYSTEM and point-in-time recovery

`RESTORE SYSTEM` restores the database copy pool and applies the log to the truncation point. It never restores logs. `LOGONLY` applies log to volumes you restored yourself.

Outline for recovery to a prior point:

1. Stop Db2 (all members in data sharing).
2. `DSNJU003`: `CRESTART CREATE,SYSPITR=point`. The point must not be earlier than the backup's data complete LRSN.
3. Start Db2. It comes up restricted for recovery.
4. Run `RESTORE SYSTEM`.
5. Check the utility output, recover or rebuild anything left in a restricted state, then stop and start Db2.

The whole subsystem goes back. Reconcile other systems, and take new backups.

## 10. Review questions

1. Which restart phase backs out in-flight work?
2. What makes a restart a cold start?
3. Does RESTORE SYSTEM restore the logs?

Answers: backward log recovery; equal STARTRBA and ENDRBA; no.

## References

Used for this article:

- [Normal restart and recovery for multiple systems (Db2 12)](https://www.ibm.com/docs/SSEPEK_12.0.0/admin/src/tpc/db2z_normalrestartmultiplesystems.html)
- [DSNJU003 change log inventory](https://www.ibm.com/docs/SSEPEK_13.0.0/ugref/src/tpc/db2z_utl_dsnju003.html)
- [BACKUP SYSTEM](https://ibm.com/docs/SSEPEK_13.0.0/ugref/src/tpc/db2z_utl_backupsystem.html)

Also consulted as search excerpts: START DB2 (Db2 12), STOP DB2, LBACKOUT, deferring restart processing, conditional restart (Db2 12), RESTORE SYSTEM (Db2 12), backups of log copy pools, point-in-time recovery with system-level backups (Db2 12).

The integrity table, log initialization, effects of deferred restart, command format and the RESTORE SYSTEM follow-up steps include general knowledge. Rehearse any system recovery on a test subsystem and check it against the IBM procedure for your level.
