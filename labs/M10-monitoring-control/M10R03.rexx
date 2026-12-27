/* REXX - M10R03: HOLD AN ACTIVE THREAD SO IT CAN BE CANCELLED     */
/* ARGUMENTS: SSID SECONDS                                         */
parse upper arg ssid secs .
if secs = '' then exit 8

address tso 'SUBCOM DSNREXX'
if rc <> 0 then x = rxsubcom('ADD', 'DSNREXX', 'DSNREXX')
address dsnrexx 'CONNECT' ssid
if sqlcode <> 0 then do
  say 'CONNECT FAILED SQLCODE='sqlcode
  exit 8
end
address dsnrexx 'EXECSQL UPDATE CRSE.MONDEMO SET NOTE = NOTE'
say 'UPDATE SQLCODE='sqlcode 'HOLDING FOR' secs 'SECONDS'

call syscalls 'ON'
address syscall 'sleep' secs

address dsnrexx 'EXECSQL ROLLBACK'
say 'AFTER WAIT, ROLLBACK SQLCODE='sqlcode
address dsnrexx 'DISCONNECT'
exit 0
