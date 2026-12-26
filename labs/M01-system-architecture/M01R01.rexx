/* REXX - M01R01: BUFFER POOL REPORT                                */
/* RUN UNDER TSO. ARGUMENT: DB2 SUBSYSTEM ID                       */
parse upper arg ssid .
if ssid = '' then do
  say 'USAGE: M01R01 ssid'
  exit 8
end

queue '-DISPLAY BUFFERPOOL(ACTIVE) DETAIL'
queue 'END'

x = outtrap('line.')
address tso "DSN SYSTEM("ssid")"
dsnrc = rc
x = outtrap('OFF')

if dsnrc <> 0 then do
  say 'DSN COMMAND FAILED, RC='dsnrc
  do i = 1 to line.0
    say line.i
  end
  exit dsnrc
end

say 'BUFFER POOL REPORT FOR' ssid
do i = 1 to line.0
  select
    when pos('DSNB401I', line.i) > 0 then do
      say ' '
      say strip(line.i)
    end
    when pos('BUFFERS', line.i) > 0  then say '  'strip(line.i)
    when pos('THRESHOLD', line.i) > 0 then say '  'strip(line.i)
    when pos('PAGE SETS', line.i) > 0 then say '  'strip(line.i)
    otherwise nop
  end
end
exit 0
