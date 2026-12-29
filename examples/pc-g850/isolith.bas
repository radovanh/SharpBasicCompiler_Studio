' isolith.bas -- SBC game in 20 rooms: an isometric stone-pushing puzzle for the PC-G850 (144x48).
' Push stones to fill pits, to hold switches down and to build steps, and climb to the flag. The hero climbs one
' level at a time; a stone that cannot be pushed any further is a step. The room (192 x 96) scrolls with the hero.
' Arrows: up = up-right, right = down-right, down = down-left, left = up-left. C turns the arrows by a quarter.
' U = undo (up to 255 steps), R = restart the room, M held = flat map, SPACE held + arrows = look around, BREAK = quit.
' Nothing is saved, so every room has a code of four letters (on its card and on the flat map): C on the title screen
' continues there.
' Rules: examples\g850\isolith\SPEC.md. The art and the rooms at the end are written by isolith\isolith_tool.py.
$TARGET PC-G850
$NOFLOAT
$PREFER SPEED GRAPHICS
$FONTSET MINI, LETTERS, DIGITS, PUNCT
$FONTSET BIG, RETRO, LETTERS
$SOUND OFF

CONST NROOMS = 20
CONST HZ = 9                             ' height of a level in pixels
CONST kSWITCH = 1, kEXIT = 2, kBORDER = 9
' the frames of the sprite Part: tops (left half, then right half) and faces
CONST mPIT = 3, mSTONE = 4, mSTONE2 = 5, mSWITCH = 6, mHELD = 7, mEXIT = 8, mHERO = 9     ' frames of MapCell
CONST pFIXED = 0, pSTONE = 2, pEXIT = 4, pPIT = 6, pFILLED = 8, pSWITCH = 10, pFACES = 12

' the room with a border of one cell: cell (x, y) is at (y + 1) * 10 + x + 1
DIM SHARED B(99), T(99), K(99) AS BYTE   ' fixed height (-1 = pit), height with stones, kind
DIM SHARED hero, back, mirror, turned, room, moves, switches, camx, camy
DIM SHARED par, solved                   ' steps of the shortest solution; steps of the room just solved (0 = none)
DIM SHARED rname$ AS STRING * 8, code$ AS STRING * 4
DIM SHARED UD(255) AS BYTE               ' undo ring: direction 0..3, + 4 if a stone was pushed
DIM SHARED uptr, ucount

DO
    Title
    DO
        LoadRoom
        PlayRoom
        room = room + 1
    LOOP UNTIL room >= NROOMS
    Finale
    room = 0
LOOP

SUB Title
    solved = 0
    DO
        CLS
        GFXPRINT BIG, (144 - GFXWIDTH(BIG, "ISOLITH")) \ 2, 1, "ISOLITH"
        GFXPRINT MINI, 20, 19, "PUSH STONES, BUILD STEPS,"
        GFXPRINT MINI, 20, 26, "CLIMB TO THE FLAG"
        GFXPRINT MINI, 20, 35, "SPACE = START"
        GFXPRINT MINI, 20, 42, "C = CONTINUE WITH A ROOM CODE"
        GFLUSH
        DO
            IF KEY(K_BREAK) THEN END
            IF KEYPRESS(K_SPACE) THEN EXIT SUB
        LOOP UNTIL KEYPRESS(K_C)
    LOOP UNTIL EnterCode
END SUB

FUNCTION EnterCode AS INTEGER            ' 1 = room is set to the room of the code
    DIM e$ AS STRING * 4
    CLS
    GFXPRINT MINI, 20, 4, "TYPE THE CODE OF A ROOM:"
    e$ = ""
    FOR j = 0 TO 3
        WAITKEY "ABCDEFGHIJKLMNOPQRSTUVWXYZ" TO k$
        e$ = e$ + k$
        GFXPRINT BIG, 50 + j * 11, 16, k$
        GFLUSH
    NEXT j
    EnterCode = 0
    RESTORE Rooms
    FOR j = 0 TO NROOMS - 1
        ReadHead
        IF code$ = e$ THEN room = j : EnterCode = 1 : EXIT FUNCTION
        FOR i = 1 TO 4 : READ s$ : NEXT i
    NEXT j
    GFXPRINT MINI, 20, 38, "NO SUCH CODE"
    SFX HIT
    DELAY 900
END FUNCTION

SUB Finale
    CLS
    GFXPRINT BIG, 18, 6, "WELL CLIMBED"
    GFXPRINT MINI, 20, 26, "ALL ROOMS ARE SOLVED."
    GFXPRINT MINI, 20, 38, "SPACE = TITLE"
    GFLUSH
    SFX BONUS
    DO
        IF KEY(K_BREAK) THEN END
    LOOP UNTIL KEYPRESS(K_SPACE)
