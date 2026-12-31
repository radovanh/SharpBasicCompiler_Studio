' newyear2027_night.bas -- New Year 2027 demo for the PC-G850, with editable art: the city is a PICTURE, the fireworks are sprites.
' Fireworks over the city, then the old year turns into NEWYEAR, then the city again, and so on.
' Like newyear2027_sprites.bas, but the city art is stored as it looks at night, so nothing is inverted.
' The PC-1360 has its own version: examples\pc1360\newyear2027_night_1360.bas.
' Build and run:  python -m sbc examples\g850\newyear2027_night.bas --run
' SPACE goes to the numbers at once (for midnight); any other key ends.
'
' The art is at the end of the file. In Studio put the cursor in a PICTURE or SPRITE block and press Ctrl+Shift+S.
'   City            the night city as on the LCD ('#' = dark sky, '.' = lit)
'   Rocket          frame 0 rising straight, frame 1 leaning right (mirrored for left)
'   Star Palm Ring  three 16x16 bursts, 5 frames from the first spark to the last
'   BigTop/Bottom   the LEFT half of a 32x32 burst, mirrored for the right half
' Sprites are drawn with XOR and drawn again to take them off, so the city and stars under them come back.
' Bursts are placed above the roofs: the program reads the roof line from the City picture, so edit it freely.
$TARGET PC-G850
$NOFLOAT

' ---- tune here ---------------------------------------------------------------------------------------------------
CONST NEWYEAR = 2027        ' the year that is coming: the numbers show NEWYEAR - 1 turning into it
CONST NIGHT = 1             ' 1 = light city on a dark screen, 0 = dark on light (inverts the art)
CONST WAITMAX = 8           ' longest pause of a slot before its next rocket (frames)
CONST OVER = 4              ' rows a burst may reach down below the highest roof under it
CONST HOLDFR = 12           ' frames the old year stands before it changes
CONST PARTYFR = 50          ' frames of bursts beside the new year
CONST NF = 3                ' fireworks at the same time
CONST DELAYMS = 60          ' pause after each frame
CONST KINDS = 4             ' 1 star, 2 palm, 3 ring, 4 big
CONST NSTAR = 26            ' stars in the sky
CONST RISE = 8              ' steps of a rocket
CONST SHOWFR = 100          ' frames of the city before the numbers
CONST CELL = 4              ' pixels per dot of a digit (a digit is 5 x 7 dots)
CONST DGAP = 6              ' pixels between digits
CONST MSTEPS = 10           ' steps from the old digit to the new one
CONST MSTEPMS = 90          ' pause after each of them

CONST W = 144               ' the screen
CONST H = 48
CONST LAST = 7              ' last step of a burst
CONST DW = 5 * CELL                                     ' digit width
CONST DX0 = (W - 4 * DW - 3 * DGAP) \ 2                 ' left edge of "2026"
CONST DY0 = (H - 7 * CELL) \ 2
CONST MAXDOT = 24                                       ' most dots one digit may have

DIM SHARED sky(W - 1) AS BYTE                           ' per column: the row of the highest roof
DIM SHARED frm%(LAST)                                   ' burst sprite frame shown at each step of a burst
DIM SHARED st%(NF)                                      ' firework state: 0 waiting, 1 rocket, 2 burst
DIM SHARED k%(NF)                                       ' firework step within the rocket or the burst
DIM SHARED t%(NF)                                       ' frames a waiting firework still waits
DIM SHARED cx%(NF), cy%(NF)                             ' burst centre
DIM SHARED kind%(NF)                                    ' burst kind: 1 star, 2 palm, 3 ring, 4 big
DIM SHARED lx%(NF), ly%(NF)                             ' rocket launch point
DIM SHARED rx%(NF), ry%(NF)                             ' where the rocket is drawn now (to take it off)
DIM SHARED stx%(NSTAR), sty%(NSTAR)                     ' star x, y: kept so a star can twinkle
DIM SHARED glyph%(69)                                   ' digit shapes 0..9, 7 rows each, 5 bits a row
DIM SHARED ax%(MAXDOT), ay%(MAXDOT)                     ' Morph: where each dot of the old digit starts
DIM SHARED bx%(MAXDOT), by%(MAXDOT)                     ' Morph: where that dot ends
DIM SHARED used%(MAXDOT)                                ' Morph: 1 = dot goes to the new digit, 0 = spark
DIM SHARED quit%                                        ' 1 = a key other than SPACE: end the program
DIM SHARED skip%                                        ' 1 = SPACE: leave the city, go to the numbers
DIM SHARED roofs%                                       ' 1 = sky() is filled, no need to scan again

