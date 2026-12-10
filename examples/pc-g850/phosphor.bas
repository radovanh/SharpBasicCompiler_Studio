' phosphor.bas -- SBC game: a green wireframe tunnel shooter for the PC-G850 (144x48 pixels).
' You fly a small delta ship down a rectangular vector tunnel; diamond drones come at you out of the dark.
' ARROWS steer (the tunnel bends the way you steer), SPACE fires, BREAK stops. Shoot the drones, do not
' let them ram you (5 shield pips); every stage has more of them and everything gets faster.
$TARGET PC-G850
$SOUND OFF
$NOFLOAT
$PREFER SPEED GRAPHICS
$FONTSET MINI, LETTERS, DIGITS, PUNCT

' ---- tuning ---------------------------------------------------------------------------------------------------
CONST ZSHIP = 3, ZAIM = 20, ZFAR = 59 ' depth of the ship, of the reticle, and where drones appear
CONST BV = 8 ' bolt speed, z units per frame
CONST SXMAX = 44, SYMIN = -16, SYMAX = 18 ' ship limits, tunnel units
CONST SXSTEP = 3, SYSTEP = 2 ' steering per frame
CONST COOLDN = 4 ' frames between two bolts
CONST R0 = 14, RMAX = 10 ' drone radius at z = 0 (units) and the cap on screen (pixels)
CONST TOLX = 14, TOLY = 11 ' bolt hits a drone within this many units
CONST TSX = 18, TSY = 13 ' a drone rams the ship within this many units
CONST MAXSH = 5
CONST FRAMEPAD = 14 ' extra milliseconds per frame (0 = as fast as it goes)
CONST DBGSTAGE = 1, DBGSCORE = 0, DBGGOD = 0, DBGFPS = 0, DBGREST = 0 ' debug: first stage, score in hundreds, no damage, frame counter, drones per stage

DIM SHARED ss(63), gs(80), sn(31) ' S(z) perspective, sine x16 (32 steps per turn)
DIM SHARED ex(5), ey(5), ez(5), et(5), ebx(5), eph(5) ' drones: tunnel x, y, depth (1/8), type (0 none), base x, phase
DIM SHARED bz(2), bx(2), by(2) ' bolts: depth (0 = none), x, y
DIM SHARED xs(2), ys(2), xf(2) ' explosions: screen x, y, frames left (0 = none)
DIM SHARED bank, sx, sy, cvx, cvy, rph, ph, qx, qy
DIM SHARED stage, lvl, rest, toSpawn, maxAlive, spawnP, dz8, ev8, shield, cool, snd, hudDirty
DIM SHARED scH, scL, bestH, bestL, frames

FOR i = 0 TO 63 : READ ss(i) : NEXT i
FOR i = 0 TO 80 : READ gs(i) : NEXT i
FOR i = 0 TO 31 : READ sn(i) : NEXT i

bestH = 0 : bestL = 0
TitleScreen
DO
    PlayGame
    GAMEOVER
LOOP

' ---- screens ----------------------------------------------------------------------------------------------
' a perspective ring about the middle (mx, 23): z picks the size
SUB StaticRing(mx, z)
    s = ss(z)
    hw = (58 * s) \ 256
    hh = (23 * s) \ 256
    LINE (mx - hw, 23 - hh) - (mx + hw, 23 + hh),, B
END SUB

SUB TitleScreen
    LINE (0, 0) - (143, 47), R, BF
    FOR z = 0 TO 40 STEP 10
        StaticRing 72, z
    NEXT z
    s = ss(40)
    hw = (58 * s) \ 256
    hh = (23 * s) \ 256
    LINE (14, 0) - (72 - hw, 23 - hh) : LINE (130, 0) - (72 + hw, 23 - hh)
    LINE (14, 46) - (72 - hw, 23 + hh) : LINE (130, 46) - (72 + hw, 23 + hh)
    LINE (36, 8) - (108, 42), R, BF
    LINE (36, 8) - (108, 42),, B
    Centre 72, 10, "== PHOSPHOR =="
    Centre 72, 17, "ARROWS STEER"
    Centre 72, 23, "SPACE FIRES"
    Centre 72, 30, "BEST " + ScoreText$(bestH, bestL)
    Centre 72, 36, "SPACE TO START"
    GFLUSH
    s = 0
    DO
        s = s + 1
        IF KEY(K_BREAK) THEN END
    LOOP UNTIL KEYPRESS(K_SPACE)
    RANDOMIZE s