END SUB

SUB ReadHead
    READ rname$, code$, par, x, y
    hero = (y + 1) * 10 + x + 1
END SUB

SUB LoadRoom
    RESTORE Rooms
    FOR n = 1 TO room
        ReadHead
        FOR i = 1 TO 4 : READ s$ : NEXT i
    NEXT n
    ReadHead
    FOR i = 0 TO 99
        B(i) = 0 : T(i) = 0 : K(i) = kBORDER
    NEXT i
    switches = 0
    i = 11
    FOR n = 1 TO 4
        READ s$
        FOR x = 1 TO 16
            v = ASC(MID$(s$, x, 1)) - 65
            B(i) = (v AND 3) - 1
            T(i) = B(i) + ((v \ 4) AND 1)
            K(i) = v \ 8
            IF K(i) = kSWITCH THEN switches = switches + 1
            i = i + 1
            IF x = 8 OR x = 16 THEN i = i + 2
        NEXT x
    NEXT n
    back = 0 : mirror = 0 : moves = 0 : ucount = 0
    camx = 24 : camy = 16
END SUB

' the number of switches with a stone on them
FUNCTION Held AS INTEGER
    c = 0
    IF switches > 0 THEN
        FOR i = 11 TO 88
            IF K(i) = kSWITCH THEN
                IF T(i) > B(i) THEN c = c + 1
            END IF
        NEXT i
    END IF
    Held = c
END FUNCTION

' sets the picture of the hero for a direction (0 up-right, 1 down-right, 2 down-left, 3 up-left); its index offset
FUNCTION Turn(dirn) AS INTEGER
    SELECT CASE dirn
        CASE 0 : Turn = -10 : back = 1 : mirror = 1
        CASE 1 : Turn = 1 : back = 0 : mirror = 0
        CASE 2 : Turn = 10 : back = 0 : mirror = 1
        CASE ELSE : Turn = -1 : back = 1 : mirror = 0
    END SELECT
END FUNCTION

' one step in a direction; 1 if the hero moved
FUNCTION TryStep(dirn) AS INTEGER
    TryStep = 0
    d = Turn(dirn)
    u = dirn
    n = hero + d
    h = T(hero)
    IF K(n) = kBORDER OR T(n) < 0 OR T(n) > h + 1 THEN EXIT FUNCTION
    IF T(n) = h + 1 AND T(n) > B(n) THEN
        m = n + d
        IF K(m) <> kBORDER AND K(m) <> kEXIT AND T(m) <= h THEN
            T(n) = T(n) - 1
            T(m) = T(m) + 1
            u = dirn + 4
        END IF
    END IF
    hero = n
    UD(uptr) = u
    uptr = (uptr + 1) AND 255
    IF ucount < 255 THEN ucount = ucount + 1
    moves = moves + 1
    TryStep = 1
END FUNCTION

SUB UndoStep
    uptr = (uptr + 255) AND 255
    ucount = ucount - 1
    moves = moves - 1
    u = UD(uptr)
    d = Turn(u AND 3)
    IF u >= 4 THEN                       ' the stone comes back to where the hero stands
        T(hero + d) = T(hero + d) - 1
        T(hero) = T(hero) + 1
    END IF
    hero = hero - d
END SUB

' the view follows the hero with a dead zone, so that most steps do not move the picture
SUB Camera
    x = hero MOD 10 - 1 : y = hero \ 10 - 1
    hx = 96 + (x - y) * 12
    hy = (x + y) * 6 - HZ * T(hero)
    WHILE hx - camx < 48 AND camx > 0 : camx = camx - 24 : WEND
    WHILE hx - camx > 96 AND camx < 48 : camx = camx + 24 : WEND
    WHILE hy - camy < 12 : camy = camy - 8 : WEND
    WHILE hy - camy > 28 AND camy < 48 : camy = camy + 8 : WEND
END SUB

SUB DrawTop(p, x, y)
    PUTSPRITE Part, x, y, p, MASK
    PUTSPRITE Part, x + 12, y, p + 1, MASK
END SUB

