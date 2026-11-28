# 🎥 Deriche Recursive Smoother on FPGA (VHDL)

[![Language](https://img.shields.io/badge/Language-VHDL-blue.svg)](#)
[![Tool](https://img.shields.io/badge/Tool-Vivado%202025.2-orange.svg)](#)
[![Board](https://img.shields.io/badge/Board-Digilent%20Zybo-8A2BE2.svg)](#)
[![Domain](https://img.shields.io/badge/Domain-Video%20Processing-success.svg)](#)

> **Short description:** VHDL video processing pipeline built around a hardware-optimized Deriche recursive smoothing filter (Electrical Engineering studies, ENIT).

---

## 📌 Table of Contents

- [Overview](#-overview)
- [Core Equation](#-core-equation)
- [Pipeline](#-pipeline)
- [Block Design](#-block-design)
- [Repository Layout](#-repository-layout)
- [Getting Started](#-getting-started)
- [Credits and Author](#-credits-and-author)

---

## 💡 Overview

![Processing chain](Chaine_de_traitement.png)

---

## 🧮 Core Equation

$$y[n] = {\color{dodgerblue}x[n]} + {\color{red}\gamma}\,\big({\color{green}y[n-1]} - {\color{dodgerblue}x[n]}\big)$$

> [!TIP]
> γ is coded on 3 bits, so the product is a sum of negative powers of 2. It is implemented with **multiplexers, hardwired shifts and adders**, without a hardware multiplier.

> [!IMPORTANT]
> No pipeline register is inserted inside the recursive loop, which preserves the filter equation.

![Smoother architecture](Architecture%20de%20lisseur.png)

---

## 🔗 Pipeline

| Stage | Modules |
|---|---|
| 🔵 Acquisition and conversion | `dvi2rgb`, `rgb2y` |
| 🟢 Recursive cells | `cellule1`, `cellule2` |
| 🟠 Bidirectional filtering | `filtre1d`, `LIFO` |
| 🟣 Window, zoom and display | `window`, `zoom`, `y2rgb`, `rgb2vga` |

---

## 🧩 Block Design

<table>
  <tr>
    <td width="33%"><a href="Block_Design.png"><img src="Block_Design.png" alt="Block design, view 1" width="100%"></a></td>
    <td width="33%"><a href="Block_Design1.png"><img src="Block_Design1.png" alt="Block design, view 2" width="100%"></a></td>
    <td width="33%"><a href="Block_Design2.png"><img src="Block_Design2.png" alt="Block design, view 3" width="100%"></a></td>
  </tr>
</table>

<p align="center"><em>Click an image to enlarge it.</em></p>

---

## 📁 Repository Layout

| Folder | Content |
|---|---|
| `vhdl/` | VHDL sources |
| `vivado/` | Vivado project |
| `dvi2rgb_v1_7/`, `rgb2vga_v1_0/` | IP cores used by the block design |

---

## 🚀 Getting Started

1. Clone the repository.
2. Open `vivado/vivado.xpr` with Vivado 2025.2.
3. In `design_1`, run *Generate Output Products*, then *Create HDL Wrapper* if needed.
4. Run synthesis, implementation and bitstream generation.

<p align="center"><img src="Carte_FPGA.png" alt="FPGA board" width="70%"></p>

---

## 🤝 Credits and Author

The `dvi2rgb` and `rgb2vga` IP cores are third-party work; their own license terms apply.

**Author:** Chaanbi Hassen
