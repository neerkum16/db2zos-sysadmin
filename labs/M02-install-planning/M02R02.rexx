/* REXX - M02R02: BUFFER POOL STORAGE TOTAL                        */
/* DD BPIN LINES: NAME BUFFERS PAGE-SIZE-IN-KB                     */
numeric digits 18
'EXECIO * DISKR BPIN (STEM bp. FINIS'
if rc <> 0 then do
  say 'CANNOT READ BPIN, RC='rc
  exit 8
end

total = 0
do i = 1 to bp.0
  parse upper var bp.i name bufs kb .
  if name = '' | left(name, 1) = '*' then iterate
  if datatype(bufs, 'W') = 0 | datatype(kb, 'W') = 0 then do
    say 'BAD LINE:' strip(bp.i)
    exit 8
  end
  mb = bufs * kb / 1024
  total = total + mb
  say left(name, 8) right(format(mb, , 1), 12) 'MB'
end
say 'TOTAL   ' right(format(total, , 1), 12) 'MB'
exit 0
