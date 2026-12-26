*---------------------------------------------------------------------*
* M02A01: WRITE ONLINE REAL STORAGE (MB) FROM CVTRLSTG (KB).          *
* READ ONLY. NOT REENTRANT.                                           *
*---------------------------------------------------------------------*
M02A01   CSECT
M02A01   AMODE 31
M02A01   RMODE ANY
         BAKR  14,0
         LR    12,15
         USING M02A01,12
         USING PSA,0
         L     2,FLCCVT
         USING CVTMAP,2
         L     3,CVTRLSTG
         SRL   3,10
         CVD   3,DBL
         UNPK  WTOL+27(8),DBL
         OI    WTOL+34,X'F0'
         WTO   MF=(E,WTOL)
         SLR   15,15
         PR
DBL      DS    D
*        TEXT STARTS AT WTOL+4. THE NUMBER IS AT WTOL+27.
WTOL     WTO   'M02A01 REAL STORAGE MB=00000000',ROUTCDE=(11),MF=L
         LTORG
         IHAPSA
         CVT   DSECT=YES
         END   M02A01