SUB DrawRoom
    LINE (0, 0)-(143, 47), R, BF
    PUTPICTURE FloorPic, 0, -camx, -camy
    PUTPICTURE FloorPic, 1, 96 - camx, -camy
    PUTPICTURE FloorPic, 2, -camx, 48 - camy
    PUTPICTURE FloorPic, 3, 96 - camx, 48 - camy
    held1 = Held
    FOR s = 0 TO 14                      ' from the back to the front
        x0 = 0 : IF s > 7 THEN x0 = s - 7
        x1 = s : IF x1 > 7 THEN x1 = 7
        py = s * 6 - camy
        IF py > 77 THEN EXIT FOR         ' even two levels and the hero end below the screen
        px = 84 + (x0 + x0 - s) * 12 - camx
        i = (s - x0 + 1) * 10 + x0 + 1
        FOR x = x0 TO x1
            IF py > -12 AND px > -24 AND px < 144 THEN
                h = T(i) : f = B(i) : kd = K(i)
                IF h <= 0 THEN
                    IF h < 0 THEN
                        DrawTop pPIT, px, py
                    ELSEIF f < 0 THEN
                        DrawTop pFILLED, px, py
                    ELSEIF kd = kSWITCH THEN
                        DrawTop pSWITCH, px, py
                    ELSEIF kd = kEXIT THEN
                        DrawTop pEXIT, px, py
                    END IF
                ELSE
                    yy = py
                    FOR l = 0 TO h - 1
                        p = pFACES : IF l >= f THEN p = pFACES + 2
                        IF T(i + 10) <= l THEN PUTSPRITE Part, px, yy - 3, p, MASK
                        IF T(i + 1) <= l THEN PUTSPRITE Part, px + 12, yy - 3, p + 1, MASK
                        yy = yy - HZ
                    NEXT l
                    p = pFIXED
                    IF h > f THEN
                        p = pSTONE
                    ELSEIF kd = kSWITCH THEN
                        p = pSWITCH
                    ELSEIF kd = kEXIT THEN
                        p = pEXIT
                    END IF
                    DrawTop p, px, yy
                END IF
                IF kd = kEXIT AND held1 = switches THEN PUTSPRITE Flag, px + 11, py - 6 - HZ * h, MASK
                IF i = hero THEN
                    mx = px + 4 + mirror : my = py - 8 - HZ * h
                    PUTSPRITE Hero1, mx, my, back, MASK, FLIP mirror
                END IF
            END IF
            px = px + 24
            i = i - 9
        NEXT x
    NEXT s
    IF T(hero + 11) - T(hero) >= 2 THEN PUTSPRITE Hero1, mx, my, back, XOR, FLIP mirror     ' hidden: shine through
    LINE (99, 41)-(143, 47), R, BF
    GFXPRINT MINI, 101, 42, "R"; room + 1; " M"; moves
    IF switches > 0 THEN GFXPRINT MINI, 132, 42, held1; "/"; switches
    GFLUSH
END SUB

SUB LookAround                           ' while SPACE is held the arrows move the view
    ox = camx : oy = camy
    WHILE KEY(K_SPACE)
        nx = camx : ny = camy
        IF KEYPRESS(K_LEFT) AND camx > 0 THEN nx = camx - 24
        IF KEYPRESS(K_RIGHT) AND camx < 48 THEN nx = camx + 24
        IF KEYPRESS(K_UP) AND camy > -16 THEN ny = camy - 16
        IF KEYPRESS(K_DOWN) AND camy < 48 THEN ny = camy + 16
        IF nx <> camx OR ny <> camy THEN camx = nx : camy = ny : DrawRoom
    WEND
    IF ox <> camx OR oy <> camy THEN camx = ox : camy = oy : DrawRoom
END SUB

SUB FlatMap                              ' while M is held; turned with the arrows: up on the map is the UP key
    held1 = Held
    CLS
    FOR y = 0 TO 7
        FOR x = 0 TO 7
            i = y * 10 + x + 11
            px = x * 6 : py = y * 6
            IF turned THEN px = 42 - y * 6 : py = x * 6
            h = T(i)
            p = h : IF h < 0 THEN p = mPIT
            PUTSPRITE MapCell, px, py, p, MASK
            p = 0
            IF h > 0 AND h > B(i) THEN
                p = mSTONE + h - 1
                IF K(i) = kSWITCH THEN p = mHELD
            ELSEIF K(i) = kSWITCH THEN
                p = mSWITCH
            ELSEIF K(i) = kEXIT THEN
                p = mEXIT
            END IF
            IF i = hero THEN p = mHERO
            IF p > 0 THEN PUTSPRITE MapCell, px, py, p, MASK
        NEXT x
    NEXT y
    GFXPRINT MINI, 54, 1, room + 1; " "; rname$; "  "; code$
    GFXPRINT MINI, 54, 8, "MOVES "; moves; "  BEST "; par
    IF switches > 0 THEN GFXPRINT MINI, 54, 16, "SWITCHES "; held1; "/"; switches
    LINE (54, 24)-(143, 24)
    FOR p = 0 TO 3                       ' the legend: heights 0, 1, 2 and the pit
        PUTSPRITE MapCell, 54 + p * 22, 29, p, MASK
    NEXT p
    GFXPRINT MINI, 62, 29, "0" : GFXPRINT MINI, 84, 29, "1" : GFXPRINT MINI, 106, 29, "2"
    GFXPRINT MINI, 128, 29, "PIT"
    PUTSPRITE MapCell, 54, 40, mSTONE, MASK
    GFXPRINT MINI, 62, 40, "STONE"
    PUTSPRITE MapCell, 88, 40, mSWITCH, MASK
    GFXPRINT MINI, 96, 40, "SWITCH"
    GFLUSH
    DO : LOOP WHILE KEY(K_M)
    DrawRoom
