# Module 04: Db2 System Migration and Modification

Labs: [labs/M04-migration-modification](../labs/M04-migration-modification/README.md)

## 1. Migration considerations

- Migration to Db2 13 starts from Db2 12 with function level `V12R1M510` activated.
- Apply the fallback SPE (APAR PH37108) to every Db2 12 member and restart each one. A member that never started with it cannot start after the first member migrates.
- In data sharing, complete the first member to function level 100 before starting other members on Db2 13. Db2 12 and Db2 13 members can then coexist.
- Review incompatible changes, removed or changed subsystem parameters, and vendor tool levels.

## 2. Readiness and premigration queries

- `-DISPLAY GROUP DETAIL` on Db2 12 reports migration readiness and the reason if not ready.
- Activation of `V12R1M510` fails if premigration conditions are not met, including package rebind currency.
- Job `DSNTIJPM` reports items to fix before migration. Run the version supplied with the new release against the current subsystem.

## 3. Prerequisites and integrity checks

| Check | Tool |
|---|---|
| Service level | SMP/E reports, Program Directory |
| Catalog and directory structure | `DSN1COPY` with `CHECK` |
| Catalog and directory indexes | `CHECK INDEX` (job `DSNTIJCX` provides it after migration) |
| Catalog logical consistency | Queries in sample member `DSNTESQ` |
| Restricted or pending objects | `-DISPLAY DATABASE(*) SPACENAM(*) RESTRICT` |
| Outstanding work | `-DISPLAY UTILITY(*)`, indoubt threads |

## 4. Back up the current system

- Image copy the catalog and directory with `DSNTIJIC` from the current release.
- Protect the BSDS, active and archive logs, parameter and application defaults modules, procedures and libraries.
- Keep the Db2 12 subsystem parameter module for fallback.

## 5. Migration steps to function level 100

The CLIST generates the jobs; run them in the documented order. Key stages: premigration checks, connect TSO, stop Db2 12, build parameter modules, define Db2 13 to z/OS and update procedures, IPL where required, start Db2 13, then tailor the catalog with `DSNTIJTC`. `DSNTIJTC` runs CATMAINT; if CATMAINT fails, its changes are rolled back, although altered indexes are not.

## 6. Additional tasks

| Job | Purpose |
|---|---|
| `DSNTIJSG` | Bind SPUFI, DCLGEN and related packages |
| `DSNTIJCX` | Check catalog and directory indexes |
| `DSNTIJRT`, `DSNTIJRV` | Set up and validate Db2-supplied routines |
| `DSNTIJXA` | Convert EXPLAIN tables |
| `DSNTIJVR` | Verify views |
| `DSNTIJIC` | Image copy the Db2 13 catalog and directory |

The administrative task scheduler stays disabled after migration until `DSNTIJRT` is run.

## 7. Fallback planning

- Fallback is possible while the subsystem is at function level 100. After function level 500 is activated, fallback and coexistence are no longer possible.
- Level `100*`, reached by activating 100 after a higher level, disables new capabilities but does not restore fallback or coexistence.
- After fallback the catalog remains at the new structure.
- Typical fallback: stop Db2 13, run the fallback job (`DSNTIJFV` in the release documentation) to restore the previous procedures, reconnect TSO, IMS and CICS to the old libraries, and start Db2 12.
- Fallback is not recovery. If the previous release is damaged, a point-in-time recovery is required.
- Agree the decision criteria, decision maker and time limit before starting.

## 8. Enabling new function

The Db2 11 ENFM jobs no longer apply. In Db2 13 you activate function levels:

1. Check `-DISPLAY GROUP DETAIL`.
2. Test: `-ACTIVATE FUNCTION LEVEL (V13R1M500) TEST`.
3. Activate 500.
4. For 501 and higher levels needing catalog changes, tailor the catalog (`DSNTIJTC`, CATMAINT), then activate. The CLIST with install type ACTIVATE generates the jobs, including `DSNTIJAF`.
5. Raise APPLCOMPAT by application, then the `APPLCOMPAT` subsystem parameter default.

## 9. Updating parameters

**With the CLIST:** run `DSNTIJXZ` to refresh the input member, run the CLIST in UPDATE mode, then run the generated jobs.

**By editing generated jobs:** change the macro value in your saved `DSNTIJUZ` and run its assembly and link steps. Record the change, or the next CLIST run can revert it. Running `DSNTIJXZ` first brings most settings back into the input member.

## 10. Invoking modified parameters

| Method | Effect |
|---|---|
| `-SET SYSPARM LOAD(name)` | Loads the named module |
| `-SET SYSPARM RELOAD` | Reloads the last named module |
| `-SET SYSPARM STARTUP` | Returns to the startup values |
| Stop and start Db2 | Required for parameters that cannot change online |

- Check the parameter directory in the documentation to see whether a parameter is online-changeable.
- If the library is managed by LLA and was compressed, issue `F LLA,REFRESH` first.
- Loading another subsystem's module is a real risk. IBM APAR PH58456 describes such a case in which the non-online `CATALOG` parameter changed; apply its fix.
- In data sharing, each member has its own module and needs its own command.

## 11. Review questions

1. What is the last point at which you can fall back?
2. Which command tests a function level without activating it?
3. Why run `DSNTIJXZ` before a parameter update?

Answers: before activating function level 500; `-ACTIVATE FUNCTION LEVEL (...) TEST`; to capture current settings in the input member.

## References

Used for this article (Db2 13 unless noted):

- [Migrating a subsystem to function level 100](https://www.ibm.com/docs/en/SSEPEK_13.0.0/inst/src/tpc/db2z_migr2newr.html)
- [Migrating the first member of a group](https://ibm.com/docs/en/SSEPEK_13.0.0/inst/src/tpc/db2z_migratefirstmember.html)
- [Check readiness for migration](https://www.ibm.com/docs/en/SSEPEK_13.0.0/inst/src/tpc/db2z_checkmigrationreadiness.html)
- [Premigration activities and function level 510](https://www.ibm.com/docs/en/SSEPEK_13.0.0/inst/src/tpc/db2z_verifypremigrate.html)
- [Tailor the catalog: DSNTIJTC](https://www.ibm.com/docs/en/SSEPEK_13.0.0/inst/src/tpc/db2z_dsntijtcmigr.html)
- [Check the catalog after migration](https://www.ibm.com/docs/en/SSEPEK_13.0.0/inst/src/tpc/db2z_ensurecatisok.html)
- [Function level 100](https://www.ibm.com/docs/SSEPEK_13.0.0/wnew/src/tpc/db2z_fl_v13r1m100.html)
- [Activating function level 500 or higher](https://www.ibm.com/docs/en/SSEPEK_13.0.0/inst/src/tpc/db2z_activateflmigrate.html)
- [Falling back to Db2 11 (Db2 12 documentation)](https://www.ibm.com/docs/SSEPEK_12.0.0/inst/src/tpc/db2z_fallingback.html)
- [-SET SYSPARM command (Db2 12)](https://www.ibm.com/docs/SSEPEK_12.0.0/comref/src/tpc/db2z_cmd_setsysparm.html)
- [APAR PH58456](https://www.ibm.com/support/pages/apar/PH58456)
- [Consistency checks with DSNTESQ (Db2 12)](https://www.ibm.com/docs/en/SSEPEK_12.0.0/inst/src/tpc/db2z_chkctlgconsistency.html)

The Db2 13 fallback sequence is inferred from the Db2 12 fallback documentation and the DSNTIJTC page. Follow the Db2 13 fallback procedure for a real migration.
