# Module 05: Connecting to Db2

Labs: [labs/M05-connecting](../labs/M05-connecting/README.md)

## 1. Attachment facilities

| Facility | Environment | Language interface |
|---|---|---|
| TSO (DSN) | TSO foreground and batch | DSNELI |
| CAF | TSO, batch, started tasks | DSNALI |
| RRSAF | TSO, batch, stored procedures, servers using RRS | DSNRLI |
| CICS | CICS regions | DSNCLI (supplied with CICS) |
| IMS | IMS regions | DFSLI000 |
| DDF | Remote clients | Not linked into the client program |

Rules:

- Different attachment facilities cannot be active concurrently in one address space.
- CAF and RRSAF must not be used in CICS or IMS address spaces.

## 2. DSNULI

The universal language interface determines the run-time environment and loads the matching language interface module. Attachment-specific entry points include `DSNALI` (CAF) and `DSNRLI` (RRSAF). The generic SQL entry points `DSNHLI` and `DSNWLI` are resolved from the current environment.

## 3. TSO attachment

- `DSN SYSTEM(ssid)` starts a session. Subcommands include RUN, BIND and END, and Db2 commands.
- Batch jobs run the terminal monitor program (`IKJEFT01`) with commands in SYSTSIN.
- `DSNTIJVC` builds the CLIST library.
- TSO needs `SDSNLOAD` (and `SDSNEXIT`) available through STEPLIB, the logon procedure or link list; CLISTs in SYSPROC; panels, messages and skeletons in the ISPF allocations (`SDSNSPFP`, `SDSNSPFM`, `SDSNSPFS`).
- To connect DB2I to the ISPF main menu, add an option that selects panel `DSNEPRI`.

## 4. CICS attachment

Three resource definitions describe the connection:

| Definition | Describes |
|---|---|
| `DB2CONN` | The connection: subsystem or group, pool threads, command threads. One installed per CICS region |
| `DB2ENTRY` | Dedicated thread settings for important transactions: plan, limits, authorization |
| `DB2TRAN` | Extra transaction IDs that use a DB2ENTRY |

- Define them with CEDA, CICS Explorer, CICSPlex SM or `DFHCSDUP`.
- Discarding DB2CONN also discards the DB2ENTRY and DB2TRAN definitions.
- `DSNC STRT` and `DSNC STOP` start and stop the attachment; `DSNC DISPLAY` and `DSNC MODIFY` show and change thread use. `DSNC -command` issues a Db2 command.

## 5. IMS attachment

- Each IMS connection is described in a subsystem member (SSM) in IMS PROCLIB, named IMSID plus a site suffix, and selected with the `SSM=` parameter.
- A positional entry has: subsystem name, language interface token, external subsystem module (usually `DSNMIN10`), resource translation table, region error option, command recognition character.
- By default the plan name equals the application load module name. A resource translation table (RTT), generated with the `DSNMAPN` macro in `SDSNMACS`, maps different names.

| IMS command | Purpose |
|---|---|
| `/START SUBSYS` | Connect |
| `/STOP SUBSYS` | Disconnect |
| `/DISPLAY SUBSYS` | Status and threads |
| `/DISPLAY OASN SUBSYS` | Outstanding units of recovery |
| `/CHANGE SUBSYS` | Remove an indoubt unit of recovery from IMS |
| `/TRACE` | Control the IMS trace |

## 6. Distributed Data Facility

- DDF serves and requests data over TCP/IP or SNA. Db2 13 can run DDF without SNA/APPC support, so VTAM is not required for DDF.
- Location name, ports (`PORT`, `SECPORT`, `RESPORT`) and addresses are held in the BSDS, changed with the `DSNJU003` utility while Db2 is stopped. Keep dual BSDS copies synchronized.
- The preferred place for the IP address is the BSDS DDF record. Do not also specify it on the TCP/IP PORT statement.
- For SNA, VTAM definitions (the APPL statement for the LU name, and mode entries) are required.
- `-START DDF`, `-STOP DDF`, `-DISPLAY DDF`.

### Communications database

Needed when Db2 is a requester. A server-only subsystem does not need it.

| Table | Content |
|---|---|
| `SYSIBM.LOCATIONS` | Location name, link name, port |
| `SYSIBM.IPNAMES` | TCP/IP attributes and addresses per link name |
| `SYSIBM.IPLIST` | Additional addresses |
| `SYSIBM.LUNAMES` | SNA attributes |

### Distributed security

Options include user ID and password, encrypted credentials, RACF PassTickets, Kerberos, certificates and TLS. TLS uses the secure port (`SECPORT`) with AT-TLS. The `TCPALVER` parameter controls whether a user ID alone is accepted. Module 06 covers authorization.

## 7. Review questions

1. Can a CICS program use CAF?
2. Where is the DDF port defined?
3. When is an RTT needed?

Answers: no; in the BSDS DDF record; when the plan name differs from the program name or a non-default error option is used.

## References

Used for this article:

- [Connecting to Db2 from your application program](https://ibm.com/docs/SSEPEK_13.0.0/apsg/src/tpc/db2z_connectapplication.html)
- [Universal language interface (Db2 12)](https://www.ibm.com/docs/en/SSEPEK_12.0.0/apsg/src/tpc/db2z_universallanguageinterface.html)
- [Making CAF available (Db2 12)](https://www.ibm.com/docs/en/SSEPEK_12.0.0/apsg/src/tpc/db2z_accesscafinterface.html)
- [How CICS connects to Db2](https://www.ibm.com/docs/SSGMCP_5.5.0/fundamentals/database/dfhtk5z.html)
- [Defining the CICS Db2 connection](https://www.ibm.com/support/knowledgecenter/SSGMCP_5.4.0/configuring/databases/dfhtk0a.html)
- [Specifying the SSM= parameter](https://www.ibm.com/docs/en/SSEPH2_13.1.0/com.ibm.ims13.doc.sdg/ims_ic0c0at6.fm.1000848.html)
- [Plans for IMS applications](https://ibm.com/docs/SSEPEK_13.0.0/inst/src/tpc/db2z_defineplans4imsapps.html)
- [Controlling IMS connections (Db2 12)](https://www.ibm.com/support/knowledgecenter/en/SSEPEK_12.0.0/admin/src/tpc/db2z_controlimsconnections.html)
- [Connecting distributed database systems](https://www.ibm.com/docs/en/SSEPEK_13.0.0/inst/src/tpc/db2z_connectdistdbsys.html)
- [Starting TCP/IP support](https://ibm.com/docs/en/SSEPEK_13.0.0/inst/src/tpc/db2z_starttcpipsupp.html)
- [DSNJU003 (change log inventory)](https://www.ibm.com/docs/SSEPEK_13.0.0/ugref/src/tpc/db2z_utl_dsnju003.html)
- [Populating the communications database](https://ibm.com/docs/en/SSEPEK_13.0.0/inst/src/tpc/db2z_populatecdbtcpip.html)
- [Configuring the Db2 server for SSL](https://ibm.com/docs/en/SSEPEK_13.0.0/seca/src/tpc/db2z_configssl4serv.html)

The TSO library setup, DSNEPRI, DSNELI, DFSLI000, SSM field order and authentication options include general Db2 knowledge. Verify before teaching.
