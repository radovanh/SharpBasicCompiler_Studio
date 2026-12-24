' sidefall.bas -- falling-block puzzle prototype with HORIZONTAL gravity (PC-G850).
' Playfield 15 columns (x, the gravity axis) x 6 rows (y) = 120 x 48 px at the left of
' the LCD. Every block is 7x7 px on an 8 px pitch (1 px gap). Pieces appear on the
' left and fall to the RIGHT; the stack grows from the right wall. A column (6 cells
' tall) that is full is removed, and everything left of it moves one cell right.
' Right of the field: score (SMALL font), and the next piece as 3x3 boxes.
' Keys: UP/DOWN (or 8/2) move the piece, SPACE rotates, RIGHT (or 6) soft drop (hold),
'       ENTER drops the piece at once, CLS quits.
$NOFLOAT

CONST FW = 15, FH = 6, PITCH = 8, NPIECE = 7
CONST SPAWNX = 0, SPAWNY = 1
CONST PVX = FW * PITCH + 8, PVY = 16        ' next-piece preview: 3x3 boxes, 4 px pitch
DIM BD(FW * FH - 1) AS BYTE                 ' board, index x * FH + y, 0 = empty
DIM PCX(NPIECE * 16 - 1) AS BYTE, PCY(NPIECE * 16 - 1) AS BYTE  ' piece, rotation, cell

' ---- piece tables: 4 rotations (x,y) -> (3-y, x) in a 4x4 box ----
FOR P = 0 TO NPIECE - 1
  FOR K = 0 TO 3
    READ PCX(P * 16 + K), PCY(P * 16 + K)
  NEXT K
  FOR R = 1 TO 3
    FOR K = 0 TO 3
      PCX(P * 16 + R * 4 + K) = 3 - PCY(P * 16 + R * 4 - 4 + K)
      PCY(P * 16 + R * 4 + K) = PCX(P * 16 + R * 4 - 4 + K)
    NEXT K
  NEXT R
NEXT P
' I, O, T, S, Z, J, L (x along the gravity, y across)
DATA 0,1, 1,1, 2,1, 3,1
DATA 1,1, 2,1, 1,2, 2,2
DATA 0,1, 1,1, 2,1, 1,2
DATA 1,1, 2,1, 0,2, 1,2
DATA 0,1, 1,1, 1,2, 2,2
DATA 0,1, 1,1, 2,1, 2,2
DATA 0,1, 1,1, 2,1, 0,2

RANDOMIZE
CLS
LOCATE 9, 2 : PRINT "SIDEFALL"
LOCATE 4, 4 : PRINT "PRESS A KEY TO START"
GOSUB PRESSKEY

DO
  ' ================= a new game =================
  FOR I = 0 TO FW * FH - 1 : BD(I) = 0 : NEXT I
  SCORE = 0 : LINES = 0 : GRAV = 12 : DEAD = 0 : QUIT = 0
  CLS
  LINE (FW * PITCH, 0)-(FW * PITCH, 47)
  GOSUB SHOWSCORE
  NP = RND(NPIECE) - 1
  GOSUB NEWPIECE
  IF DEAD THEN EXIT DO

  DO
    GOSUB ERASEP
    ' ---- input ----
    IF KEYPRESS(K_UP) OR KEYPRESS(K_8) THEN NY = OY - 1 : GOSUB TRYMOVE
    IF KEYPRESS(K_DOWN) OR KEYPRESS(K_2) THEN NY = OY + 1 : GOSUB TRYMOVE
    IF KEYPRESS(K_SPACE) THEN GOSUB ROTATE
    IF KEY(K_CLS) THEN QUIT = -1
    HARD = 0
    IF KEYPRESS(K_RETURN) THEN HARD = -1

    ' ---- gravity: one cell to the right every GRAV frames (every frame when RIGHT is held) ----
    FC = FC + 1
    LANDED = 0
    IF HARD THEN
      DO
        OX = OX + 1 : GOSUB FITS
        IF NOT OKF THEN OX = OX - 1 : EXIT DO
      LOOP
      LANDED = -1
    ELSEIF FC >= GRAV OR KEY(K_RIGHT) OR KEY(K_6) THEN
      FC = 0
      OX = OX + 1 : GOSUB FITS
      IF NOT OKF THEN OX = OX - 1 : LANDED = -1
    END IF
    GOSUB DRAWP

    IF LANDED THEN
      GOSUB LOCK
      GOSUB CLEARCOLS
      GOSUB NEWPIECE
    END IF
    DELAY 30
  LOOP UNTIL DEAD OR QUIT

  IF QUIT THEN EXIT DO
  GFXPRINT SMALL, FW * PITCH + 2, 36, "END", OPAQUE
  GOSUB PRESSKEY
LOOP
END

