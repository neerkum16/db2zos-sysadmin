/* REXX - M03R01: LIST DSNTIJ* MEMBERS OF A JCL LIBRARY            */
/* ARGUMENT: DATA SET NAME WITHOUT QUOTES                          */
parse upper arg dsn .
if dsn = '' then do
  say 'ARGS: data-set-name'
  exit 8
end

x = outtrap('line.')
address tso "LISTDS '"dsn"' MEMBERS"
lrc = rc
x = outtrap('OFF')
if lrc <> 0 then do
  say 'LISTDS FAILED, RC='lrc
  exit lrc
end

found = 0
inmem = 0
do i = 1 to line.0
  if pos('--MEMBERS--', line.i) > 0 then do
    inmem = 1
    iterate
  end
  member = word(line.i, 1)
  if inmem & left(member, 6) = 'DSNTIJ' then do
    say member
    found = found + 1
  end
end
say found 'DSNTIJ MEMBERS IN' dsn
exit 0
