/* REXX - M12R01: RANDOM SINGLETON SELECTS                        */
/* ARGUMENTS: SSID ITERATIONS                                     */
parse upper arg ssid n .
if n = '' then exit 8

address tso 'SUBCOM DSNREXX'
if rc <> 0 then x = rxsubcom('ADD', 'DSNREXX', 'DSNREXX')
address dsnrexx 'CONNECT' ssid
if sqlcode <> 0 then do
  say 'CONNECT FAILED SQLCODE='sqlcode
  exit 8
end

sql = 'SELECT AMOUNT FROM CRSE.PERFDEMO WHERE ID = ?'
address dsnrexx 'EXECSQL DECLARE C1 CURSOR FOR S1'
address dsnrexx 'EXECSQL PREPARE S1 FROM :SQL'
if sqlcode <> 0 then do
  say 'PREPARE FAILED SQLCODE='sqlcode
  exit 8
end

call time 'R'
do i = 1 to n
  key = random(1, 20000)
  address dsnrexx 'EXECSQL OPEN C1 USING :KEY'
  address dsnrexx 'EXECSQL FETCH C1 INTO :AMT'
  if sqlcode <> 0 then do
    say 'FETCH SQLCODE='sqlcode 'KEY='key
    leave
  end
  address dsnrexx 'EXECSQL CLOSE C1'
end
say i - 1 'SELECTS IN' time('E') 'SECONDS'
address dsnrexx 'EXECSQL COMMIT'
address dsnrexx 'DISCONNECT'
exit 0
