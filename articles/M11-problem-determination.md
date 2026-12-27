# Module 11: Problem Determination

Labs: [labs/M11-problem-determination](../labs/M11-problem-determination/README.md)

## 1. Code structure and subcomponents

Db2 modules belong to subcomponents. The letter after `DSN` in a message or module name usually identifies it.

| Prefix | Subcomponent |
|---|---|
| `DSNB` | Buffer manager |
| `DSNI` | Data manager |
| `DSNJ` | Recovery log manager |
| `DSNL` | Distributed Data Facility |
| `DSNP` | Data space manager |
| `DSNR` | Recovery manager |
| `DSNT` | Messages from several services, including SQL and resources |
| `DSNU` | Utilities |
| `DSNV` | Agent services |
| `DSNW` | Instrumentation |
| `DSNX` | Relational data system |
| `DSN3` | Subsystem support |
| `DXR` | IRLM |

Reason codes have the form `00xxnnnn`, where `xx` identifies the component, for example `00C9` (data) and `00F3` (attachment).

### Control blocks

Control blocks describe the subsystem, its address spaces and each thread (for example, the agent control element). You rarely read them by hand. The dump formatter presents them.

## 2. Page sets and page structure

A page set is one table space or index space, held in one or more VSAM linear data sets named `catpfx.DSNDBC.db.space.y0001.Annn`, where `y` is `I` or `J`.

| Page | Content |
|---|---|
| Header page | First page: identifiers and attributes of the page set |
| Space map pages | Which pages have free space |
| Data pages | Rows |
| Dictionary pages | Compression dictionary, if compressed |
| System pages | Version information |

### Data page

| Part | Content |
|---|---|
| Page header | Flags, page log point, page number, free space and hole information |
| Rows | Each has a 6-byte row header |
| Free space | Contiguous space, plus holes |
| ID map | 2-byte entries that point to rows in the page |
| Page trailer | Consistency check |

The row header holds flags, the length, the OBID of the table and the ID map entry number.

### RIDs, pointers and holes

A RID is a page number plus an ID map entry number. Indexes store RIDs. A row can move within its page without changing its RID, because only the ID map entry changes. If an updated row no longer fits in its page, it moves to another page and a pointer record stays behind. A deleted or moved row leaves a hole that Db2 can reuse. REORG removes pointer records and holes.

### Row format

In reordered row format, fixed-length columns come first, then offsets to the varying-length columns, then their values. In basic row format, each varying column is preceded by its length, in column order. New data uses reordered row format.

## 3. Index structure

An index is a tree: a root page, non-leaf pages and leaf pages, plus space map pages. Leaf pages hold key values with their RIDs, in key order. A non-unique key can have a list of RIDs. When a leaf page fills, it splits. Many splits lower performance, and REORG INDEX restores the order.

Data access is by table space scan, or by index: root to leaf, then the RID to the page, ID map and row.

## 4. Versions, system pages and OBDRECs

Some ALTER statements create a new version of a table or index. Old rows stay in their old format. Db2 keeps a description of each version (the OBDREC) in system pages, so that it can read every row and image copy.

- `OLDEST_VERSION` and `CURRENT_VERSION` in the catalog show the range.
- Example: create a table (version 0), add a column (version 1). Rows written before keep version 0 until changed or reorganized.
- REORG converts rows to the current version. MODIFY RECOVERY can then advance the oldest version.
- After moving data with `DSN1COPY`, use `OBIDXLAT` for the identifiers and `REPAIR VERSIONS` for the catalog.

## 5. Identifying and handling problems

1. Record the symptom: message ID, reason code, abend code, time, job, object.
2. Look up the message and reason code.
3. Check the scope: one thread, one object, one member or the subsystem.
4. Collect before you change: job logs, MSTR and DBM1 logs, dump, DISPLAY output, SYS1.LOGREC.
5. Search IBM support with the symptom string.
6. Act, verify, record.

### Dump analysis

Db2 dumps are read with IPCS. `VERBEXIT DSNWDMP` formats them. Start with the dump title, the abend and reason codes, and the failing module and thread.

### Diagnostic tools

