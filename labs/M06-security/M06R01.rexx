/* REXX - M06R01: TABLE PRIVILEGES AND DBADM FOR AN ID             */
/* ARGUMENTS: SSID AUTHID                                          */
parse upper arg ssid id .
if id = '' then do
  say 'ARGS: ssid authid'
  exit 8
end

address tso 'SUBCOM DSNREXX'
if rc <> 0 then x = rxsubcom('ADD', 'DSNREXX', 'DSNREXX')
address dsnrexx 'CONNECT' ssid
if sqlcode <> 0 then do
  say 'CONNECT FAILED SQLCODE='sqlcode
  exit 8
end

sql = "SELECT STRIP(TCREATOR) CONCAT '.' CONCAT STRIP(TTNAME)",
      "FROM SYSIBM.SYSTABAUTH WHERE GRANTEE = ?"
call report 'TABLE PRIVILEGES'
sql = "SELECT NAME FROM SYSIBM.SYSDBAUTH",
      "WHERE GRANTEE = ? AND DBADMAUTH <> ' '"
call report 'DBADM ON DATABASES'

address dsnrexx 'DISCONNECT'
x = rxsubcom('DELETE', 'DSNREXX', 'DSNREXX')
exit 0

report:
  parse arg title
  say title 'FOR' id
  address dsnrexx
  'EXECSQL DECLARE C1 CURSOR FOR S1'
  'EXECSQL PREPARE S1 FROM :sql'
  'EXECSQL OPEN C1 USING :id'
  if sqlcode <> 0 then do
    say 'SQL FAILED SQLCODE='sqlcode
    return
  end
  do forever
    'EXECSQL FETCH C1 INTO :item'
    if sqlcode <> 0 then leave
    say '  'item
  end
  'EXECSQL CLOSE C1'
  return
