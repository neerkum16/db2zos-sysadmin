*---------------------------------------------------------------------*
* M05A01: CAF CONNECT AND DISCONNECT. NOT REENTRANT.                  *
*---------------------------------------------------------------------*
M05A01   CSECT
M05A01   AMODE 31
M05A01   RMODE ANY
         BAKR  14,0
         LR    12,15
         USING M05A01,12
         LA    13,SAVE
         LOAD  EP=DSNALI
         LR    7,0                    SAVE ENTRY ADDRESS
         LR    15,7
         CALL  (15),(FCONN,SSID,TECB,SECB,RIBP,RC1,RS1),VL,MF=(E,PL)
         L     6,RC1
         CVD   6,DBL
         UNPK  WTOL+22(2),DBL
         OI    WTOL+23,X'F0'
         UNPK  HEXW(9),RS1(5)
         TR    HEXW(8),HEXTAB-240
         MVC   WTOL+32(8),HEXW
         WTO   MF=(E,WTOL)
         C     6,=F'4'
         BH    DONE
         LR    15,7
         CALL  (15),(FDISC,RC2,RS2),VL,MF=(E,PL)
DONE     DELETE EP=DSNALI
         LR    15,6                   RETURN THE CONNECT CODE
         PR
FCONN    DC    CL12'CONNECT'
FDISC    DC    CL12'DISCONNECT'
SSID     DC    CL4'DSN1'
TECB     DC    F'0'
SECB     DC    F'0'
RIBP     DC    A(0)
RC1      DC    F'0'
RS1      DC    F'0'
RC2      DC    F'0'
RS2      DC    F'0'
PL       DS    8A
SAVE     DS    18F
DBL      DS    D
HEXW     DS    CL9
HEXTAB   DC    C'0123456789ABCDEF'
*        RC IS AT WTOL+22, REASON AT WTOL+32.
WTOL     WTO   'M05A01 CONNECT RC=00 REASON=00000000',                 X
               ROUTCDE=(11),MF=L
         LTORG
         END   M05A01
