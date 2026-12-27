/* REXX - M09R01: INSERT ROWS, WAIT, THEN ROLL BACK                */
/* ARGUMENTS: SSID ROWS SECONDS                                    */
parse upper arg ssid rows secs .
if secs = '' then do
  say 'ARGS: ssid rows seconds'
  exit 8
end

address tso 'SUBCOM DSNREXX'
if rc <> 0 then x = rxsubcom('ADD', 'DSNREXX', 'DSNREXX')
address dsnrexx 'CONNECT' ssid
if sqlcode <> 0 then do
  say 'CONNECT FAILED SQLCODE='sqlcode
  exit 8
end

do i = 1 to rows
  address dsnrexx 'EXECSQL INSERT INTO CRSE.RESTDEMO',
    "VALUES (" i ", 'UNCOMMITTED')"
  if sqlcode <> 0 then do
    say 'INSERT FAILED SQLCODE='sqlcode
    leave
  end
end
say i - 1 'ROWS INSERTED, NOT COMMITTED. WAITING' secs 'SECONDS'

call syscalls 'ON'
address syscall 'sleep' secs

address dsnrexx 'EXECSQL ROLLBACK'
say 'ROLLBACK SQLCODE='sqlcode
address dsnrexx 'DISCONNECT'
x = rxsubcom('DELETE', 'DSNREXX', 'DSNREXX')
exit 0
