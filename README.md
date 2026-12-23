# AutoCAD LISP Blueprints

**Programmatic 2D Mechanical Engineering Drawings in Pure Native AutoLISP ("CAD-as-Code")**

![Engineering Drawings Preview](preview.png)

This repository generates exact, ISO metric, layered and dimensioned AutoCAD 2D mechanical blueprints from pure native AutoLISP—compatible with both interactive AutoCAD and headless AutoCAD Core Console (`accoreconsole.exe`).

## Included Drawings

1. **Slotted & Dovetail Block** (`110 × 90 mm`, origin `(0, 0)`)
   - Closed polyline outer profile on layer `PROFILE` (`0.50 mm` lineweight)
   - Verified exact area: **`8075.0000 mm²`**
2. **3-Hole Gusset Bracket Plate** (`56 × 100 mm`, offset `X = 190 mm`)
   - Tangent line + arc outer contour joined into a closed polyline, with `3 × Ø16 mm` holes and `CENTER2` centerlines
   - Verified outer area: **`4125.7522 mm²`** | Holes: **`603.1858 mm²`** | Net area: **`3522.5664 mm²`**

## Layers & Standards

| Layer | Color | Linetype | Lineweight |
| --- | --- | --- | --- |
| `PROFILE` | 7 (White/Black) | `Continuous` | `0.50 mm` |
| `CENTER` | 1 (Red) | `CENTER2` | `0.15 mm` |
| `DIMENSIONS` | 3 (Green) | `Continuous` | `0.15 mm` |

## Project Structure

```text
autocad-lisp-blueprints/
├── build_drawings.lsp      # Native AutoLISP geometry, layers, dims & area verifier
├── build_drawings.scr      # Portable headless build + PNG plot script
├── commands_only.scr       # Pure AutoCAD command script (no AutoLISP required)
├── engineering_drawings.dwg# Generated AutoCAD 2018 DWG output
├── preview.png             # High-res monochrome plot preview (1600×1280)
└── .gitignore              # Excludes .bak, .log, .err & local scratch files
```

## Quick Start

### Headless Build (AutoCAD Core Console)
From the repository folder:

```powershell
"C:\Program Files\Autodesk\AutoCAD 2026\accoreconsole.exe" /s "$PWD\build_drawings.scr"
```

### Interactive AutoCAD
- Run `APPLOAD` → select `build_drawings.lsp` → execute `(build-all-drawings)`.
- Or open a metric template (`acadiso.dwt`) and run `SCRIPT` → select `commands_only.scr`.

## License

MIT