END SUB

SUB Centre(mx, y, t$)
    GFXPRINT MINI, mx - (GFXWIDTH(MINI, t$) - 1) \ 2, y, t$
END SUB

SUB GAMEOVER
    LINE (0, 0) - (143, 47), R, BF
    LINE (30, 4) - (113, 43),, B
    Centre 72, 9, "GAME OVER"
    Centre 72, 17, "SCORE " + ScoreText$(scH, scL)
    Centre 72, 23, "STAGE " + LTRIM$(STR$(Min2(stage, 99)))
    Centre 72, 29, "BEST " + ScoreText$(bestH, bestL)
    Centre 72, 37, "SPACE AGAIN"
    GFLUSH
    SFX GAMEOVER
    KEYDRAIN
    DO
        IF KEY(K_BREAK) THEN END
    LOOP UNTIL KEYPRESS(K_SPACE)
END SUB

' ---- a run ------------------------------------------------------------------------------------------------
SUB PlayGame
    shield = MAXSH : scH = DBGSCORE : scL = 0 : stage = DBGSTAGE
    sx = 0 : sy = 12 : rph = 0 : ph = 0 : frames = 0
    DO
        StartStage
        PlayStage
        IF shield <= 0 THEN EXIT DO
        AddScore Min2(stage, 20) * 10
        IF shield < MAXSH THEN shield = shield + 1
        IF stage < 32000 THEN stage = stage + 1
    LOOP
    IF scH > bestH OR (scH = bestH AND scL > bestL) THEN bestH = scH : bestL = scL
END SUB

SUB StartStage
    lvl = Min2(stage - 1, 20)
    rest = 12 + 3 * Min2(stage - 1, 60)
    IF DBGREST > 0 THEN rest = DBGREST
    toSpawn = rest
    dz8 = 6 + lvl
    ev8 = 4 + lvl \ 2
    spawnP = Max2(3, 12 - lvl \ 2)
    maxAlive = Min2(2 + lvl \ 3, 6)
    FOR i = 0 TO 5 : et(i) = 0 : NEXT i
    FOR i = 0 TO 2 : bz(i) = 0 : xf(i) = 0 : NEXT i
    cool = 0 : snd = 0
    Bend
    LINE (0, 0) - (143, 47), R, BF
    DrawHud
    LINE (0, 0) - (119, 47), R, BF
    DrawTunnel
    LINE (38, 15) - (82, 31), R, BF
    LINE (38, 15) - (82, 31),, B
    'PAINT (62,27),3
    LINE (38, 15) - (82, 31), S, &H3333, BF
    LINE (46, 20) - (74, 26), R, BF
    Centre 60, 21, "STAGE " + LTRIM$(STR$(Min2(stage, 99)))
    GFLUSH (0, 0) - (119, 47)
    DELAY 1000, NOFLUSH
    KEYDRAIN
END SUB

