# Module 05 labs

Status: not yet run on z/OS. Replace `DSN1`, `DSN.V13R1`, `YOURHLQ`, BSDS and CICS names. Test systems only.

## Lab 1: TSO attachment in batch (M05J01)

Find your own thread in the output and note its connection name.

## Lab 2: DDF configuration (M05J02)

`-DISPLAY DDF DETAIL` is in M05J01. M05J02 prints the BSDS log map (read only). Compare location and ports.

## Lab 3: Communications database from REXX (M05R01, run by M05J03)

Uses DSNREXX, which must be bound at your site. Needs SELECT on the CDB tables. No rows means this subsystem has no remote locations defined.

## Lab 4: CAF connect from assembler (M05A01, run by M05J04)

Change the SSID constant. The program connects, writes return and reason codes, and disconnects. Then change the SSID to a name that does not exist, run again and look up the reason code.

## Lab 5: CICS definitions (M05J05)

Loads DB2CONN, DB2ENTRY and DB2TRAN into group `DB2CRSE`. Use a test CSD. Then install the group and run `DSNC STRT` and `DSNC DISPLAY STAT`.

## Lab 6: IMS review (M05P01.ssm)

Identify each field of the sample SSM entry. With an IMS test system, run `/DISPLAY SUBSYS ALL`.
