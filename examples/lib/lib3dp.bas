' lib3dp.bas -- perspective for lib3d.bas (an include that includes lib3d.bas).
'
'   $INCLUDE: 'lib/lib3dp.bas'          (instead of lib3d.bas; it pulls that in)
'
'   L3ProjectP yaw, pitch, dist         like L3Project, but with perspective: a point that is nearer than the
'                                       middle of the model is drawn bigger, a farther one smaller
'
' The model is set up and drawn exactly as with lib3d.bas (L3Init, L3Vertex, L3Face, L3Draw). dist is the distance
' from the eye to the middle of the model, in the model's own units; the scale of L3Init is the size on screen of
' a point in the middle (256 = 1:1). Take dist at least twice the radius of the model (a cube of +-32 has a radius
' of 55, dist 120 is a strong perspective, 250 a gentle one). A point nearer than the eye is held at depth 1.
' The factor dist / depth is worked out with FIXDIV once for each vertex, then FIXMUL applies it to x and y.
' With perspective the scale times the factor must stay below 32767 (the nearest point of the model has the
' biggest factor, 2.2 for dist = 120 and a cube of +-32): L3_MAXSC / 2.5 = about 4,800 is safe for that.
' Speed (headless model): about 9,900 T-states for each vertex, against 5,800 for L3Project (the division is
' about 2,100 of the difference); 8 vertices take about 79,000 T, so a whole cube frame is about 190,000 T.

$INCLUDE: 'lib3d.bas'

SUB L3ProjectP (yaw%, pitch%, dist%)
    sy0% = ISIN(yaw%)
    cy0% = ICOS(yaw%)
    sp0% = ISIN(pitch%)
    cp0% = ICOS(pitch%)
    FOR i% = 0 TO L3NV - 1
        x1% = (L3VX(i%) * cy0% + L3VZ(i%) * sy0%) \ 256        ' yaw: x and z
        z1% = (L3VZ(i%) * cy0% - L3VX(i%) * sy0%) \ 256
        y2% = (L3VY(i%) * cp0% - z1% * sp0%) \ 256              ' pitch: y and the depth
        z2% = (L3VY(i%) * sp0% + z1% * cp0%) \ 256
        d% = dist% + z2%                                         ' z2 < 0 is towards the eye (the visible faces)
        IF d% < 1 THEN d% = 1
        g% = FIXMUL(L3SC, FIXDIV(dist%, d%))                     ' scale * dist / depth, 8.8
        L3SX(i%) = L3CX + FIXMUL(x1%, g%)
        L3SY(i%) = L3CY + FIXMUL(y2%, g%)
    NEXT i%
END SUB
