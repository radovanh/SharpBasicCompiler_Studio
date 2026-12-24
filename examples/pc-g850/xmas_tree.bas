' xmas_tree.bas -- SBC example for the PC-G850: a Christmas tree that scrolls down the screen, with twinkling
' sparkles, blinking baubles and falling snow.
' The tree is never stored as a picture. Each frame the middle window (x 32..111) is scrolled one pixel down with
' SCROLL and the one new row at the top is computed (DrawRow): a gap, the trunk, three tiers, a gap, the star. The
' first row made ends up lowest, so the tree comes in from the top trunk first and the star last, then it repeats.
' Three kinds of moving things are drawn on top of the picture and taken off again before every SCROLL:
'   sparkles  small XOR shapes that ride down with the tree (the XOR is undone by drawing it again)
'   baubles   8x8 MASK sprites (ball / ring frames, so they blink) that ride down with the tree; SAVEBG / RESTBG
'             keep the tree under them
'   snow      single XOR pixels that fall by 1..3 pixels a frame over the whole screen, faster than the tree
' The order is always: take off snow and sparkles, take off baubles, SCROLL, new row, put on baubles, then sparkles
' and snow (so the layers nest). The side columns (x 0..31 and 112..143) are outside the scroll window, so the
' greeting stays still. Any key ends the program.
$TARGET PC-G850
$NOFLOAT
OPTION BGSLOTS 8
CONST CX = 72          ' tree centre x
CONST GAP = 16         ' blank rows between two trees
CONST CYCLE = 86       ' GAP + 6 trunk + 54 tiers + 1 air + 9 star
CONST NS = 12          ' sparkle slots
CONST NB = 8           ' bauble slots (= BGSLOTS)
CONST NF = 14          ' snowflakes
CONST DELAYMS = 25
DIM SHARED sx%(NS), sy%(NS), sp%(NS)      ' sparkle x, y, phase; sy < -50 = free slot
DIM SHARED bx%(NB), by%(NB), bp%(NB), bv%(NB)   ' bauble centre x, y, phase, drawn flag; by < -50 = free slot
DIM SHARED fx%(NF), fy%(NF), fs%(NF)      ' flake x, y, speed
DIM SHARED star%(9)

FOR i% = 0 TO 8
    READ star%(i%)
NEXT i%
DATA 0, 0, 1, 1, 6, 3, 2, 3, 3          ' star half widths, top row first

FOR i% = 0 TO NS - 1
    sy%(i%) = -100
NEXT i%
FOR i% = 0 TO NB - 1
    by%(i%) = -100
NEXT i%
RANDOMIZE
FOR i% = 0 TO NF - 1
    fx%(i%) = RND(144) - 1
    fy%(i%) = RND(48) - 1
    fs%(i%) = RND(3)
NEXT i%
CLS
GFXPRINT SMALL, 2, 20, "MERRY"
GFXPRINT SMALL, 118, 20, "XMAS"
k% = GAP        ' start right at the trunk, not in the gap
DO
    ' 1. take everything off, outermost layer first
    FOR i% = 0 TO NF - 1
        PSET (fx%(i%), fy%(i%)), X
    NEXT i%
    FOR i% = 0 TO NS - 1
        IF sy%(i%) > -50 THEN Spark sx%(i%), sy%(i%), sp%(i%)
    NEXT i%
    FOR i% = NB - 1 TO 0 STEP -1
        IF bv%(i%) <> 0 THEN
            RESTBG i%
            bv%(i%) = 0
        END IF
    NEXT i%
    ' 2. the tree one pixel down; the top row is blank, draw it
    SCROLL 0, 1, (32, 0)-(111, 47)
    DrawRow k%
    k% = k% + 1
    IF k% >= CYCLE THEN k% = 0
    ' 3. move the baubles and put them on
    FOR i% = 0 TO NB - 1
        IF by%(i%) > -50 THEN
            by%(i%) = by%(i%) + 1
            bp%(i%) = bp%(i%) + 1
            IF by%(i%) > 50 THEN
                by%(i%) = -100
            ELSEIF by%(i%) >= 3 THEN
                SAVEBG i%, bx%(i%) - 3, by%(i%) - 3, Ball
                PUTSPRITE Ball, bx%(i%) - 3, by%(i%) - 3, (bp%(i%) \ 7) AND 1, MASK
                bv%(i%) = 1
            END IF
        END IF
    NEXT i%
    ' 4. move the sparkles, advance the twinkle, put them back
    FOR i% = 0 TO NS - 1
        IF sy%(i%) > -50 THEN
            sy%(i%) = sy%(i%) + 1
            sp%(i%) = sp%(i%) + 1
            IF sy%(i%) > 47 THEN
                sy%(i%) = -100
            ELSE
                Spark sx%(i%), sy%(i%), sp%(i%)
            END IF
        END IF
    NEXT i%
    ' 5. the snow falls; a flake that leaves at the bottom starts again at the top
    FOR i% = 0 TO NF - 1
        fy%(i%) = fy%(i%) + fs%(i%)
        IF fy%(i%) > 47 THEN
            fy%(i%) = 0
            fx%(i%) = RND(144) - 1
            fs%(i%) = RND(3)
        ELSEIF RND(6) = 1 THEN
            fx%(i%) = fx%(i%) + RND(3) - 2
            IF fx%(i%) < 0 THEN fx%(i%) = 0
            IF fx%(i%) > 143 THEN fx%(i%) = 143
        END IF
        PSET (fx%(i%), fy%(i%)), X
    NEXT i%
    GFLUSH
    DELAY DELAYMS, NOFLUSH
