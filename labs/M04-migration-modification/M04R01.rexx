/* REXX - M04R01: LEVEL AND READINESS REPORT                       */
/* ARGUMENT: DB2 SUBSYSTEM ID                                      */
parse upper arg ssid .
if ssid = '' then do
  say 'ARGS: ssid'
  exit 8
end

queue '-DISPLAY GROUP DETAIL'
queue 'END'
x = outtrap('line.')
address tso "DSN SYSTEM("ssid")"
dsnrc = rc
x = outtrap('OFF')

if dsnrc <> 0 then say 'DSN COMMAND RC='dsnrc
do i = 1 to line.0
  if dsnrc <> 0 | pos('LEVEL', line.i) > 0 |,
     pos('READINESS', line.i) > 0 | pos('REASON', line.i) > 0 then
    say strip(line.i)
end
exit dsnrc
