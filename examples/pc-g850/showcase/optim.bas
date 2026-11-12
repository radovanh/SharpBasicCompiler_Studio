' optim.bas -- section 9: what the optimizer changes (M6b, SPEC 19; README "Optimizer").
' The optimizer is a build setting, not a statement: [build] optimize = true (the default)
' in sbc_config.toml, Studio Settings > Build, or --optimize / --no-optimize on the command
' line. It changes how fast the code runs and how big it is, never what it computes.
' So this section prints a checksum that must be the same with the switch on and off.
'
' What it does to the loop below: "\ 8" and "MOD 16" become shifts and masks instead of
' calls to the divide routine, "* 7" becomes shifts and adds, the signed compares use the
' overflow flag, and a peephole pass removes redundant loads and turns jumps into short ones.
'
' Measured on this loop alone, in the headless Z80 harness at 8 MHz (no PRINT in between):
'   optimizer off: 5,974,000 T (0.75 s)     optimizer on: 1,071,000 T (0.13 s)
' The whole little program also shrinks from 1,137 to 890 bytes: without the divide and
' multiply routines the runtime does not need to link math16.s. Typical programs gain far
' less (the M6 sample: 8.8 % faster, 189 bytes smaller); this loop is the best case.
' The test in tests/run/test_showcase.py runs this section built both ways and compares the screens.

CONST REPS = 8, NITER = 240

SUB DemoOptim
    CLS
    PRINT "OPTIMIZER LOOP"
    PRINT "REPS "; REPS; " x "; NITER
    LOCATE 0, 5 : PRINT "WORKING...";
    ' sum% wraps around at 16 bits, and does so identically with the switch on or off.
    sum% = 0
    FOR r% = 1 TO REPS
        FOR i% = 1 TO NITER
            a% = i% \ 8 + i% MOD 16         ' constant powers of two: shifts and masks
            b% = i% * 7                     ' a multiplication by a constant
            IF a% > 20 THEN sum% = sum% + a% ELSE sum% = sum% - b% \ 4
        NEXT i%
    NEXT r%
    CLS
    PRINT "CHECKSUM "; sum%
    PRINT "SAME ON AND OFF"
    Finish 9
END SUB
