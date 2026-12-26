# Module 04 labs

Status: not yet run on z/OS. Replace `DSN1`, `DSN.V13R1`, `YOURHLQ`. Test systems only. This module needs no assembler routine.

## Lab 1: System state (M04J01)

Record the function level, running utilities, indoubt threads and restricted objects.

## Lab 2: Catalog queries (M04S01, run by M04J02)

Find invalid or inoperative packages, the oldest rebind levels and the latest catalog image copies.

## Lab 3: Catalog index check (M04J03)

Runs CHECK INDEX for one catalog table space. SHRLEVEL REFERENCE blocks updates while it runs, so use a quiet test system.

## Lab 4: Level report in REXX (M04R01, run by M04J04)

## Lab 5: Readiness checklist

Complete [CHECKLIST.md](CHECKLIST.md) for your subsystem.

## Lab 6: Parameter change (instructor demo)

1. Pick an online-changeable parameter.
2. Build a test module under a new name with your site's DSNTIJUZ copy. Do not overwrite the current module.
3. Run `-SET SYSPARM LOAD(testname)` and verify the value.
4. Run `-SET SYSPARM STARTUP` and verify the value returned.
