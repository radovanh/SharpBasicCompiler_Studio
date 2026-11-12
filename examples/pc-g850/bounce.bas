' bounce.bas -- SBC M1 smoke test: a bouncing pixel with a trail box,
' a frame counter printed over the graphics, BEEP on each wall hit.
' Text and graphics share the VRAM buffer, so neither erases the other.
CLS
LINE (0,0)-(143,47), , B
X = 10 : Y = 5 : DX = 1 : DY = 1
MAINLOOP:
  PRESET (X, Y)
  X = X + DX : Y = Y + DY
  IF X <= 1 OR X >= 142 THEN DX = -DX : BEEP
  IF Y <= 1 OR Y >= 46 THEN DY = -DY
  PSET (X, Y)
  CIRCLE (72, 24), 10
  LINE (60,40)-(84,44), , BF
  N = N + 1 : LOCATE 1, 1 : PRINT "FRAME "; N;
  DELAY 10
  IF INKEY$ = "" THEN GOTO MAINLOOP
LOCATE 1, 3 : PRINT "BYE"
DELAY 1500
END
