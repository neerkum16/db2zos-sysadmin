# Module 12: Performance Overview

Labs: [labs/M12-performance](../labs/M12-performance/README.md)

## 1. Defining performance

Performance is how well the system meets the needs of its users for a given workload and cost: response time, throughput and resource use (CPU, I/O, storage).

### Objectives and SLAs

An objective is measurable: what work, how much, how fast, how often it must be met, and how it is measured. Example: 95% of balance inquiries complete in under 0.3 seconds at 200 per second, measured from accounting data.

A service level agreement records such objectives between the service provider and the users, with the period and the action when they are missed. Without an objective, tuning has no end point.

## 2. Workload categories

| Category | Typical concern |
|---|---|
| Online transactions | Response time, concurrency |
| Batch | Elapsed time against the window, commit frequency |
| Utilities | Availability impact, window |
| Dynamic query and reporting | Resource use, access paths, limits (RLF) |
| Distributed (DDF) | Thread use, WLM classification, network time |

WLM goals in z/OS decide which work gets resources first.

## 3. Performance factors

Look at them in this order: has anything changed (code, data volume, statistics, maintenance, configuration), then z/OS (CPU, paging, I/O response), then Db2 subsystem, database design and application.

### System parameters

| Area | Parameters |
|---|---|
| Threads | `CTHREAD`, `MAXDBAT`, `CONDBAT` |
| Logging | `OUTBUFF`, `CHKFREQ` |
| Locking | `IRLMRWT`, `NUMLKTS`, `NUMLKUS` |
| Caching | `CACHEDYN`, `EDMSTMTC`, `EDM_SKELETON_POOL`, `EDMDBDC` |
| Sort and RID | `SRTPOOL`, `MAXRBLK` |

## 4. EDM pool sizing

The EDM pools hold the dynamic statement cache (`EDMSTMTC`), skeleton copies of packages (`EDM_SKELETON_POOL`) and database descriptors (`EDMDBDC`).

Check in the statistics report:

- failures because a pool is full (should be zero);
- DBD and package requests that had to load from disk;
- dynamic statement cache hit ratio.

Cache hit ratio:

```
(PREPARE requests - (full prepares + catalog lookups)) / PREPARE requests
```

A low ratio has two common causes: a cache that is too small, or SQL with literals instead of parameter markers, so that statements never match. More cache does not fix the second.

## 5. Buffer pools

A getpage is a request for a page. If the page is not in the pool, Db2 must read it.

### Sizing

```
hit ratio = (getpages - pages read from disk) / getpages
```

Pages read includes synchronous reads and sequential, list and dynamic prefetch. (IBM's formula also removes conditional requests not found.) A low ratio is not always bad: large scans give a ratio near zero, and it can be negative when prefetched pages are not used. Watch for changes over time, and watch read I/O per second. Check that real storage can back a larger pool: paging is worse than I/O.

### Fixed thresholds

Percent of pages that are unavailable (in use or updated).

| Threshold | Value | When exceeded |
|---|---|---|
| Immediate write | 97.5% | Updated pages are written synchronously |
| Data management | 95% | A page is accessed once per row, raising CPU |
| Prefetch | 90% | Prefetch is not scheduled, or is cancelled |

Reaching them often means the pool is too small.

### Changeable thresholds

| Threshold | Meaning | Default |
|---|---|---|
| `VPSEQT` | Share of the pool for sequentially accessed pages | 80% |
| `VPPSEQT` | Share of `VPSEQT` for parallel work | 50% |
| `DWQT` | Updated pages in the pool that start deferred writes | 30% |
| `VDWQT` | Updated pages of one data set that start writes | 5% |

### Development and tuning

1. Separate by use: catalog, data, indexes, work files, LOBs.
2. Separate random from sequential objects, so their thresholds can differ.
3. Consider `PGFIX(YES)` with large frames for I/O-intensive pools, if real storage is available.
4. Keep the number of pools small enough to manage.
5. Change one thing, measure with `DISPLAY BUFFERPOOL DETAIL(INTERVAL)` or statistics, keep or revert.

## 6. Database design factors

- Indexes that match frequent predicates. Each index adds cost to insert, update and delete.
- Clustering that matches sequential access.
- Partitioning for large tables, to limit the scope of work and utilities.
- Free space to reduce splits and pointer records.
- Data types and lengths that match program host variables.
- Current statistics (`RUNSTATS`) and timely `REORG`.

## 7. Application design factors

- Select only the needed columns and rows. Filter in SQL, not in the program.
- Use indexable, stage 1 predicates.
- Use parameter markers in dynamic SQL.
- Commit often enough in batch, with restart logic.
- Use multi-row fetch and insert for volume.
- Choose isolation level and lock avoidance deliberately.
- Check access paths with `EXPLAIN` before and after change, and rebind with a way back (`APREUSE`, `REBIND ... SWITCH`).

## 8. Traces for performance analysis

| Trace | Use |
|---|---|
| Statistics (classes 1, 3, 4, 5, 6) | Subsystem trends: pools, locking, logging, storage |
| Accounting (1, 2, 3, 7, 8) | Where each plan and package spends time |
| Performance (selected classes and IFCIDs) | Short, targeted investigation of one problem |

Start with statistics and accounting. Use a performance trace only when they point to something specific. Trace commands are in Module 10.

## 9. Review questions

1. What happens above 95% unavailable pages?
2. Why can more statement cache fail to raise the hit ratio?
3. What is needed before you can say performance is bad?

Answers: page access once per row; literals make each statement unique; an objective and a measurement.

## References

Used for this article (page text read):

- [Fixed buffer pool thresholds (Db2 12)](https://www.ibm.com/support/knowledgecenter/SSEPEK_12.0.0/perf/src/tpc/db2z_bufferpoolfixedthresholds.html)
- [Buffer pool thresholds that you can change (Db2 12)](https://www.ibm.com/docs/SSEPEK_12.0.0/perf/src/tpc/db2z_bufferpoolthresholds2change.html)
- [The buffer pool hit ratio (Db2 12)](https://www.ibm.com/docs/SSEPEK_12.0.0/perf/src/tpc/db2z_bphitratio.html)

Consulted as search excerpts only:

- [Calculating the EDM statement cache hit ratio](https://www.ibm.com/docs/en/SSEPEK_12.0.0/perf/src/tpc/db2z_calculateedmstmtcachehit.html)
- [EDM storage](https://www.ibm.com/support/knowledgecenter/en/SSEPEK_12.0.0/perf/src/tpc/db2z_edmstorage.html)

Definitions, SLAs, workload categories, system parameter list, tuning steps and design factors are general knowledge. Figures are from Db2 12 pages: confirm them for your Db2 13 level.