FOR i% = 0 TO LAST
    READ frm%(i%)
NEXT i%
DATA 0, 1, 2, 2, 2, 3, 3, 4

' The big digits. Each line: the digit, then its 7 rows, top row first (16 = left dot, 8, 4, 2, 1 = right dot).
' Only the digits of the two years are needed. For another year, take the comment off the digits it uses.
RESTORE Digits
READ d%
DO WHILE d% >= 0
    FOR r% = 0 TO 6
        READ glyph%(d% * 7 + r%)
    NEXT r%
    READ d%
LOOP
Digits:
DATA 0,   14, 17, 19, 21, 25, 17, 14
' DATA 1,    4, 12,  4,  4,  4,  4, 14
DATA 2,   14, 17,  1,  2,  4,  8, 31
' DATA 3,   31,  2,  4,  2,  1, 17, 14
' DATA 4,    2,  6, 10, 18, 31,  2,  2
' DATA 5,   31, 16, 30,  1,  1, 17, 14
DATA 6,    6,  8, 16, 30, 17, 17, 14
DATA 7,   31,  1,  2,  4,  8,  8,  8
' DATA 8,   14, 17, 17, 14, 17, 17, 14
' DATA 9,   14, 17, 17, 15,  1,  2, 12
DATA -1

RANDOMIZE
KEYDRAIN
DO
    CityShow
    IF quit% = 0 THEN Finale
LOOP UNTIL quit% <> 0
CLS
END

SUB Tick(ms%)                                           ' show one frame, wait, read keys: SPACE skips, other key quits
    GFLUSH
    DELAY ms%, NOFLUSH
    k$ = INKEY$
    IF k$ = " " THEN
        skip% = 1
    ELSEIF k$ <> "" THEN
        quit% = 1
    END IF
END SUB

SUB CityShow()                                          ' the city with stars and fireworks
    PUTPICTURE City, 0, 0
    IF roofs% = 0 THEN                                  ' once: it takes a while
        FindRoofs
        roofs% = 1
    END IF
    IF NIGHT = 0 THEN LINE (0, 0)-(W - 1, H - 1), X, BF   ' day: the only case that inverts
    DrawStars
    FOR i% = 0 TO NF - 1
        st%(i%) = 0
        t%(i%) = 1 + i% * 6
    NEXT i%
    skip% = 0
    f% = 0
    DO
        FOR i% = 0 TO NF - 1
            Firework i%
        NEXT i%
        IF RND(4) = 1 THEN Twinkle
        Tick DELAYMS
        f% = f% + 1
    LOOP UNTIL f% >= SHOWFR OR skip% <> 0 OR quit% <> 0
END SUB

' ---- 2026 -> 2027 ------------------------------------------------------------------------------------------------
SUB Finale()                                            ' old year appears, turns into the new one, party
    IF NIGHT THEN                                       ' wipe straight over the city
        LINE (0, 0)-(W - 1, H - 1), S, BF
    ELSE
        LINE (0, 0)-(W - 1, H - 1), R, BF
    END IF
    NightStars
    FOR d% = 0 TO 3                                     ' the old year, each digit out of its own rocket
        ShowDigit d%, DigitOf(NEWYEAR - 1, d%)
        IF quit% <> 0 THEN EXIT SUB
    NEXT d%
    FOR f% = 1 TO HOLDFR
        Twinkle
        Tick DELAYMS
        IF quit% <> 0 THEN EXIT SUB
    NEXT f%
    FOR d% = 3 TO 0 STEP -1                             ' change what differs, from the right
        a% = DigitOf(NEWYEAR - 1, d%)
        b% = DigitOf(NEWYEAR, d%)
        IF a% <> b% THEN Morph d%, a%, b%
        IF quit% <> 0 THEN EXIT SUB
    NEXT d%
    Party
END SUB

