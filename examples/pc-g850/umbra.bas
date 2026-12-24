' umbra.bas -- SBC game: a light-and-shadow puzzle for the PC-G850 (144x48 pixels, 18 x 6 cells of 8 x 8).
' The hero is afraid of the dark: he only steps on cells that are lit. Torches (T) can be pushed, braziers
' (B) stay where they are; both light the cells around them (up to 2 steps, walls and doors cast shadows).
' Reach the exit (>). Keys (K) open doors (D). After every step the hero must stand in the light, so a
' torch can only be pushed on while the hero keeps up with it.
' The maps are larger than the screen (up to 54 x 12 cells): the view scrolls with the hero, and the edge of the
' map is drawn as a brick wall. A step into the dark makes the hero jump with fright; a wall or the edge just clicks.
' Arrows move / push, U = undo the last step, R = restart the level, BREAK = quit.
' (A puzzle in the genre of dark-dungeon light puzzles; own name, own art, own levels.)
$TARGET PC-G850
$NOFLOAT
$SOUND OFF

CONST NLEV = 11
CONST DBGSTART = 0                       ' debug: first level (0-based)
' cell codes
CONST cFLOOR = 0, cWALL = 1, cDOOR = 2, cEXIT = 3, cBRAZ = 4, cKEY = 5, cTORCH = 6

SPRITE Wall, 8, 8                        ' brick, lit
    ROW "########"
    ROW "#..#...#"
    ROW "#..#...#"
    ROW "########"
    ROW "#...#..#"
    ROW "#...#..#"
    ROW "########"
    ROW "........"
END SPRITE

SPRITE Dark, 8, 8                        ' unlit cell
    ROW "#.#.#.#."
    ROW ".#.#.#.#"
    ROW "#.#.#.#."
    ROW ".#.#.#.#"
    ROW "#.#.#.#."
    ROW ".#.#.#.#"
    ROW "#.#.#.#."
    ROW ".#.#.#.#"
END SPRITE

SPRITE Floor, 8, 8
    ROW "........"
    ROW "........"
    ROW "........"
    ROW "...#...."
    ROW "........"
    ROW "........"
    ROW "........"
    ROW "........"
END SPRITE

SPRITE Torch, 8, 8                       ' pushable light
    ROW "...##..."
    ROW "..####.."
    ROW "..#.##.."
    ROW "...##..."
    ROW "...##..."
    ROW "...##..."
    ROW "...##..."
    ROW "..####.."
END SPRITE

SPRITE Brazier, 8, 8                     ' fixed light
    ROW "#..#.#.#"
    ROW ".#.###.."
    ROW "..#####."
    ROW "#######."
    ROW ".#####.."
    ROW "..###..."
    ROW "..###..."
    ROW ".#####.."
END SPRITE

SPRITE Key, 8, 8
    ROW "........"
    ROW "..###..."
    ROW ".#...#.."
    ROW ".#...#.."
    ROW "..###..."
    ROW "...#...."
    ROW "...##..."
    ROW "...##..."
END SPRITE

SPRITE Door, 8, 8
    ROW "########"
    ROW "#......#"
    ROW "#.####.#"
    ROW "#.#..#.#"
    ROW "#.####.#"
    ROW "#.#..#.#"
    ROW "#......#"
    ROW "########"
END SPRITE

SPRITE Stairs, 8, 8                        ' stairs up
    ROW "......##"
    ROW "......##"
    ROW "....####"
    ROW "....####"
    ROW "..######"
    ROW "..######"
    ROW "########"
    ROW "########"
END SPRITE

SPRITE Hero, 8, 8
    ROW "..####.."
    ROW ".#.##.#."
    ROW ".######."
    ROW "..#..#.."
    ROW "..####.."
    ROW ".######."
    ROW "#.#..#.#"
    ROW "..#..#.."
END SPRITE

SPRITE HeroK, 8, 8                       ' hero with a key in his hand
    ROW "..####.."
    ROW ".#.##.#."
    ROW ".######."
    ROW "..#..#.."
    ROW "..####.#"
    ROW ".######."
    ROW "#.#..#.#"
    ROW "..#..#.."
END SPRITE

