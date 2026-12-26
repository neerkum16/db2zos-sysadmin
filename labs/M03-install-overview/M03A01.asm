*---------------------------------------------------------------------*
* M03A01: LOAD THE PARAMETER MODULE AND WRITE ITS SIZE. NOT REENTRANT.*
*---------------------------------------------------------------------*
M03A01   CSECT
M03A01   AMODE 31
M03A01   RMODE ANY
         BAKR  14,0
         LR    12,15
         USING M03A01,12
         LOAD  EP=DSNZPARM,ERRET=NOLOAD
         LR    3,1
         N     3,=X'00FFFFFF'         SIZE IN DOUBLEWORDS
         SLL   3,3
         CVD   3,DBL
         UNPK  WTOL+26(8),DBL
         OI    WTOL+33,X'F0'
         WTO   MF=(E,WTOL)
         DELETE EP=DSNZPARM
         SLR   15,15
         PR
NOLOAD   WTO   'M03A01 LOAD FAILED',ROUTCDE=(11)
         LA    15,8
         PR
DBL      DS    D
*        TEXT STARTS AT WTOL+4. THE NUMBER IS AT WTOL+26.
WTOL     WTO   'M03A01 DSNZPARM BYTES=00000000',ROUTCDE=(11),MF=L
         LTORG
         END   M03A01
