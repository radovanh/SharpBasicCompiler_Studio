' sfx_demo.bas -- the nine sound effects of SFX (SN1, SPEC 21.6.1).
' Keys 1..9 play the effect with that number (SFX n, the number form: any INTEGER
' expression), S and E play SHOOT and EXPLOSION by name (SFX SHOOT, SFX EXPLOSION),
' SPACE quits. SFX is blocking: the program waits until the effect has ended (GAMEOVER
' takes about 3 seconds, EXPLOSION 2, LEVELUP 1; SHOOT, HIT and BLIP are a game-loop
' sized 15 to 30 ms). The name of the effect is shown before it sounds.
' A named effect links only its own data; this program uses the number form, which
' links all nine (about 255 bytes).

CLS
LOCATE 0, 0 : PRINT "SFX DEMO  SPACE quits  ";
LOCATE 0, 1 : PRINT "1 SHOOT     6 BLIP";
LOCATE 0, 2 : PRINT "2 EXPLOSION 7 BONUS";
LOCATE 0, 3 : PRINT "3 PICKUP    8 HIT";
LOCATE 0, 4 : PRINT "4 LEVELUP   9 PLAYERHIT";
LOCATE 0, 5 : PRINT "5 GAMEOVER  S E by name";

DO
  K$ = INKEY$
  IF K$ = " " THEN EXIT DO
  IF K$ = "S" OR K$ = "s" THEN
    LOCATE 0, 0 : PRINT "SFX SHOOT            ";
    SFX SHOOT
  ELSEIF K$ = "E" OR K$ = "e" THEN
    LOCATE 0, 0 : PRINT "SFX EXPLOSION        ";
    SFX EXPLOSION
  ELSEIF LEN(K$) = 1 THEN
    N% = ASC(K$) - 48
    IF N% >= 1 AND N% <= 9 THEN
      LOCATE 0, 0 : PRINT "SFX "; N%; "                ";
      SFX N%
    END IF
  END IF
LOOP

CLS
PRINT "BYE"