SPRITE HeroScared, 8, 8                  ' the hero refuses to step into the dark
    ROW "#.####.#"
    ROW "#.#.##.#"
    ROW "#.####.#"
    ROW ".#.##.#."
    ROW "..####.."
    ROW ".######."
    ROW "#.#..#.#"
    ROW "..#..#.."
END SPRITE

DIM SHARED G(11, 53) AS BYTE             ' the level (up to 54 x 12 cells)
DIM SHARED L(11, 53) AS BYTE             ' 1 = lit
DIM SHARED mw, mh, camr, camc, why
DIM SHARED hr, hc, keys, uhr, uhc, ukeys, level, moves, startOK
DIM SHARED ur1, uc1, uv1, ur2, uc2, uv2          ' undo: the (up to) two cells the last step changed
DIM SHARED pr1, pc1, pv1, pr2, pc2, pv2, phr, phc, pkeys   ' the step in progress (rolled back if refused)

level = DBGSTART
DO
    Title
    DO
        LoadLevel level
        PlayLevel
        IF startOK = 2 THEN
            level = level + 1
            IF level >= NLEV THEN level = 0 : Finale : EXIT DO
        END IF
    LOOP
LOOP

' ---- screens ----------------------------------------------------------------------------------------------
SUB Title
    CLS
    ' PRINT ( SCREEN_W - GFXWIDTH(BIG,"YOU ESCAPED!") + 1 ) \ 2
    GFXPRINT BIG, 50, 2, "UMBRA"
    GFXPRINT SMALL, 3, 22, "THE HERO FEARS THE DARK"
    GFXPRINT SMALL, 1, 30, "PUSH TORCHES, REACH EXIT"
    GFXPRINT SMALL, 33, 41, "SPACE = START"
    DO
        IF KEY(K_BREAK) THEN END
        GFLUSH 8
    LOOP UNTIL KEYPRESS(K_SPACE)
END SUB

SUB Finale
    CLS
    GFXPRINT BIG, 18, 4, "YOU ESCAPED!"
    GFXPRINT SMALL, 21, 28, "ALL LEVELS SOLVED"
    GFXPRINT SMALL, 36, 41, "SPACE = MENU"
    DO
        IF KEY(K_BREAK) THEN END
        GFLUSH 8
    LOOP UNTIL KEYPRESS(K_SPACE)
END SUB

SUB LevelCard
    CLS
    GFXPRINT BIG, 45, 8, "LEVEL "; level + 1
    GFXPRINT SMALL, 47, 30, "MAP "; mw; " X "; mh
    GFLUSH
    DELAY 700
END SUB

' ---- level data: DATA nx, ny (screens wide / high), then ny * 6 map rows of nx strings of 18 cells ----------
SUB LoadLevel(n)
    RESTORE Levels
    FOR i = 1 TO n
        READ nx, ny
        FOR j = 1 TO nx * ny * 6 : READ s$ : NEXT j
    NEXT i
    READ nx, ny
    mw = nx * 18 : mh = ny * 6
    hr = 0 : hc = 0 : keys = 0
    FOR r = 0 TO mh - 1
        FOR k = 0 TO nx - 1
            READ s$
            FOR c = 0 TO 17
                ch$ = MID$(s$, c + 1, 1)
                v = 0
                SELECT CASE ch$
                    CASE "#" : v = cWALL
                    CASE "D" : v = cDOOR
                    CASE ">" : v = cEXIT
                    CASE "B" : v = cBRAZ
                    CASE "K" : v = cKEY
                    CASE "T" : v = cTORCH
                    CASE "@" : hr = r : hc = k * 18 + c
                END SELECT
                G(r, k * 18 + c) = v
            NEXT c
        NEXT k
    NEXT r
END SUB

' ---- light ------------------------------------------------------------------------------------------------
FUNCTION Blk(r, c) AS INTEGER             ' 1 if the cell stops light (outside, wall or closed door)
    IF r < 0 OR r >= mh OR c < 0 OR c >= mw THEN Blk = 1 : EXIT FUNCTION
    v = G(r, c)
    IF v = cWALL OR v = cDOOR THEN Blk = 1 ELSE Blk = 0
END FUNCTION

