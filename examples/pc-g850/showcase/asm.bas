' asm.bas -- section 8: inline assembly and library routines (SPEC 4.3; README "Inline assembly").
' When is assembly worth it? When a hot loop or a hardware trick matters and a library
' routine already does it. For everything else BASIC is as fast to write and much safer.

' DECLARE ASM names a routine that already exists in the runtime or a library. Its
' arguments go in HL, DE, BC in that order, and a FUNCTION returns HL. AT "label" gives
' the assembly label (default: the name in lower case).
' Those two live in math16.s, which the compiler links when a program multiplies or divides
' by something that is not a constant (this one does: see "1000 * w" below). Naming a
' routine of a file that is not linked is an assembler error ("undefined symbol").
DECLARE ASM FUNCTION ShiftLeft(v, n) AT "shl16" ' HL = HL << DE, from math16.s
DECLARE ASM FUNCTION Absolute(v) AT "abs16" ' HL = ABS(HL), from math16.s

SUB DemoAsm
    CLS
    ' Library routines are called like any FUNCTION.
    PRINT "1 << 4 = "; ShiftLeft(1, 4)
    PRINT "ABS(-300) = "; Absolute(-300)

    ' An ASM ... END ASM block is copied as written. {NAME} becomes the label of the BASIC
    ' variable NAME, so the block can read and write it. Registers are free to use: the
    ' compiler saves nothing across an ASM block.
    v% = 1000
    ASM
        ld      hl,({v%})
        add     hl,hl               ; double it
        add     hl,hl               ; and again
        ld      ({v%}),hl
    END ASM
    w% = 4
    PRINT "1000 * 4 = "; v%; " "; 1000 * w% ' the same product in BASIC

    ' The same loop in BASIC and in assembly: add 1 to a counter 10000 times.
    c% = 0
    FOR i% = 1 TO 10000
        c% = c% + 1
    NEXT i%
    d% = 0
    ASM
        ld      hl,0
        ld      bc,10000
asm_loop:
        inc     hl
        dec     bc
        ld      a,b
        or      c
        jr      nz,asm_loop
        ld      ({d%}),hl
    END ASM
    PRINT "BASIC "; c%; " ASM "; d%
    Finish 8
END SUB