SUB PlayStage
    DO
        bank = 0
        IF KEY(K_BREAK) THEN END
        IF KEY(K_LEFT) OR KEY(k_4) THEN sx = sx - SXSTEP : bank = 1
        IF KEY(K_RIGHT) OR KEY(k_6) THEN sx = sx + SXSTEP : bank = bank + 2
        IF KEY(K_UP) OR KEY(k_8) THEN sy = sy - SYSTEP
        IF KEY(K_DOWN) OR KEY(k_2) OR KEY(k_5) THEN sy = sy + SYSTEP
        ' bank = 0
        ' IF KEY(K_LEFT) OR KEY(k_4) THEN bank = 1
        ' IF KEY(K_RIGHT) OR KEY(k_6) THEN bank = bank + 2
        IF bank = 3 THEN bank = 0
        sx = Clamp(sx, -SXMAX, SXMAX)
        sy = Clamp(sy, SYMIN, SYMAX)
        IF cool > 0 THEN cool = cool - 1
        IF KEY(K_SPACE) THEN
            IF cool = 0 THEN Fire
        END IF

        Update

        LINE (0, 0) - (119, 47), R, BF
        DrawTunnel
        FOR i = 0 TO 5
            IF et(i) > 0 THEN DrawDrone i
        NEXT i
        DrawBolts
        DrawBursts
        DrawShip
        IF DBGFPS THEN GFXPRINT MINI, 1, 1, frames, OPAQUE
        IF hudDirty THEN
            DrawHud
            hudDirty = 0
        END IF
        GFLUSH (0, 0) - (119, 47)
        frames = frames + 1
        IF snd = 3 THEN
            SFX PLAYERHIT
        ELSEIF snd = 2 THEN
            SFX HIT
        ELSEIF snd = 1 THEN
            SFX SHOOT
        END IF
        snd = 0
        IF FRAMEPAD > 0 THEN DELAY FRAMEPAD, NOFLUSH
    LOOP UNTIL rest <= 0 OR shield <= 0
END SUB

' ---- the world ----------------------------------------------------------------------------------------------
SUB Fire
    FOR i = 0 TO 2
        IF bz(i) = 0 THEN
            bz(i) = ZSHIP + 1 : bx(i) = sx : by(i) = sy
            cool = COOLDN
            IF snd < 1 THEN snd = 1
            EXIT FOR
        END IF
    NEXT i
END SUB

' the far end of the tunnel leans against the steering and sways a little (more with the stage)
SUB Bend
    amp = Min2(lvl, 12)
    p = (ph \ 4) AND 31
    cvx = -(sx \ 4) + (sn(p) * amp) \ 16
    cvy = -(sy \ 4) + (sn((p + 8) AND 31) * amp) \ 32
END SUB

SUB Update
    ph = (ph + 1) AND 255
    rph = rph - (dz8 * 2) \ 3
    IF rph < 0 THEN rph = rph + 64
    Bend

    ' bolts fly into the tunnel and hit the first drone near them
    FOR b = 0 TO 2
        IF bz(b) > 0 THEN
            bz(b) = bz(b) + BV
            IF bz(b) > ZFAR THEN
                bz(b) = 0
            ELSE
                FOR e = 0 TO 5
                    IF et(e) > 0 THEN
                        IF ABS(ez(e) \ 8 - bz(b)) <= 7 THEN
                            IF ABS(ex(e) - bx(b)) < TOLX AND ABS(ey(e) - by(b)) < TOLY THEN
                                KillDrone e, 0
                                bz(b) = 0
                                EXIT FOR
                            END IF
                        END IF
                    END IF
                NEXT e
            END IF
        END IF
    NEXT b

    ' drones come closer; one that reaches the ship rams it or flies past
    alive = 0
    FOR e = 0 TO 5
        IF et(e) > 0 THEN
            ez(e) = ez(e) - dz8 - ev8
            IF et(e) = 2 THEN
                eph(e) = eph(e) + 1
                ex(e) = ebx(e) + sn((eph(e) \ 2) AND 31)
            END IF
            IF ez(e) \ 8 <= ZSHIP THEN
                IF ABS(ex(e) - sx) < TSX AND ABS(ey(e) - sy) < TSY THEN
                    KillDrone e, -1
                ELSE
                    et(e) = 0 : toSpawn = toSpawn + 1 ' escaped: it comes round again
                END IF
            ELSE
                alive = alive + 1
            END IF
        END IF
    NEXT e

    ' new drones at the far end
    IF toSpawn > 0 THEN
        IF alive = 0 OR (alive < maxAlive AND RND(spawnP) = 1) THEN Spawn
    END IF
