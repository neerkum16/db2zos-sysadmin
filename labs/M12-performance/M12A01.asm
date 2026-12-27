*---------------------------------------------------------------------*
* M12A01: ISSUE A DB2 COMMAND THROUGH IFI AND PRINT THE REPLY.        *
* COMMAND TEXT IS THE EXEC PARM. CHANGE DSN1. NOT REENTRANT.         *
*---------------------------------------------------------------------*
M12A01   CSECT
M12A01   AMODE 31
M12A01   RMODE 24
         BAKR  14,0
         LR    12,15
         USING M12A01,12
         LA    13,SAVE
         L     2,0(,1)             ADDRESS OF PARM
         LH    3,0(,2)             PARM LENGTH
         CH    3,=H'1'
         BL    NOPARM
         CH    3,=H'100'
         BH    NOPARM
         LR    4,3
         BCTR  4,0
         EX    4,MOVECMD
         LA    4,4(,3)             COMMAND LENGTH PLUS HEADER
         STH   4,OUTAREA
         OPEN  (SYSPRINT,OUTPUT)
         CALL  DSNALI,(FCONN,SSID,TECB,SECB,RIBP,RC,RS),VL,MF=(E,PL)
         CLC   RC,=F'4'
         BH    FAIL
         CALL  DSNWLI,(FCMD,IFCA,RETAREA,OUTAREA),VL,MF=(E,PL)
         L     4,IFCABM            BYTES MOVED
         LTR   4,4
         BNP   NOOUT
         LA    5,RETAREA+4         FIRST RECORD
LOOP     LH    6,0(5)              RECORD LENGTH, INCLUDES 4
         CH    6,=H'4'
         BNH   DONE
         MVC   LINE,=CL121' '
         LR    7,6
         SH    7,=H'4'             TEXT LENGTH
         CH    7,=H'120'
         BNH   LENOK
         LA    7,120
LENOK    BCTR  7,0
         EX    7,MOVETXT
         PUT   SYSPRINT,LINE
         AR    5,6
         SR    4,6
         BP    LOOP
         B     DONE
NOOUT    WTO   'M12A01 NO OUTPUT FROM COMMAND',ROUTCDE=(11)
DONE     L     8,IFCARC1
         CALL  DSNALI,(FDISC,RC,RS),VL,MF=(E,PL)
         CLOSE (SYSPRINT)
         LR    15,8
         PR
FAIL     WTO   'M12A01 CONNECT FAILED',ROUTCDE=(11)
         CLOSE (SYSPRINT)
         LA    15,12
         PR
NOPARM   WTO   'M12A01 PARM MUST BE 1 TO 100 BYTES',ROUTCDE=(11)
         LA    15,16
         PR
MOVETXT  MVC   LINE+1(0),4(5)
MOVECMD  MVC   OUTAREA+4(0),2(2)
FCONN    DC    CL12'CONNECT'
FDISC    DC    CL12'DISCONNECT'
FCMD     DC    CL8'COMMAND'
SSID     DC    CL4'DSN1'
TECB     DC    F'0'
SECB     DC    F'0'
RIBP     DC    A(0)
RC       DC    F'0'
RS       DC    F'0'
PL       DS    8A
SAVE     DS    18F
* INSTRUMENTATION FACILITY COMMUNICATION AREA (IFCA)
         DS    0F
IFCA     DC    H'180'              LENGTH
         DC    XL2'00'             FLAGS, RESERVED
         DC    CL4'IFCA'           EYE CATCHER
         DC    CL4'M12A'           OWNER
IFCARC1  DC    F'0'                RETURN CODE
IFCARC2  DC    F'0'                REASON CODE
IFCABM   DC    F'0'                BYTES MOVED
         DC    XL156'00'
* COMMAND: LENGTH, ZERO HALFWORD, TEXT
OUTAREA  DC    H'0',H'0',CL100' '
LINE     DS    CL121
SYSPRINT DCB   DDNAME=SYSPRINT,DSORG=PS,MACRF=PM,RECFM=FBA,LRECL=121
         LTORG
* RETURN AREA LAST: ONLY ITS START NEEDS BASE ADDRESSABILITY
RETAREA  DC    F'8192',XL8188'00'
         END   M12A01
