*---------------------------------------------------------------------*
* M01A01: LIST Z/OS SUBSYSTEM NAMES FROM THE SSCT CHAIN.              *
* CVT -> JESCT -> SSCT. READ ONLY. NOT REENTRANT.                     *
*---------------------------------------------------------------------*
M01A01   CSECT
M01A01   AMODE 31
M01A01   RMODE ANY
         BAKR  14,0
         LR    12,15
         USING M01A01,12
         USING PSA,0
         L     2,FLCCVT
         USING CVTMAP,2
         L     3,CVTJESCT
         USING JESCT,3
         L     4,JESSSCT
         USING SSCT,4
LOOP     LTR   4,4
         BZ    DONE
         MVC   WTOL+21(4),SSCTSNAM
         WTO   MF=(E,WTOL)
         L     4,SSCTSCTA
         B     LOOP
DONE     SLR   15,15
         PR
*        TEXT STARTS AT WTOL+4. THE NAME IS AT WTOL+21.
WTOL     WTO   'M01A01 SUBSYSTEM ....',ROUTCDE=(11),MF=L
         LTORG
         IHAPSA
         CVT   DSECT=YES
         IEFJESCT
         IEFJSCVT
         END   M01A01
