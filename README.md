# AutoCAD LISP Blueprints

Generate two ISO metric 2D mechanical drawings in pure AutoLISP, including layers, dimensions, and area checks.

![Engineering Drawings Preview](preview.png)

I built this to automate repetitive 2D drafting tasks using native AutoLISP so the drawings can be rebuilt reproducibly from AutoCAD Core Console (`accoreconsole.exe`) or inside interactive AutoCAD.

## Included drawings

1. **Slotted & Dovetail Block** (`110 × 90 mm`, origin `(0, 0)`) — closed polyline profile, expected area `8075.0000 mm²`.
2. **3-Hole Gusset Bracket Plate** (`56 × 100 mm`, offset `X = 190 mm`) — tangent line/arc contour joined into a closed polyline with `3 × Ø16 mm` holes and `CENTER2` centerlines. Expected outer area `4125.7522 mm²`, holes `603.1858 mm²`, net `3522.5664 mm²`.

Layers created: `PROFILE` (`0.50 mm`), `CENTER` (red, `CENTER2`, `0.15 mm`), `DIMENSIONS` (green, `0.15 mm`).

## Files

- `build_drawings.lsp` — geometry, layers, dimensions, `*error*` cleanup handler, and area verification
- `build_drawings.scr` — headless build + PNG plot script (saves and restores `SECURELOAD`)
- `commands_only.scr` — pure AutoCAD command version (no AutoLISP needed)
- `verify_geometry.py` — CAD-free Python script to verify all drawing areas independently
- `engineering_drawings.dwg` — generated AutoCAD 2018 output
- `preview.png` — plotted monochrome preview (`1600×1280`)

## Usage

### Verify geometry without AutoCAD

```bash
python verify_geometry.py
```

### Headless build (Windows, adjust path to your AutoCAD version)

```powershell
"C:\Program Files\Autodesk\AutoCAD 2026\accoreconsole.exe" /s "$PWD\build_drawings.scr"
```

### Interactive AutoCAD

- Run `APPLOAD`, load `build_drawings.lsp`, and run `(build-all-drawings)`.
- Or open a metric template (`acadiso.dwt`) and run `SCRIPT` on `commands_only.scr`.

## Known limitations

- `build_drawings.scr` uses Windows path separators (`\\`), so it assumes Windows AutoCAD Core Console.
- The plot step expects `PublishToWeb PNG.pc3` and `monochrome.ctb`.

## License

MIT
