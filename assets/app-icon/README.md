# ADD Grid app icon

The ADD brand mark for ADD Grid, made by ADD Individual Solutions Ltd: the letters "ADD" in white
over a gold bar, on a rounded navy tile, in the ADD brand colours (navy `#0504AA`, gold `#E8A731`
fading to `#C48A18`), with the app's own label, **GRID**, in gold capitals under the bar so the
ADD apps can be told apart in ADD Launcher. Every ADD app uses the same mark with its own label.
It replaces GridCraft's placeholder ledger-page icon, which is not part of this fork.

The letters ("ADD" and the label) are outlines of glyphs from **Fraunces** ExtraBold (800),
converted to paths so no font is embedded or needed at runtime. Fraunces is Copyright 2020 The
Fraunces Project Authors (github.com/undercasetype/Fraunces) and licensed under the SIL Open Font
License 1.1, which allows its glyphs to be used in artwork such as logos and icons. The icon itself
is covered by the repository's MIT OR Apache-2.0 license; the ADD name and mark are ADD Individual
Solutions Ltd's.

## Label

The label is drawn from Fraunces ExtraBold outlines (overlaps removed with fontTools), cap height
46 units, letter spacing 0.14 em, baseline at y = 374, fill `#E8A731`, centred on the glyphs'
advance widths. A label whose advance width is over 300 units is scaled down to 300; GRID fits
unscaled. The mark ("ADD" and the bar) is moved up 44 units so the whole group stays centred on
the tile. At 16–24 px a label is unreadable, so those sizes use the plain mark.

## Files

- `add-grid.svg`: the master SVG with the GRID label (512 grid, corner radius 110).
- `add-grid-small.svg`: the plain ADD mark without a label, rendered for the 16–24 px sizes.
- `add-grid-1024.png`: 1024 px full-bleed render.
- `add-grid-macos-512.png`: the window and Dock icon on macOS, on Apple's icon grid (tile body 824
  of 1024 px).
- `add-grid.icns`: macOS bundle icon (`CFBundleIconFile`), on Apple's icon grid.
- `add-grid.ico`: Windows icon, 16–256 px, embedded in `add-grid.exe` by `apps/add-grid/build.rs`.
- `hicolor/<size>/apps/com.addindividualsolutions.add-grid.png` (16–512): Linux icon theme; the
  256 px one is also the window icon on Windows and Linux, the 128 px one the update prompt's
  icon. `hicolor/scalable/apps/com.addindividualsolutions.add-grid.svg` is a copy of
  `add-grid.svg`.
- `LICENSE.txt`: the licence of the files in this directory.
- `add-grid-nightly-1024.png`, `add-grid-nightly.png` (256 px), `add-grid-nightly.ico`,
  `add-grid-nightly.icns`: the Nightly channel's variants, the same artwork on a deeper navy
  tile (`#02015C`).

`packaging/icons.sh` regenerates every render from the two SVGs (resvg; `cargo xtask ico` packs
the `.ico` files; `iconutil`, or a Python fallback, writes the `.icns`). The outputs are
committed, so builds and packaging never need those tools.