' ---- does piece CP, rotation CR at (OX,OY) fit? -> OKF ----
FITS:
  OKF = -1
  B = (CP * 4 + CR) * 4
  FOR K = 0 TO 3
    X = OX + PCX(B + K) : Y = OY + PCY(B + K)
    IF X < 0 OR X >= FW OR Y < 0 OR Y >= FH THEN OKF = 0 : EXIT FOR
    IF BD(X * FH + Y) THEN OKF = 0 : EXIT FOR
  NEXT K
  RETURN

' ---- move to row NY if it fits ----
TRYMOVE:
  SY = OY : OY = NY : GOSUB FITS
  IF NOT OKF THEN OY = SY
  RETURN

' ---- rotate; try a few sideways / backwards kicks ----
ROTATE:
  SR = CR : SXX = OX : SY = OY
  CR = (CR + 1) AND 3
  FOR KX = 0 TO -1 STEP -1
    FOR KY = 0 TO 4
      OX = SXX + KX
      IF KY = 0 THEN OY = SY
      IF KY = 1 THEN OY = SY - 1
      IF KY = 2 THEN OY = SY + 1
      IF KY = 3 THEN OY = SY - 2
      IF KY = 4 THEN OY = SY + 2
      GOSUB FITS
      IF OKF THEN RETURN
    NEXT KY
  NEXT KX
  CR = SR : OX = SXX : OY = SY
  RETURN

' ---- draw / erase the falling piece ----
DRAWP:
  B = (CP * 4 + CR) * 4
  FOR K = 0 TO 3
    CX = (OX + PCX(B + K)) * PITCH : CY = (OY + PCY(B + K)) * PITCH
    LINE (CX, CY)-(CX + 6, CY + 6), , BF
  NEXT K
  RETURN

ERASEP:
  B = (CP * 4 + CR) * 4
  FOR K = 0 TO 3
    CX = (OX + PCX(B + K)) * PITCH : CY = (OY + PCY(B + K)) * PITCH
    LINE (CX, CY)-(CX + 6, CY + 6), R, BF
  NEXT K
  RETURN

' ---- write the piece into the board ----
LOCK:
  B = (CP * 4 + CR) * 4
  FOR K = 0 TO 3
    BD((OX + PCX(B + K)) * FH + OY + PCY(B + K)) = 1
  NEXT K
  SCORE = SCORE + 1
  RETURN

' ---- remove full columns; blocks left of one shift a cell right ----
CLEARCOLS:
  NCLR = 0
  X = FW - 1
  DO WHILE X >= 0
    FULL = -1
    FOR Y = 0 TO FH - 1
      IF BD(X * FH + Y) = 0 THEN FULL = 0 : EXIT FOR
    NEXT Y
    IF FULL THEN
      FOR XX = X TO 1 STEP -1
        FOR Y = 0 TO FH - 1
          BD(XX * FH + Y) = BD((XX - 1) * FH + Y)
        NEXT Y
      NEXT XX
      FOR Y = 0 TO FH - 1 : BD(Y) = 0 : NEXT Y
      NCLR = NCLR + 1
    ELSE
      X = X - 1
    END IF
  LOOP
  IF NCLR > 0 THEN
    SCORE = SCORE + NCLR * NCLR * 10
    LINES = LINES + NCLR
    GRAV = 12 - LINES \ 4
    IF GRAV < 2 THEN GRAV = 2
    GOSUB REDRAW
  END IF
  IF SCORE > 999 THEN SCORE = 999
  GOSUB SHOWSCORE
  RETURN

' ---- redraw the whole field from the board ----
REDRAW:
  LINE (0, 0)-(FW * PITCH - 1, 47), R, BF
  FOR X = 0 TO FW - 1
    FOR Y = 0 TO FH - 1
      IF BD(X * FH + Y) THEN
        CX = X * PITCH : CY = Y * PITCH
        LINE (CX, CY)-(CX + 6, CY + 6), , BF
      END IF
    NEXT Y
  NEXT X
  RETURN

' ---- the next piece becomes current; pick and show a new next piece ----
NEWPIECE:
  CP = NP : CR = 0 : OX = SPAWNX : OY = SPAWNY : FC = 0
  NP = RND(NPIECE) - 1
  LINE (PVX, PVY)-(PVX + 15, PVY + 15), R, BF
  B = NP * 16
  FOR K = 0 TO 3
    CX = PVX + PCX(B + K) * 4 : CY = PVY + PCY(B + K) * 4
    LINE (CX, CY)-(CX + 2, CY + 2), , BF
  NEXT K
  GOSUB FITS
  IF NOT OKF THEN DEAD = -1
  GOSUB DRAWP
  RETURN

SHOWSCORE:
  GFXPRINT SMALL, FW * PITCH + 2, 2, SCORE, OPAQUE
  RETURN

PRESSKEY:
  DO : LOOP UNTIL INKEY$ = ""
  DO : LOOP WHILE INKEY$ = ""
  RETURN