END SUB

SUB Spawn
    FOR e = 0 TO 5
        IF et(e) = 0 THEN
            ex(e) = RND(89) - 45 : ey(e) = RND(27) - 14 : ez(e) = ZFAR * 8
            et(e) = 1
            IF stage > 1 THEN
                IF RND(3) = 1 THEN
                    et(e) = 2 : ebx(e) = RND(61) - 31 : eph(e) = RND(63) : ex(e) = ebx(e)
                END IF
            END IF
            toSpawn = toSpawn - 1
            EXIT FOR
        END IF
    NEXT e
END SUB

' a drone is destroyed by a bolt (rammed = 0) or by ramming the ship (rammed = -1: costs a shield pip)
SUB KillDrone(e, rammed)
    Proj ex(e), ey(e), Max2(ez(e) \ 8, 0)
    k = 0
    FOR i = 0 TO 2
        IF xf(i) = 0 THEN k = i : EXIT FOR
    NEXT i
    xs(k) = Clamp(qx, 10, 109) : ys(k) = Clamp(qy, 10, 37) : xf(k) = 4
    et(e) = 0
    rest = rest - 1
    IF rammed THEN
        IF DBGGOD = 0 THEN shield = shield - 1
        snd = 3
    ELSE
        AddScore 50
        IF snd < 2 THEN snd = 2
    END IF
    hudDirty = -1
END SUB

' score = scH * 100 + scL, shown as five digits, held at 99999
SUB AddScore(n)
    scL = scL + n
    DO WHILE scL >= 100
        scL = scL - 100
        scH = scH + 1
    LOOP
    IF scH > 999 THEN scH = 999 : scL = 99
    hudDirty = -1
END SUB

FUNCTION ScoreText$(h, l) AS STRING * 8
    ScoreText$ = RIGHT$("000" + LTRIM$(STR$(h)), 3) + RIGHT$("0" + LTRIM$(STR$(l)), 2)
END FUNCTION

' ---- drawing ------------------------------------------------------------------------------------------------
' screen position of the tunnel point (x, y, z) -> qx, qy
SUB Proj(x, y, z)
    s = ss(z)
    o = 256 - s
    qx = 60 + (cvx * o + x * s) \ 256
    qy = 23 + (cvy * o + y * s) \ 256
END SUB

' five rings (one LINE ..., B each), each 0.7 times the size of the one before so the far ones never crowd and the four edges of the tunnel; everything stays inside x 2..118, y 0..46
SUB DrawTunnel
    FOR i = 0 TO 4
        s = gs((rph + 64 * i) \ 4)
        o = 256 - s
        cx = 60 + (cvx * o) \ 256
        cy = 23 + (cvy * o) \ 256
        hw = (58 * s) \ 256
        hh = (23 * s) \ 256
        LINE (cx - hw, cy - hh) - (cx + hw, cy + hh),, B
    NEXT i
    s = ss(ZFAR)
    o = 256 - s
    cx = 60 + (cvx * o) \ 256
    cy = 23 + (cvy * o) \ 256
    hw = (58 * s) \ 256
    hh = (23 * s) \ 256
    LINE (2, 0) - (cx - hw, cy - hh)
    LINE (118, 0) - (cx + hw, cy - hh)
    LINE (2, 46) - (cx - hw, cy + hh)
    LINE (118, 46) - (cx + hw, cy + hh)
END SUB

