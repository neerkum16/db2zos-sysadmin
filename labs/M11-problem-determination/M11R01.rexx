/* REXX - M11R01: COUNT DB2 MESSAGE IDS IN A SAVED LOG            */
/* INPUT: DD LOGIN. FLAGS IDS ENDING IN E (ERROR) OR A (ACTION).  */
"EXECIO * DISKR LOGIN (STEM line. FINIS"
if rc <> 0 then do
  say 'CANNOT READ LOGIN'
  exit 8
end

area.    = 'OTHER / LOOK UP'
area.B   = 'BUFFER MANAGER'
area.I   = 'DATA MANAGER'
area.J   = 'RECOVERY LOG MANAGER'
area.L   = 'DISTRIBUTED DATA FACILITY'
area.M   = 'IMS ATTACHMENT'
area.P   = 'DATA SPACE MANAGER'
area.R   = 'RECOVERY MANAGER'
area.T   = 'SERVICE CONTROLLER / SQL'
area.U   = 'UTILITIES'
area.V   = 'AGENT SERVICES'
area.W   = 'INSTRUMENTATION'
area.X   = 'RELATIONAL DATA SYSTEM'
area.3   = 'SUBSYSTEM SUPPORT'

count. = 0
ids = ''
do i = 1 to line.0
  do w = 1 to words(line.i)
    t = word(line.i, w)
    if left(t,3) <> 'DSN' then iterate
    if length(t) < 7 | length(t) > 9 then iterate
    last = right(t,1)
    if pos(last, 'IEAW') = 0 then iterate
    num = substr(t, 5, length(t) - 5)
    if datatype(num, 'W') = 0 then iterate
    if count.t = 0 then ids = ids t
    count.t = count.t + 1
  end
end

say left('MESSAGE',10) left('COUNT',6) left('FLAG',5) 'AREA'
do k = 1 to words(ids)
  t = word(ids, k)
  c = substr(t, 4, 1)
  flag = ''
  if pos(right(t,1), 'EA') > 0 then flag = '**'
  say left(t,10) left(count.t,6) left(flag,5) area.c
end
say words(ids) 'DIFFERENT MESSAGE IDS'
exit 0
