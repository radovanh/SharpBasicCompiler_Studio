' graphics.bas -- section 6: drawing, a small animation and sound (README "Graphics and text").
' Everything is drawn into a screen buffer that is sent to the LCD at the sync points
' (after PRINT and CLS, before INKEY$, BEEP, DELAY and WAIT), so text and graphics share
' one picture and never erase each other.

CONST NNOTES = 4, FRAMES = 50

SUB DemoGraphics
    CLS
    ' PSET (x, y) sets one pixel; (0, 0) is the top left corner, the screen is 144 x 48.
    FOR x% = 2 TO 30 STEP 4
        PSET (x%, 2)
    NEXT x%

    ' LINE (x1, y1)-(x2, y2) draws a line. After the comma comes an optional mode letter,
    ' S (set, the default), R (reset) or X (xor), then B for a box outline or BF filled.
    LINE (2, 6) - (30, 20)
    LINE (36, 6) - (60, 20),, B
    LINE (66, 6) - (90, 20),, BF
    LINE (70, 10) - (86, 16), X, BF         ' XOR flips what it covers: a hole in the box

    ' CIRCLE (x, y), r draws a circle. PAINT (x, y), n floods the region around a point
    ' with pattern n (1 to 7, as in ROM BASIC) up to the nearest set pixels.
    CIRCLE (116, 13), 12
    PAINT (116, 13), 5

    ' GCURSOR (x, y) then GPRINT writes bytes straight to the LCD as 8-pixel-high columns
    ' (bit 0 on top, y is the bottom pixel). Hex pairs are one column each: a smiley.
    GCURSOR (4, 31)
    GPRINT "3C4295A1A195423C"
    LOCATE 8, 4 : PRINT "SET BOX FILL XOR";
    More 1, 3

    ' ---- a bouncing ball ----
    ' The loop draws the ball, waits, erases it with the reset mode (R) and moves it.
    ' DELAY ms pauses for a number of milliseconds. The keys change the speed while it
    ' runs: INKEY$ returns "" when nothing is pressed.
    LINE (0, 0) - (143, 39),, B
    LOCATE 0, 5 : PRINT "4/6 SPEED  SPACE=SKIP";
    x% = 20 : y% = 12 : dx% = 3 : dy% = 2 : d% = 10
    FOR f% = 1 TO FRAMES
        CIRCLE (x%, y%), 3
        DELAY d%
        CIRCLE (x%, y%), 3, R
        x% = x% + dx%
        y% = y% + dy%
        IF x% < 5 OR x% > 138 THEN dx% = -dx% : x% = x% + dx%
        IF y% < 5 OR y% > 34 THEN dy% = -dy% : y% = y% + dy%
        k$ = INKEY$
        SELECT CASE k$
            CASE "6" : IF d% > 2 THEN d% = d% - 4
            CASE "4" : IF d% < 60 THEN d% = d% + 4
            CASE " " : EXIT FOR
        END SELECT
    NEXT f%
    CLS

    ' ---- a melody ----
    ' BEEP count, tone, length: tone 0..255 (smaller is higher), length in ticks.
    ' DATA/READ walks along the notes, RESTORE rewinds.
    ' As on the Sharp, WAIT n makes every PRINT pause n/64 s afterwards (WAIT 0 turns that
    ' off again, a bare WAIT would wait for a key): the notes appear one by one.
    RESTORE Notes
    WAIT 10
    PRINT "BEEP MELODY"
    FOR i% = 1 TO NNOTES
        READ tn%
        PRINT "NOTE "; i%; " TONE "; tn%
        BEEP 1, tn%, 20
    NEXT i%
    WAIT 0
    Finish 6
    EXIT SUB

Notes:
    DATA 30, 24, 20, 15
END SUB
