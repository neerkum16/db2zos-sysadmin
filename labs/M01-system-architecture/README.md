# Module 01 labs

Status: not yet run on z/OS. Replace `DSN1`, `DSN.V13R1` and `YOURHLQ` first. All labs are read-only.

## Lab 1: Address spaces and status (M01J01)

1. From SDSF, enter `/D A,DSN1*` and list the address spaces. Find the IRLM address space (`/D A,` followed by its procedure name).
2. Submit `M01J01`.
3. Record: release and function level, data sharing members, DDF port, number of active threads, active log data sets in use.

Needs: DISPLAY privilege or SYSOPR authority.

## Lab 2: Catalog exploration (M01S01, run by M01J02)

Submit `M01J02`. Record:

1. Which buffer pools hold the catalog table spaces?
2. How many user table spaces use each buffer pool?
3. Which table space types exist? (`G` partition-by-growth, `R` partition-by-range, `P` implicit, blank non-universal)

Needs: SELECT on the catalog tables.

## Lab 3: Buffer pool report in REXX (M01R01, run by M01J03)

Submit `M01J03`. For each active pool, note size, thresholds and in-use counts. Identify which pool has the most open page sets.

Needs: DISPLAY privilege.

## Lab 4: Find subsystems from assembler (M01A01, run by M01J04)

Submit `M01J04`. The program follows the CVT, JESCT and SSCT chain and writes every z/OS subsystem name to the job log. Find your Db2 SSID and its IRLM name. No special authority is needed.

## Questions

1. Which of the displayed buffer pools would you resize first, and what further data do you need before deciding?
2. Why does the assembler list alone not tell you which subsystems are Db2?
