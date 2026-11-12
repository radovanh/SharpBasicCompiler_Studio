' lib3d.bas -- a small 3D wireframe library for SBC (rotate, project, draw), for $INCLUDE.
'
'   $INCLUDE: 'lib/lib3d.bas'            (put it near the top, before the first call)
'
' It keeps one model: up to L3_MAXV vertices and L3_MAXF faces of 3 or 4 corners. The program describes the
' model once, then each frame calls L3Project (rotate + project) and L3Draw (hidden faces left out).
'
'   L3Init cx, cy, scale        screen centre and size (256 = 1:1, 141 = 0.55); clears the model
'   L3Scale scale               changes the size alone (1 to L3_MAXSC); a model several times bigger than the
'                               screen is fine: LINE cuts what is outside (that part is slower, about 10,000 T a line)
'   L3Vertex x, y, z            adds a vertex; they are numbered 0, 1, 2 ... in the order added
'   L3Face n, a, b, c, d        adds a face of n = 3 or 4 corners (d is ignored for 3), the vertex numbers going
'                               CLOCKWISE seen from OUTSIDE the solid (that is what hides the back faces)
'   L3Project yaw, pitch        rotates the model around the vertical axis (yaw), then the horizontal (pitch),
'                               and fills the screen points L3SX(), L3SY()
'   L3Draw                      draws the outline of every face that looks towards you with LINE
'
' Angles are on a 256-step circle (64 = 90 degrees; ISIN / ICOS), any INTEGER is an angle. The screen has
' y growing downwards. Nothing is cleared for you: CLS before L3Draw.
'
' Limits: coordinates are INTEGER and should stay within about +-40 (the rotation adds products of a coordinate
' and a sine that is up to 256, so |x| + |z| must stay below 127 or the 16-bit arithmetic wraps; use the scale
' to make the picture bigger: the scale goes up to L3_MAXSC = 12000, 47 times life size, which keeps the screen
' points within 16 bits for a model of that size). Orthographic (no perspective). Vertices or faces past the
' maximum are ignored.
' RAM: about 330 bytes. Speed with $PREFER SPEED GRAPHICS (a cube, measured in the headless model): L3Project
' 47,000 T-states (about 5,800 a vertex), L3Draw 92,000 (6 face tests and 12 edges, about 6,500 an edge), CLS
' 58,000; the whole frame is about 197,000 T (25 ms at 8 MHz). The default SIZE graphics make LINE about 4 times slower.
'
' Names: everything starts with L3 / l3 so it does not meet the names of the program.

CONST L3_MAXV = 16, L3_MAXF = 16, L3_MAXSC = 12000
DIM SHARED L3VX(L3_MAXV - 1), L3VY(L3_MAXV - 1), L3VZ(L3_MAXV - 1)      ' the model's vertices
DIM SHARED L3SX(L3_MAXV - 1), L3SY(L3_MAXV - 1)                          ' the projected points (screen)
DIM SHARED L3FI(L3_MAXF * 4 - 1), L3FN(L3_MAXF - 1)                      ' face corners (4 per face), corner counts
DIM SHARED L3NV, L3NF, L3CX, L3CY, L3SC                                  ' counts, screen centre, scale

SUB L3Init (cx%, cy%, sc%)
    L3CX = cx%
    L3CY = cy%
    L3SC = sc%
    IF L3SC < 1 THEN L3SC = 1
    IF L3SC > L3_MAXSC THEN L3SC = L3_MAXSC
    L3NV = 0
    L3NF = 0
END SUB

SUB L3Scale (sc%)
    L3SC = sc%
    IF L3SC < 1 THEN L3SC = 1
    IF L3SC > L3_MAXSC THEN L3SC = L3_MAXSC
END SUB

SUB L3Vertex (x%, y%, z%)
    IF L3NV >= L3_MAXV THEN EXIT SUB
    L3VX(L3NV) = x%
    L3VY(L3NV) = y%
    L3VZ(L3NV) = z%
    L3NV = L3NV + 1
END SUB

SUB L3Face (n%, a%, b%, c%, d%)
    IF L3NF >= L3_MAXF THEN EXIT SUB
    f4% = L3NF * 4
    L3FI(f4%) = a%
    L3FI(f4% + 1) = b%
    L3FI(f4% + 2) = c%
    L3FI(f4% + 3) = d%
    L3FN(L3NF) = n%
    L3NF = L3NF + 1
END SUB

SUB L3Project (yaw%, pitch%)
    sy0% = ISIN(yaw%)
    cy0% = ICOS(yaw%)
    sp0% = ISIN(pitch%)
    cp0% = ICOS(pitch%)
    FOR i% = 0 TO L3NV - 1
        x1% = (L3VX(i%) * cy0% + L3VZ(i%) * sy0%) \ 256        ' yaw: x and z
        z1% = (L3VZ(i%) * cy0% - L3VX(i%) * sy0%) \ 256
        y2% = (L3VY(i%) * cp0% - z1% * sp0%) \ 256              ' pitch: y (z is not needed without perspective)
        L3SX(i%) = L3CX + FIXMUL(x1%, L3SC)
        L3SY(i%) = L3CY + FIXMUL(y2%, L3SC)
    NEXT i%
END SUB

SUB L3Draw
    FOR f% = 0 TO L3NF - 1
        b% = f% * 4
        i0% = L3FI(b%)
        i1% = L3FI(b% + 1)
        i2% = L3FI(b% + 2)
        ' z of the cross product of the first two edges: negative = the face looks at us. A big picture would
        ' overflow the products, so the four differences are halved until they are small (the sign stays)
        ax% = L3SX(i1%) - L3SX(i0%)
        ay% = L3SY(i1%) - L3SY(i0%)
        bx% = L3SX(i2%) - L3SX(i0%)
        by% = L3SY(i2%) - L3SY(i0%)
        m% = (ABS(ax%) + ABS(ay%)) \ 2 + (ABS(bx%) + ABS(by%)) \ 2
        DO WHILE m% > 180
            ax% = ax% \ 2
            ay% = ay% \ 2
            bx% = bx% \ 2
            by% = by% \ 2
            m% = m% \ 2
        LOOP
        cr% = ax% * by% - ay% * bx%
        IF cr% < 0 THEN
            n% = L3FN(f%)
            FOR k% = 0 TO n% - 1
                e% = k% + 1
                IF e% = n% THEN e% = 0
                p% = L3FI(b% + k%)
                q% = L3FI(b% + e%)
                LINE (L3SX(p%), L3SY(p%))-(L3SX(q%), L3SY(q%))
            NEXT k%
        END IF
    NEXT f%
END SUB