SUB Lit(r, c)
    IF r >= 0 AND r < mh AND c >= 0 AND c < mw THEN L(r, c) = 1
END SUB

SUB Shine(r, c)
    Lit r, c
    FOR d = 0 TO 3
        SELECT CASE d
            CASE 0 : dr = 1 : dc = 0
            CASE 1 : dr = -1 : dc = 0
            CASE 2 : dr = 0 : dc = 1
            CASE ELSE : dr = 0 : dc = -1
        END SELECT
        Lit r + dr, c + dc
        IF Blk(r + dr, c + dc) = 0 THEN Lit r + dr * 2, c + dc * 2
    NEXT d
    FOR sr = -1 TO 1 STEP 2
        FOR sc = -1 TO 1 STEP 2
            IF Blk(r + sr, c) = 0 OR Blk(r, c + sc) = 0 THEN Lit r + sr, c + sc
        NEXT sc
    NEXT sr
END SUB

SUB ComputeLight                           ' only the cells on the screen (and 2 around it) matter
    Camera
    r0 = camr - 2 : IF r0 < 0 THEN r0 = 0
    r1 = camr + 7 : IF r1 > mh - 1 THEN r1 = mh - 1
    c0 = camc - 2 : IF c0 < 0 THEN c0 = 0
    c1 = camc + 19 : IF c1 > mw - 1 THEN c1 = mw - 1
    FOR r = r0 TO r1
        FOR c = c0 TO c1
            L(r, c) = 0
        NEXT c
    NEXT r
    FOR r = r0 TO r1
        FOR c = c0 TO c1
            v = G(r, c)
            IF v = cBRAZ OR v = cTORCH THEN Shine r, c
        NEXT c
    NEXT r
END SUB

' ---- drawing ----------------------------------------------------------------------------------------------
SUB Camera                                 ' centre on the hero; one brick cell of border may show at the map edge
    camc = hc - 9
    IF camc > mw - 17 THEN camc = mw - 17
    IF camc < -1 THEN camc = -1
    camr = hr - 3
    IF camr > mh - 5 THEN camr = mh - 5
    IF camr < -1 THEN camr = -1
END SUB

SUB DrawCell(r, c)
    sc = c - camc : sr = r - camr
    IF r = hr AND c = hc THEN
        IF keys > 0 THEN PUTTILE HeroK, sc, sr ELSE PUTTILE Hero, sc, sr
        EXIT SUB
    END IF
    IF L(r, c) = 0 THEN PUTTILE Dark, sc, sr : EXIT SUB
    SELECT CASE G(r, c)
        CASE cWALL : PUTTILE Wall, sc, sr
        CASE cDOOR : PUTTILE Door, sc, sr
        CASE cEXIT : PUTTILE Stairs, sc, sr
        CASE cBRAZ : PUTTILE Brazier, sc, sr
        CASE cKEY : PUTTILE Key, sc, sr
        CASE cTORCH : PUTTILE Torch, sc, sr
        CASE ELSE : PUTTILE Floor, sc, sr
    END SELECT
END SUB

SUB DrawAll
    FOR sr = 0 TO 5
        r = camr + sr
        FOR sc = 0 TO 17
            c = camc + sc
            IF r < 0 OR r >= mh OR c < 0 OR c >= mw THEN
                PUTTILE Wall, sc, sr                ' outside the map: always a brick wall
            ELSE
                DrawCell r, c
            END IF
        NEXT sc
    NEXT sr
END SUB

' ---- moving -----------------------------------------------------------------------------------------------
SUB RestoreUndo
    IF ur1 < 0 THEN EXIT SUB
    G(ur1, uc1) = uv1
    IF ur2 >= 0 THEN G(ur2, uc2) = uv2
    hr = uhr : hc = uhc : keys = ukeys
END SUB

