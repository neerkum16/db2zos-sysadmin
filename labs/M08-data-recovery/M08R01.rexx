/* REXX - M08R01: COPY HISTORY FOR ONE DATABASE                    */
/* ARGUMENTS: SSID DBNAME                                          */
parse upper arg ssid db .
if db = '' then do
  say 'ARGS: ssid dbname'
  exit 8
end

address tso 'SUBCOM DSNREXX'
if rc <> 0 then x = rxsubcom('ADD', 'DSNREXX', 'DSNREXX')
address dsnrexx 'CONNECT' ssid
if sqlcode <> 0 then do
  say 'CONNECT FAILED SQLCODE='sqlcode
  exit 8
end

sql = "SELECT TSNAME, ICTYPE, CHAR(TIMESTAMP)",
      "FROM SYSIBM.SYSCOPY WHERE DBNAME = ?",
      "ORDER BY TSNAME, TIMESTAMP"
address dsnrexx
'EXECSQL DECLARE C1 CURSOR FOR S1'
'EXECSQL PREPARE S1 FROM :sql'
'EXECSQL OPEN C1 USING :db'
rows = 0
if sqlcode = 0 then do forever
  'EXECSQL FETCH C1 INTO :ts, :type, :stamp'
  if sqlcode <> 0 then leave
  rows = rows + 1
  say left(ts, 10) type stamp
end
if sqlcode < 0 then say 'SQL FAILED SQLCODE='sqlcode
if rows = 0 then say 'NO SYSCOPY ROWS FOR' db
'EXECSQL CLOSE C1'
address dsnrexx 'DISCONNECT'
x = rxsubcom('DELETE', 'DSNREXX', 'DSNREXX')
exit 0
