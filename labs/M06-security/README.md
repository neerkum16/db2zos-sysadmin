# Module 06 labs

Status: not yet run on z/OS. Replace `DSN1`, `DSN.V13R1`, `YOURHLQ`, `CATPFX` and the IDs `STUD01`, `PAYGRP`, `HRGRP`. Test systems only, with the security administrator's approval.

| Lab | Member | Run by | Needs |
|---|---|---|---|
| 1 Table, view and grants | M06S01 | M06J01 | Create objects, grant |
| 2 Row permission and column mask | M06S02 | M06J01 with MEMBER=M06S02 | SECADM |
| 3 Catalog authorization queries | M06S03 | M06J01 with MEMBER=M06S03 | SELECT on catalog |
| 4 Cleanup | M06S04 | M06J01 with MEMBER=M06S04 | SECADM and owner |
| 5 List RACF profiles | | M06J02 | RACF list authority |
| 6 Define a DSNR profile | | M06J03 | RACF security administrator |
| 7 Authorization report | M06R01 | M06J04 | DSNREXX, SELECT on catalog |
| 8 RACF check from assembler | M06A01 | M06J05 | None |

For labs 1 and 2, log on as `STUD01` (not in HRGRP or PAYGRP) and compare what each query returns before and after.

Do not run M06J03 if your site already has `DSNR` profiles for the subsystem. Activating a class or adding a profile with UACC(NONE) can stop other users connecting.
