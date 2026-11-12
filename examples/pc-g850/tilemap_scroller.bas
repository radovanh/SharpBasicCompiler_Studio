$FONTSET BIG, DIGITS
' tilemap_scroller.bas -- SBC example: TILEMAP, DRAWMAP, MAPTILE, MAPSET and a sprite on a scrolling level.
' A TILEMAP is w x h cells of 8x8 tiles; each ROW character is drawn with the SPRITE named in a TILE line
' ('.' and ' ' are blank). DRAWMAP Level, mx, my draws the part of the map whose top-left pixel is (mx, my),
' so a smooth scroll is just a growing mx; it replaces the whole picture, so no background is saved.
' Frame: DRAWMAP, then the sprites on top, then GFLUSH. MAPTILE(Level, tx, ty) reads a cell (the character
' code, 0 outside the map); MAPSET changes one: the coins are picked up by overwriting them with '.'.
' The keys A and D change the speed, SPACE ends the program.
' The level LOOPS without a seam: it is 48 cells wide but its last 18 columns repeat the first 18, so the
' picture at mx = 240 (30 cells) is the picture at mx = 0 and wrapping mx by 240 shows no jump. A coin has a
' twin 30 cells away, and the twin is picked up with it, so the level looks the same after the wrap.
TILEMAP Level, 48, 6
    TILE "#", Brick
    TILE "o", Coin
    TILE "^", Spike
    ROW "################################################"
    ROW "..o.....o......o.......o...o....o.....o......o.."
    ROW "....##.......o.....^...##.........##.......o...."
    ROW ".o.......o.......^.......o.....o.......o.......^"
    ROW "......^......##.......o.....^.......^......##..."
    ROW "################################################"
END TILEMAP

CONST PERIOD = 240                     ' 30 cells: the level repeats after this many pixels
OPTION BGSLOTS 1
mx% = 0 : v% = 1 : score% = 0 : y% = 28 : sd% = 1
DO
    DRAWMAP Level, mx%, 0
    ' the ship flies at x = 30 on the screen: the cell under its centre
    tx% = (mx% + 34) \ 8
    ty% = (y% + 4) \ 8
    IF MAPTILE(Level, tx%, ty%) = ASC("o") THEN
        MAPSET Level, tx%, ty%, ASC(".")
        IF tx% >= 30 THEN MAPSET Level, tx% - 30, ty%, ASC(".")
        IF tx% < 18 THEN MAPSET Level, tx% + 30, ty%, ASC(".")
        score% = score% + 1
    END IF
    y% = y% + sd%
    IF y% < 10 OR y% > 30 THEN sd% = -sd% : y% = y% + sd% + sd%
    PUTSPRITE Ship, 30, y%, MASK
    GFXPRINT BIG, 2, 0, RIGHT$("000" + STR$(score%), 3), OPAQUE
    mx% = mx% + v%
    IF mx% >= PERIOD THEN mx% = mx% - PERIOD
    k$ = INKEY$
    IF k$ = "A" THEN IF v% > 1 THEN v% = v% - 1
    IF k$ = "D" THEN IF v% < 6 THEN v% = v% + 1
    GFLUSH
LOOP WHILE k$ <> " "
END

SPRITE Brick, 8, 8
    ROW "########"
    ROW "#.#..#.#"
    ROW "##.##.##"
    ROW "#..##..#"
    ROW "#..##..#"
    ROW "##.##.##"
    ROW "#.#..#.#"
    ROW "########"
END SPRITE

SPRITE Coin, 8, 8
    ROW "..####.."
    ROW ".#....#."
    ROW "#..##..#"
    ROW "#.#..#.#"
    ROW "#.#..#.#"
    ROW "#..##..#"
    ROW ".#....#."
    ROW "..####.."
END SPRITE

SPRITE Spike, 8, 8
    ROW "........"
    ROW "........"
    ROW "...##..."
    ROW "...##..."
    ROW "..####.."
    ROW "..####.."
    ROW ".######."
    ROW "########"
END SPRITE

SPRITE Ship, 16, 8
    ROW "................"
    ROW "......oooo......"
    ROW "...ooo####ooo..."
    ROW "..o##########o.."
    ROW "..o##########o.."
    ROW "...ooo####ooo..."
    ROW "......oooo......"
    ROW "................"
END SPRITE
