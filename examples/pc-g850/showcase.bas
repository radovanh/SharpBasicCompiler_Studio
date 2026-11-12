' showcase.bas -- a guided tour of what SBC compiles today (M1 to M6b).
' A menu: press 1..9 to run one demo section, 0 to quit. Every section is a SUB in its own
' file under showcase\ (pasted in at the end with $INCLUDE) and returns here when it is done.
' Read a section while it runs: the comments say which feature each line shows.
' The screen is 24 columns x 6 rows of text over 144 x 48 pixels, so a section shows its
' results a page at a time: More waits for a key between pages, Finish ends the section.

' ---- the main program: the menu loop ----
DO
    DO : LOOP UNTIL INKEY$ = ""             ' let go of the key that ended the last section
    CLS
    PRINT "SBC SHOWCASE"
    PRINT "1 BASICS    5 NUMBERS"
    PRINT "2 FLOW      6 GRAPHICS"
    PRINT "3 DATA      7 SUB/FUNC"
    PRINT "4 STRINGS   8 ASM"
    LOCATE 0, 5 : PRINT "9 OPTIMIZER 0 QUIT";
    k$ = ""
    DO : k$ = INKEY$ : LOOP WHILE k$ = ""   ' INKEY$ returns "" while no key is down
    ' SELECT CASE on a string: one SUB call per menu key. Anything else just redraws.
    SELECT CASE k$
        CASE "1" : DemoBasics
        CASE "2" : DemoFlow
        CASE "3" : DemoData
        CASE "4" : DemoStrings
        CASE "5" : DemoNumbers
        CASE "6" : DemoGraphics
        CASE "7" : DemoSubs
        CASE "8" : DemoAsm
        CASE "9" : DemoOptim
        CASE "0" : EXIT DO
    END SELECT
LOOP
CLS
PRINT "BYE"
END

' ---- helpers shared by all sections ----

' WaitKey: wait until a key is pressed and released again. Waiting for the release first
' keeps one long key press from skipping several pages.
SUB WaitKey
    DO : LOOP UNTIL INKEY$ = ""
    DO : LOOP WHILE INKEY$ = ""
END SUB

' More: the page is full. Show the prompt (with the page number, which also keeps the test's
' bot from mistaking two pages for one) on the last text row, wait, clear for the next page.
SUB More(p%, n%)
    LOCATE 0, 5 : PRINT "[KEY] PAGE "; p%; "/"; n%;
    WaitKey
    CLS
END SUB

' Finish: the last page of section n. The "END n" marker is what test_showcase.py looks for.
SUB Finish(n%)
    LOCATE 0, 5 : PRINT "END "; n%; " [KEY] MENU";
    WaitKey
END SUB

$INCLUDE: 'showcase/basics.bas'
$INCLUDE: 'showcase/flow.bas'
$INCLUDE: 'showcase/data.bas'
$INCLUDE: 'showcase/strings.bas'
$INCLUDE: 'showcase/numbers.bas'
$INCLUDE: 'showcase/graphics.bas'
$INCLUDE: 'showcase/subs.bas'
$INCLUDE: 'showcase/asm.bas'
$INCLUDE: 'showcase/optim.bas'
