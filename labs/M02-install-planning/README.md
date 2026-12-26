# Module 02 labs

Status: not yet run on z/OS. Replace `DSN1`, `DSN.V13R1`, `YOURHLQ` and `CATPFX` (the Db2 data set catalog prefix). All labs are read-only.

## Lab 1: Current space use (M02S01, run by M02J01)

Record the ten largest table spaces and index spaces and the total space per database. Needs SELECT on the catalog.

## Lab 2: System data sets (M02J02)

List the catalog, directory and active log data sets. Record sizes, volumes, and whether the two log copies are on different volumes.

## Lab 3: Table and index estimate (M02R01, run by M02J03)

Arguments: rows, row length, page size (bytes), table PCTFREE, FREEPAGE, key length, index PCTFREE.

1. Run with the supplied values.
2. Repeat with a 32 KB page and compare.
3. Pick a real table, estimate it, and compare with Lab 1.

## Lab 4: Pool storage estimate (M02R02, run by M02J04)

Take buffer pool sizes from `-DISPLAY BUFFERPOOL(ACTIVE)` and enter them in the BPIN data.

## Lab 5: Online real storage (M02A01, run by M02J05)

The program reads CVTRLSTG and writes the LPAR's online real storage in MB to the job log. Compare with your Lab 4 total.

## Lab 6: Data sharing (data sharing systems only)

    -DISPLAY GROUP
    -DISPLAY GROUPBUFFERPOOL(*)
    D XCF,STR,STRNAME=groupname_*

Record each structure's size, coupling facility and duplexing status.