END SUB

SUB RoomCard
    CLS
    IF solved > 0 THEN GFXPRINT MINI, 20, 0, "SOLVED IN "; solved; " STEPS"
    GFXPRINT BIG, (144 - GFXWIDTH(BIG, rname$)) \ 2, 10, rname$
    GFXPRINT MINI, 20, 31, "ROOM "; room + 1; "   BEST "; par; "   CODE "; code$
    GFXPRINT MINI, 20, 41, "SPACE = GO"
    GFLUSH
    DO
        IF KEY(K_BREAK) THEN END
    LOOP UNTIL KEYPRESS(K_SPACE)
END SUB

SUB PlayRoom
    RoomCard
    Camera
    DrawRoom
    DO
        IF KEY(K_SPACE) THEN LookAround
        IF KEY(K_M) THEN FlatMap
        dirn = -1
        IF KEYPRESS(K_UP) THEN dirn = 0
        IF KEYPRESS(K_RIGHT) THEN dirn = 1
        IF KEYPRESS(K_DOWN) THEN dirn = 2
        IF KEYPRESS(K_LEFT) THEN dirn = 3
        IF dirn >= 0 THEN
            IF turned THEN dirn = (dirn + 3) AND 3
            IF TryStep(dirn) THEN
                Camera
                DrawRoom
                IF K(hero) = kEXIT THEN
                    IF Held = switches THEN
                        solved = moves
                        SFX PICKUP
                        DELAY 400
                        EXIT DO
                    END IF
                END IF
            ELSE
                DrawRoom                 ' only turns
                SFX BLIP
            END IF
        END IF
        IF KEYPRESS(K_U) THEN
            IF ucount > 0 THEN
                UndoStep
                Camera
                DrawRoom
            ELSE
                SFX BLIP
            END IF
        END IF
        IF KEYPRESS(K_C) THEN turned = 1 - turned : SFX BLIP
        IF KEYPRESS(K_R) THEN LoadRoom : Camera : DrawRoom
        IF KEY(K_BREAK) THEN END
    LOOP
END SUB