FUNCTION DigitOf(n%, d%)                                ' digit d of a year, 0 = the thousands
    SELECT CASE d%
    CASE 0
        DigitOf = n% \ 1000
    CASE 1
        DigitOf = (n% \ 100) MOD 10
    CASE 2
        DigitOf = (n% \ 10) MOD 10
    CASE ELSE
        DigitOf = n% MOD 10
    END SELECT
END FUNCTION

SUB NightStars()                                        ' stars everywhere except behind the numbers
    FOR i% = 0 TO NSTAR - 1
        DO
            x% = RND(W) - 1
            y% = RND(H) - 1
        LOOP UNTIL x% < DX0 - 3 OR x% > W - DX0 + 2 OR y% < DY0 - 3 OR y% > DY0 + 7 * CELL + 2
        stx%(i%) = x%
        sty%(i%) = y%
        PSET (x%, y%), X
    NEXT i%
END SUB

SUB Dot(x%, y%, lit%)                                   ' one dot of a digit: lit or dark, whatever NIGHT is
    IF lit% <> NIGHT THEN
        LINE (x%, y%)-(x% + CELL - 2, y% + CELL - 2), S, BF
    ELSE
        LINE (x%, y%)-(x% + CELL - 2, y% + CELL - 2), R, BF
    END IF
END SUB

SUB ShowDigit(d%, g%)                                   ' rocket, flash, then digit g at position d
    x0% = DX0 + d% * (DW + DGAP)
    mx% = x0% + DW \ 2
    my% = H \ 2
    FOR n% = 1 TO RISE                                   ' the rocket
        y% = H - 8 - (H - 8 - my%) * n% \ RISE
        PUTSPRITE Rocket, mx% - 4, y%, 0
        Tick DELAYMS \ 2
        PUTSPRITE Rocket, mx% - 4, y%, 0
    NEXT n%
    FOR f% = 0 TO 2                                     ' the flash
        PUTSPRITE Star, mx% - 8, my% - 7, f%
        Tick DELAYMS
        PUTSPRITE Star, mx% - 8, my% - 7, f%
    NEXT f%
    DrawGlyph x0%, g%                                   ' the digit
    Tick DELAYMS
END SUB

SUB DrawGlyph(x0%, g%)                                  ' digit g as a 5 x 7 grid of square dots, left edge x0
    FOR r% = 0 TO 6
        bits% = glyph%(g% * 7 + r%)
        m% = 16
        FOR c% = 0 TO 4
            IF (bits% AND m%) <> 0 THEN Dot x0% + c% * CELL, DY0 + r% * CELL, 1
            m% = m% \ 2
        NEXT c%
    NEXT r%
END SUB

SUB Morph(d%, a%, b%)                                   ' dots of digit a fly to digit b (position d); spare ones fall as sparks
    x0% = DX0 + d% * (DW + DGAP)
    n6% = 0
    FOR r% = 0 TO 6                                     ' where the old digit has its dots
        m% = 16
        FOR c% = 0 TO 4
            IF (glyph%(a% * 7 + r%) AND m%) <> 0 AND n6% <= MAXDOT THEN
                ax%(n6%) = x0% + c% * CELL
                ay%(n6%) = DY0 + r% * CELL
                used%(n6%) = 0
                n6% = n6% + 1
            END IF
            m% = m% \ 2
        NEXT c%
    NEXT r%
    FOR r% = 0 TO 6                                     ' each new dot takes the nearest free one
        m% = 16
        FOR c% = 0 TO 4
            IF (glyph%(b% * 7 + r%) AND m%) <> 0 THEN
                tx% = x0% + c% * CELL
                ty% = DY0 + r% * CELL
                best% = -1
                bd% = 32000
                FOR i% = 0 TO n6% - 1
                    q% = ABS(ax%(i%) - tx%) + ABS(ay%(i%) - ty%)
                    IF used%(i%) = 0 AND q% < bd% THEN
                        best% = i%
                        bd% = q%
                    END IF
                NEXT i%
                IF best% >= 0 THEN
                    used%(best%) = 1
                    bx%(best%) = tx%
                    by%(best%) = ty%
                END IF
            END IF
            m% = m% \ 2
        NEXT c%
    NEXT r%
    FOR i% = 0 TO n6% - 1                               ' left over: down and to the right, never into a neighbour
        IF used%(i%) = 0 THEN
            bx%(i%) = ax%(i%) + (ax%(i%) - x0% - 2 * CELL) * 2 + CELL
            IF bx%(i%) < x0% THEN bx%(i%) = x0%          ' a neighbour is only DGAP away
            IF d% < 3 AND bx%(i%) > x0% + 4 * CELL THEN bx%(i%) = x0% + 4 * CELL
            by%(i%) = ay%(i%) + (ay%(i%) - DY0 - 3 * CELL) + 3 * CELL
        END IF
    NEXT i%
    FOR s% = 1 TO MSTEPS
        FOR i% = 0 TO n6% - 1
            Dot ax%(i%) + (bx%(i%) - ax%(i%)) * (s% - 1) \ MSTEPS, ay%(i%) + (by%(i%) - ay%(i%)) * (s% - 1) \ MSTEPS, 0
        NEXT i%
        FOR i% = 0 TO n6% - 1
            Dot ax%(i%) + (bx%(i%) - ax%(i%)) * s% \ MSTEPS, ay%(i%) + (by%(i%) - ay%(i%)) * s% \ MSTEPS, 1
        NEXT i%
        Tick MSTEPMS
        IF quit% <> 0 THEN EXIT SUB
    NEXT s%
    FOR i% = 0 TO n6% - 1                               ' the sparks go out
        IF used%(i%) = 0 THEN Dot bx%(i%), by%(i%), 0
    NEXT i%
    DrawGlyph x0%, b%                                   ' and the new digit stands whole
