*---------------------------------------------------------------------*
* M11A01: PRINT THE FIRST 20 BYTES OF EACH PAGE IN A SEQUENTIAL       *
* COPY MADE BY DSN1COPY (4K PAGES). READ ONLY. NOT REENTRANT.         *
*---------------------------------------------------------------------*
M11A01   CSECT
M11A01   AMODE 31
M11A01   RMODE 24
         BAKR  14,0
         LR    12,15
         USING M11A01,12
         LA    13,SAVE
         OPEN  (PAGEIN,INPUT,SYSPRINT,OUTPUT)
         SR    5,5                 PAGE COUNTER
NEXT     GET   PAGEIN
         LR    3,1                 ADDRESS OF PAGE
         MVC   LINE,=CL121' '
         MVC   LINE+1(4),=C'PAGE'
         CVD   5,DWORD             RELATIVE PAGE, DECIMAL
         UNPK  LINE+6(7),DWORD
         OI    LINE+12,X'F0'
         LA    4,4                 FOUR GROUPS OF 5 BYTES
         LA    6,LINE+15
HEX      UNPK  WORK(11),0(6,3)     10 DIGITS + 1 SPARE
         TR    WORK(10),HEXTAB-240
         MVC   0(10,6),WORK
         LA    3,5(,3)
         LA    6,11(,6)
         BCT   4,HEX
         PUT   SYSPRINT,LINE
         LA    5,1(,5)
         B     NEXT
EOF      CLOSE (PAGEIN,,SYSPRINT)
         SLR   15,15
         PR
HEXTAB   DC    C'0123456789ABCDEF'
DWORD    DS    D
WORK     DS    CL11
LINE     DS    CL121
SAVE     DS    18F
PAGEIN   DCB   DDNAME=PAGEIN,DSORG=PS,MACRF=GL,EODAD=EOF
SYSPRINT DCB   DDNAME=SYSPRINT,DSORG=PS,MACRF=PM,RECFM=FBA,LRECL=121
         LTORG
         END   M11A01
