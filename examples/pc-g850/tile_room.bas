' tile_room.bas -- PUTTILE (SPEC 21.5.3): a game screen built from 8x8 tiles.
' The screen is 18 x 6 cells of 8 x 8 pixels. PUTTILE name, column, row puts the picture
' of an 8x8 SPRITE into one cell (it replaces the cell: no XOR, no mask), so a level is a
' table of cell codes and a loop of PUTTILE calls; a moving thing is drawn by redrawing
' the cell it leaves and the cell it enters. Arrow keys (or 4/6/8/2) walk the player,
' coins are picked up, a wall stops you, SPACE quits.
' (For a level bigger than the screen, scrolling and per-pixel placement use TILEMAP and
' DRAWMAP instead.)

SPRITE Wall, 8, 8
    ROW "########"
    ROW "#.#..#.#"
    ROW "########"
    ROW "..#..#.."
    ROW "########"
    ROW "#.#..#.#"
    ROW "########"
    ROW "..#..#.."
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

CONST COLS = 18, ROWS = 6
DIM SHARED G(ROWS - 1, COLS - 1) AS BYTE   ' 0 floor, 1 wall, 2 coin

SUB LoadRow(r, s$)
    FOR c = 0 TO COLS - 1
        SELECT CASE MID$(s$, c + 1, 1)
            CASE "#" : G(r, c) = 1
            CASE "o" : G(r, c) = 2
            CASE ELSE : G(r, c) = 0
        END SELECT
    NEXT c
END SUB

SUB DrawCell(c, r)
    SELECT CASE G(r, c)
        CASE 1 : PUTTILE Wall, c, r
        CASE 2 : PUTTILE Coin, c, r
        CASE ELSE : PUTTILE Floor, c, r
    END SELECT
END SUB

LoadRow 0, "##################"
LoadRow 1, "#o...#..... #...o#"
LoadRow 2, "#.##.#.####.#.##.#"
LoadRow 3, "#.#....#o.....#..#"
LoadRow 4, "#o..####.####...o#"
LoadRow 5, "##################"

FOR r = 0 TO ROWS - 1
    FOR c = 0 TO COLS - 1
        DrawCell c, r
    NEXT c
NEXT r

px = 1 : py = 1 : score = 0
PUTTILE Hero, px, py

DO
    dx = 0 : dy = 0
    IF KEY(K_LEFT) OR KEY(K_4) THEN dx = -1
    IF KEY(K_RIGHT) OR KEY(K_6) THEN dx = 1
    IF KEY(K_UP) OR KEY(K_8) THEN dy = -1
    IF KEY(K_DOWN) OR KEY(K_2) THEN dy = 1
    IF dx <> 0 OR dy <> 0 THEN
        nx = px + dx : ny = py + dy
        IF nx >= 0 AND nx < COLS AND ny >= 0 AND ny < ROWS THEN
            IF G(ny, nx) <> 1 THEN
                DrawCell px, py                  ' put the floor back where the hero was
                px = nx : py = ny
                IF G(py, px) = 2 THEN G(py, px) = 0 : score = score + 1
                PUTTILE Hero, px, py
            END IF
        END IF
    END IF
    GFLUSH
    DELAY 120
LOOP UNTIL KEY(K_SPACE)

CLS
PRINT "COINS:"; score
