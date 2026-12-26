*---------------------------------------------------------------------*
* M06A01: ASK RACF WHETHER THIS USER HAS READ ON DSNR PROFILE         *
* SSID.BATCH. WRITES THE SAF RETURN CODE. NOT REENTRANT.              *
*---------------------------------------------------------------------*
M06A01   CSECT
M06A01   AMODE 31
M06A01   RMODE 24
         BAKR  14,0
         LR    12,15
         USING M06A01,12
         LA    13,SAVE
         RACROUTE REQUEST=AUTH,CLASS='DSNR',ENTITYX=ENTX,ATTR=READ,    X
               WORKA=RACWK,RELEASE=1.9,DECOUPL=YES,                    X
               MF=S
         LR    6,15                   SAF RETURN CODE
         CVD   6,DBL
         UNPK  WTOL+28(2),DBL
         OI    WTOL+29,X'F0'
         WTO   MF=(E,WTOL)
         SLR   15,15
         PR
*        BUFFER LENGTH, NAME LENGTH, NAME. CHANGE DSN1.
ENTX     DC    H'0',H'10',CL10'DSN1.BATCH'
SAVE     DS    18F
DBL      DS    D
RACWK    DS    CL512
*        TEXT STARTS AT WTOL+4. THE NUMBER IS AT WTOL+28.
WTOL     WTO   'M06A01 DSNR READ SAF RC=00',ROUTCDE=(11),              X
               MF=L
         LTORG
         END   M06A01