| Tool | Use |
|---|---|
| Traces | Performance or global trace of a failing path |
| `DSN1PRNT` | Print and format pages |
| `DSN1COPY` | Copy page sets, check pages (`CHECK`) |
| `DSN1CHKR` | Verify links in catalog and directory table spaces |
| `DSN1LOGP` | Print log records |
| `DSNJU004` | Print the BSDS |
| `CHECK DATA, INDEX, LOB` | Consistency between data, indexes, constraints and LOBs |
| `REPAIR` | Locate, verify, dump and, with great care, change data |

## 6. Problem areas

### Active log out of space

`DSNJ110E` warns that the last active log data set is filling. `DSNJ111E` means the logs are full and Db2 halts update processing until an offload completes.

1. Satisfy any pending offload request, such as a tape mount.
2. `-ARCHIVE LOG CANCEL OFFLOAD` restarts a stuck offload.
3. If it cannot be fixed quickly, add active logs. When Db2 must be stopped for this, the IBM procedure uses the z/OS `CANCEL` command, then `DEFINE`, `DSNJLOGF` and `DSNJU003`, then restart.

Current levels can also add an active log online with `-SET LOG NEWLOG`.

### Active log I/O errors

On a write error, Db2 marks the data set truncated and moves to the next one. With dual logging, the other copy serves reads. Replace the bad data set.

### Archive log I/O errors

If offload fails, correct the allocation or device problem so it can rerun. If an archive copy cannot be read during recovery, use the second copy, or recover to a different point.

### BSDS errors

| Situation | Action |
|---|---|
| `DSNJ126I`, forced single BSDS mode, with `DSNJ107I` or `DSNJ108I` | Rename or delete the bad copy, define it again (statements in `DSNTIJIN`), then `-RECOVER BSDS` |
| `DSNJ120I`, unequal timestamps, and Db2 cannot resynchronize | Compare both with `DSNJU004`, rename the old one, define a new one, `REPRO` the good copy |
| Single BSDS lost | Db2 stops until it is recovered from a backup copy |

Repair a failed copy before the next restart. A restored volume can also leave old active log or database data: see the IBM procedure before restarting.

### Data errors

A page problem can put a range in the logical page list (`DSNB250E`), or in `GRECP` in data sharing. Db2 tries automatic recovery. If it does not succeed, use `-START DATABASE(db) SPACENAM(x) ACCESS(RW)` or `RECOVER`. For damaged index, `REBUILD INDEX`.

### Down-level data sets

A data set restored outside Db2 (volume restore, DFSMS) is older than Db2 expects. Db2 detects this and reports it. The `DLDFREQ` parameter affects how current the level information is. Bring the object forward with `RECOVER`. Accept the old level with `REPAIR LEVELID` only when you are certain the data is consistent.

## 7. Review questions

1. What is in a RID?
2. What must you do before running DSN1PRNT on a live table space?
3. Which command copies a good BSDS into a newly defined one?

Answers: page number and ID map entry; stop it; `-RECOVER BSDS`.

## References

Used for this article (page text read):

- [Recovering from being out of space in active logs (Db2 12)](https://www.ibm.com/support/knowledgecenter/SSEPEK_12.0.0/trbshoot/src/tpc/db2z_recoveractivelogoutofspace.html)
- [Recovering from unequal timestamps on BSDSs (Db2 12)](https://www.ibm.com/support/knowledgecenter/SSEPEK_12.0.0/trbshoot/src/tpc/db2z_recoverbsdsunequaltimestamps.html)
- [Recovering from an I/O error on the BSDS (Db2 12)](https://www.ibm.com/support/knowledgecenter/SSEPEK_12.0.0/trbshoot/src/tpc/db2z_recoverbsdsioerrors.html)

Consulted as search excerpts only:

- [DSN1PRNT](https://www.ibm.com/docs/en/SSEPEK_12.0.0/ugref/src/tpc/db2z_utl_dsn1prnt.html)
- [Recovering from a write I/O error on an active log data set](https://www.ibm.com/support/knowledgecenter/SSEPEK_12.0.0/trbshoot/src/tpc/db2z_recoveractivelogwriteerror.html)
- [DSNB250E](https://ibm.com/docs/en/SSEPEK_13.0.0/msgs/src/tpc/dsnb250e.html)
- [Database monitoring options](https://www.ibm.com/docs/SSEPEK_12.0.0/dshare/src/tpc/db2z_databasemonitoropts.html)

Subcomponent prefixes, control blocks, page, row and index structure, versions, dump analysis, archive log errors and down-level data sets are general knowledge. Check them against Db2 13 Diagnosis and Troubleshooting documentation.
