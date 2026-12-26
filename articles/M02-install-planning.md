# Module 02: Db2 Installation and Migration Planning

Labs: [labs/M02-install-planning](../labs/M02-install-planning/README.md)

## 1. What planning covers

Before installing or migrating, plan disk (DASD) storage, virtual storage, real storage and, where used, data sharing resources. Coordinate with other subsystems, particularly if DDF will be used.

The installation CLIST calculates many sizes from estimates you enter on its panels (for example DSNTIPD). During migration, Db2 keeps the existing catalog, directory, BSDS and active logs, so the related fields cannot be changed then.

## 2. DASD for the Db2 system

| Item | Sizing driver |
|---|---|
| Db2 target and distribution libraries | Fixed by the product |
| Catalog and directory | Number of objects, plans and packages; grows with the site |
| Work file database | Concurrent sorts and temporary tables |
| Active logs | Update volume and the time needed to offload; dual copies double it |
| Archive logs | Log volume multiplied by retention |
| BSDS | Small, two copies on separate volumes |
| Image copies | Object sizes, copy frequency and retention |

Practical rules:

- Put the two log copies and two BSDS copies on separate devices and failure domains.
- Estimate log volume from measured or expected changed data per peak hour, then multiply by the hours of log you want to keep active.
- Allow headroom for migration: catalog table spaces and indexes can grow, and REORG needs shadow space.

## 3. DASD for user data

Records are stored in pages of 4, 8, 16 or 32 KB, with overhead for each row and each page.

Working method for a table (planning approximation):

1. Record length = average row length + 8 (row header and page map entry).
2. Usable bytes = (page size - 22) x (100 - PCTFREE) / 100.
3. Rows per page = usable bytes / record length, rounded down. Maximum 255.
4. Data pages = rows / rows per page, rounded up.
5. If FREEPAGE is n > 0, multiply by (n + 1) / n.
6. On 3390 devices, one cylinder holds 180 pages of 4 KB, 90 of 8 KB, 45 of 16 KB or 22 of 32 KB (approximately).

The default PCTFREE for table spaces is 5. At least one row is placed on each page regardless of the value. Too little free space leads to overflow records (watch NEARINDREF and FARINDREF).

Compression reduces the record length. Space map pages and header pages add a small overhead. LOB and XML data need separate estimates.

## 4. DASD for user indexes

Rough leaf page estimate:

1. Entry length = key length + 7 (RID and overhead).
2. Entries per page = (page size - 58) x (100 - PCTFREE) / 100 / entry length, rounded down.
3. Leaf pages = entries / entries per page, rounded up.
4. Add about 1 to 2 percent for non-leaf pages with short keys; more for long keys.

This ignores duplicate keys, variable-length keys and index compression. Confirm against a test load and real-time statistics.

## 5. Virtual storage

| Area | Notes |
|---|---|
| DBM1 | Largest address space; mostly above the 2 GB bar |
| MSTR, DIST | Use region size 0 KB |
| IRLM | Lock control blocks are held in its private space |
| Common storage | Mostly ECSA and 64-bit common |
| Allied spaces | Attachment code storage, mostly below the line |

Plan `MEMLIMIT`, ECSA size and, for DDF and stored procedures, the number of concurrent threads.

## 6. Buffer, sort, RID and EDM pool storage

| Pool | Estimate |
|---|---|
| Buffer pools | Sum of (number of buffers x page size) |
| Sort pool | SRTPOOL x concurrent sorts |
| RID pool | MAXRBLK |
| EDM | EDMDBDC + EDMSTMTC + EDM_SKELETON_POOL |

Buffer pool control blocks add a small overhead on top of the page storage.

## 7. DSCBs and working storage

Each data set on a volume needs at least one data set control block (DSCB) in the VTOC. A Db2 system with many table spaces, partitions and image copies creates many data sets, so size VTOCs, VVDS and catalog space accordingly. `DSMAX` limits concurrently open data sets and affects storage use.

Working storage covers thread storage and system storage in DBM1. It grows with the number of active threads (`CTHREAD`, `MAXDBAT`).

