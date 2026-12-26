# Module 01: Db2 System Architecture

Labs: [labs/M01-system-architecture](../labs/M01-system-architecture/README.md)

## 1. Overview

A Db2 subsystem is a z/OS formal subsystem identified by a subsystem ID (SSID) of up to four characters. It runs as a set of cooperating address spaces. Applications connect from their own address spaces through an attachment facility. Several subsystems can share one z/OS image, and several members can share one set of data in a data sharing group on a Parallel Sysplex.

```
 TSO  Batch  CICS  IMS  RRSAF          Remote clients (DRDA)
   \    |     |    |    /                        |
    Attachment facilities                     ssnmDIST
              \                                 /
   ssnmMSTR ---- ssnmDBM1 ---- IRLM ---- WLM procedure address spaces
      |              |
   BSDS, logs    Buffer pools, catalog, directory, user data
```

## 2. Address spaces

| Address space | Role |
|---|---|
| `ssnmMSTR` (system services) | Starts and stops Db2, controls local connections, system-wide functions including logging |
| `ssnmDBM1` (database services) | Database access and SQL I/O. Largest address space. Uses storage above the 2 GB bar |
| `ssnmDIST` (DDF) | Network communication and requests from remote users. Optional |
| `irlmproc` (IRLM) | Locking. Lock structures are held in its private storage |
| WLM stored procedure spaces | Run stored procedures and user-defined functions. Each is tied to a WLM application environment |
| `ssnmADMT` | Administrative task scheduler |
| Allied address spaces | Any user address space attached to Db2 |

Points for the administrator:

- Specify `REGION=0K` for MSTR and DIST startup procedures, as IBM advises; sites normally do the same for DBM1.
- Plan WLM environments so that workloads with different needs (language, security, NUMTCB) are separated.
- IRLM is started with its own procedure and can be controlled with z/OS `MODIFY` commands.

## 3. Working storage areas

Db2 is a 64-bit product. Most large storage objects are above the bar in DBM1. Storage in use by Db2 falls into these groups:

- Buffer pools
- EDM pools
- Sort pool and RID pool
- Thread and system working storage
- Common storage (ECSA and 64-bit common)

Real storage matters as much as virtual storage. Paging of buffer pools or thread storage degrades the whole subsystem. The z/OS `MEMLIMIT` and the Db2 `REALSTORAGE_MAX` and `REALSTORAGE_MANAGEMENT` parameters are relevant here.

## 4. Buffer pools

Buffer pools cache table and index pages.

| Page size | Pool names |
|---|---|
| 4 KB | BP0 to BP49 |
| 8 KB | BP8K0 to BP8K9 |
| 16 KB | BP16K0 to BP16K9 |
| 32 KB | BP32K, BP32K1 to BP32K9 |

Key attributes, changed with `-ALTER BUFFERPOOL`:

| Attribute | Meaning | Default |
|---|---|---|
| `VPSIZE` | Number of buffers | Set at installation |
| `VPSEQT` | Share of the pool usable by sequential pages | 80% |
| `DWQT` | Deferred write threshold for the pool | 30% |
| `VDWQT` | Deferred write threshold for one data set | 5% |
| `PGSTEAL` | Page replacement: LRU, FIFO, NONE | LRU |
| `PGFIX` | Fix buffers in real storage | NO |

Fixed thresholds, which cannot be changed: immediate write (97.5%), data management (95%), sequential prefetch (90%). Reaching the data management threshold is a serious condition.

Common practice: keep BP0 for the catalog and directory, and separate user table spaces, indexes and work files into their own pools.

64-bit addressing lets pools be far larger than the old 2 GB limit. The practical limit is available real storage.

## 5. EDM pool

The environmental descriptor manager (EDM) caches the control structures Db2 needs to run work.

| Area | Parameter | Holds |
|---|---|---|
| DBD cache | `EDMDBDC` | Database descriptors |
| Statement cache | `EDMSTMTC` | Prepared dynamic SQL |
| Skeleton pool | `EDM_SKELETON_POOL` | Skeleton package and cursor tables |

Executable copies of package and cursor tables are held in thread storage. A low hit ratio causes reloads from the directory or repeated full prepares.

## 6. Sort pool

Sorting for `ORDER BY`, `GROUP BY`, joins and similar operations is done in storage allocated per sort, limited by the `SRTPOOL` parameter. A sort that does not fit uses work files in the work file database (DSNDB07 on a non-data-sharing subsystem). Raising `SRTPOOL` uses more real storage for each concurrent sort.

## 7. RID pool

The record identifier pool is used to sort and process RID lists for list prefetch, multiple index access and hybrid join. `MAXRBLK` sets its size. When a RID list cannot be held, Db2 can overflow to work files (limited by `MAXTEMPS_RID`) or fall back to a table space scan.

## 8. Attachment facilities

| Facility | Used by | Notes |
|---|---|---|
| TSO (DSN) | Foreground, batch through IKJEFT01 | SPUFI, DB2I |
| CAF | Programs needing explicit connect and disconnect | Module DSNALI |
| RRSAF | Programs using RRS coordination, sign-on switching | Module DSNRLI |
| CICS | CICS transactions | Controlled by DB2CONN definitions |
| IMS | IMS regions | Defined in the IMS subsystem member (SSM) |
| DDF | Remote DRDA clients | TCP/IP or SNA |

