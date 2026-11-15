' apex_run.bas -- SBC game: "Apex Run" with a scrolling mountain range and a track map, for the PC-G850 (144x48 pixels).
' UP = throttle, DOWN = brake, LEFT / RIGHT = steer.
' SPACE starts, BREAK stops. M shows or hides the track map: a box at the right of the road with the track as a plan
' and the bike as a small square on its segment.
' The horizon is a pregenerated mountain range: a profile of 144 ridge heights (one per pixel column, a period of
' exactly the band's width, so it wraps without a seam) stored as DATA. NewRace draws it once into the band
' (pixel rows 8..15, the horizon line on row 15) as a ridge line with a checker fill below. Every frame the band is
' scrolled with WRAP by the road's curve: a bend to the right turns the mountains to the left, and the more speed,
' the faster they move. The accumulator 'hacc' keeps the fractions, so a gentle bend still moves them now and then.
' The road is a stack of 32 scanlines: each row has a half-width and a distance from tables made once at start;
' the bends come from adding a curve value row by row (dx += curve, cx += dx); the kerbs blink on and off with
' the distance, which is what makes the road look as if it moves under the bike.
' Everything in the main loop is INTEGER ($NOFLOAT: a division slash, a power or SIN would be a compile error).
' Units: lateral position and road centre in 1/64 pixel; track position in "units" (a lap is 16450 of them).
$TARGET PC-G850
$SOUND OFF
$NOFLOAT
$PREFER SPEED GRAPHICS
$FONTSET SMALL, LETTERS, DIGITS, PUNCT
$FONTSET BIG, DIGITS

' ---- tuning ---------------------------------------------------------------------------------------------------
CONST LAPS = 2                    ' laps in a race
CONST MAXSPEED = 200              ' top speed (arbitrary units)
CONST ACC = 5                     ' throttle, speed units per frame (less near the top)
CONST BRK = 7                     ' brake, per frame
CONST DRAG = 1                    ' coasting, per frame
CONST STEERMAX = 100              ' most lateral movement of the keys per frame (1/64 pixel)
CONST PUSHDIV = 32                ' centrifugal push = curve * (speed \ 8)^2 \ PUSHDIV
CONST HDIV = 512                  ' horizon scroll: one pixel per HDIV of (curve * speed) summed over the frames
CONST TIMESTART = 40              ' ticks on the clock at the start of a race
CONST CPBONUS = 30                ' ticks added at a checkpoint (the DATA bonus is 1 = this many)
CONST FRAMEPAD = 25               ' extra milliseconds per frame after the flush (0 = as fast as it goes)
CONST DBGBENCH = 0                ' 1 = benchmark: full speed, no keys, prints the frame count after 26 ticks
CONST DBGMUL = 1                  ' debug: track advance multiplier (16 = a lap in 90 frames, for the long run)
CONST DBGSEG = 0                  ' debug: start this segment

' ---- geometry -------------------------------------------------------------------------------------------------
CONST HOR = 15                    ' pixel row of the horizon line; the road is rows HOR+1 .. 47
CONST BANDTOP = 8                 ' the mountain band is pixel rows BANDTOP .. HOR (the HUD is rows 0..7)
CONST NR = 32                     ' road rows: r = 1 (far) .. NR (near)
CONST ZK = 400                    ' distance of row r = ZK \ r
CONST NSEG = 23                   ' track segments
CONST EDGE = 3700                 ' |px| beyond this is off the road (half the bottom width is 3584)
CONST MAPX = 121                  ' the track map box: left, top, width and height in pixels
CONST MAPY = 18
CONST MAPW = 20
CONST MAPH = 26

DIM SHARED hw(NR), zt(NR), kb(NR)              ' road half-width, distance, kerb width per row
DIM SHARED tl(NSEG - 1), tc(NSEG - 1), tk(NSEG - 1)    ' segment length, curve, checkpoint bonus (ticks)
DIM SHARED mh(143)                             ' mountain ridge height above the horizon, per pixel column (0..6)
DIM SHARED pxs(NSEG - 1), pys(NSEG - 1)     ' the track as a plan: start point of each segment in the map box (0..37, 0..23)

