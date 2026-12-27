*---------------------------------------------------------------------*
* M07A01: ISSUE -DISPLAY LOG THROUGH IFI AND PRINT THE REPLY.         *
* CHANGE DSN1 AND THE PLAN NAME. NOT REENTRANT.                       *
*---------------------------------------------------------------------*
M07A01   CSECT
M07A01   AMODE 31
M07A01   RMODE 24
         BAKR  14,0
         LR    12,15
         USING M07A01,12
         LA    13,SAVE
         OPEN  (SYSPRINT,(OUTPUT))
         CALL  DSNALI,(FCONN,SSID,TECB,SECB,RIBP,RC,RS),VL,MF=(E,PL)
         CLC   RC,=F'4'
         BH    FAILCAF
         CALL  DSNALI,(FOPEN,SSID,PLAN,RC,RS),VL,MF=(E,PL)
         CLC   RC,=F'4'
         BH    FAILOPEN
         CALL  DSNWLI,(FCMD,IFCA,RETAREA,OUTAREA),VL,MF=(E,PL)
         CLC   IFCARC1,=F'4'
         BH    FAILIFI
*   WALK THE RETURNED LINES: LENGTH, 2 BYTES, TEXT
         L     3,IFCABM                BYTES RETURNED
         LA    4,RETAREA+4             FIRST RECORD
LOOP     LTR   3,3
         BNP   CLOSEDB2
         SLR   5,5
         ICM   5,3,0(4)                RECORD LENGTH
         LTR   5,5
         BNP   CLOSEDB2
         LR    6,5
         SH    6,=H'4'                 TEXT LENGTH
         BNP   NEXT
         CH    6,=H'132'
         BNH   MOVE
         LA    6,132
MOVE     MVC   LINE,=CL133' '
         BCTR  6,0
         EX    6,MVCTEXT
         PUT   SYSPRINT,LINE
NEXT     AR    4,5
         SR    3,5
         B     LOOP
CLOSEDB2 CALL  DSNALI,(FCLOSE,TOPT,RC,RS),VL,MF=(E,PL)
DISC     CALL  DSNALI,(FDISC,RC,RS),VL,MF=(E,PL)
EXIT     CLOSE (SYSPRINT)
         L     15,MAXRC
         PR
FAILCAF  WTO   'M07A01 CONNECT FAILED',ROUTCDE=(11)
         MVC   MAXRC,=F'8'
         B     EXIT
FAILOPEN WTO   'M07A01 OPEN FAILED',ROUTCDE=(11)
         MVC   MAXRC,=F'8'
         B     DISC
FAILIFI  WTO   'M07A01 IFI COMMAND FAILED',ROUTCDE=(11)
         MVC   MAXRC,=F'8'
         B     CLOSEDB2
MVCTEXT  MVC   LINE+1(0),4(4)
FCONN    DC    CL12'CONNECT'
FOPEN    DC    CL12'OPEN'
FCLOSE   DC    CL12'CLOSE'
FDISC    DC    CL12'DISCONNECT'
TOPT     DC    CL4'SYNC'
SSID     DC    CL4'DSN1'
PLAN     DC    CL8'DSNTEP13'
FCMD     DC    CL8'COMMAND'
TECB     DC    F'0'
SECB     DC    F'0'
RIBP     DC    A(0)
RC       DC    F'0'
RS       DC    F'0'
MAXRC    DC    F'0'
PL       DS    8A
SAVE     DS    18F
*   OUTPUT AREA: LENGTH (TEXT+4), ZEROS, COMMAND
OUTAREA  DC    H'16',H'0',CL12'-DISPLAY LOG'
*   IFCA: 180 BYTES, OFFSETS AS IN DSNDIFCA
IFCA     DS    0F
         DC    H'180',XL2'00'
         DC    CL4'IFCA'
         DC    CL4'CRSE'
IFCARC1  DC    F'0'
IFCARC2  DC    F'0'
IFCABM   DC    F'0'
         DC    XL156'00'
LINE     DC    CL133' '
SYSPRINT DCB   DDNAME=SYSPRINT,DSORG=PS,MACRF=PM,RECFM=FB,             X
               LRECL=133
         LTORG
*   FIRST WORD HOLDS THE AREA LENGTH
RETAREA  DC    F'8192'
         DS    CL8188
         END   M07A01
