/* REXX - M05R01: LIST REMOTE LOCATIONS FROM THE CDB               */
/* ARGUMENT: DB2 SUBSYSTEM ID                                      */
parse upper arg ssid .
if ssid = '' then do
  say 'ARGS: ssid'
  exit 8
end

address tso 'SUBCOM DSNREXX'
if rc <> 0 then x = rxsubcom('ADD', 'DSNREXX', 'DSNREXX')

address dsnrexx 'CONNECT' ssid
if sqlcode <> 0 then call fail 'CONNECT'

sql = 'SELECT LOCATION, LINKNAME, PORT FROM SYSIBM.LOCATIONS'
address dsnrexx
'EXECSQL DECLARE C1 CURSOR FOR S1'
'EXECSQL PREPARE S1 FROM :sql'
if sqlcode <> 0 then call fail 'PREPARE'
'EXECSQL OPEN C1'
if sqlcode <> 0 then call fail 'OPEN'

n = 0
do forever
  'EXECSQL FETCH C1 INTO :loc, :link, :port'
  if sqlcode <> 0 then leave
  n = n + 1
  say strip(loc) 'LINK='strip(link) 'PORT='strip(port)
end
if sqlcode <> 100 then call fail 'FETCH'
say n 'LOCATIONS'
'EXECSQL CLOSE C1'
'DISCONNECT'
x = rxsubcom('DELETE', 'DSNREXX', 'DSNREXX')
exit 0

fail:
  parse arg step
  say step 'FAILED SQLCODE='sqlcode
  address dsnrexx 'DISCONNECT'
  x = rxsubcom('DELETE', 'DSNREXX', 'DSNREXX')
  exit 8
