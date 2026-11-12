' scroll_landscape.bas -- SBC example: SCROLL on windows, a WRAP star band and a sprite over a moving background.
' SCROLL dx, dy [, (x1, y1)-(x2, y2)] [, WRAP] moves the picture in the VRAM buffer by dx, dy pixels (a pixel at
' (x, y) goes to (x + dx, y + dy)); the pixels that leave the window are gone, or with WRAP they come back on the
' other side. What the move leaves blank is drawn by the program: here one terrain column at the right edge.
' The picture has three layers:
'   pixel rows 0..15   the score (GFXPRINT BIG, two text rows), outside every window, so it never moves
'   pixel rows 16..23  stars, a window of its own scrolled with WRAP once every 4 frames (a slow band)
'   pixel rows 24..47  terrain, scrolled one pixel per frame, a new column drawn at x = 143
' The ship is a MASK sprite. SCROLL moves everything in the buffer, so a frame runs in this order: take the sprite
' off (RESTBG), SCROLL, draw the new edge, put the sprite on (SAVEBG, PUTSPRITE), GFLUSH. SPACE ends the program.
OPTION BGSLOTS 1
CONST TOP = 24
n% = 0 : f% = 0 : score% = 0 : sy% = 30 : sd% = 1
CLS
FOR i% = 1 TO 16
    PSET ((i% * 37) MOD 144, 16 + (i% * 5) MOD 8)
NEXT i%
FOR x% = 0 TO 143
    LINE (x%, 47 - Height(x%))-(x%, 47)
NEXT x%
n% = 143
GFXPRINT BIG, 2, 0, "0000", OPAQUE
SAVEBG 0, 20, sy%, Ship
DO
    RESTBG 0
    SCROLL -1, 0, (0, TOP)-(143, 47)
    n% = n% + 1
    LINE (143, 47 - Height(n%))-(143, 47)
    IF n% MOD 4 = 0 THEN SCROLL -1, 0, (0, 16)-(143, 23), WRAP
    sy% = sy% + sd%
    IF sy% < 17 OR sy% > 31 THEN sd% = -sd% : sy% = sy% + sd% + sd%
    SAVEBG 0, 20, sy%, Ship
    PUTSPRITE Ship, 20, sy%, MASK
    f% = f% + 1
    IF f% MOD 8 = 0 THEN
        score% = score% + 1
        GFXPRINT BIG, 2, 0, RIGHT$("0000" + STR$(score%), 4), OPAQUE
    END IF
    GFLUSH
LOOP WHILE INKEY$ <> " "
END

FUNCTION Height(n) AS INTEGER
    Height = 6 + ABS((n MOD 56) - 28) \ 2
END FUNCTION

SPRITE Ship, 16, 8
    ROW "................"
    ROW "......oooo......"
    ROW "...ooo####ooo..."
    ROW "oo############oo"
    ROW "o##############o"
    ROW "oo############oo"
    ROW "...ooo####ooo..."
    ROW "......oooo......"
END SPRITE
