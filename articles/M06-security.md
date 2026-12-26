# Module 06: Db2 Security Administration

Labs: [labs/M06-security](../labs/M06-security/README.md)

## 1. Layers of security

| Layer | Controlled by |
|---|---|
| Who may connect | RACF (DSNR class), DDF authentication |
| Data sets (catalog, logs, BSDS, user data) | RACF data set profiles |
| Address spaces | RACF STARTED class |
| Objects, commands, utilities | Db2 authorization or the RACF access control module |
| Rows and columns | Views, row permissions, column masks, multilevel security |

## 2. Address space authorization and protected access profiles

- Assign user IDs to the Db2 and IRLM started tasks through the STARTED class, with protected IDs.
- Define profiles in the `DSNR` class such as `ssnm.BATCH`, `ssnm.DIST`, `ssnm.MASS` (IMS), `ssnm.SASS` (CICS) and `ssnm.RRSAF`, then PERMIT the users or groups that may use each attachment.
- Protect system and user data sets with profiles that give access only to Db2 started task IDs and recovery staff. A user who can read the data sets bypasses Db2 authorization.

## 3. Db2 or RACF, transaction manager or Db2

- Native Db2 security uses GRANT and REVOKE recorded in the catalog.
- The RACF access control module replaces the default exit at point `DSNX@XAC`. The source is `DSNXRXAC` in `SDSNSAMP`, assembled by a modified `DSNTIJEX`.
- CICS and IMS can control who runs a transaction; Db2 then authorizes the ID presented by the thread. Decide which ID that is.
- Centralised administration uses a security team and SECADM. Decentralised administration delegates through database-level authorities.

## 4. Authorization IDs, ownership and terms

| Term | Meaning |
|---|---|
| Primary authorization ID | The connecting user |
| Secondary IDs | Usually the user's RACF groups, set by the sign-on exit |
| Current SQLID | ID used for unqualified dynamic SQL |
| Owner | Holds implicit privileges on an object or package |
| Role | Privileges grouped for use in a trusted context |
| Trusted context | Conditions under which a connection is trusted |

The owner of an object has implicit privileges on it. Prefer group or role ownership to personal IDs.

## 5. Data control language and privileges

```
GRANT SELECT, UPDATE ON TABLE CRSE.EMP TO PAYGRP;
REVOKE UPDATE ON TABLE CRSE.EMP FROM PAYGRP;
```

Privileges are explicit (granted) or implicit (from ownership). Revoke can cascade to grants made by the revoked ID, depending on the statement options and parameter settings. Check before revoking.

## 6. Administrative authorities

| Authority | Scope |
|---|---|
| Installation SYSADM, SYSOPR | Set by subsystem parameters; emergency and setup use |
| SYSADM | Broadest system authority |
| SYSCTRL | System control without direct access to user data |
| SYSOPR | Operator commands |
| DBADM, DBCTRL, DBMAINT | Levels within a database |
| PACKADM | Packages in collections |
| SECADM | Security objects and access; no inherent access to table data |
| System DBADM | Manage objects across the subsystem |
| SQLADM | Monitor and tune SQL |
| ACCESSCTRL | Grant and revoke |
| DATAACCESS | Access to user data |

### SEPARATE_SECURITY

The subsystem parameter (default `NO`) separates security administration from system administration. Before setting `YES`, define at least one SECADM ID or role. It does not affect installation SYSADM. Some newer security functions require SECADM even when it is `NO`.

## 7. Views

A view can restrict columns and rows:

```
CREATE VIEW CRSE.EMPPUB AS
  SELECT EMPNO, NAME, DEPT FROM CRSE.EMP;
```

Grant on the view, not the table.

## 8. Row and column access control

- A row permission is a rule that filters rows. A column mask defines what a column returns.
- Creating them requires SECADM.
- They take effect only after `ALTER TABLE ... ACTIVATE ROW ACCESS CONTROL` or `ACTIVATE COLUMN ACCESS CONTROL`.
- One mask per column; several permissions per table. When row access control is active, a default permission also applies, so users without a matching rule see no rows.
- Create permissions before activating, to limit repeated package invalidation.
- Definitions are recorded in `SYSIBM.SYSCONTROLS`.

## 9. Multilevel security

- Classifies users and data by security labels made of hierarchical levels and categories, using RACF.
- Object level needs RACF labels and the external access control exit. Row level uses a security label column and works with either Db2 or RACF authorization.
- SELECT returns only rows the user's label allows. INSERT, UPDATE, DELETE, MERGE and TRUNCATE are also checked, and users need a valid label.
- LOAD, UNLOAD and REORG TABLESPACE are affected.
- Write-down (lowering classification) needs a specific privilege.
- A table cannot have both a security label column and row access control.

## 10. RACF access control module

- Uses RACF general resource classes supplied for Db2, checked in addition to Db2 authorization.
- Class scope: **multiple-subsystem** classes (for example `MDSNTB`, `GDSNTB`), where the profile name starts with the subsystem or group name; or **single-subsystem** classes, where the subsystem name is part of the class name.
- `M` classes hold member profiles and `G` classes hold grouping profiles.

| Object | Member class |
|---|---|
| Tables, views, indexes | MDSNTB |
| Table spaces | MDSNTS |
| Stored procedures | MDSNSP |
| Sequences | MDSNSQ |
| System privileges | MDSNSM |
| Databases | MDSNDB |

Customisation options are set in the module before assembly. Keep both exit load modules so you can switch back, and reapply changes after maintenance.

## 11. Review questions

1. Does SECADM allow reading table data?
2. What must be done after CREATE MASK for it to apply?
3. Which class controls batch connection to Db2?

Answers: not by itself; activate column access control; DSNR.

## References

Used for this article:

- [SECADM authority](https://ibm.com/docs/SSEPEK_13.0.0/seca/src/tpc/db2z_secadmauthority.html)
- [SYSADM authority](https://ibm.com/docs/SSEPEK_13.0.0/seca/src/tpc/db2z_sysadmauthority.html)
- [Administrative authorities (Db2 12)](https://www.ibm.com/docs/en/SSEPEK_12.0.0/seca/src/tpc/db2z_adminauthorities.html)
- [SEPARATE_SECURITY parameter (Db2 12)](https://www.ibm.com/docs/en/SSEPEK_12.0.0/inst/src/tpc/db2z_ipf_separatesecurity.html)
- [CREATE PERMISSION](https://www.ibm.com/support/knowledgecenter/en/SSEPEK_13.0.0/sqlref/src/tpc/db2z_sql_createpermission.html)
- [Creating row permissions](https://ibm.com/docs/SSEPEK_13.0.0/seca/src/tpc/db2z_createrowpermission.html)
- [Permissions, masks and ownership (Db2 12)](https://www.ibm.com/support/knowledgecenter/SSEPEK_12.0.0/sqlref/src/tpc/db2z_authprivilegesandobjownership.html)
- [Multilevel security (Db2 12)](https://www.ibm.com/docs/en/SSEPEK_12.0.0/seca/src/tpc/db2z_mls.html)
- [Data in a multilevel-secure environment (Db2 12)](https://www.ibm.com/docs/SSEPEK_12.0.0/seca/src/tpc/db2z_datawithmls.html)
- [The default Db2 exit routine](https://ibm.com/docs/SSEPEK_13.0.0/racf/src/tpc/db2z_defaultexitroutine.html)
- [RACF access control module (Db2 12)](https://www.ibm.com/docs/en/SSEPEK_12.0.0/racf/src/tpc/db2z_racfoverview.html)

RACF connection and started task profiles, authorization ID terms and revoke behaviour include general knowledge. Verify with your security team.
