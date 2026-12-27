/* REXX - M10R02: DB2 HEALTH CHECK FROM DISPLAY COMMANDS           */
/* ARGUMENT: SSID. PRINTS OUTPUT AND FLAGS LINES TO REVIEW.        */
parse upper arg ssid .
if ssid = '' then exit 8

flags = 0
call check '-DISPLAY DATABASE(*) SPACENAM(*) RESTRICT LIMIT(*)',
           'STOP COPY RECP CHKP LPL GRECP RBDP RESTP'
call check '-DISPLAY UTILITY(*)', 'STOPPED'
call check '-DISPLAY THREAD(*) TYPE(INDOUBT)', 'COORDINATOR'
call check '-DISPLAY THREAD(*) TYPE(POSTPONED)', 'P-ABORT'
say 'LINES FLAGGED:' flags
if flags > 0 then exit 4
exit 0

check: procedure expose ssid flags
  parse arg cmd, words
  say copies('-', 60)
  say cmd
  x = outtrap('out.')
  queue cmd
  queue 'END'
  address tso 'DSN SYSTEM('ssid')'
  x = outtrap('off')
  do i = 1 to out.0
    mark = '   '
    do j = 1 to words(words)
      if pos(word(words, j), out.i) > 0 then mark = '** '
    end
    if mark = '** ' then flags = flags + 1
    say mark || out.i
  end
  return