DIM SHARED seg, pos, segLen, curC, curN, spos, speed, px
DIM SHARED lap, tleft, lapT0, lapTime, bestLap, reason, frames, dLo, dHi, flash, steer, bonus
DIM SHARED hudSpd, hudTime, hudLap, hudDirty, off, upK, dnK, lfK, rtK, hacc, mapOn

SPRITE Bike, 16, 16, FRAMES 3
	ROW ".....o####o....."
	ROW "....o##oo##o...."
	ROW "....o#oooo#o...."
	ROW "....o######o...."
	ROW "...o##oooo##o..."
	ROW "...o#oooooo#o..."
	ROW "..o###oooo###o.."
	ROW ".....o####o....."
	ROW "....o##oo##o...."
	ROW "...o##o##o##o..."
	ROW "...o#o####o#o..."
	ROW "...o#o####o#o..."
	ROW "...o#o####o#o..."
	ROW ".....o####o....."
	ROW ".....o####o....."
	ROW "......o##o......"
	FRAME
	ROW "..o####o........"
	ROW ".o##oo##o......."
	ROW ".o#oooo#o......."
	ROW ".o######o......."
	ROW "o###oo###o......"
	ROW "o#oooooo#o......"
	ROW "o##ooo#####o...."
	ROW ".o##o##ooo##o..."
	ROW ".o####ooooo#o..."
	ROW "o##oooo##oo#o..."
	ROW "o##ooo####o....."
	ROW ".o##oo#####o...."
	ROW "..o##oo#####o..."
	ROW "...o##o#####o..."
	ROW ".......o####o..."
	ROW "........o##o...."
	FRAME
	ROW "........o####o.."
	ROW ".......o##oo##o."
	ROW ".......o#oooo#o."
	ROW ".......o######o."
	ROW "......o###oo###o"
	ROW "......o#oooooo#o"
	ROW "....o#####ooo##o"
	ROW "...o##oooo##o##o"
	ROW "...o#ooooo####o."
	ROW "...o#oo##oooo##o"
	ROW ".....o####ooo##o"
	ROW "....o#####oo##o."
	ROW "...o#####oo##o.."
	ROW "...o#####o##o..."
	ROW "...o####o......."
	ROW "....o##o........"
END SPRITE

' ---- start-up: tables ------------------------------------------------------------------------------------------
FOR r = 1 TO NR
    hw(r) = (r * 56) \ NR
    zt(r) = ZK \ r
    kb(r) = 1 + r \ 12
NEXT r
RESTORE TrackData
FOR i = 0 TO NSEG - 1
    READ tl(i), tc(i), tk(i)
NEXT i
RESTORE MountData
FOR i = 0 TO 143
    READ mh(i)
NEXT i

RESTORE MapData
FOR i = 0 TO NSEG - 1
    READ pxs(i), pys(i)
NEXT i

bestLap = 0
mapOn = 0
DO
    TitleScreen
    NewRace
    CountDown
    PlayRace
    ResultScreen
LOOP

' ---- screens ----------------------------------------------------------------------------------------------
SUB TitleScreen
    LINE (0, 0)-(143, 47), R, BF
    spos = 0 : speed = 0 : px = 0 : curC = 3 : curN = -3 : pos = 0 : segLen = 800
    DrawRoad
    PUTSPRITE Bike, 56, 31, 0, MASK
    GFXPRINT SMALL, 45, 1, "APEX RUN"
    GFXPRINT SMALL, 33, 8, "SPACE TO START"
    IF bestLap > 0 THEN GFXPRINT SMALL, 4, 1, "BEST "; bestLap
    s = 0
    DO
        s = s + 1
        IF KEY(K_BREAK) THEN END
        GFLUSH 8
    LOOP UNTIL KEYPRESS(K_SPACE)
END SUB

