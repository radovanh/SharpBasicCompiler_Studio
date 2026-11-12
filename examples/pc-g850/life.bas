' life.bas -- Conway's Game of Life on a 16 x 8 board that wraps around (F1a).
' The board is one 3-D array, G(plane, x, y): plane CUR is shown and read, the other plane gets the
' next generation, then the two swap roles. Cells are 8 x 6 pixels. 60 generations; SPACE quits.

CONST W = 16, H = 8
DIM G(1, W - 1, H - 1) AS BYTE
CUR = 0

' a glider and a blinker
G(CUR, 1, 0) = 1 : G(CUR, 2, 1) = 1 : G(CUR, 0, 2) = 1 : G(CUR, 1, 2) = 1 : G(CUR, 2, 2) = 1
G(CUR, 10, 5) = 1 : G(CUR, 11, 5) = 1 : G(CUR, 12, 5) = 1

CLS
FOR GEN = 1 TO 60
  NXT = 1 - CUR
  FOR X = 0 TO W - 1
    XL = X - 1 : IF XL < 0 THEN XL = W - 1
    XR = X + 1 : IF XR = W THEN XR = 0
    FOR Y = 0 TO H - 1
      YU = Y - 1 : IF YU < 0 THEN YU = H - 1
      YD = Y + 1 : IF YD = H THEN YD = 0
      N = G(CUR, XL, YU) + G(CUR, X, YU) + G(CUR, XR, YU) + G(CUR, XL, Y) + G(CUR, XR, Y)
      N = N + G(CUR, XL, YD) + G(CUR, X, YD) + G(CUR, XR, YD)
      IF G(CUR, X, Y) THEN
        G(NXT, X, Y) = (N = 2 OR N = 3) AND 1
      ELSE
        G(NXT, X, Y) = (N = 3) AND 1
      END IF
    NEXT
  NEXT
  CUR = NXT
  CLS
  FOR X = 0 TO W - 1
    FOR Y = 0 TO H - 1
      IF G(CUR, X, Y) THEN LINE (X * 8, Y * 6)-(X * 8 + 6, Y * 6 + 4), , BF
    NEXT
  NEXT
  GFLUSH
  IF INKEY$ = " " THEN EXIT FOR
NEXT
