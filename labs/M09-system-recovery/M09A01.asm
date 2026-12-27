*---------------------------------------------------------------------*
* M09A01: WAIT UNTIL DB2 IS UP, USING THE CAF STARTUP ECB.            *
* CHANGE DSN1. NOT REENTRANT.                                         *
*---------------------------------------------------------------------*
M09A01   CSECT
M09A01   AMODE 31
M09A01   RMODE 24
         BAKR  14,0
         LR    12,15
         USING M09A01,12
         LA    13,SAVE
RETRY    XC    SECB,SECB
         XC    TECB,TECB
         CALL  DSNALI,(FCONN,SSID,TECB,SECB,RIBP,RC,RS),VL,MF=(E,PL)
         CLC   RC,=F'4'
         BNH   UP
         CLC   RS,=X'00F30012'         DB2 NOT ACTIVE?
         BNE   FAIL
         WTO   'M09A01 DB2 DOWN. WAITING',ROUTCDE=(11)
         WAIT  ECB=SECB
         B     RETRY
UP       WTO   'M09A01 DB2 IS AVAILABLE',ROUTCDE=(11)
         CALL  DSNALI,(FDISC,RC,RS),VL,MF=(E,PL)
         SLR   15,15
         PR
FAIL     WTO   'M09A01 CONNECT FAILED',ROUTCDE=(11)
         LA    15,8
         PR
FCONN    DC    CL12'CONNECT'
FDISC    DC    CL12'DISCONNECT'
SSID     DC    CL4'DSN1'
TECB     DC    F'0'
SECB     DC    F'0'
RIBP     DC    A(0)
RC       DC    F'0'
RS       DC    F'0'
PL       DS    8A
SAVE     DS    18F
         LTORG
         END   M09A01