END SUB

SUB Party()                                             ' bursts left and right of the new year
    FOR i% = 0 TO NF - 1
        st%(i%) = 0
        t%(i%) = 1 + i% * 3
    NEXT i%
    FOR f% = 1 TO PARTYFR
        FOR i% = 0 TO NF - 1
            IF st%(i%) = 2 THEN
                Firework i%
            ELSE
                t%(i%) = t%(i%) - 1
                IF t%(i%) <= 0 AND f% < PARTYFR - LAST THEN SideBurst i%
            END IF
        NEXT i%
        Twinkle
        Tick DELAYMS
        IF quit% <> 0 THEN EXIT SUB
    NEXT f%
END SUB

SUB SideBurst(i%)                                       ' start a burst left or right of the year, without a rocket
    x% = 8 + RND(DX0 - 15) - 1
    IF RND(2) = 1 THEN x% = W - x%
    cx%(i%) = x%
    cy%(i%) = 7 + RND(H - 16) - 1
    kind%(i%) = RND(3)
    st%(i%) = 2
    k%(i%) = 0
    Burst i%, frm%(0)
END SUB

SUB FindRoofs()                                         ' sky(x) = the row of the highest roof in each column
    FOR x% = 0 TO W - 1
        y% = 0
        DO WHILE y% < H - 1
            IF POINT(x%, y%) = 0 THEN EXIT DO           ' the first lit dot: a roof
            y% = y% + 1
        LOOP
        sky(x%) = y%
    NEXT x%
END SUB

FUNCTION OpenSky(x%, y%)                                ' a star keeps clear of the roofs, also in the narrow gaps
    OpenSky = 1
    FOR c% = x% - 2 TO x% + 2
        IF c% >= 0 AND c% < W THEN
            IF y% >= sky(c%) - 2 THEN OpenSky = 0
        END IF
    NEXT c%
END FUNCTION

SUB DrawStars()                                         ' place the city stars at random in open sky
    FOR i% = 0 TO NSTAR - 1
        DO
            x% = RND(W) - 1
            y% = RND(H - 10) - 1
        LOOP UNTIL OpenSky(x%, y%) <> 0
        stx%(i%) = x%
        sty%(i%) = y%
        PSET (x%, y%), X
    NEXT i%
END SUB

SUB Twinkle()                                           ' one star off, or on again
    i% = RND(NSTAR) - 1
    PSET (stx%(i%), sty%(i%)), X
END SUB

