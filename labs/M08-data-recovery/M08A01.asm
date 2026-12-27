*---------------------------------------------------------------------*
* M08A01: COUNT THE PAGE RECORDS IN AN IMAGE COPY (DD COPYIN).        *
*---------------------------------------------------------------------*
M08A01   CSECT
M08A01   AMODE 31
M08A01   RMODE 24
         BAKR  14,0
         LR    12,15
         USING M08A01,12
         LA    13,SAVE
         OPEN  (COPYIN,(INPUT))
         LTR   15,15
         BNZ   NOOPEN
         TM    COPYIN+48,X'10'         OPEN SUCCESSFUL?
         BZ    NOOPEN
         SLR   5,5                     RECORD COUNT
LOOP     GET   COPYIN                  LOCATE MODE
         LA    5,1(,5)
         B     LOOP
EOF      CLOSE (COPYIN)
         CVD   5,DBL
         UNPK  WTOL+17(9),DBL
         OI    WTOL+25,X'F0'
         WTO   MF=(E,WTOL)
         SLR   15,15
         PR
NOOPEN   WTO   'M08A01 OPEN FAILED',ROUTCDE=(11)
         LA    15,8
         PR
SAVE     DS    18F
DBL      DS    D
COPYIN   DCB   DDNAME=COPYIN,DSORG=PS,MACRF=GL,EODAD=EOF
*   TEXT STARTS AT WTOL+4. THE NUMBER IS AT WTOL+17.
WTOL     WTO   'M08A01 PAGES=000000000',ROUTCDE=(11),MF=L
         LTORG
         END   M08A01