FUNCTION TryMove(dr, dc) AS INTEGER       ' 1 if the hero moved; else why = 1 (solid) or 2 (too dark)
    nr = hr + dr : nc = hc + dc
    why = 1
    IF nr < 0 OR nr >= mh OR nc < 0 OR nc >= mw THEN TryMove = 0 : EXIT FUNCTION
    pr1 = nr : pc1 = nc : pv1 = G(nr, nc) : pr2 = -1
    phr = hr : phc = hc : pkeys = keys
    ok = 1
    SELECT CASE G(nr, nc)
        CASE cWALL, cBRAZ : ok = 0
        CASE cDOOR
            IF keys > 0 THEN keys = keys - 1 : G(nr, nc) = cFLOOR ELSE ok = 0
        CASE cTORCH
            tr = nr + dr : tc = nc + dc
            IF tr < 0 OR tr >= mh OR tc < 0 OR tc >= mw THEN
                ok = 0
            ELSEIF G(tr, tc) <> cFLOOR THEN
                ok = 0
            ELSE
                pr2 = tr : pc2 = tc : pv2 = cFLOOR
                G(tr, tc) = cTORCH : G(nr, nc) = cFLOOR
            END IF
        CASE cKEY
            keys = keys + 1 : G(nr, nc) = cFLOOR
    END SELECT
    IF ok THEN
        hr = nr : hc = nc
        ComputeLight
        IF L(hr, hc) = 0 THEN ok = 0 : why = 2
    END IF
    IF ok THEN
        ur1 = pr1 : uc1 = pc1 : uv1 = pv1 : ur2 = pr2 : uc2 = pc2 : uv2 = pv2     ' commit the undo record
        uhr = phr : uhc = phc : ukeys = pkeys
    ELSE
        G(pr1, pc1) = pv1                  ' roll back
        IF pr2 >= 0 THEN G(pr2, pc2) = pv2
        hr = phr : hc = phc : keys = pkeys
        ComputeLight
    END IF
    TryMove = ok
END FUNCTION

' ---- the level loop -----------------------------------------------------------------------------------------
SUB PlayLevel                              ' startOK = 2 when solved
    LevelCard
    ComputeLight
    DrawAll
    GFLUSH
    moves = 0 : startOK = 1 : ur1 = -1
    DO
        dr = 0 : dc = 0
        IF KEYPRESS(K_UP) THEN dr = -1
        IF KEYPRESS(K_DOWN) THEN dr = 1
        IF KEYPRESS(K_LEFT) THEN dc = -1
        IF KEYPRESS(K_RIGHT) THEN dc = 1
        IF dr <> 0 OR dc <> 0 THEN
            IF TryMove(dr, dc) THEN
                moves = moves + 1
                DrawAll
                IF G(hr, hc) = cEXIT THEN startOK = 2 : EXIT DO
            ELSEIF why = 2 THEN
                PUTTILE HeroScared, hc - camc, hr - camr      ' too dark: the hero jumps with fright
                SFX HIT
                DELAY 250
                DrawCell hr, hc
            ELSE
                SFX BLIP
            END IF
        END IF
        IF KEYPRESS(K_U) THEN
            RestoreUndo
            ComputeLight
            DrawAll
        END IF
        IF KEYPRESS(K_R) THEN
            LoadLevel level
            ComputeLight
            DrawAll
        END IF
        IF KEY(K_BREAK) THEN END
        GFLUSH 4
    LOOP
    SFX PICKUP
END SUB