`DSNULI` is the universal language interface that works with several of these. Module 05 covers configuration.

## 9. System data sets and databases

| Item | Purpose |
|---|---|
| Catalog (database `DSNDB06`) | Tables describing every object, authorization and package |
| Directory (database `DSNDB01`) | Internal control data such as SPT01, DBD01, SYSLGRNX, SYSUTILX |
| Work file database | Sorts and declared or created temporary tables |
| `DSNDB04` | Default database |
| Active logs | VSAM data sets receiving log records, usually dual |
| Archive logs | Offloaded copies of the active logs |
| BSDS | Bootstrap data set: inventory of logs, checkpoints, conditional restart records. Dual copies |
| Subsystem parameter module | Load module (default `DSNZPARM`) holding installation settings |

The catalog can be queried with SQL. The directory is mainly for Db2's own use.

## 10. Db2 objects

| Object | Description | Characteristics |
|---|---|---|
| Storage group | List of volumes or SMS classes | Db2 manages data sets through it |
| Database | Logical grouping of spaces | Unit for start, stop and authorization |
| Table space | Physical store for tables | Universal: partition-by-growth or partition-by-range |
| Table | Rows and columns | Has a schema and owner |
| Index space / index | Access paths, uniqueness, clustering | One index per index space |
| View | Stored query | Used for access control |
| Alias, synonym | Alternative names | Synonyms are deprecated |
| Package / plan | Bound access paths | Package holds SQL; plan lists packages |

Segmented (non-universal) and partitioned (non-universal) table spaces are deprecated.

## 11. SQL overview

| Category | Statements |
|---|---|
| DDL | CREATE, ALTER, DROP |
| DML | SELECT, INSERT, UPDATE, DELETE, MERGE |
| DCL | GRANT, REVOKE |
| Transaction control | COMMIT, ROLLBACK, SAVEPOINT |

SQL is static (bound in a package before execution) or dynamic (prepared at run time and cached).

## 12. DB2I

DB2 Interactive is an ISPF panel application. The primary option menu includes:

| Option | Function |
|---|---|
| 1 | SPUFI |
| 2 | DCLGEN |
| 3 | Program preparation |
| 4 | Precompile |
| 5 | BIND, REBIND, FREE |
| 6 | RUN |
| 7 | DB2 commands |
| 8 | Utilities |
| D | DB2I defaults |

Option 7 opens the command panel, where commands are typed with the hyphen prefix.

## 13. Basic operations and commands

Commands can be entered from a z/OS console (using the command prefix), a DSN session, DB2I, a CICS or IMS terminal, or a program using the instrumentation facility interface.

| Command | Shows or does |
|---|---|
| `-START DB2` | Starts Db2 (z/OS console only) |
| `-STOP DB2 MODE(QUIESCE)` | Lets current work finish, then stops |
| `-DISPLAY THREAD(*)` | Active connections and threads |
| `-DISPLAY DATABASE(name) SPACENAM(*) LIMIT(*)` | Status of spaces |
| `-DISPLAY BUFFERPOOL(ACTIVE)` | Buffer pool settings and use |
| `-DISPLAY LOG` | Active log and checkpoint status |
| `-DISPLAY UTILITY(*)` | Utility status |
| `-DISPLAY DDF` | DDF status and connection details |
| `-DISPLAY GROUP` | Release, function level, members |

## 14. Review questions

1. Which address space holds the buffer pools?
2. What happens when a sort does not fit in its sort pool allocation?
3. Which data set records the log inventory?
4. Name two attachment facilities a batch program can use.
5. Why is reaching the data management threshold a problem?

Answers: DBM1; work files are used; BSDS; any two of TSO, CAF, RRSAF; Db2 changes to per-row page access, which raises CPU sharply.

## References

Used for this article:

- [Virtual storage requirements for Db2 address spaces (Db2 13)](https://www.ibm.com/docs/en/SSEPEK_13.0.0/inst/src/tpc/db2z_virtualstgreqsaddrspcs.html)
- [Db2 catalog tables (Db2 13)](https://www.ibm.com/docs/en/SSEPEK_13.0.0/cattab/src/tpc/db2z_catalogtablesintro.html)
- [Db2 directory tables (Db2 13)](https://www.ibm.com/docs/en/SSEPEK_13.0.0/sqlref/src/tpc/db2z_directorytablesintro.html)
- [Db2 commands (Db2 13)](https://www.ibm.com/docs/en/SSEPEK_13.0.0/comref/src/tpc/db2z_commanddescriptions.html)
- [Commands for controlling Db2 and related facilities](https://ibm.com/docs/en/SSEPEK_13.0.0/intro/src/tpc/db2z_controlwithcommands.html)

Further reading (not checked line by line):

- [IBM Db2 13 for z/OS and More, SG24-8527](https://redbooks.ibm.com/redbooks/pdfs/sg248527.pdf)
- [IBM Db2 13 for z/OS Performance Topics, SG24-8536](https://www.redbooks.ibm.com/redbooks/pdfs/sg248536.pdf)

Sections on pool thresholds, storage parameters, objects and DB2I draw on general Db2 knowledge. Verify defaults against the documentation for your function level.
