# Module 08: Db2 Data Recovery

Labs: [labs/M08-data-recovery](../labs/M08-data-recovery/README.md)

## 1. Backup and recovery components

| Component | Role |
|---|---|
| Image copy | Backup of a table space or index, full or incremental |
| Recovery log | Changes applied after a copy, or backed out |
| `SYSIBM.SYSCOPY` | Records of copies, quiesce points, recoveries and other events |
| `SYSIBM.SYSLGRNX` | Log ranges in which objects were updated, which limits the log scan |
| BSDS | Where the log data sets are |

A recovery restores a copy and applies log records. Copies you cannot find, or logs you have discarded, make it impossible.

## 2. Running online utilities

Online utilities run under program `DSNUTILB` against an active Db2. Ways to invoke them:

- DB2I Utilities panel, or the `DSNU` CLIST, which generate JCL
- The `DSNUPROC` procedure
- Your own JCL with `EXEC PGM=DSNUTILB,PARM='ssid,uid,utproc'`
- Stored procedures `DSNUTILU` and `DSNUTILV`

### Control statements

`SYSIN` holds the statements. `LISTDEF` names a set of objects and `TEMPLATE` builds data set names and allocations, so that you do not code a DD for each output.

```
TEMPLATE C DSN(HLQ.&DB..&TS..D&DATE..T&TIME.) UNIT SYSDA
LISTDEF  L INCLUDE TABLESPACES DATABASE PAYDB
COPY LIST L COPYDDN(C) SHRLEVEL REFERENCE
```

Include the date and time in copy data set names so that a later copy does not collide with a cataloged one.

### Controlling utilities

| Action | Command or option |
|---|---|
| Show status | `-DISPLAY UTILITY(uid)` or `(*)`. No authorization needed |
| Stop and discard | `-TERM UTILITY(uid)` |
| Restart | Resubmit with the same utility ID and `RESTART` |

`-TERM UTILITY` gives up the restart point and can leave objects in a restricted state. Decide between restart and terminate before using it. The DB2I panel `DB2 COMMANDS` can issue these commands.

## 3. COPY

| Option | Effect |
|---|---|
| `FULL YES` | All pages |
| `FULL NO` | System pages and data pages changed since the last copy |
| `SHRLEVEL REFERENCE` | Readers only. The copy is a point of consistency. Default |
| `SHRLEVEL CHANGE` | Updates allowed. The copy alone is not consistent |
| `COPYDDN`, `RECOVERYDDN` | Local and recovery-site copies |

- Incremental copies apply to table spaces, not index spaces. `TRACKMOD YES` lets Db2 find changed pages faster.
- An index can be copied only if defined `COPY YES`.
- A full copy of a table space resets COPY-pending.

## 4. COPYTOCOPY and MERGECOPY

- **COPYTOCOPY** makes additional local or recovery-site copies from an existing copy, without touching the table space. Options such as `FROMLASTFULLCOPY` choose the input.
- **MERGECOPY** merges incremental copies. `NEWCOPY YES` merges them with the full copy into a new full copy. `NEWCOPY NO` merges them into one incremental copy.

## 5. QUIESCE

QUIESCE records a point at which the listed objects are consistent with each other, in `SYSCOPY` with `ICTYPE='Q'`. Quiesce all related table spaces together (`TABLESPACESET`). Updates wait while it runs.

## 6. RECOVER

| Form | Result |
|---|---|
| `RECOVER TABLESPACE db.ts` | To current |
| `TOLOGPOINT X'...'` or `TORBA X'...'` | To a log point. Uncommitted work is backed out |
| `TOCOPY`, `TOLASTCOPY`, `TOLASTFULLCOPY` | To a copy |
| `BACKOUT YES` with a log point | Backs out committed work instead of restoring. Has restrictions |
| `LOGONLY` | Applies log to a data set you restored by other means |

Recovery to current needs no decision about data loss. Point-in-time recovery discards later changes.

Choose a `SHRLEVEL REFERENCE` copy if you use `TOCOPY`. For a `SHRLEVEL CHANGE` copy, use its `PIT_RBA` with `TOLOGPOINT`.