' a diamond that grows as it comes closer; type 2 (the swaying kind) has wings
SUB DrawDrone(e)
    z = ez(e) \ 8
    Proj ex(e), ey(e), z
    r = (R0 * ss(z)) \ 256
    IF r > RMAX THEN r = RMAX
    IF r < 2 THEN
        qx = Clamp(qx, 1, 118) : qy = Clamp(qy, 1, 46)
        PSET (qx, qy) : PSET (qx - 1, qy) : PSET (qx + 1, qy) : PSET (qx, qy - 1) : PSET (qx, qy + 1)
    ELSE
        m = r + 2
        qx = Clamp(qx, m, 119 - m) : qy = Clamp(qy, m, 47 - m)
        LINE (qx, qy - r) - (qx + r, qy)
        LINE -(qx, qy + r)
        LINE -(qx - r, qy)
        LINE -(qx, qy - r)
        IF et(e) = 2 THEN LINE (qx - r - 2, qy) - (qx + r + 2, qy)
        IF r >= 5 THEN PSET (qx, qy)
    END IF
END SUB

SUB DrawBolts
    FOR b = 0 TO 2
        IF bz(b) > 0 THEN
            Proj bx(b), by(b), bz(b)
            x1 = qx : y1 = qy
            Proj bx(b), by(b), Min2(bz(b) + 3, 63)
            LINE (x1, y1) - (qx, qy)
        END IF
    NEXT b
END SUB

SUB DrawBursts
    FOR k = 0 TO 2
        IF xf(k) > 0 THEN
            x = xs(k) : y = ys(k)
            r = (5 - xf(k)) * 2
            r2 = (r * 3) \ 4
            PSET (x - r, y) : PSET (x + r, y) : PSET (x, y - r) : PSET (x, y + r)
            PSET (x - r2, y - r2) : PSET (x + r2, y - r2) : PSET (x - r2, y + r2) : PSET (x + r2, y + r2)
            IF r > 2 THEN PSET (x - r \ 2, y) : PSET (x + r \ 2, y) : PSET (x, y - r \ 2) : PSET (x, y + r \ 2)
            xf(k) = xf(k) - 1
        END IF
    NEXT k
END SUB

SUB DrawShip
    Proj sx, sy, ZSHIP
    ' a 16x16 MASK sprite: its 'o' pixels hide the tunnel behind the ship, its '.' pixels leave the screen alone
    ' frame 0 level, 1 banked left, 2 banked right (the arrows held), 3 nose forward (steady, in the upper half)
    fr = bank
    IF fr = 0 AND qy < 24 THEN fr = 3
    PUTSPRITE Ship, Clamp(qx, 8, 111) - 8, Clamp(qy, 4, 41) - 6, fr, MASK
    ' the aim point: four short ticks, where a bolt would be at ZAIM
    Proj sx, sy, ZAIM
    x = Clamp(qx, 5, 114) : y = Clamp(qy, 4, 43)
    PSET (x - 3, y) : PSET (x - 2, y) : PSET (x + 2, y) : PSET (x + 3, y)
    PSET (x, y - 3) : PSET (x, y - 2) : PSET (x, y + 2) : PSET (x, y + 3)
END SUB

' the strip x 120..143: stage, score, shield pips, drones left (redrawn whole when a value changed)
SUB DrawHud
    LINE (120, 0) - (143, 47), R, BF
    LINE (120, 0) - (120, 47)
    GFXPRINT MINI, 122, 1, "ST "; Min2(stage, 99)
    GFXPRINT MINI, 122, 9, "SCORE"
    GFXPRINT MINI, 122, 15, ScoreText$(scH, scL)
    GFXPRINT MINI, 122, 23, "SHLD"
    FOR p = 0 TO MAXSH - 1
        IF p < shield THEN
            LINE (122 + p * 4, 30) - (124 + p * 4, 32),, BF
        ELSE
            LINE (122 + p * 4, 30) - (124 + p * 4, 32),, B
        END IF
    NEXT p
    GFXPRINT MINI, 122, 36, "LEFT"
    GFXPRINT MINI, 122, 42, Max2(rest, 0)
    GFLUSH (120, 0) - (143, 47)
END SUB

FUNCTION Clamp(v, lo, hi) AS INTEGER
    IF v < lo THEN
        Clamp = lo
    ELSEIF v > hi THEN
        Clamp = hi
    ELSE
        Clamp = v
    END IF
END FUNCTION

