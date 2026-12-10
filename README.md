# SBC Studio (SharpBasic Compiler), PC-G850 edition

SBC Studio is an editor and BASIC compiler for the Sharp PC-G850 pocket computer. It compiles BASIC programs (`.bas`) to Z80 machine code that runs on the PC-G850 (G850, G850S, G850V and G850VS). It also assembles Z80 assembly files (`.asm`, `.s`).

This build contains the **PC-G850 target only**. It is the public edition: generated assembly is not shown or kept, and the compiler runtime is packed inside the executable.

Version: SBC 1.3 (compiled programs end with the line `Compiled by SBC 1.3`).

## Files

| File | What it is |
|---|---|
| `SBC-Studio_PC-G850.exe` | SBC Studio (Windows executable, one file) |
| `SBCStudio-commands.md` | Command reference for the PC-G850 target |
| `README.md` | This file |
| `LICENSE.md` | License terms (read before use) |

## Requirements

- Windows 10 or later.
- Nothing else for editing, building and the built-in headless run (F6).
- Optional: the **g800** emulator (Windows), for running programs in an emulator (F5). Set its path in Studio's Settings.
- Optional: a serial cable and the PC-G850 link, for sending programs to a real machine.

## Quick start

1. Start `SBC-Studio_PC-G850.exe`.
2. Open a `.bas` file, or write a new program.
3. Press **F7** to build. The output (`.bin` and `.ihx`) goes to a `build` folder next to the source.
4. Press **F5** to run the program in g800, or **F6** to run it headless inside SBC.
5. *Build, Open build folder* shows the output.

## Keys

| Key | Action |
|---|---|
| F1 | Help on the word under the cursor |
| F5 | Run in the emulator (g800) |
| F6 | Run headless (built into SBC) |
| F7 | Build |
| Ctrl+Tab | Switch between open files |
| Ctrl+W | Close a file (a middle click also closes it) |

## Language highlights

- INTEGER and SINGLE numbers, STRING values, arrays (`DIM`, dynamic `DIM`), `DATA`, `READ`, `INPUT`.
- `SUB` and `FUNCTION`; `IF`, `FOR`, `REPEAT`/`UNTIL`, `WHILE`/`WEND` and `SWITCH`/`CASE` control flow.
- Text output (`PRINT`, `PRINT USING`), `LOCATE`, `INKEY$`, `WAIT`, `BEEP`.
- Graphics: `PSET`, `LINE`, boxes, `CIRCLE`, `PAINT`, `POINT`, `GPRINT`, `GFLUSH`, fonts.
- Sprites, tile maps, scrolling, hit tests, `KEY` and `KEYPRESS`, sound effects (`SFX`).
- `TIMER` and `WAITFRAME`.
- Inline Z80 assembly.
- `$PREFER` directives choose speed or size for the runtime routines.

The full command list is in `SBCStudio-commands.md`.

## Output notes

- Compiled programs can run on a real PC-G850 by loading the `.bin` or `.ihx` file.
- The compiler's runtime is included in the executable, so no other files are needed to build.

## Limitations

- Timing (`TIMER`, `WAITFRAME`) in the emulator is not the same as on a real PC-G850, so check timing-sensitive programs on the real machine.
- This build contains only the PC-G850 target. The PC-G815, PC-E220 and PC-1600 are not in it.

## Support and source

The source code of SBC is not part of this distribution. Questions about this build go to the author. See `LICENSE.md` for what you may and may not do with this software.

![GitHub all releases](https://img.shields.io/github/downloads/radovanh/SharpBasicCompiler_Studio/total)


