<div align="center">

# hl

**A fast log viewer and processor for JSON and logfmt logs.**

</div>

## About

hl converts structured logs (JSON or logfmt, one entry per line) into a clear,
colourised, human-readable view. It can filter entries by level (`-l`), time
range (`--since`, `--until`), field values (`-f`) or a query expression
(`-q 'status>=400 or duration>=15'`), sort entries from several files
chronologically (`-s`), follow growing files (`-F`), and read bzip2, gzip, xz
and zstd compressed files directly.

Output goes through a pager when stdout is a terminal: `HL_PAGER` or `PAGER`,
falling back to `less`. Use `-P` to disable it.

Run `hl app.log` to view a file, `kubectl logs ... | hl` to read from a pipe,
`hl --list-themes` to see the colour themes and `hl --help` (or `man hl`) for
the full command reference.

**[Read the documentation](https://github.com/pamburus/hl)**