FUNCTION Max2(a, b) AS INTEGER
    IF a > b THEN Max2 = a ELSE Max2 = b
END FUNCTION

FUNCTION Min2(a, b) AS INTEGER
    IF a < b THEN Min2 = a ELSE Min2 = b
END FUNCTION

SPRITE Ship, 16, 16, FRAMES 4
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW ".......##......."
    ROW "......#oo#......"
    ROW ".....#oooo#....."
    ROW "....#oo##oo#...."
    ROW "...#oo#oo#oo#..."
    ROW "..#oo#oooo#oo#.."
    ROW ".#oooooooooooo#."
    ROW "#oooo######oooo#"
    ROW "#oo###....###oo#"
    ROW "###..........###"
    ROW "................"
    ROW "................"
    FRAME
    ROW "................"
    ROW "................"
    ROW "................"
    ROW ".......##......."
    ROW "......#oo##....."
    ROW "......#oooo#...."
    ROW ".....#o##ooo#..."
    ROW "....#o#oo##oo##."
    ROW "...#ooooooooooo#"
    ROW "..#oo#oooo#oooo#"
    ROW ".#oooo#######o##"
    ROW ".#ooo#.......#.."
    ROW "#oo###.........."
    ROW "#o#............."
    ROW "##.............."
    ROW "................"
    FRAME
    ROW "................"
    ROW "................"
    ROW "................"
    ROW ".......##......."
    ROW ".....##oo#......"
    ROW "....#oooo#......"
    ROW "...#ooo##o#....."
    ROW ".##oo##oo#o#...."
    ROW "#ooooooooooo#..."
    ROW "#oooo#oooo#oo#.."
    ROW "##o#######oooo#."
    ROW "..#.......#ooo#."
    ROW "..........###oo#"
    ROW ".............#o#"
    ROW "..............##"
    ROW "................"
    FRAME
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW ".......##......."
    ROW "......#oo#......"
    ROW "....##oooo##...."
    ROW "...#oo#oo#oo#..."
    ROW ".##oo#oooo#oo##."
    ROW "#oooo######oooo#"
    ROW "#oo###....###oo#"
    ROW "####........####"
    ROW "................"
    ROW "................"
    ROW "................"
    ROW "................"
END SPRITE

' S(z) = round(2790 / (z + 10.9)), z = 0..63 (256 at z = 0, 40 at the far wall z = 59)
DATA 256, 234, 216, 201, 187, 175, 165, 156, 148, 140, 133, 127, 122, 117, 112, 108
DATA 104, 100, 97, 93, 90, 87, 85, 82, 80, 78, 76, 74, 72, 70, 68, 67
DATA 65, 64, 62, 61, 59, 58, 57, 56, 55, 54, 53, 52, 51, 50, 49, 48
DATA 47, 47, 46, 45, 44, 44, 43, 42, 42, 41, 40, 40, 39, 39, 38, 38
' ring sizes: 256 * 0.7 ^ (j / 16), j = 0..80 (a ring is 16 steps = one ratio of 0.7 from the next)
DATA 256, 250, 245, 239, 234, 229, 224, 219, 214, 209, 205, 200, 196, 192, 187, 183
DATA 179, 175, 171, 168, 164, 160, 157, 153, 150, 147, 143, 140, 137, 134, 131, 128
DATA 125, 123, 120, 117, 115, 112, 110, 107, 105, 103, 100, 98, 96, 94, 92, 90
DATA 88, 86, 84, 82, 80, 79, 77, 75, 73, 72, 70, 69, 67, 66, 64, 63
DATA 61, 60, 59, 57, 56, 55, 54, 53, 51, 50, 49, 48, 47, 46, 45, 44
DATA 43
' sine x16, 32 steps per turn
DATA 0, 3, 6, 9, 11, 13, 15, 16, 16, 16, 15, 13, 11, 9, 6, 3
DATA 0, -3, -6, -9, -11, -13, -15, -16, -16, -16, -15, -13, -11, -9, -6, -3
