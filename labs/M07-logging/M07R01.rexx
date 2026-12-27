/* REXX - M07R01: ISSUE -DISPLAY LOG AND SHOW THE KEY LINES        */
/* ARGUMENT: SSID. RUN UNDER IKJEFT01 OR TSO.                      */
parse upper arg ssid .
if ssid = '' then do
  say 'ARGS: ssid'
  exit 8
end

x = outtrap('line.')
queue '-DISPLAY LOG'
queue 'END'
address tso 'DSN SYSTEM('ssid')'
dsnrc = rc
x = outtrap('OFF')
if dsnrc <> 0 then do
  say 'DSN FAILED RC='dsnrc
  do i = 1 to line.0
    say line.i
  end
  exit 8
end

say 'LOG SUMMARY FOR' ssid
do i = 1 to line.0
  t = translate(line.i)
  if pos('FULL', t) > 0 | pos('CHECKPOINT', t) > 0 |,
     pos('OFFLOAD', t) > 0 | pos('RBA', t) > 0 then
    say strip(line.i)
end
exit 0
