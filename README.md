# Lorenz 96 4DEnSV (Wu26 release)

MATLAB implementation of 4DEnSV (Wu *et al.*, 2026, *GRL*) on the Lorenz-96 model.

## What is in this package

- **`core/`** — Lorenz-96 dynamics, ETKF-based DA (`main_DA`), EnSV analysis, and related utilities  
- **`script/`** — plotting scripts for the paper figures  
- **`data/`** — pre-bundled inputs used in Wu26. New results will also be saved here (see For a new experiment below)  

## Quick start

The `Xf` (Lorenz ensemble) and ESV results used in Wu26 are **prepared in `data/`**.

1. Open MATLAB and set the **current folder** to this repository root.  
2. Run **`run_all_plots.m`**, or run individual plotting scripts under **`script/`**, to reproduce the paper figures.

## For a new experiment

1. Set the **Data I/O filenames** (and parameters as needed) in **`config_Wu26.m`**.  
2. Run **`run_1_generate_Xf`** — generates a new ensemble trajectories `Xf` (and configurations `cfg`) using the settings in `config_Wu26.m`.  
3. Run **`run_2_ensv_experiments`** — runs the five Wu26 experiments with `config_Wu26.m` and saves variables for the plotting.  
4. Run **`run_all_plots.m`** — produces all figures from the new results.

## Citation

Please cite: Wu *et al.* (2026), *Geophysical Research Letters*. *(DOI will be updated when available.)*