LOOP WHILE INKEY$ = ""
END

' Phase p: the twinkle shape is (p \ 2) AND 7: nothing, dot, small plus, big plus, small plus, dot, nothing, nothing.
SUB Spark(x%, y%, p%)
    s% = (p% \ 2) AND 7
    IF s% = 0 OR s% > 5 THEN EXIT SUB
    PSET (x%, y%), X
    IF s% = 1 OR s% = 5 THEN EXIT SUB
    PSET (x% - 1, y%), X
    PSET (x% + 1, y%), X
    PSET (x%, y% - 1), X
    PSET (x%, y% + 1), X
    IF s% = 3 THEN
        PSET (x% - 2, y%), X
        PSET (x% + 2, y%), X
        PSET (x%, y% - 2), X
        PSET (x%, y% + 2), X
    END IF
END SUB

' New row k% of the cycle at y = 0.
SUB DrawRow(k%)
    kk% = k% - GAP
    IF kk% < 0 THEN EXIT SUB
    IF kk% < 6 THEN
        LINE (CX - 2, 0)-(CX + 2, 0)
        EXIT SUB
    END IF
    IF kk% >= 60 THEN
        IF kk% < 61 THEN EXIT SUB                 ' one row of air between the tree top and the star
        hw% = star%(69 - kk%)
        LINE (CX - hw%, 0)-(CX + hw%, 0)
        IF kk% = 64 THEN SpawnSpark CX
        EXIT SUB
    END IF
    t% = kk% - 6
    tier% = t% \ 18
    j% = t% MOD 18
    hm% = 22 - tier% * 5
    hw% = hm% - (j% * (hm% - 3)) \ 17
    x1% = CX - hw%
    IF ((x1% + k%) AND 1) = 0 THEN
        LINE (x1%, 0)-(CX + hw%, 0), S, 43690
    ELSE
        LINE (x1%, 0)-(CX + hw%, 0), S, 21845
    END IF
    PSET (x1%, 0)
    PSET (CX + hw%, 0)
    IF j% = 0 THEN LINE (x1%, 0)-(CX + hw%, 0)           ' a bright lower hem for every tier
    IF hw% >= 3 AND RND(6) = 1 THEN SpawnSpark x1% - 1 + RND(2 * hw% + 1)
    ' a bauble only where the rows above it (narrower by about 1 pixel per row) still hold the whole ball
    IF hw% >= 10 AND RND(5) = 1 THEN SpawnBauble CX - (hw% - 7) - 1 + RND(2 * (hw% - 7) + 1)
END SUB

SUB SpawnSpark(x%)
    FOR i% = 0 TO NS - 1
        IF sy%(i%) < -50 THEN
            sx%(i%) = x%
            sy%(i%) = -1                 ' one step above the new row: the main loop moves it onto it
            sp%(i%) = RND(16)
            EXIT SUB
        END IF
    NEXT i%
END SUB

' A bauble starts hidden at the new row (by = -1) and shows once it is 3 rows down, when the rows above it exist.
SUB SpawnBauble(x%)
    ' keep clear of the other baubles: at least 9 pixels away across or down (a ball is 6 wide and tall)
    FOR i% = 0 TO NB - 1
        IF by%(i%) > -50 THEN
            IF ABS(bx%(i%) - x%) < 9 AND by%(i%) < 8 THEN EXIT SUB
        END IF
    NEXT i%
    FOR i% = 0 TO NB - 1
        IF by%(i%) < -50 THEN
            bx%(i%) = x%
            by%(i%) = -1
            bp%(i%) = RND(14)
            EXIT SUB
        END IF
    NEXT i%
END SUB

SPRITE Ball, 8, 8, FRAMES 2
    ROW "........"
    ROW "..oooo.."
    ROW ".oo##oo."
    ROW ".o####o."
    ROW ".o####o."
    ROW ".oo##oo."
    ROW "..oooo.."
    ROW "........"
    FRAME
    ROW "........"
    ROW "..oooo.."
    ROW ".oo##oo."
    ROW ".o#oo#o."
    ROW ".o#oo#o."
    ROW ".oo##oo."
    ROW "..oooo.."
    ROW "........"
END SPRITE
