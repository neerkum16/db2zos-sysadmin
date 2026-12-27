# Db2 for z/OS Systems Administration

Course material with articles and labs for systems programmers and Db2 system administrators.

Target level: Db2 13 for z/OS. Adjust version-specific names for your site.

## Layout

| Path | Content |
|---|---|
| `articles/` | One Markdown file per module, with references |
| `labs/` | One folder per module: lab guide, JCL, REXX, SQL, assembler |

## Modules

| # | Module | Status |
|---|---|---|
| 01 | [System Architecture](articles/M01-system-architecture.md) | Draft, labs untested |
| 02 | [Installation and Migration Planning](articles/M02-install-planning.md) | Draft, labs untested |
| 03 | [Installation and Migration Overview](articles/M03-install-overview.md) | Draft, labs untested |
| 04 | [Migration and Modification](articles/M04-migration-modification.md) | Draft, labs untested |
| 05 | [Connecting to Db2](articles/M05-connecting.md) | Draft, labs untested |
| 06 | [Security Administration](articles/M06-security.md) | Draft, labs untested |
| 07 | [Logging](articles/M07-logging.md) | Draft, labs untested |
| 08 | [Data Recovery](articles/M08-data-recovery.md) | Draft, labs untested |
| 09 | [System Recovery](articles/M09-system-recovery.md) | Draft, labs untested |
| 10 | [Monitoring and Control](articles/M10-monitoring-control.md) | Draft, labs untested |
| 11 | [Problem Determination](articles/M11-problem-determination.md) | Draft, labs untested |
| 12 | [Performance Overview](articles/M12-performance-overview.md) | Draft, labs untested |

## Prerequisites

Basic z/OS, TSO/ISPF, JCL and SQL. Access to a non-production Db2 subsystem.

## Running the labs

1. Upload each file to a PDS with LRECL 80. The member name is the file name without its extension. Use separate libraries for JCL, REXX, SQL and assembler.
2. Replace the placeholders:

| Placeholder | Meaning |
|---|---|
| `DSN1` | Subsystem ID |
| `DSN.V13R1` | Db2 library high-level qualifier |
| `YOURHLQ` | Your data set high-level qualifier |

3. Add your site's JOB card values.

## Member naming

`MnnJnn` JCL, `MnnRnn` REXX, `MnnSnn` SQL, `MnnAnn` assembler.

## Disclaimer

Run labs only on test systems. The code has not yet been run on a z/OS system.
