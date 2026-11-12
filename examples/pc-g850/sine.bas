$TARGET PC-G850
$FONTSET NORMAL ROM
' sine.bas -- SINGLE (M4) demo: a sine and a cosine curve, then a few values.
' Angles are in degrees (the default; RADIAN / GRAD change it).
' Any key ends the program.
CLS
FOR X = 0 TO 143
  A! = X * 2.5                              ' 0..357.5 degrees across the screen
  PSET (X, 23 - CINT(SIN(A!) * 20))
  PSET (X, 23 - CINT(COS(A!) * 20))
NEXT
LINE (0, 23)-(143, 23)
LOCATE 0, 0 : PRINT "SIN COS"
K$ = INKEY$
DO : K$ = INKEY$ : LOOP UNTIL K$ <> ""
CLS
PRINT "SQR(2) ="; SQR(2)
PRINT "PI     ="; PI
R! = 2.5 : PRINT "AREA R=2.5:"; PI * R! ^ 2
PRINT "1/3    ="; 1 / 3
PRINT "2^-10  ="; 2 ^ -10
DO : LOOP UNTIL INKEY$ = ""                 ' let go of the first key
DO : K$ = INKEY$ : LOOP UNTIL K$ <> ""
