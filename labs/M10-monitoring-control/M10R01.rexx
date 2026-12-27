/* REXX - M10R01: START ACCOUNTING TRACE, RUN A QUERY, STOP IT     */
/* ARGUMENT: SSID                                                  */
parse upper arg ssid .
if ssid = '' then exit 8

call dsncmd '-START TRACE(ACCTG) CLASS(1,2,3) DEST(SMF)',
            'PLAN(DSNREXX)'
tno = ''
do i = 1 to out.0
  if pos('TRACE NUMBER', out.i) > 0 then
    parse var out.i 'TRACE NUMBER' tno .
end
if tno = '' then do
  say 'NO TRACE NUMBER RETURNED'
  exit 8
end
call dsncmd '-DISPLAY TRACE(ACCTG) DETAIL(*)'

address tso 'SUBCOM DSNREXX'
if rc <> 0 then x = rxsubcom('ADD', 'DSNREXX', 'DSNREXX')
address dsnrexx 'CONNECT' ssid
if sqlcode = 0 then do
  sql = 'SELECT COUNT(*) FROM SYSIBM.SYSTABLES'
  address dsnrexx 'EXECSQL DECLARE C1 CURSOR FOR S1'
  address dsnrexx 'EXECSQL PREPARE S1 FROM :SQL'
  address dsnrexx 'EXECSQL OPEN C1'
  address dsnrexx 'EXECSQL FETCH C1 INTO :CNT'
  say 'TABLES:' cnt 'SQLCODE:' sqlcode
  address dsnrexx 'EXECSQL CLOSE C1'
  address dsnrexx 'DISCONNECT'
end
else say 'CONNECT FAILED SQLCODE='sqlcode

call dsncmd '-STOP TRACE(ACCTG) TNO('strip(tno)')'
exit 0

dsncmd: procedure expose ssid out.
  parse arg p1, p2
  cmd = strip(p1 p2)
  drop out.
  out.0 = 0
  x = outtrap('out.')
  queue cmd
  queue 'END'
  address tso 'DSN SYSTEM('ssid')'
  x = outtrap('off')
  do i = 1 to out.0
    say out.i
  end
  return