## 8. Real storage

Real storage needed is roughly the sum of buffer pools, other pools, thread and system working storage, code and control blocks. Db2 performance depends on avoiding paging, so compare the estimate with the LPAR's real storage after subtracting everything else running there. Include dump capture: a large DBM1 dump needs adequate MAXSPACE.

## 9. Planning for data sharing

Members share data through coupling facility structures:

| Structure | Type | Purpose |
|---|---|---|
| Lock (LOCK1) | Lock | Protects shared resources |
| SCA | List | Database exception status and recovery information |
| Group buffer pools | Cache | Caching and cross-invalidation of shared pages |

- One group buffer pool exists for each shared buffer pool name. Every group needs GBP0.
- A group buffer pool holds directory entries and data pages; the ratio affects behaviour.
- `GBPCACHE` on the object controls what is cached: changed pages, all pages, system pages, or none.
- Use at least two coupling facilities. A single one is a single point of failure. Consider duplexing.
- Initial structure sizes come from the CFRM policy (`INITSIZE`, `SIZE`).

Inputs for sizing: peak lock rate, number of members, numbers of table spaces, databases and tables, buffer counts and page sizes.

IBM's CFSizer page announces that the web application is to be withdrawn in 4Q26, while the SIZER utility remains available. Check which is current before relying on it.

## 10. Planning checklist

- Workload estimates: rows, growth, transaction rate, concurrency
- DASD for system, logs, copies, user data, indexes
- Real and virtual storage, ECSA, MEMLIMIT
- WLM environments and priorities
- Security, DDF network names and ports
- Data sharing structures and policies
- Naming standards and SMS classes
- Backup and fallback plan

## 11. Review questions

1. Why can log data set fields not be changed during migration?
2. How many 4 KB buffers give a 2 GB pool?
3. Which two structures are required for a data sharing group to function?

Answers: Db2 adopts the existing data sets; 524,288; lock structure and SCA.

## References

Used for this article:

- [Preparing your system to install or migrate to Db2 13](https://www.ibm.com/docs/en/SSEPEK_13.0.0/inst/src/tpc/db2z_preparingyoursystem.html)
- [DSNTIPD: Sizes panel 1 (Db2 13)](https://www.ibm.com/docs/en/SSEPEK_13.0.0/inst/src/tpc/db2z_dsntipd.html)
- [Virtual storage requirements for Db2 address spaces (Db2 13)](https://www.ibm.com/docs/en/SSEPEK_13.0.0/inst/src/tpc/db2z_virtualstgreqsaddrspcs.html)
- [Common service area storage requirements (Db2 13)](https://ibm.com/docs/SSEPEK_13.0.0/inst/src/tpc/db2z_csastgreqs.html)
- [Db2 subsystem storage requirements (Db2 12)](https://www.ibm.com/docs/SSEPEK_12.0.0/inst/src/tpc/db2z_db2subsystemstgreqs.html)
- [Row design for effective space use (Db2 12)](https://www.ibm.com/docs/SSEPEK_12.0.0/intro/src/tpc/db2z_rowdesign.html)
- [Reserving free space in table spaces (Db2 12)](https://www.ibm.com/docs/en/SSEPEK_12.0.0/perf/src/tpc/db2z_reservefreespacetable.html)
- [Coupling facility structures (Db2 12)](https://www.ibm.com/docs/en/SSEPEK_12.0.0/inst/src/tpc/db2z_cfstructures.html)
- [Group buffer pool sizes (Db2 12)](https://www.ibm.com/docs/SSEPEK_12.0.0/inst/src/tpc/db2z_groupbufferpoolsizesds.html)
- [Planning for coupling facility availability (Db2 12)](https://www.ibm.com/docs/SSEPEK_12.0.0/inst/src/tpc/db2z_plancfavailability.html)
- [Coupling facility structure size parameters, CFSizer](https://www.ibm.com/support/pages/db2)

The estimation formulas in sections 3 and 4, and the material on DSCBs and real storage, are general Db2 knowledge and planning approximations, not taken from the pages above. Verify them before teaching.