' >>> GENERATED by isolith/isolith_tool.py export (edit isolith/art.txt and isolith/rooms.txt instead)
' frame 0: TopFixed left
' frame 1: TopFixed right
' frame 2: TopStone left
' frame 3: TopStone right
' frame 4: TopExit left
' frame 5: TopExit right
' frame 6: TopPit left
' frame 7: TopPit right
' frame 8: TopFilled left
' frame 9: TopFilled right
' frame 10: TopSwitch left
' frame 11: TopSwitch right
' frame 12: FaceFixedL
' frame 13: FaceFixedR
' frame 14: FaceStoneL
' frame 15: FaceStoneR
SPRITE Part, 16, 16, FRAMES 16
    ROW "..........##...."
    ROW "........##oo...."
    ROW "......##oooo...."
    ROW "....##oooooo...."
    ROW "..##oooooooo...."
    ROW "##oooooooooo...."
    ROW "##oooooooooo...."
    ROW "..##oooooooo...."
    ROW "....##oooooo...."
    ROW "......##oooo...."
    ROW "........##oo...."
    ROW "..........##...."
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
FRAME
    ROW "##.............."
    ROW "oo##............"
    ROW "oooo##.........."
    ROW "oooooo##........"
    ROW "oooooooo##......"
    ROW "oooooooooo##...."
    ROW "oooooooooo##...."
    ROW "oooooooo##......"
    ROW "oooooo##........"
    ROW "oooo##.........."
    ROW "oo##............"
    ROW "##.............."
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
FRAME
    ROW "..........##...."
    ROW "........##oo...."
    ROW "......##oooo...."
    ROW "....##ooooo#...."
    ROW "..##ooooo##o...."
    ROW "##ooooo##ooo...."
    ROW "##ooooo##ooo...."
    ROW "..##ooooo##o...."
    ROW "....##ooooo#...."
    ROW "......##oooo...."
    ROW "........##oo...."
    ROW "..........##...."
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
FRAME
    ROW "##.............."
    ROW "oo##............"
    ROW "oooo##.........."
    ROW "#ooooo##........"
    ROW "o##ooooo##......"
    ROW "ooo##ooooo##...."
    ROW "ooo##ooooo##...."
    ROW "o##ooooo##......"
    ROW "#ooooo##........"
    ROW "oooo##.........."
    ROW "oo##............"
    ROW "##.............."
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
FRAME
    ROW "..........##...."
    ROW "........####...."
    ROW "......##oooo...."
    ROW "....########...."
    ROW "..##oooooooo...."
    ROW "############...."
    ROW "##oooooooooo...."
    ROW "..##########...."
    ROW "....##oooooo...."
    ROW "......######...."
    ROW "........##oo...."
    ROW "..........##...."
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
FRAME
    ROW "##.............."
    ROW "####............"
    ROW "oooo##.........."
    ROW "########........"
    ROW "oooooooo##......"
    ROW "############...."
    ROW "oooooooooo##...."
    ROW "##########......"
    ROW "oooooo##........"
    ROW "######.........."
    ROW "oo##............"
    ROW "##.............."
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
FRAME
    ROW "..........##...."
    ROW "........##o#...."
    ROW "......###o#o...."
    ROW "....##o#o#o#...."
    ROW "..###o#o#o##...."
    ROW "##o#o#o#####...."
    ROW "###o#o######...."
    ROW "..##########...."
    ROW "....########...."
    ROW "......######...."
    ROW "........####...."
    ROW "..........##...."
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
FRAME
    ROW "##.............."
    ROW "oo##............"
    ROW "oooo##.........."
    ROW "##oooo##........"
    ROW "####oooo##......"
    ROW "######oooo##...."
    ROW "########oo##...."
    ROW "##########......"
    ROW "########........"
    ROW "######.........."
    ROW "####............"
    ROW "##.............."
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
FRAME
    ROW "..........##...."
    ROW "........##oo...."
    ROW "......##oooo...."
    ROW "....##ooooo#...."
    ROW "..##ooooo##o...."
    ROW "##ooooo##ooo...."
    ROW "##ooooo##ooo...."
    ROW "..##ooooo##o...."
    ROW "....##ooooo#...."
    ROW "......##oooo...."
    ROW "........##oo...."
    ROW "..........##...."
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
FRAME
    ROW "##.............."
    ROW "oo##............"
    ROW "oooo##.........."
    ROW "#ooooo##........"
    ROW "o##ooooo##......"
    ROW "ooo##ooooo##...."
    ROW "ooo##ooooo##...."
    ROW "o##ooooo##......"
    ROW "#ooooo##........"
    ROW "oooo##.........."
    ROW "oo##............"
    ROW "##.............."
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
FRAME
    ROW "..........##...."
    ROW "........##oo...."
    ROW "......##ooo#...."
    ROW "....##ooo##o...."
    ROW "..##ooo##ooo...."
    ROW "##ooo##ooo##...."
    ROW "##ooo##ooo##...."
    ROW "..##ooo##ooo...."
    ROW "....##ooo##o...."
    ROW "......##ooo#...."
    ROW "........##oo...."
    ROW "..........##...."
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
FRAME
    ROW "##.............."
    ROW "oo##............"
    ROW "#ooo##.........."
    ROW "o##ooo##........"
    ROW "ooo##ooo##......"
    ROW "##ooo##ooo##...."
    ROW "##ooo##ooo##...."
    ROW "ooo##ooo##......"
    ROW "o##ooo##........"
    ROW "#ooo##.........."
    ROW "oo##............"
    ROW "##.............."
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
FRAME
    ROW "#o.............."
    ROW "#ooo............"
    ROW "#ooo#o.........."
    ROW "#ooo#ooo........"
    ROW "##oo#oooo#......"
    ROW "#o###oooo#oo...."
    ROW "#o#o##ooo#oo...."
    ROW "#o#ooo##o#oo...."
    ROW "###oooo###oo...."
    ROW "..##ooo#oo##...."
    ROW "....##o#oooo...."
    ROW "......##oooo...."
    ROW "........##oo...."
    ROW "..........##...."
    ROW "................"
    ROW "................"
FRAME
    ROW "..........##...."
    ROW "........o#o#...."
    ROW "......###o##...."
    ROW "....o#o#o#o#...."
    ROW "..#o#o###o##...."
    ROW "o###o#o#o#o#...."
    ROW "#o#o#o######...."
    ROW "o#####o#o#o#...."
    ROW "#o#o#o#o####...."
    ROW "##o###o###......"
    ROW "#o#o#o##........"
    ROW "o#o###.........."
    ROW "#o##............"
    ROW "##.............."
    ROW "................"
    ROW "................"