SUB Firework(i%)                                        ' one step of firework i: wait, rocket, burst
    SELECT CASE st%(i%)
    CASE 0
        t%(i%) = t%(i%) - 1
        IF t%(i%) <= 0 THEN Launch i%
    CASE 1
        IF k%(i%) > 0 THEN DrawRocket i%                  ' take the rocket off
        k%(i%) = k%(i%) + 1
        IF k%(i%) <= RISE THEN
            n% = k%(i%)
            rx%(i%) = lx%(i%) + (cx%(i%) - lx%(i%)) * n% \ RISE - 4
            ry%(i%) = ly%(i%) - (ly%(i%) - cy%(i%)) * (n% * (RISE + RISE - n%)) \ (RISE * RISE)
            DrawRocket i%
        ELSE
            st%(i%) = 2
            k%(i%) = 0
            Burst i%, frm%(0)
        END IF
    CASE 2
        old% = frm%(k%(i%))
        IF k%(i%) = LAST THEN
            Burst i%, old%                              ' the last frame goes out
            st%(i%) = 0
            t%(i%) = RND(WAITMAX)
        ELSE
            k%(i%) = k%(i%) + 1
            new% = frm%(k%(i%))
            IF new% <> old% THEN
                Burst i%, old%
                Burst i%, new%
            END IF
        END IF
    END SELECT
END SUB

SUB DrawRocket(i%)                                        ' XOR: the same call takes it off
    d% = cx%(i%) - lx%(i%)
    IF d% > 5 THEN
        PUTSPRITE Rocket, rx%(i%), ry%(i%), 1
    ELSEIF d% < -5 THEN
        PUTSPRITE Rocket, rx%(i%), ry%(i%), 1, FLIPX
    ELSE
        PUTSPRITE Rocket, rx%(i%), ry%(i%), 0
    END IF
END SUB

SUB Burst(i%, f%)                                       ' XOR: the same call takes it off
    x% = cx%(i%) - 8
    y% = cy%(i%) - 7
    SELECT CASE kind%(i%)
    CASE 1
        PUTSPRITE Star, x%, y%, f%
    CASE 2
        PUTSPRITE Palm, x%, y%, f%
    CASE 3
        PUTSPRITE Ring, x%, y%, f%
    CASE 4
        y% = cy%(i%) - 13
        PUTSPRITE BigTop, x% - 8, y%, f%
        PUTSPRITE BigTop, x% + 8, y%, f%, FLIPX
        PUTSPRITE BigBottom, x% - 8, y% + 16, f%
        PUTSPRITE BigBottom, x% + 8, y% + 16, f%, FLIPX
    END SELECT
END SUB

FUNCTION Place(i%, kd%)                                 ' a burst centre above the roofs (cx, cy); 0 if none found
    half% = 8
    up% = 5                                             ' the highest centre
    down% = 8                                           ' rows of the burst below the centre
    IF kd% = 4 THEN
        half% = 16
        up% = 11
        down% = 13
    END IF
    Place = 0
    FOR try% = 1 TO 5
        x% = half% + RND(W - half% - half%) - 1
        low% = H
        FOR c% = x% - half% TO x% + half% - 1
            IF sky(c%) < low% THEN low% = sky(c%)
        NEXT c%
        room% = low% + OVER - down% - up%               ' rows the centre can move in
        IF room% >= 0 THEN
            IF room% > 8 THEN room% = 8
            cx%(i%) = x%
            cy%(i%) = up% + RND(room% + 1) - 1
            Place = 1
            EXIT FUNCTION
        END IF
    NEXT try%
END FUNCTION

SUB Launch(i%)                                          ' pick kind and place of firework i, send up its rocket
    kd% = RND(KINDS)
    IF Place(i%, kd%) = 0 THEN
        kd% = RND(3)
        IF Place(i%, kd%) = 0 THEN                      ' a city with no room: burst at the top
            cx%(i%) = 7 + RND(W - 16)
            cy%(i%) = 6
        END IF
    END IF
    kind%(i%) = kd%
    x% = cx%(i%) + RND(41) - 21                         ' the rocket comes from the left, the right or below
    IF x% < 4 THEN x% = 4
    IF x% > W - 5 THEN x% = W - 5
    lx%(i%) = x%
    ly%(i%) = sky(x%) - 4
    st%(i%) = 1
    k%(i%) = 0
END SUB

' ---- the art -----------------------------------------------------------------------------------------------------
SPRITE Rocket, 8, 8, FRAMES 2
    ROW "...#...."
    ROW "...#...."
    ROW "........"
    ROW "...#...."
    ROW "...#...."
    ROW "........"
    ROW "...#...."
    ROW "........"
FRAME
    ROW ".....#.."
    ROW "....#..."
    ROW "........"
    ROW "...#...."
    ROW "..#....."
    ROW "........"
    ROW ".#......"
    ROW "........"
