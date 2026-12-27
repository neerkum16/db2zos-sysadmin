/* REXX - M12R02: BUFFER POOL SUMMARY FROM DISPLAY BUFFERPOOL     */
/* ARGUMENT: SSID. APPROXIMATE HIT RATIO =                        */
/* (GETPAGES - SYNC READS - PREFETCHED PAGES) / GETPAGES          */
parse upper arg ssid .
if ssid = '' then exit 8

x = outtrap('out.')
queue '-DISPLAY BUFFERPOOL(ACTIVE) DETAIL'
queue 'END'
address tso 'DSN SYSTEM('ssid')'
x = outtrap('off')

pools = ''
bp = ''
do i = 1 to out.0
  l = out.i
  if pos('BUFFERPOOL NAME', l) > 0 then do
    parse var l 'BUFFERPOOL NAME' bp ','
    bp = strip(bp)
    pools = pools bp
    get.bp = 0
    io.bp = 0
  end
  if bp = '' then iterate
  call add 'RANDOM GETPAGE', 'G'
  call add 'SEQ. GETPAGE', 'G'
  call add 'SYNC READ I/O (R)', 'I'
  call add 'SYNC READ I/O (S)', 'I'
  call add 'PAGES READ', 'I'
end

say left('POOL',8) right('GETPAGES',14) right('PAGES READ',14),
    right('HIT %',8)
do k = 1 to words(pools)
  bp = word(pools, k)
  if get.bp = 0 then ratio = '-'
  else ratio = format(100 * (get.bp - io.bp) / get.bp, , 1)
  say left(bp,8) right(get.bp,14) right(io.bp,14) right(ratio,8)
end
exit 0

add:
  parse arg label, kind
  p = pos(label, l)
  if p = 0 then return
  parse value substr(l, p + length(label)) with . '=' v .
  if datatype(v, 'W') = 0 then return
  if kind = 'G' then get.bp = get.bp + v
  else io.bp = io.bp + v
  return