SUB ResultScreen
    LINE (0, 0)-(143, 47), R, BF
    IF reason = 1 THEN
        GFXPRINT SMALL, 45, 2, "FINISHED"
        SFX BONUS
    ELSE
        GFXPRINT SMALL, 48, 2, "TIME UP"
        SFX GAMEOVER
    END IF
    GFXPRINT SMALL, 24, 12, "LAP "; lap; "  TIME "; TIMER
    GFXPRINT SMALL, 24, 19, "DISTANCE "; dHi; "."; dLo \ 100; " KM"
    IF bestLap > 0 THEN GFXPRINT SMALL, 24, 26, "BEST LAP "; bestLap ELSE GFXPRINT SMALL, 24, 26, "NO LAP DONE"
    GFXPRINT SMALL, 33, 40, "SPACE AGAIN"
    GFLUSH
    DO
        IF KEY(K_BREAK) THEN CLS : END
        GFLUSH 8
    LOOP UNTIL KEYPRESS(K_SPACE)
END SUB

' ---- race set-up ------------------------------------------------------------------------------------------
SUB NewRace
    seg = DBGSEG : pos = 0 : spos = 0 : speed = 0 : px = 0
    lap = 1 : reason = 0 : frames = 0 : dLo = 0 : dHi = 0 : flash = 0
    LoadSeg
    TIMER = 0
    lapT0 = 0 : bonus = 0 : tleft = TIMESTART
    hudSpd = -1 : hudTime = -1 : hudLap = -1
    LINE (0, 0)-(143, 47), R, BF
    LINE (0, 0)-(37, 6), , B
    GFXPRINT SMALL, 50, 1, "T"
    GFXPRINT SMALL, 100, 1, "L"
    DrawHorizon
    hacc = 0
    hudDirty = -1
END SUB

' the mountain range into the band (rows BANDTOP..HOR): a ridge line at HOR - mh(x), a checker fill under it,
' and the horizon line. The band is one period of 144 columns, so the scroll wraps without a seam.
SUB DrawHorizon
    LINE (0, BANDTOP)-(143, HOR), R, BF
    FOR x = 0 TO 143
        y = HOR - mh(x)
        PSET (x, y)
        FOR yy = y + 1 TO HOR - 1
            IF ((x + yy) AND 1) = 0 THEN PSET (x, yy)
        NEXT yy
    NEXT x
    LINE (0, HOR)-(143, HOR)
END SUB

' the band moves with the road's curve: a bend to the right (curC > 0) moves the mountains to the left,
' and the speed sets how fast (hacc keeps the fraction of a pixel from frame to frame)
SUB Horizon
    hacc = hacc - curC * speed
    hs = hacc \ HDIV
    hacc = hacc - hs * HDIV
    IF hs <> 0 THEN SCROLL hs, 0, (0, BANDTOP)-(143, HOR), WRAP
END SUB

' segment 'seg' becomes the current one: its length and curve, and the next one's curve
SUB LoadSeg
    segLen = tl(seg)
    curC = tc(seg)
    n = seg + 1
    IF n >= NSEG THEN n = 0
    curN = tc(n)
END SUB

SUB CountDown
    FOR n = 3 TO 1 STEP -1
        LINE (0, 16)-(143, 47), R, BF
        DrawRoad
        PUTSPRITE Bike, 56, 31, 0, MASK
        GFXPRINT BIG, 68, 20, n
        GFLUSH
        SFX BLIP
        DELAY 700
    NEXT n
END SUB

' ---- the race ---------------------------------------------------------------------------------------------
SUB PlayRace
    DO
        Physics
        Advance
        IF reason THEN EXIT DO
        IF KEY(K_BREAK) THEN END
        IF KEYPRESS(K_M) THEN mapOn = 1 - mapOn
        Horizon
        LINE (0, HOR + 1)-(143, 47), R, BF
        DrawRoad
        DrawBike
        DrawHud
        IF mapOn THEN DrawMap
        IF hudDirty THEN GFLUSH : hudDirty = 0 ELSE GFLUSH (0, 8)-(143, 47)
        frames = frames + 1
        IF FRAMEPAD > 0 THEN DELAY FRAMEPAD, NOFLUSH
        IF DBGBENCH THEN
            IF TIMER >= 26 THEN
                GFXPRINT SMALL, 0, 9, "F "; frames, OPAQUE
                GFLUSH
                END
            END IF
        END IF
    LOOP
END SUB