END SPRITE

SPRITE Star, 16, 16, FRAMES 5
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW ".......##......."
    ROW "......####......"
    ROW ".......##......."
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
FRAME
    ROW "................"
    ROW "................"
    ROW "................"
    ROW ".......##......."
    ROW "....#..##..#...."
    ROW ".....#.##.#....."
    ROW "......####......"
    ROW "...##########..."
    ROW "......####......"
    ROW ".....#.##.#....."
    ROW "....#..##..#...."
    ROW ".......##......."
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
FRAME
    ROW "................"
    ROW ".......##......."
    ROW ".....#.##.#....."
    ROW "..##...##...##.."
    ROW "...##..##..##..."
    ROW "..#..#.##.#..#.."
    ROW "......#..#......"
    ROW ".#####.##.#####."
    ROW "##....#..#....##"
    ROW "..#..#.##.#..#.."
    ROW "....##.##.##...."
    ROW "...#...##...#..."
    ROW "..##.#.##.#.##.."
    ROW "..#....##....#.."
    ROW ".......##......."
    ROW ".......##......."
FRAME
    ROW "................"
    ROW "................"
    ROW ".......##......."
    ROW ".....#.##.#....."
    ROW "...#.##..##.#..."
    ROW "....#......#...."
    ROW "..##........##.."
    ROW "...#........#..."
    ROW ".#............#."
    ROW "...#........#..."
    ROW "..#.#......#.#.."
    ROW ".....#.##.#....."
    ROW "...#.#....#.#..."
    ROW ".....#....#....."
    ROW ".......##......."
    ROW "................"
FRAME
    ROW "................"
    ROW "................"
    ROW "................"
    ROW ".......##......."
    ROW "................"
    ROW "..#..........#.."
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "#..............#"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "..#..........#.."
END SPRITE

SPRITE Palm, 16, 16, FRAMES 5
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW ".......##......."
    ROW "......####......"
    ROW ".......##......."
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
FRAME
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "......#..#......"
    ROW "....##.##.##...."
    ROW "......####......"
    ROW ".......##......."
    ROW ".....##..##....."
    ROW "....#......#...."
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
FRAME
    ROW "................"
    ROW "....##....##...."
    ROW "...#..#..#..#..."
    ROW "......#..#......"
    ROW "...###.##.###..."
    ROW "..#...####...#.."
    ROW ".#.....##.....#."
    ROW ".#...##..##...#."
    ROW "#...#......#...#"
    ROW "...#........#..."
    ROW "...#........#..."
    ROW "..#..........#.."
    ROW "..#..........#.."
    ROW "..#..........#.."
    ROW "................"
    ROW "................"
FRAME
    ROW "................"
    ROW ".....#....#....."
    ROW "...#........#..."
    ROW "......#..#......"
    ROW "....#......#...."
    ROW "..#..........#.."
    ROW "................"
    ROW ".#............#."
    ROW "....#......#...."
    ROW "................"
    ROW "...#........#..."
    ROW "................"
    ROW "..#..........#.."
    ROW "................"
    ROW "................"
    ROW "................"
FRAME
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "....#......#...."
    ROW "...#........#..."
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW ".#............#."
    ROW "#..............#"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "..#..........#.."
    ROW "..#..........#.."
END SPRITE

SPRITE Ring, 16, 16, FRAMES 5
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW ".......##......."
    ROW "......#..#......"
    ROW ".....#....#....."
    ROW "................"
    ROW "......####......"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
FRAME
    ROW "................"
    ROW "................"
    ROW "................"
    ROW ".......##......."
    ROW "................"
    ROW ".....#....#....."
    ROW "................"
    ROW "...#........#..."
    ROW "................"
    ROW "................"
    ROW ".....#....#....."
    ROW ".......##......."
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
FRAME
    ROW "................"
    ROW ".......##......."
    ROW "....#......#...."
    ROW "................"
    ROW "..#..........#.."
    ROW ".....#.##.#....."
    ROW "................"
    ROW ".#...#....#...#."
    ROW ".....#....#....."
    ROW "................"
    ROW "..#..#.##.#..#.."
    ROW "................"
    ROW "................"
    ROW "....#..##..#...."
    ROW "................"
    ROW "................"
