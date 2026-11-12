# SBC showcase

A guided tour of what SBC compiles today (M1 to M6b). `examples\g850\showcase.bas` is a menu; every
section is a `SUB` in its own file in this folder, pulled in with `$INCLUDE` (SPEC 4.3b). Read the
source while the section runs: the comments explain the feature, not the line.

## Build and run

From the compiler folder (`projects\SharpBasic Compiler`):

```
python -m sbc examples\g850\showcase.bas --run                 compile and start g800
python -m sbc examples\g850\showcase.bas --headless 5          run in the built-in Z80 harness (menu screen)
python studio\sbc_studio.py examples\g850\showcase.bas         Studio: F7 build, F5 run in g800, F6 headless
python -m sbc examples\g850\showcase.bas --no-optimize --run   the same without the optimizer
```

The image is about 18.7 KB (program 6.0 KB, runtime 11.8 KB, data 0.9 KB, arrays 1.3 KB), RAM end `5E30h`, so it
fits the PC-G850 program area with several KB to spare. Most of the runtime is the float, string and graphics
libraries that the sections need.

## Keys

Menu: `1` to `9` run a section, `0` quits. In a section any key goes to the next page ("[KEY] PAGE 1/3") and, on
the last page ("END n [KEY] MENU"), back to the menu. In the bouncing ball of section 6: `6` faster,
`4` slower, SPACE skips the animation.

## Sections

| Key | File | Shows | Explained in |
|---|---|---|---|
| 1 | `basics.bas` | `PRINT` with `;` and `,`, `LOCATE`, `CLS`; INTEGER, BYTE, SINGLE, STRING; `\` `MOD` `^` `AND` `OR` `XOR` `NOT`; 16-bit wrap | SPEC 3, 4.2 (M1) |
| 2 | `flow.bas` | block `IF/ELSEIF/ELSE`, `FOR` with `STEP` and `EXIT FOR`, `WHILE/WEND`, `DO/LOOP`, `REPEAT/UNTIL`, `SELECT CASE` (list, range, `IS`), `ON n GOSUB`, `GOSUB/RETURN`, Sharp's `SWITCH`, `RANDOMIZE seed` and `RND` | SPEC 4.2 (M1, M2) |
| 3 | `data.bas` | `DIM` (INTEGER, `AS BYTE`, 2-D), `CONST`, `DATA/READ/RESTORE label` | SPEC 4.2 (M2), README "Language" |
| 4 | `strings.bas` | `LEFT$` `RIGHT$` `MID$` (also `MID$(...) =`), `INSTR`, `STR$`, `VAL%`, `CHR$`, `ASC`, `UCASE$`, `LCASE$`, `+`, comparisons, `SPACE$` `STRING$` `LTRIM$` `RTRIM$` `HEX$`, `INPUT`, `LINE INPUT` | SPEC 4.2 (M5), 5.4 |
| 5 | `numbers.bas` | `SQR` `SIN` `COS` `LN` `EXP`, `DEGREE`/`RADIAN`, `INT` `FIX` `CINT`, SINGLE output, INTEGER overflow | SPEC 3.1 to 3.4, 4.2 (M4) |
| 6 | `graphics.bas` | `PSET`, `LINE` (plain, `B`, `BF`, `X`), `CIRCLE` (`R` to erase), `PAINT`, `GCURSOR`/`GPRINT`, an animation with `DELAY` and `INKEY$`, `BEEP` melody, `WAIT n` | SPEC 4.2 (M3), 4.4, README "Graphics and text" |
| 7 | `subs.bas` | `SUB`/`FUNCTION`, `BYVAL`/`BYREF`, `STATIC`, `SHARED`, string and SINGLE FUNCTIONs, nested calls, `EXIT SUB` | SPEC 18, README "SUB and FUNCTION" |
| 8 | `asm.bas` | `ASM ... END ASM` with `{VAR}`, `DECLARE ASM FUNCTION ... AT "label"` for `shl16` and `abs16` from `math16.s` | SPEC 4.3, 5.1 |
| 9 | `optim.bas` | a loop the optimizer helps most; the checksum is the same with the switch on or off | SPEC 19, README "Optimizer" |

Notes on things that behave differently from what you might expect:

- `WAIT n` sets a pause after every `PRINT` (n/64 s, as on the Sharp); `WAIT 0` turns it off. Frame timing in an
  animation is `DELAY ms`.
- A `CONST` shares its name space with variables: `CONST N` clashes with `n%`.
- A SINGLE-valued FUNCTION must be called with its suffix: `Area!(3, 5)`, not `Area(3, 5)`.
- `DECLARE ASM` can only name a routine whose file the compiler links. `shl16` and `abs16` are in `math16.s`,
  which a program gets when it multiplies or divides by something that is not a constant.

## The optimizer section

SBC has no TIMER function, so the section does not time itself. The figures are in the comment at the top of
`optim.bas`, measured on the loop alone in the headless harness at 8 MHz: **5,974,000 T with the optimizer off,
1,071,000 T on** (5.6 times faster), and the little program shrinks from 1,137 to 890 bytes. To see it yourself,
build the showcase with and without `--no-optimize` and compare how long section 9 shows its "WORKING..." line
(about 0.75 s against 0.13 s on the real clock).

## Test

```
python -m unittest discover -s tests\run -p "test_showcase.py"     about 30 seconds
python tests\run\test_showcase.py -v                               every page, the sizes, T-states per section
```

`tests\run\test_showcase.py` builds the showcase with the optimizer off and on, and a bot that reads the last
text row walks the menu (keys 1 to 9, then 0). It checks that every section reaches its `END n` marker, that
the program quits (the bot also types into the `INPUT` and `LINE INPUT`), that key lines are printed as expected, and that every page matches pixel for pixel
between the two builds.