SUB Physics
    IF DBGBENCH THEN
        upK = -1 : dnK = 0 : lfK = 0 : rtK = 0
    ELSE
        upK = KEY(K_UP) OR KEY(K_A) : dnK = KEY(K_DOWN) OR KEY(K_Z) : lfK = KEY(K_LEFT) : rtK = KEY(K_RIGHT)
    END IF
    off = (px > EDGE) OR (px < -EDGE)
    top = MAXSPEED
    IF off THEN top = MAXSPEED \ 4
    IF upK THEN
        IF speed < top THEN speed = speed + ACC - speed \ 64
    ELSE
        speed = speed - DRAG
    END IF
    IF dnK THEN speed = speed - BRK
    IF speed > top THEN speed = speed - 4
    IF off THEN speed = speed - 1
    IF speed < 0 THEN speed = 0
    ' steering: does nothing when stopped; the lean frame follows the keys
    sa = speed \ 2
    IF sa > STEERMAX THEN sa = STEERMAX
    steer = 0
    IF lfK THEN px = px - sa : steer = 1
    IF rtK THEN px = px + sa : steer = 2
    ' the centrifugal push: curve * (speed \ 8)^2, outward
    v8 = speed \ 8
    px = px - (curC * (v8 * v8)) \ PUSHDIV
    IF px > 9000 THEN px = 9000
    IF px < -9000 THEN px = -9000
    IF off AND (frames AND 31) = 0 THEN SFX BLIP
END SUB

' move along the track; segment changes, laps, checkpoints, the clock
SUB Advance
    adv = (speed \ 16) * DBGMUL
    pos = pos + adv
    spos = (spos + adv) AND 1023
    dLo = dLo + adv
    IF dLo >= 1000 THEN dLo = dLo - 1000 : dHi = dHi + 1
    IF pos >= segLen THEN
        pos = pos - segLen
        seg = seg + 1
        IF seg >= NSEG THEN
            seg = 0
            lapTime = TIMER - lapT0
            IF bestLap = 0 OR lapTime < bestLap THEN bestLap = lapTime
            lapT0 = TIMER
            lap = lap + 1
            IF lap > LAPS THEN reason = 1
        END IF
        LoadSeg
        IF tk(seg) > 0 AND reason = 0 THEN
            bonus = bonus + tk(seg) * CPBONUS
            flash = 24
            SFX BLIP
        END IF
    END IF
    tleft = TIMESTART + bonus - TIMER
    IF tleft <= 0 AND reason = 0 THEN reason = 2 : tleft = 0
END SUB

' ---- drawing ------------------------------------------------------------------------------------------------
' the road, near to far. The curve of a row comes from this segment while the row's distance is inside it, and from
' the next one beyond its end: a bend opens at the horizon and sweeps toward the bike as 'pos' advances.
SUB DrawRoad
    remn = segLen - pos
    cxf = 4608 - px
    dx = 0
    FOR r = NR TO 1 STEP -1
        IF zt(r) > remn THEN dx = dx + curN ELSE dx = dx + curC
        cxf = cxf + dx
        y = HOR + r
        x = cxf \ 64
        h = hw(r)
        lo = x - h
        ro = x + h
        z = spos + zt(r)
        IF z AND 16 THEN
            w = kb(r)
            LINE (lo - w, y)-(lo, y)
            LINE (ro, y)-(ro + w, y)
        ELSE
            PSET (lo, y)
            PSET (ro, y)
        END IF
        IF (z AND 48) = 16 THEN PSET (x, y)
    NEXT r
END SUB

SUB DrawBike
    f = steer
    IF f = 0 THEN
        IF curC > 2 THEN f = 2
        IF curC < -2 THEN f = 1
    END IF
    by = 31
    IF off THEN by = by + (frames AND 1)
    PUTSPRITE Bike, 56, by, f, MASK
END SUB