FRAME
    ROW ".......##......."
    ROW "....#......#...."
    ROW "................"
    ROW "................"
    ROW ".#....#..#....#."
    ROW ".....#....#....."
    ROW "....#......#...."
    ROW "#..............#"
    ROW "....#......#...."
    ROW "................"
    ROW ".....#....#....."
    ROW ".#....#..#....#."
    ROW "................"
    ROW "....#......#...."
    ROW ".......##......."
    ROW "................"
FRAME
    ROW "................"
    ROW ".......##......."
    ROW "................"
    ROW "................"
    ROW "................"
    ROW ".#............#."
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW ".#............#."
    ROW "................"
    ROW "................"
    ROW ".......##......."
END SPRITE

SPRITE BigTop, 16, 16, FRAMES 5
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "...............#"
    ROW "..............##"
    ROW ".............###"
    ROW "..............##"
    ROW "...............#"
FRAME
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "...............#"
    ROW "............#..#"
    ROW "............##.#"
    ROW ".............###"
    ROW ".........####.##"
    ROW "............####"
    ROW "..........######"
    ROW ".........#...###"
    ROW "...........#####"
FRAME
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "..............#."
    ROW "..............##"
    ROW "........###....#"
    ROW "...........##..#"
    ROW "............##.#"
    ROW ".......######.##"
    ROW ".....###....####"
    ROW "....#......#####"
    ROW ".........###..##"
    ROW ".......##...##.#"
FRAME
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "..............#."
    ROW "...............#"
    ROW "........###.#..."
    ROW "................"
    ROW "................"
    ROW "......#.##.....#"
    ROW "....#.........##"
    ROW "...............#"
    ROW ".........#......"
FRAME
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "..............#."
    ROW "..............#."
    ROW ".........#......"
    ROW "........#......."
    ROW "................"
    ROW "................"
    ROW ".....#.........."
    ROW "................"
END SPRITE

SPRITE BigBottom, 16, 16, FRAMES 5
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
FRAME
    ROW "..........##..#."
    ROW ".........##..#.."
    ROW ".............#.."
    ROW "............#..."
    ROW "............#..."
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
FRAME
    ROW ".....##....#..#."
    ROW "....##....##.#.."
    ROW "...#.....#...#.."
    ROW "........#...##.."
    ROW ".......#....#..."
    ROW ".......#....#..."
    ROW "......#....#...."
    ROW ".....#.....#...."
    ROW "....##....##...."
    ROW "....#.....#....."
    ROW "..........#....."
    ROW ".........##....."
    ROW ".........#......"
    ROW ".........#......"
    ROW ".........#......"
    ROW "................"
FRAME
    ROW ".......#........"
    ROW ".....#.........."
    ROW ".........#......"
    ROW "...#............"
    ROW ".......#........"
    ROW "............#..."
    ROW "................"
    ROW "......#........."
    ROW "...........#...."
    ROW "................"
    ROW "....#..........."
    ROW "..........#....."
    ROW "................"
    ROW "................"
    ROW "................"
    ROW ".........#......"
FRAME
    ROW "...#............"
    ROW "................"
    ROW "................"
    ROW "....#..........."
    ROW "................"
    ROW "................"
    ROW "..#............."
    ROW "................"
    ROW "................"
    ROW ".....#.........."
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "...#............"
    ROW ".........#......"
    ROW "................"
END SPRITE

