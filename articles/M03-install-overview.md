# Module 03: Db2 Installation and Migration Overview

Labs: [labs/M03-install-overview](../labs/M03-install-overview/README.md)

## 1. Terms

| Term | Meaning |
|---|---|
| Installation | Creating a new Db2 subsystem |
| Migration | Upgrading a subsystem, for Db2 13 from Db2 12 |
| Update | Changing parameters of an existing subsystem |
| Activation | Enabling a function level |
| Fallback | Returning to the previous release after migration |
| Code level | Capability of the installed Db2 load modules |
| Catalog level | Level of the catalog structure |
| Function level | Activated set of capabilities, for example `V13R1M500` |
| APPLCOMPAT | SQL behaviour level for an application or package |

## 2. Db2 11 modes

Db2 11 and earlier migrations moved through modes: conversion mode (CM), enabling-new-function mode (ENFM) and new-function mode (NFM). Starred variants (CM*, ENFM*) indicate a return from a later mode. This is history for Db2 13, but still appears in older documentation.

## 3. Function levels

Db2 12 replaced modes with function levels, and Db2 13 continues this.

- The format is `VvvRrMmmm`. `V13R1M508` is function level 508.
- Before migrating to Db2 13, activate function level `V12R1M510` in Db2 12. It verifies premigration conditions, including catalog level and package rebinds.
- A migrated subsystem starts Db2 13 at function level 100.
- New capabilities generally need function level 500 or higher; those depending on catalog changes need 501 or higher.
- Each function level needs a minimum catalog level, though not every function level introduces a new one.
- Activating a level also activates all lower levels.
- `-ACTIVATE FUNCTION LEVEL` requires that no Db2 12 members are active. Use the `TEST` option first.
- Activating a lower level gives a "star" level such as `V13R1M100*`.
- New SQL syntax generally also needs the matching APPLCOMPAT level.

## 4. Installation and migration steps

1. Plan (Module 02) and check software and maintenance prerequisites.
2. Read the Program Directory and PSP information.
3. Load the product libraries with SMP/E and apply service.
4. Make the CLIST and panels available to TSO.
5. Run the installation CLIST to generate tailored jobs.
6. Run the jobs in the documented order.
7. Start Db2 and verify with the sample applications.
8. For migration, activate function levels when ready.

## 5. Loading libraries with SMP/E

SMP/E receives, applies and accepts the product and its service into target and distribution libraries, tracked in a consolidated software inventory (CSI). Commonly referenced target libraries:

| Library | Content |
|---|---|
| `SDSNLOAD` | Main load modules |
| `SDSNEXIT` | Exits and site-built modules such as the parameter module |
| `SDSNSAMP` | Sample jobs and programs |
| `SDSNCLST` | CLISTs, including the installation CLIST |
| `SDSNSPFP` | ISPF panels |

Before start-up, the site must also handle subsystem definitions (IEFSSNxx), APF authorization and, if used, link list entries.

## 6. The installation CLIST

The CLIST (`DSNTINST`) displays ISPF panels, takes values from a defaults input member (`DSNTIDxx`), and writes tailored jobs and a new output member. It can also generate z/OSMF workflows.

- Keep every output member. It is the input for the next update, migration or activation.
- For migration or function level activation, job `DSNTIJBC` can run the CLIST in the background. A new installation must be run interactively.

### DSNTIJXZ

`DSNTIJXZ` runs the `DSNTXAZP` tool, which builds an updated `DSNTIDxx` member from the current subsystem settings. Use it because values changed outside the CLIST are otherwise not in the input member. It does not update every setting.

- Before migrating to Db2 13, run the Db2 12 version of the job on Db2 12.
- Before updating a Db2 13 subsystem, run the Db2 13 version.

## 7. Panels

| Panel | Use |
|---|---|
| `DSNTIPA1` | Main panel: install type, input and output members, z/OSMF choice |
| `DSNTILA1` | Replaces DSNTIPA1 when z/OSMF workflows are selected |
| `DSNTIPA2` | Catalog and directory data parameters |
| `DSNTIPD` | Size estimates |
| `DSNTIPC`, `DSNTIPC1` | Values calculated by the CLIST, which can be reviewed and overridden |

