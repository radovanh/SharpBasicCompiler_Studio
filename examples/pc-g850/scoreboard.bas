' scoreboard.bas -- SBC example: GFXPRINT BIG, and GFXPRINT SMALL, over a sprite scene.
' GFXPRINT BIG, x, y, items draws 8x16 text and GFXPRINT SMALL, 5x5 text at a pixel position
' (x across 0..143, y down 0..47); items are strings and integer expressions, separated
' by ";" like PRINT. Letters (either case), digits and the common punctuation exist in both
' fonts; any other character leaves a blank box of the same width (examples\custom_font.bas
' shows how to redefine glyphs and leave sets out). The pen moves 9 (big) or 6 (small)
' pixels per character. Normally only the glyph pixels are drawn and the background shows
' through; ", OPAQUE" replaces the whole box, which is what a number needs when it is
' drawn again over its old value (the score is padded to five digits so the new text
' always covers the old). The ball is a MASK sprite kept clean with SAVEBG / RESTBG; it
' bounces between the score board and the floor. Any key ends the program.
OPTION BGSLOTS 1
CONST FLOOR = 40
S = 0 : HI = 1250 : X = 10 : Y = 30 : DX = 2 : DY = 1 : T = 0
CLS
GFXPRINT SMALL, 2, 1, "SCORE"
GFXPRINT SMALL, 80, 1, "HI-SCORE"
GFXPRINT BIG, 80, 8, RIGHT$("00000" + STR$(HI), 5), OPAQUE
LINE (0, FLOOR)-(143, FLOOR)
GFXPRINT SMALL, 2, 42, "press any key"
SAVEBG 0, X, Y, Ball
DO
    RESTBG 0
    X = X + DX
    Y = Y + DY
    IF X < 1 OR X > 134 THEN DX = -DX : X = X + DX + DX
    IF Y < 26 OR Y > FLOOR - 9 THEN DY = -DY : Y = Y + DY + DY
    SAVEBG 0, X, Y, Ball
    PUTSPRITE Ball, X, Y, MASK
    T = T + 1
    IF T MOD 4 = 0 THEN
        S = S + 10
        IF S > HI THEN HI = S : GFXPRINT BIG, 80, 8, RIGHT$("00000" + STR$(HI), 5), OPAQUE
        GFXPRINT BIG, 2, 8, RIGHT$("00000" + STR$(S), 5), OPAQUE
    END IF
    GFLUSH
    DELAY 30
LOOP WHILE INKEY$ = ""
END

SPRITE Ball, 8, 8
    ROW "..oooo.."
    ROW ".o####o."
    ROW "o##oo##o"
    ROW "o#o##o#o"
    ROW "o#o##o#o"
    ROW "o##oo##o"
    ROW ".o####o."
    ROW "..oooo.."
END SPRITE