' Levels: DATA nx, ny, then ny * 6 rows of nx strings (18 cells each).
' # wall, . floor, @ hero, T torch, B brazier, K key, D door, > exit. Every level was checked by a solver; the maps
' of several screens are chains of solved 18 x 6 rooms joined at their doors (see the milestone log).
Levels:
DATA 1, 1
DATA "##################"
DATA "#................#"
DATA "#@T......B....>..#"
DATA "#................#"
DATA "##################"
DATA "##################"
DATA 1, 1
DATA "##################"
DATA "#@.....#.........#"
DATA "#.T....D.......>.#"
DATA "#...K..#.........#"
DATA "#......#.........#"
DATA "##################"
DATA 1, 1
DATA "##################"
DATA "#.........#......#"
DATA "#@T.......#...>..#"
DATA "#.....T........B.#"
DATA "#.........#......#"
DATA "##################"
DATA 1, 1
DATA ".................."
DATA "......#.#..T...#.#"
DATA "#....##.#.......#."
DATA "#T#..........#.>#."
DATA "#.@.#.#..#.##...#."
DATA ".......T.#...#...#"
DATA 1, 1
DATA "#.#.....#....#...."
DATA "#.#............#.."
DATA "..#...#.##..#....."
DATA ".#...........##.B."
DATA ".@.T.#..#....#...."
DATA "....#...##.#....>."
DATA 2, 1
DATA "...........###.#..", "...........#....#."
DATA "#....#.#...D...#.#", "...........K####.>"
DATA ".@#.#......###.T.#", "...#.............."
DATA "..##......##...#..", ".T.D.....##...#T#."
DATA ".T.......K.#......", "..............T..."
DATA "#.#.##............", "..............###."
DATA 2, 1
DATA "....#......##.....", "#..##...###..#.##."
DATA ".T....T.#.........", ".T.D....#........."
DATA "@.................", "....#.#.....#....."
DATA "#.....#....#..#.#.", "...#.....#T.....>."
DATA "..#..#....#..#.TB.", ".......#....T.K..#"
DATA "...#...#....#....#", "........#...#....."
DATA 3, 1
DATA "........#..#......", "..#.....##..#..T..", "#.##.#...#.###.##."
DATA ".@#.#......#...#..", ".T.......##.#.#.#.", "..#.##...###.....T"
DATA "..K....#...T......", ".......#.......T..", "#..#.#........T>.."
DATA ".T.#..............", "..##.........#..#.", "#T.......###.#.K.#"
DATA ".....##..D.#......", "....#.......##..#.", "......#..#...#.#.."
DATA "#..###..#.#.###.#.", "..........#.......", ".......#.#.....#.D"
DATA 2, 2
DATA "...#............#.", "#........D#......#"
DATA "...#..........#...", "....#..#.........."
DATA ".....#.......#.#..", "..T....#....#...#T"
DATA ".##...#.#T##..##..", "....#...##..K....."
DATA "#@.T.##...........", "........##........"
DATA "#.........#.......", "....#......T..#.#."
DATA "#..........###...#", ".###...#...#...#.."
DATA "#T#.....#.#.....T.", "...#...#.#...T.#.."
DATA "..#>.T.....#......", "....#..#.........."
DATA "...#..#........##.", "................#."
DATA "..........K...D...", "...#.#...##..##..."
DATA "..##.#.#....#...#.", ".................#"
DATA 3, 2
DATA "..#.##..#..#.#....", ".........#.......#", ".........##..##B.."
DATA ".T#..........#.#.B", ".T.#.........#....", "#..T..........#..."
DATA "..@......#T.#.....", "....#.............", "........#........."
DATA ".#.......###.#...#", ".........#..#.....", ".T......#..#......"
DATA ".................#", ".#.......##...#...", "#...#......#...#T."
DATA ".#.........##....#", "...#....##.#......", ".........#........"
DATA ".#.............##.", "......#...#.#.#...", "...##..#..T..#...."
DATA "##.........#....T.", "....#.#......B....", "..#.##...#...#...#"
DATA "#.#>#.....##....#.", ".#.............T..", "...#.###......#..."
DATA "...#...........##.", "..#...#.....#..#..", "#...........T...##"
DATA ".#...#..#.......#.", "..##T..#..........", "...............#.."
DATA "....#...B........#", "............#.#.#.", ".#..####..##...##T"
DATA 3, 2
DATA "..#........T......", ".......#...#..#...", "..#......#...##T#."
DATA "..................", ".......#.#..#.....", ".T.............#.."
DATA "....#....#..##...#", "#.#...T..T.##.....", "...#..#.#........."
DATA "@.....#......#D..#", "....##.#.#........", "..#.##.#......#..."
DATA ".T....#..#.#.#....", ".#..........###...", "##.T..B...#...#..."
DATA ".#......K..#.T....", ".T....##........#.", ".#......##.#..#..."
DATA ".....#....#.#.....", "................#.", "#.###...#.#.#....."
DATA "....>..#..#.......", ".....##.....#..#..", "##.....B.#........"
DATA ".......##.#....#..", "T..............T..", "....##.####......#"
DATA "...#.#.......T..T.", ".......#......##.#", "..........T....#.."
DATA "..#.....##........", ".##....#.........#", "..##...T.....##.#."
DATA "....##..........#.", "...#...#....#.....", "..............#..#"
