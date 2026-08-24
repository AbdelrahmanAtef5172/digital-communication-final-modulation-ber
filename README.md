# Final Project — Digital Modulation Performance Analysis (AWGN)

Simulated vs theoretical BER for OOK / PRK (BPSK) / BFSK and for M-ASK (M=2,4,8) over AWGN — `N=10⁶–1.2×10⁶` bits, `Eb/N₀` swept, coherent detection with exact `Q(√·)` theory.

[![MATLAB](https://img.shields.io/badge/MATLAB-R2023a%2B-orange?logo=mathworks)](https://mathworks.com)

## Overview

Two independent Monte-Carlo experiments share the same AWGN model `r = s + n`, `n ∼ 𝒩(0,σ²)`:

- **Part I:** binary schemes OOK, PRK/BPSK, and orthogonal BFSK — compares antipodal vs orthogonal vs unipolar power efficiency.
- **Part II:** `M`-ASK `M=2,4,8` with Gray coding — shows the power vs bandwidth trade-off as bits/symbol grows.

In both, simulation (solid, markers) matches theory (dashed) over 4–5 decades of BER.

## Part I — OOK vs PRK vs BFSK

| Scheme | Mapping | Decision | Theory `Pb` |
|---|---|---|---|
| **OOK** | `0→0, 1→1` | `r>0.5` | `Q(√(Eb/2N₀))` |
| **PRK** (BPSK) | `0→-1, 1→+1` | `r>0` | `Q(√(2Eb/N₀))` |
| **BFSK** (coherent) | `0→1, 1→j` | `Im{r}>Re{r}` | `Q(√(Eb/N₀))` |

`σ = √(1/2·Eb/N₀)` per real dimension (`part1.m:32,41,51`); BFSK adds complex noise `σ·(randn + j·randn)`.

<p align="center">
  <img src="figures/part1_ook_prk_bfsk.png" alt="Part I BER" width="85%">
  <br><em>Fig. 1 — Part I: BER vs Eb/N₀ — PRK ≈ 3 dB better than BFSK, 6 dB better than OOK.</em>
</p>

PRK is optimal binary antipodal; BFSK pays 3 dB for orthogonality; OOK pays another 3 dB for unipolar (asymmetric threshold). At `12 dB`: PRK `≈10⁻⁷`, BFSK `≈10⁻⁵`, OOK `≈10⁻³`.

## Part II — M-ASK (M=2,4,8, Gray coded)

| M | k= log₂M | Levels | Gray mapping | `Pavg` |
|---|---|---|---|---|
| 2 | 1 | `±1` | — | 1 |
| 4 | 2 | `±3,±1` | `00→-3, 01→-1, 11→+1, 10→+3` | 5 |
| 8 | 3 | `±7..±1` | `000→-7,001→-5,011→-3,010→-1,110→+1,111→+3,101→+5,100→+7` | 21 |

`Pavg = (M²-1)/3`. Noise `σ = √(Pavg / 2k·Eb/N₀)` (`part2.m:22,44,80`). Thresholds at mid-points (`-2,0,+2` for 4-ASK; `-6..+6` step 2 for 8-ASK).

General theory: `Pb ≈ 2(M-1)/(M·k)·Q(√(6k/(M²-1)·Eb/N₀))` → `Q(√2γ)` (2-ASK), `3/4·Q(√0.8γ)` (4-ASK), `7/12·Q(√0.285γ)` (8-ASK), `γ=Eb/N₀`.

<p align="center">
  <img src="figures/part2_mask.png" alt="Part II BER" width="85%">
  <br><em>Fig. 2 — Part II: BER vs Eb/N₀ — ~4 dB per doubling of M (k+1 bit/symbol at cost of power).</em>
</p>

2-ASK (identical to PRK) is most power-efficient; 4-ASK needs ~4 dB more than 2-ASK, 8-ASK ~4 dB more than 4-ASK for the same BER — the classic power–bandwidth trade-off. Gray coding keeps adjacent errors to one bit at high SNR.

## Comparison (simulation)

| Modulation | `Eb/N₀` @ `BER=10⁻⁵` |
|---|---|
| PRK / 2-ASK | ~9.6 dB |
| BFSK | ~12.6 dB |
| OOK | ~15.6 dB |
| 4-ASK | ~13.5 dB |
| 8-ASK | ~17.5 dB |
