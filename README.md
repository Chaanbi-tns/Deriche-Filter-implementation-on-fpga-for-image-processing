# 🎥 Deriche Recursive Smoother on FPGA (VHDL)

[![Language](https://img.shields.io/badge/Language-VHDL-blue.svg)](#)
[![Tool](https://img.shields.io/badge/Tool-Vivado%202025.2-orange.svg)](#)
[![Board](https://img.shields.io/badge/Board-Digilent%20Zybo-8A2BE2.svg)](#)
[![Domain](https://img.shields.io/badge/Domain-Video%20Processing-success.svg)](#)

> **Short description:** VHDL video processing pipeline built around a hardware-optimized Deriche recursive smoothing filter. Starting from its transfer function, the equation is transformed into an architecture based on multiplexers, shifts and adders (Electrical Engineering studies, ENIT).

---

## 📌 Table of Contents

- [Overview](#-overview)
- [From Equation to Architecture](#-from-equation-to-architecture)
- [Pipeline](#-pipeline)
- [Block Design](#-block-design)
- [Repository Layout](#-repository-layout)
- [Getting Started](#-getting-started)
- [Credits and Author](#-credits-and-author)

---

## 💡 Overview

![Processing chain](Chaine_de_traitement.png)

---

## 🧮 From Equation to Architecture

### 🔵 Step 1: Transfer function to recurrence equation

Starting from the first-order transfer function H(z), with γ = e<sup>-α</sup>, we obtain:

$$y_n = {\color{red}\gamma} \cdot ({\color{green}y_{n-1}} - {\color{dodgerblue}x_n}) + {\color{dodgerblue}x_n}$$

<p align="center"><img src="Equation1.png" alt="Derivation of the recurrence equation" width="70%"></p>

### 🟢 Step 2: Direct architecture

The equation maps to a subtractor, a multiplication by γ, an adder and a register (R) that stores the previous output.

<p align="center"><img src="Equation%20vers%20archietectures.png" alt="Direct architecture of the recursive cell" width="70%"></p>

### 🟠 Step 3: Multiplier-free architecture

γ is coded on 3 bits. The equation is rewritten so that each bit drives a multiplexer:

<p align="center"><img src="Equation2.png" alt="Architecture with multiplexers, shifts and adders" width="70%"></p>

> [!TIP]
> Each bit of γ selects x<sub>n</sub> (0) or y<sub>n-1</sub> (1). The selected values are weighted by 2<sup>-1</sup>, 2<sup>-2</sup> and 2<sup>-3</sup> using **hardwired shifts**, then added: no hardware multiplier.

> [!IMPORTANT]
> No pipeline register is inserted inside the recursive loop, which preserves the filter equation.

### 🟣 Smoother architecture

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
## 🧩 Results
<table>
  <tr>
    <td width="50%" align="center"><a href="Carte_FPGA.png"><img src="Carte_FPGA.png" alt="FPGA board" width="100%"></a></td>
    <td width="50%" align="center"><a href="Figure1.png"><img src="Figure1.png" alt="Figure 1" width="100%"></a></td>
  </tr>
</table>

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
3. In `design_1`, run *Generate Output Products*, then *Create HDL Wrapper* if needed,you might have to add IP block from folder "dvi2rgb_v1_7" and "rgb2vga_v1_0" then you you update block design in the project,before generating bitstream and program the device.
4. Run synthesis, implementation and bitstream generation.
##Hardware needed
*VGA monitor use hdmi to vga adapter in case od hdmi monitor
*Computer
*USB ,vga and hdmi cables


---

## 🤝 Credits and Author

Equation and architecture figures come from the ENIT course material *Projet FPGA : Détection de contours* (v2.2).

The `dvi2rgb` and `rgb2vga` IP cores are third-party work; their own license terms apply.

**Author:** Chaanbi Hassen
