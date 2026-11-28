# Deriche Recursive Smoother on FPGA (VHDL)

VHDL video processing pipeline built around a hardware-optimized Deriche recursive smoothing filter.
Electrical Engineering studies, ENIT (National Engineering School of Tunis).

![Processing chain](Chaine_de_traitement.png)

## Core equation

    y[n] = x[n] + g * (y[n-1] - x[n])

`g` (gamma) is coded on 3 bits, so the product is a sum of negative powers of 2.
It is implemented with multiplexers, hardwired shifts and adders, without a hardware multiplier.
No pipeline register is inserted inside the recursive loop, which preserves the filter equation.

![Smoother architecture](Architecture de lisseur.png)

## Pipeline

| Stage | Modules |
|---|---|
| Acquisition and conversion | `dvi2rgb`, `rgb2y` |
| Recursive cells | `cellule1`, `cellule2` |
| Bidirectional filtering | `filtre1d`, `LIFO` |
| Window, zoom and display | `window`, `zoom`, `y2rgb`, `rgb2vga` |

![Block design](Block_Design.png)
![Block design](Block_Design1.png)
![Block design](Block_Design2.png)
## Repository layout

| Folder | Content |
|---|---|
| `vhdl/` | VHDL sources |
| `vivado/` | Vivado project |
| `dvi2rgb_v1_7/`, `rgb2vga_v1_0/` | IP cores used by the block design |
| `docs/` | Figures |

## Getting started

- Tool: Vivado 2025.2
- Board: Digilent Zybo

1. Clone the repository.
2. Open `vivado/vivado.xpr`.
3. In `design_1`, run *Generate Output Products*, then *Create HDL Wrapper* if needed.
4. Run synthesis, implementation and bitstream generation.

![FPGA board](Carte_FPGA.png)

## Credits

The `dvi2rgb` and `rgb2vga` IP cores are third-party work; their own license terms apply.

## Author

Chaanbi Hassen