FRAME
    ROW "#o.............."
    ROW "#ooo............"
    ROW "#ooooo.........."
    ROW "#ooooooo........"
    ROW "#oo###oooo......"
    ROW "#oo#oo##ooo#...."
    ROW "#oo#oooo#oo#...."
    ROW "#oo#oooo#oo#...."
    ROW "##oo##oo#oo#...."
    ROW "..##oo###oo#...."
    ROW "....##ooooo#...."
    ROW "......##ooo#...."
    ROW "........##o#...."
    ROW "..........##...."
    ROW "................"
    ROW "................"
FRAME
    ROW "..........##...."
    ROW "........o#o#...."
    ROW "......#ooo##...."
    ROW "....o#ooooo#...."
    ROW "..#ooo###o##...."
    ROW "o#oo##oo#oo#...."
    ROW "#oo#oooo#o##...."
    ROW "o#o#oooo#oo#...."
    ROW "#oo#oo##oo##...."
    ROW "o#o###oo##......"
    ROW "#ooooo##........"
    ROW "o#oo##.........."
    ROW "#o##............"
    ROW "##.............."
    ROW "................"
    ROW "................"
END SPRITE

' frame 0: front
' frame 1: back
SPRITE Hero1, 16, 16, FRAMES 2
    ROW "...oooooooo....."
    ROW "...o######o....."
    ROW "..oo######oo...."
    ROW "ooo########ooo.."
    ROW "o############o.."
    ROW "ooo#oooooo#ooo.."
    ROW "..o#oo#o#o#o...."
    ROW "..o#oo#o#o#o...."
    ROW ".ooo#oooo#ooo..."
    ROW "oo##########oo.."
    ROW "o#o########o#o.."
    ROW "o#o##oooo##o#o.."
    ROW "oooo######oooo.."
    ROW "...o##oo##o....."
    ROW "...o##oo##o....."
    ROW "...o###o###o...."
FRAME
    ROW "...oooooooo....."
    ROW "...o######o....."
    ROW "..oo######oo...."
    ROW "ooo########ooo.."
    ROW "o############o.."
    ROW "ooo########ooo.."
    ROW "..o########o...."
    ROW "..o#o####o#o...."
    ROW ".ooo######ooo..."
    ROW "oo##########oo.."
    ROW "o#o#oooooo#o#o.."
    ROW "o#o#o####o#o#o.."
    ROW "oooo##oo##oooo.."
    ROW "...o##oo##o....."
    ROW "...o##oo##o....."
    ROW "...o###o###o...."
END SPRITE

SPRITE Flag, 8, 16
    ROW "o#oooo.."
    ROW "o###oooo"
    ROW "o#####oo"
    ROW "o######o"
    ROW "o#####oo"
    ROW "o###oooo"
    ROW "o#ooo..."
    ROW "o#o....."
    ROW "o#o....."
    ROW "o#o....."
    ROW "o#o....."
    ROW "o#o....."
    ROW "........"
    ROW "........"
    ROW "........"
    ROW "........"
END SPRITE

' frame 0: MapH0
' frame 1: MapH1
' frame 2: MapH2
' frame 3: MapPit
' frame 4: MapStone
' frame 5: MapStone2
' frame 6: MapSwitch
' frame 7: MapHeld
' frame 8: MapExit
' frame 9: MapHero
SPRITE MapCell, 8, 8, FRAMES 10
    ROW "oooooo.."
    ROW "oooooo.."
    ROW "oooooo.."
    ROW "oooooo.."
    ROW "oooooo.."
    ROW "ooooo#.."
    ROW "........"
    ROW "........"
FRAME
    ROW "#oo#oo.."
    ROW "oooooo.."
    ROW "oooooo.."
    ROW "#oo#oo.."
    ROW "oooooo.."
    ROW "oooooo.."
    ROW "........"
    ROW "........"
FRAME
    ROW "#o#o#o.."
    ROW "o#o#o#.."
    ROW "#o#o#o.."
    ROW "o#o#o#.."
    ROW "#o#o#o.."
    ROW "o#o#o#.."
    ROW "........"
    ROW "........"
FRAME
    ROW "######.."
    ROW "######.."
    ROW "######.."
    ROW "######.."
    ROW "######.."
    ROW "######.."
    ROW "........"
    ROW "........"
FRAME
    ROW ".####..."
    ROW "#oooo#.."
    ROW "#oooo#.."
    ROW "#oooo#.."
    ROW "#oooo#.."
    ROW ".####..."
    ROW "........"
    ROW "........"
FRAME
    ROW ".####..."
    ROW "#oooo#.."
    ROW "#o##o#.."
    ROW "#o##o#.."
    ROW "#oooo#.."
    ROW ".####..."
    ROW "........"
    ROW "........"
FRAME
    ROW "oooooo.."
    ROW "o#oo#o.."
    ROW "oo##oo.."
    ROW "oo##oo.."
    ROW "o#oo#o.."
    ROW "oooooo.."
    ROW "........"
    ROW "........"