' the track map: a box at the right of the road. The track is a polyline through the segment start points (a closed
' loop, the last segment joins the first), and the bike is a 3x3 square on its segment, at the part of the segment it
' has covered. The box is cleared each frame, as the road is.
SUB DrawMap
    LINE (MAPX, MAPY)-(MAPX + MAPW - 1, MAPY + MAPH - 1), R, BF
    LINE (MAPX, MAPY)-(MAPX + MAPW - 1, MAPY + MAPH - 1), , B
    FOR i = 0 TO NSEG - 1
        j = i + 1
        IF j >= NSEG THEN j = 0
        LINE (MAPX + 1 + pxs(i), MAPY + 1 + pys(i))-(MAPX + 1 + pxs(j), MAPY + 1 + pys(j))
    NEXT i
    j = seg + 1
    IF j >= NSEG THEN j = 0
    bx = MAPX + 1 + pxs(seg) + (pxs(j) - pxs(seg)) * (pos \ 8) \ (segLen \ 8)
    by = MAPY + 1 + pys(seg) + (pys(j) - pys(seg)) * (pos \ 8) \ (segLen \ 8)
    LINE (bx - 1, by - 1)-(bx + 1, by + 1), , BF
END SUB

' speed bar, clock and lap on pixel rows 0..7 (redrawn only when a value changed)
SUB DrawHud
    w = speed \ 6
    IF w <> hudSpd THEN
        LINE (1, 1)-(36, 5), R, BF
        IF w > 0 THEN LINE (1, 1)-(w, 5), , BF
        hudSpd = w : hudDirty = -1
    END IF
    IF tleft <> hudTime THEN
        GFXPRINT SMALL, 56, 1, RIGHT$("   " + STR$(tleft), 3), OPAQUE
        hudTime = tleft : hudDirty = -1
    END IF
    IF lap <> hudLap THEN
        GFXPRINT SMALL, 106, 1, STR$(lap) + "/" + STR$(LAPS), OPAQUE
        hudLap = lap : hudDirty = -1
    END IF
END SUB

' ---- the mountain profile: 144 ridge heights (0..6 pixels above the horizon), one per pixel column. ------------
' Pregenerated offline: seeded peaks with a left and a right slope, one column step at most 1 apart, periodic
' over the 144 columns (the last column is next to the first). Read once at start into mh().
MountData:
DATA 5, 5, 6, 6, 6, 6, 5, 5, 4, 4, 3, 2, 2, 1, 1, 2
DATA 2, 2, 3, 3, 3, 4, 4, 4, 3, 3, 3, 2, 2, 1, 1, 1
DATA 0, 0, 0, 0, 0, 0, 0, 1, 2, 2, 3, 4, 5, 5, 6, 6
DATA 6, 5, 5, 4, 3, 2, 2, 1, 0, 0, 0, 0, 0, 0, 0, 0
DATA 0, 0, 0, 0, 0, 0, 1, 2, 3, 4, 5, 6, 6, 5, 5, 4
DATA 4, 3, 3, 3, 2, 2, 2, 2, 3, 4, 5, 5, 6, 6, 6, 5
DATA 4, 3, 2, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
DATA 0, 0, 0, 0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 3, 2, 2
DATA 2, 2, 1, 1, 1, 1, 1, 2, 2, 3, 4, 4, 5, 5, 6, 5

' ---- the track map: the start point of each segment, pregenerated from the track's curves (a plan of a closed loop:
' each heading turns by curve * 0.3 rad per segment plus an even share of the lap's full turn, the closing gap spread over the lap)
MapData:
DATA 1, 8, 2, 4, 5, 3, 7, 3, 9, 2, 11, 1, 12, 4, 14, 4
DATA 16, 5, 14, 8, 12, 9, 14, 12, 14, 14, 12, 16, 10, 17, 8, 20
DATA 4, 22, 3, 20, 2, 20, 2, 19, 4, 17, 2, 15, 1, 13

' ---- the track: segment length, curve (-8..8, + = right), checkpoint bonus in ticks ----------------------
TrackData:
DATA 1200, 0, 1
DATA 700, 2, 0
DATA 500, 0, 0
DATA 800, -3, 0
DATA 600, 0, 0
DATA 700, 4, 0
DATA 550, -4, 0
DATA 600, 0, 0
DATA 800, 6, 1
DATA 500, 0, 0
DATA 800, -7, 0
DATA 600, 0, 0
DATA 700, 3, 0
DATA 500, 0, 0
DATA 900, -2, 0
DATA 1000, 0, 1
DATA 600, 5, 0
DATA 450, -5, 0
DATA 450, 5, 0
DATA 600, 0, 0
DATA 900, -5, 0
DATA 500, 0, 0
DATA 1500, 0, 0