`INSTALL TYPE` includes INSTALL, MIGRATE, UPDATE and ACTIVATE. UPDATE is not supported with the z/OSMF workflow option.

The syllabus lists `DSNTIP0A` and `DSNTIP0B` as data sharing option panels. Confirm the panel names on your release; they were not verified for this article.

Optional panels cover features you choose to configure, such as DDF, data sharing and protection settings.

## 8. Customized jobs

The CLIST tailors a different job set for each scenario. Examples:

| Job | Purpose |
|---|---|
| `DSNTIJMV` | Define Db2 to z/OS |
| `DSNTIJMA` | Add or update startup procedures |
| `DSNTIJIN`, `DSNTIJID` | Define and initialize system data sets (installation) |
| `DSNTIJTC` | Tailor the catalog (CATMAINT UPDATE) |
| `DSNTIJSG` | Bind SPUFI, DCLGEN and related packages |
| `DSNTIJVC` | Build the CLIST library |
| `DSNTIJPM` | Premigration checks |
| `DSNTIJAF` | Activate function levels |

## 9. DSNTIJUx jobs: defining parameters

| Job | Builds |
|---|---|
| `DSNTIJUZ` | Subsystem parameter module (DSNZPxxx) from macros DSN6ARVP, DSN6FAC, DSN6GRP, DSN6LOGP, DSN6SPRM, DSN6SYSP |
| `DSNTIJUA` | Application defaults module (DSNHDECP) |
| `DSNTIJUM` | Offline message CCSID module |
| `DSNTIJUL` | Related updates, generated when particular values apply or change |

Each data sharing member has its own parameter module. Some parameters can be changed online with `-SET SYSPARM`; others need a restart.

## 10. Review questions

1. At which function level does a migrated Db2 13 subsystem start?
2. Which job refreshes the CLIST input member from a running subsystem?
3. Which job builds the parameter module?

Answers: 100; DSNTIJXZ; DSNTIJUZ.

## References

Used for this article (Db2 13 unless noted):

- [Installing or migrating to Db2 13](https://www.ibm.com/docs/en/SSEPEK_13.0.0/inst/src/tpc/db2z_installingmigratingdb2.html)
- [Migrating to Db2 13 at function level 100](https://www.ibm.com/docs/en/SSEPEK_13.0.0/inst/src/tpc/db2z_migr2newr.html)
- [Premigration activities and function level 510](https://www.ibm.com/docs/en/SSEPEK_13.0.0/inst/src/tpc/db2z_verifypremigrate.html)
- [Function levels and related levels](https://www.ibm.com/docs/en/SSEPEK_13.0.0/wnew/src/tpc/db2z_functionlevels.html)
- [Activating function level 500 or higher](https://www.ibm.com/docs/en/SSEPEK_13.0.0/inst/src/tpc/db2z_activateflmigrate.html)
- [-ACTIVATE command](https://www.ibm.com/docs/en/SSEPEK_13.0.0/comref/src/tpc/db2z_cmd_activate.html)
- [Jobs that the CLIST tailors](https://www.ibm.com/docs/en/SSEPEK_13.0.0/inst/src/tpc/db2z_whichinstjobsclisttailors.html)
- [Running the CLIST in the background](https://www.ibm.com/docs/en/SSEPEK_13.0.0/inst/src/tpc/db2z_runclistbatch.html)
- [Job DSNTIJXZ](https://www.ibm.com/docs/en/SSEPEK_13.0.0/inst/src/tpc/db2z_jobdsntijxz.html)
- [Installation panels with z/OSMF](https://ibm.com/docs/en/SSEPEK_13.0.0/inst/src/tpc/db2z_zosmfinstallpanels.html)
- [Initialization parameters for migrating members](https://ibm.com/docs/SSEPEK_13.0.0/inst/src/tpc/db2z_definitparmsmigrds.html)
- [APAR PI85657: split of DSNTIJUZ (Db2 12)](https://www.ibm.com/support/pages/apar/PI85657)

The Db2 11 modes, SMP/E library table and panels DSNTIPC and DSNTIPC1 come from general Db2 knowledge. Verify before teaching.