FRAME
    ROW ".####..."
    ROW "##oo##.."
    ROW "#o##o#.."
    ROW "#o##o#.."
    ROW "##oo##.."
    ROW ".####..."
    ROW "........"
    ROW "........"
FRAME
    ROW "o#oooo.."
    ROW "o###oo.."
    ROW "o####o.."
    ROW "o###oo.."
    ROW "o#oooo.."
    ROW "o#oooo.."
    ROW "........"
    ROW "........"
FRAME
    ROW ".####..."
    ROW "######.."
    ROW "#o##o#.."
    ROW "######.."
    ROW "##oo##.."
    ROW ".####..."
    ROW "........"
    ROW "........"
END SPRITE

' the empty floor: top left, top right, bottom left, bottom right
PICTURE FloorPic, 96, 48, FRAMES 4
    PAGE "0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000808040406060D0901808440412024501"
    PAGE "00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000808040402020501018187424464291814400110044001100C581524225245C18"
    PAGE "00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000080804040602010104808140446061D09511024205140C48091804440712014104909170646061D09511024205140C480"
    PAGE "0000000000000000000000000000000000000000000000000000000000000000808040406060D09018084404120245011101470214044908949071606460D1901C084504120245011101470214044908949071606460D1901C08450412024501"
    PAGE "00000000000000000000000000000000808040402020501018187424464291814400110044001100C581524225245C1819187424474291814400110044001100C581524225245C1819187424474291814400110044001100C581524225245C18"
    PAGE "80804040602010104808140446061D09511024205140C48091804440712014104909170646061D09511024205140C48091804440712014104909170646061D09511024205140C48091804440712014104909170646061D09511024205140C480"
FRAME
    PAGE "110146021404480890906060404080800000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000"
    PAGE "19187424474291814400110044001100C581524224245818101060204040808000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000"
    PAGE "91804440712014104909170646061D09511024205140C480918044407120141049091606440418085010202040408080000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000"
    PAGE "1101470214044908949071606460D1901C084504120245011101470214044908949071606460D1901C08450412024501110146021404480890906060404080800000000000000000000000000000000000000000000000000000000000000000"
    PAGE "19187424474291814400110044001100C581524225245C1819187424474291814400110044001100C581524225245C1819187424474291814400110044001100C581524224245818101060204040808000000000000000000000000000000000"
    PAGE "91804440712014104909170646061D09511024205140C48091804440712014104909170646061D09511024205140C48091804440712014104909170646061D09511024205140C480918044407120141049091606440418085010202040408080"
FRAME
    PAGE "0101030204040908141031206460D1901C084504120245011101470214044908949071606460D1901C084504120245011101470214044908949071606460D1901C084504120245011101470214044908949071606460D1901C08450412024501"
    PAGE "000000000000000000000000000000000101020205040C0819183424474291814400110044001100C581524225245C1819187424474291814400110044001100C581524225245C1819187424474291814400110044001100C581524225245C18"
    PAGE "00000000000000000000000000000000000000000000000000000000000000000101030206060D09111024205140C48091804440712014104909170646061D09511024205140C48091804440712014104909170646061D09511024205140C480"
    PAGE "0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000101030204040908141031206460D1901C084504120245011101470214044908949071606460D1901C08450412024501"
    PAGE "000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000101020205040C0819183424474291814400110044001100C581524225245C18"
    PAGE "00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000101030206060D09111024205140C480"
FRAME
    PAGE "1101470214044908949071606460D1901C084504120245011101470214044908949071606460D1901C084504120245011101470214044908949071606460D1901C08450412024501110147021404490894907160242011100C08050402020101"
    PAGE "19187424474291814400110044001100C581524225245C1819187424474291814400110044001100C581524225245C1819187424474291814400110044001100C581524225241C18090804040302010100000000000000000000000000000000"
    PAGE "91804440712014104909170646061D09511024205140C48091804440712014104909170646061D09511024205140C480918044403120141009090706020201010000000000000000000000000000000000000000000000000000000000000000"
    PAGE "1101470214044908949071606460D1901C08450412024501110147021404490894907160242011100C08050402020101000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000"
    PAGE "19187424474291814400110044001100C581524225241C18090804040302010100000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000"
    PAGE "918044403120141009090706020201010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000"
END PICTURE

