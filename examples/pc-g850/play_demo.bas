' play_demo.bas -- PLAY, a tune from a string (SN2, SPEC 21.6.4).
' Keys 1..4 play a tune, SPACE quits. PLAY is blocking: the program waits until the tune has
' ended (BREAK stops it at the next note). The text is the music macro language of GW-BASIC /
' MSX BASIC: notes A..G (# or + sharp, - flat, then a length and dots), P or R a rest,
' O n octave (O4 A = 440 Hz), < > octave down / up, L n default length, T n tempo.
' The string is read while it plays, so a tune can be put together at run time (tune 4).
$TARGET PC-G850
CLS
LOCATE 0, 0 : PRINT "PLAY DEMO  SPACE quits";
LOCATE 0, 1 : PRINT "1 Scale up and down";
LOCATE 0, 2 : PRINT "2 Ode to Joy";
LOCATE 0, 3 : PRINT "3 Dotted notes, rests";
LOCATE 0, 4 : PRINT "4 Built at run time";
DIM T$ AS STRING * 80
DO
  K$ = INKEY$
  IF K$ = " " THEN EXIT DO
  IF K$ = "1" THEN
    LOCATE 0, 5 : PRINT "T150 L8 O4 C D E F...  ";
    PLAY "T150 L8 O4 C D E F G A B > C < B A G F E D C"
  ELSEIF K$ = "2" THEN
    LOCATE 0, 5 : PRINT "T140 O4 L4 E E F G...  ";
    PLAY "T140 O4 L4 E E F G G F E D C C D E E4. D8 D2"
  ELSEIF K$ = "3" THEN
    LOCATE 0, 5 : PRINT "T100 L8 C. C16 R4 ...  ";
    PLAY "T100 L8 C. C16 R4 E C R G2 > C4. < B16 A16 G2"
  ELSEIF K$ = "4" THEN
    LOCATE 0, 5 : PRINT "an octave run, built   ";
    T$ = "T200 L16 O2 "
    FOR I% = 1 TO 4
      T$ = T$ + "C D E F G A B > "
    NEXT I%
    PLAY T$
  END IF
LOOP

CLS
PRINT "BYE"