PICTURE City, 144, 48
    ROW "################################################################################################################################################"
    ROW "################################################################################################################################################"
    ROW "################################################################################################################################################"
    ROW "################################################################################################################################################"
    ROW "################################################################################################################################################"
    ROW "################################################################################################################################################"
    ROW "################################################################################################################################################"
    ROW "################################################################################################################################################"
    ROW "################################################################################################################################################"
    ROW "################################################################################################################################################"
    ROW "################################################################################################################################################"
    ROW "###########################################################################################################....#################################"
    ROW "##########################################################################################################.####.################################"
    ROW "##########################################################################################################.####.################################"
    ROW "#########################################################################################################........###############################"
    ROW "########################.###############################################################.################..####..###############################"
    ROW "########################.###############################################################.################.#.##.#.###############################"
    ROW "########################.###############################################################.################.#.#.##.###############################"
    ROW "####################........###########################################################...###############.##.###.###############################"
    ROW "####################.######.##########################################################.#.#.##############..####..###############################"
    ROW "##################............#######################################################.##.##.#############.#.##.#.###############################"
    ROW "##################.##########.################################........##############.###.###.############.#.#.##.###############################"
    ROW "##################.#........#.###############################.########.############............##########.##.###.###############################"
    ROW "##################.##########.###############################.########.############.#.#...#.##.##########..####..###########......##############"
    ROW "##################.#........#.##############################............###########.##.#.#.#.#.##########.#.##.#.###########.####.##############"
    ROW "##################.##########.###########......#############.##########.###########.#.#...#.##.##########.#.#.##.###########.####.##############"
    ROW "##################.#........#.###########.####.#############.#..#..#..#.###########.##.#.#.#.#.##########.##.###.#########..........############"
    ROW "##################.##########.###########.####.#############.#..#..#..#.###########.#.#...#.##.##########..####..#########.########.############"
    ROW "##################.#........#.#########..........###########.##########.###########.##.#.#.#.#.##########.#.##.#.#########.#......#.############"
    ROW ".......###########.##########.#########.########.###########.#..#..#..#.###########.#.#...#.##.##########.#.#.##.#########.########.############"
    ROW ".#####.###########.#........#.#########.#......#.###########.#..#..#..#.###########.##.#.#.#.#.##########.##.###.#########.#......#.#..........#"
    ROW ".#.#.#.###########.##########.#########.########.###########.##########.#.........#.#.#...#.##.##########..####..#.......#.########.#.########.#"
    ROW ".#####.#.........#.#........#.#.......#.#......#.#.........#.#..#..#..#.#.#######.#.##.#.#.#.#.#........#.#.##.#.#.#####.#.#......#.#.#..#..##.#"
    ROW ".#.#.#.#.#######.#.##########.#.#####.#.########.#.#######.#.#..#..#..#.#.#..#..#.#.#.#...#.##.#.######.#.#.#.##.#.#.#.#.#.########.#.#..#..##.#"
    ROW ".#####.#.#..#..#.#.#........#.#.#.#.#.#.#......#.#.#.....#.#.##########.#.#..#..#.#.##.#.#.#.#.#.#....#.#.##.###.#.#####.#.#......#.#.########.#"
    ROW ".#.#.#.#.#..#..#.#.##########.#.#####.#.########.#.#######.#.#..#..#..#.#.#######.#.#.#...#.##.#.######.#..####..#.#.#.#.#.########.#.#..#..##.#"
    ROW ".#####.#.#######.#.#........#.#.#.#.#.#.#......#.#.#.....#.#.#..#..#..#.#.#..#..#.#.##.#.#.#.#.#.#....#.#.#.##.#.#.#####.#.#......#.#.#..#..##.#"
    ROW ".#.#.#.#.#..#..#.#.##########.#.#####.#.########.#.#######.#.##########.#.#..#..#.#.#.#...#.##.#.######.#.#.#.##.#.#.#.#.#.########.#.########.#"
    ROW ".#####.#.#..#..#.#.#........#.#.#.#.#.#.#......#.#.#.....#.#.#..#..#..#.#.#######.#.##.#.#.#.#.#.#....#.#.##.###.#.#####.#.#......#.#.#..#..##.#"
    ROW ".#.#.#.#.#######.#.##########.#.#####.#.########.#.#######.#.#..#..#..#.#.#..#..#.#.#.#...#.##.#.######.#.######.#.#.#.#.#.########.#.#..#..##.#"
    ROW ".#####.#.#######.#.#........#.#.#.#.#.#.#......#.#.#.....#.#.##########.#.#..#..#.#.##.#.#.#.#.#.#....#.#.######.#.#####.#.#......#.#.########.#"
    ROW ".......#.........#............#.......#..........#.........#............#.........#............#........#........#.......#..........#..........#"
    ROW "################################################################################################################################################"
    ROW "................................................................................................................................................"
    ROW ".#...#...#...#...#...#...#...#...#...#...#...#...#...#...#...#...#...#...#...#...#...#...#...#...#...#...#...#...#...#...#...#...#...#...#...#.."
    ROW "................................................................................................................................................"
    ROW "################################################################################################################################################"
    ROW "########...............#############################..........##################################...........#####................#####..........."
END PICTURE
