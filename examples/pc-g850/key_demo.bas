' key_demo.bas -- KEY and KEYPRESS (K1, SPEC 21.7).
' INKEY$ returns one key per call, so a ship cannot move and fire in the same frame.
' KEY(code) is true while that key is down, whatever else is down: hold LEFT or RIGHT
' and press SPACE at the same time. KEYPRESS(code) is true once per press: P pauses and
' resumes, and holding P does not flip it again and again. Q quits.
' The key codes are the predefined constants K_LEFT, K_RIGHT, K_FIRE (= K_SPACE),
' K_P, K_Q, ... (README, "Keys").
' KEY does not flush the screen like INKEY$ does; this text-only program prints directly.

CLS
LOCATE 0, 0 : PRINT "<> move SPC fire P Q";
x% = 10 : by% = 0 : bx% = 0 : paused% = 0

DO
  IF KEYPRESS(K_P) THEN
    paused% = NOT paused%
    LOCATE 0, 1
    IF paused% THEN PRINT "PAUSED" ELSE PRINT "      ";
  END IF
  IF KEY(K_Q) THEN EXIT DO
  IF paused% = 0 THEN
    LOCATE x%, 5 : PRINT " ";
    IF KEY(K_LEFT) AND x% > 0 THEN x% = x% - 1
    IF KEY(K_RIGHT) AND x% < 23 THEN x% = x% + 1
    IF KEY(K_FIRE) AND by% = 0 THEN bx% = x% : by% = 4
    IF by% > 0 THEN
      LOCATE bx%, by% : PRINT " ";
      by% = by% - 1
      IF by% >= 2 THEN LOCATE bx%, by% : PRINT "|"; ELSE by% = 0
    END IF
    LOCATE x%, 5 : PRINT "A";
  END IF
  DELAY 60
LOOP

CLS
PRINT "BYE"