' a room: name, code, shortest solution, hero x, y, then 4 strings of 16 cells; a cell is the letter
' A + (height + 1) + 4 * stone + 8 * kind (1 switch, 2 exit)
Rooms:
DATA "STEP", "DKHZ", 9, 6, 6
DATA "DDDDCBBBDBBBBBBB", "DBBBBBBBTBBBBBBB", "DBBBBBBBDBBBFBBB", "CBBBBBBBBBBBBBBB"
DATA "GAP", "QNRB", 15, 7, 7
DATA "DDDDABBBTBBBABBB", "DBBBABFBDBBBABBB", "DBBBABBBDBBBABFB", "CBBBABBBBBBBABBB"
DATA "MOAT", "TFZL", 15, 5, 4
DATA "DDDBBBBBDBABBBBB", "DBABBBAADBABBBBB", "TBABBBBBDBABBBBB", "CBABBBBBBBABBBFB"
DATA "TOWER", "JNMD", 16, 5, 3
DATA "DDDDDDTCDBBBBBBB", "DBBDDBBBDBBBBBFB", "DBBBBBBBDBBBBBBB", "DBBBBJBBCBBBBBBB"
DATA "STAIRS", "PCGG", 24, 5, 7
DATA "TDDCBBBBDBBBBFBB", "DBBCCBBBDBBBBBJB", "DBBBBBBBBBBBBBBB", "BJFBBBBBBBBBBBBB"
DATA "WELL", "FXRS", 19, 3, 3
DATA "DDDDDDBBDBBBBBBB", "DBBBBBBBTBBBBBBB", "DBBBBBBBDBBBBJBB", "DBBFBBABBBFBBBBB"
DATA "LEDGE", "MRQQ", 30, 6, 4
DATA "DDDBBJBBDBBBBBBB", "TBDDBBBBDBBCBBBB", "DBBBBBBBDBBBBBBB", "CBBFBBBBBBBBBBBB"
DATA "FORD", "FMTX", 23, 4, 1
DATA "DDDDDDDBDBABBBBB", "DBTBBBBBDBACBBBB", "DBABBBBBCBABBBBB", "BFAFBBBBBBABBBBB"
DATA "PILLAR", "TZKF", 24, 7, 1
DATA "DDDDDDTBDBBFBBBB", "DBCJBBBBDBDBBBBB", "BBBBBBBBBBFBBBBB", "BJBFBBBBBBBBBBBB"
DATA "HALL", "VPFS", 31, 4, 4
DATA "DTCBBBBBDBFBBBBB", "DBBBBBBBDBBBBBJB", "DBBBBBBBDBBBBBBF", "CBBBBBBBBBBBBBBJ"
DATA "SHAFT", "CPQN", 31, 0, 6
DATA "DDDDDCBBDBBBBBBB", "DBBBFBBBDBTBBBBB", "DBBBBBBBBBBBBBBB", "BBBBABFBBBBJABBB"
DATA "SHELF", "WCBH", 28, 1, 7
DATA "DDTBBBBBDBBBBBBB", "BBBBBBBBBBBBBBBB", "BBBCBBBBBBBCFBFB", "BJBBBBBBBBBBBBBB"
DATA "CANAL", "WFKT", 33, 5, 7
DATA "DDBBBBBBDBBBFJBB", "DBBBBBBBTBBDDBBB", "BBBBBBBBAAAAAAAA", "FBBBFBBBBBBBBBBB"
DATA "TERRACE", "KGWG", 35, 0, 6
DATA "DDDTDDBBDBABBBBJ", "CFACCCBBBJABBBBB", "BBAFBBBBBFABBBBB", "BBABBBBBBBABBBBB"
DATA "COURT", "CFPV", 38, 0, 7
DATA "DDCBBBBBDBBBBBBF", "DBBBBBBBTFBCBBBB", "DBBBBFBBDBJBBBBB", "CBBBBBBJBJBBBBBB"
DATA "HOLLOW", "KJCC", 53, 5, 4
DATA "DDDDDDTBDBBBBFAB", "DBDDBBAJDBBBBBAA", "DFFBBBABDBBBBBAB", "DJBBBCABCBBBBBAB"
DATA "SPIRE", "THVS", 45, 3, 4
DATA "TDBBBBBBDBBBBFFB", "DBBBBBBBCBCBBBBB", "BBBBBBBBJBBBBBBB", "JBBBBBBBBBBBBBBB"
DATA "WEIGHT", "ZTSC", 40, 1, 7
DATA "DDTDDCBBDBBBBCBB", "DBFBBGCKDBBBBCBB", "CBBBBABBBBFBBABB", "BBBBBAJBBBBBFABB"
DATA "PLATEAU", "RTTF", 50, 1, 7
DATA "DDDDTBBBDBFBABBB", "DBBBABCBDBBDCBCB", "BBFAABCBFCBAAFBB", "BBJBABBJBBBBCBBB"
DATA "BRIDGE", "KNFW", 53, 7, 6
DATA "DDDDDDTCDBBBBBBB", "DBBFBBBBDBJBCFBB", "CBBBBBBBAAAAAAAA", "JBBBBFBBBBBBBBBB"
' <<< GENERATED
