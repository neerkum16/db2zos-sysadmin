# Module 03 labs

Status: not yet run on z/OS. Replace `DSN1`, `DSN.V13R1`, `YOURHLQ` and the SMP/E names. Test systems only.

## Lab 1: SMP/E inventory (M03J01)

List the function SYSMODs in the Db2 target zone. Identify the Db2 FMIDs. Needs read access to the CSI. LIST changes nothing.

## Lab 2: Installation jobs in SDSNSAMP (M03R01, run by M03J02)

List the `DSNTIJ*` members. Run it against SDSNSAMP and, if you may read it, your site's tailored job library. Explain five jobs.

## Lab 3: Levels and APPLCOMPAT (M03S01, run by M03J03)

Record the current function level, catalog level, level history and package counts by APPLCOMPAT.

Optional, with authority and instructor approval, test the next level without activating it:

    -ACTIVATE FUNCTION LEVEL (V13R1Mnnn) TEST

## Lab 4: Parameter module (M03J04 and M03A01 run by M03J05)

`M03J04` maps the module with AMBLIST. `M03J05` loads it and writes its size. Change `DSNZPARM` in both if your site uses another name. For program objects the size returned by LOAD can be unreliable; compare with AMBLIST.

## Lab 5: CLIST walkthrough (paper or instructor demo)

1. Find `DSNTINST` in SDSNCLST and your latest `DSNTIDxx` member.
2. Following IBM's procedure, open panel DSNTIPA1.
3. Note INSTALL TYPE, INPUT MEMBER and OUTPUT MEMBER.
4. Exit without generating jobs. Never write to the site's production members or libraries.
