/* REXX - M02R01: TABLE AND INDEX SPACE ESTIMATE (3390)            */
/* ARGS: ROWS ROWLEN PAGESIZE PCTFREE FREEPAGE KEYLEN IXPCTFREE    */
/* PLANNING APPROXIMATION. INDEX PAGE SIZE IS ASSUMED 4096.        */
numeric digits 18
parse arg rows rowlen pgsz pct fp keylen ixpct .
if ixpct = '' then do
  say 'ARGS: rows rowlen pagesize pctfree freepage keylen ixpct'
  exit 8
end

select
  when pgsz = 4096  then ppc = 180
  when pgsz = 8192  then ppc = 90
  when pgsz = 16384 then ppc = 45
  when pgsz = 32768 then ppc = 22
  otherwise do
    say 'PAGE SIZE MUST BE 4096, 8192, 16384 OR 32768'
    exit 8
  end
end

usable = (pgsz - 22) * (100 - pct) % 100
rpp = min(255, usable % (rowlen + 8))
if rpp < 1 then rpp = 1
pages = (rows + rpp - 1) % rpp
if fp > 0 then pages = (pages * (fp + 1) + fp - 1) % fp
cyls = (pages + ppc - 1) % ppc

epp = (4096 - 58) * (100 - ixpct) % 100 % (keylen + 7)
if epp < 1 then do
  say 'KEY TOO LONG FOR THIS ESTIMATE'
  exit 8
end
leaf = (rows + epp - 1) % epp
ixcyls = (leaf + 179) % 180

say 'TABLE ROWS PER PAGE :' rpp
say 'TABLE DATA PAGES    :' pages
say 'TABLE CYLINDERS     :' cyls
say 'INDEX ENTRIES/PAGE  :' epp
say 'INDEX LEAF PAGES    :' leaf
say 'INDEX CYLINDERS     :' ixcyls
exit 0