## 7. Implications of point-in-time recovery

| Area | Effect | Action |
|---|---|---|
| Indexes | REBUILD-pending, unless recovered to a log point in the same statement | REBUILD INDEX, or include them |
| Referential sets | CHECK-pending if not all members go to the same point | Recover the set together, then CHECK DATA |
| LOB and XML spaces | Must match the base table space | Recover together |
| Later definition changes | Can block the recovery | Check before altering, copy after |
| Application data | Related systems and files are now out of step | Reconcile with the business owner |

Take a new full copy after the recovery.

## 8. REBUILD INDEX, REPORT and MODIFY

- **REBUILD INDEX** builds indexes from the data. `REBUILD INDEX (ALL) TABLESPACE db.ts`.
- **REPORT RECOVERY** lists copies, log ranges and log data sets for an object. **REPORT TABLESPACESET** lists related table spaces.
- **MODIFY RECOVERY** removes old `SYSCOPY` and `SYSLGRNX` records, by age, date or `RETAIN LAST(n)`. It does not replace a data set retention policy. Removing too much removes your recovery points.

## 9. Other utilities

| Online | Use |
|---|---|
| CHECK DATA, CHECK INDEX, CHECK LOB | Verify consistency |
| LOAD, UNLOAD, REORG | Move and reorganize data |
| RUNSTATS | Collect statistics |
| REPAIR | Change or reset data and states. Use with great care |

| Stand-alone or service aid | Use |
|---|---|
| DSN1COPY | Copy data sets or pages, with optional ID translation |
| DSN1PRNT | Print table space or image copy pages |
| DSN1CHKR | Check directory and catalog table space integrity |
| DSN1COMP | Estimate compression savings |
| DSN1LOGP | Read the log |

Stand-alone utilities run without Db2 and bypass its controls.

## 10. Catalog and directory recovery

- Recover the BSDS first if the log inventory changed, then the catalog and directory, then user data.
- Follow the object order in the IBM procedure for your level. It starts with `DSNDB01.SYSUTILX`, then `DBD01` and `SYSLGRNX`, `DSNDB06.SYSTSCPY` and `DSNDB01.SYSDBDXA`.
- `SYSUTILX`, its indexes and `DBD01` need a job step with no other utility statements.
- Requires installation SYSADM or installation SYSOPR.

The full order is not reproduced here. Keep a tested job for it, built from the IBM procedure.

### Point-in-time recovery of the catalog and directory

Full recovery is strongly preferred. If you must go back, treat the catalog, directory and all user objects as one unit and recover them to the same point. IBM recommends stopping Db2 cleanly and restarting with `ACCESS(MAINT)` first. Afterwards check indexes and data.

## 11. Review questions

1. Is a `SHRLEVEL CHANGE` copy a point of consistency?
2. What happens to indexes after `TOCOPY`?
3. What does `MERGECOPY NEWCOPY YES` produce?

Answers: no; REBUILD-pending; a new full image copy.

## References

Used for this article:

- [COPY utility (Db2 12)](https://www.ibm.com/docs/en/SSEPEK_12.0.0/ugref/src/tpc/db2z_utl_copy.html)
- [Point-in-time recovery (Db2 12)](https://www.ibm.com/support/knowledgecenter/SSEPEK_12.0.0/ugref/src/tpc/db2z_pointintimerecovery.html)
- [Recovering catalog and directory objects (Db2 12)](https://www.ibm.com/docs/en/SSEPEK_12.0.0/ugref/src/tpc/db2z_recovercatalogdirectoryobjects.html)

Also consulted as search excerpts: point-in-time recovery of catalog and directory (Db2 13), SYSCOPY table (Db2 13), MERGECOPY, MODIFY RECOVERY, COPYTOCOPY samples, invoking online utilities, DISPLAY UTILITY.

COPY SHRLEVEL and incremental details, TERM UTILITY effects, the stand-alone utility table and control statement examples include general knowledge. Check syntax against the Utility Guide for your level.
