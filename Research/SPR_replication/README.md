# MATLAB replication: BK7/BaTiO3/Ag/BP SPR biosensor

Reference: A. Saha, M. T. Rahman and B. Dey, “A high-performance BaTiO3/Ag/BP-based plasmonic biosensor for label-free detection of cancer biomarkers,” Sensors and Actuators A: Physical 396 (2025) 117121, DOI 10.1016/j.sna.2025.117121, and its supplementary document. This is an independent implementation, not the authors' original source code.

## Quick start

1. Unzip the package. Open MATLAB (R2020a or newer, base MATLAB).
2. Set the Current Folder to `SPR_replication/matlab`.
3. At the Command Window, execute:

```matlab
run_all
```

All six figures will open and be saved under `MATLAB_output` in the package root, in editable `.fig` format and 300 dpi PNG format. Numerical tables and a summary are also written there. To specify a different output location: `run_all('C:\MyResearch\SPR_results')`.

The included `figures/` directory contains already-rendered PNG and vector SVG figures, generated with the equivalent independent Python implementation. The CSVs in `data/` are calculated, not extracted from plots. MATLAB was not installed in the execution environment, so the `.m` files were reviewed but not executed in MATLAB. The Python calculations were executed; the two TMM formulations were cross-checked, with maximum absolute reflectance difference 1.14e-14 for the optimized high-RI spectrum. The Python rendering is an independently generated preview and not a MATLAB screenshot.

## Model and conventions

- 633 nm, TM/p-polarized incidence in a BK7 prism, n = 1.5151 (Table 1 rounded value).
- BaTiO3 n = 2.4042; Ag n = 0.0563 + 4.276i; BP n = 3.5 + 0.01i. BP modeled isotropically, as in the scalar TMM stated by the paper. BP thickness = 0.53 nm per layer, so 5L = 2.65 nm.
- Incident and sensing media are semi-infinite. Finite layers are [BTO nm, Ag nm, BP layer count].
- The recursion (S8–S10) and characteristic-matrix method (S3–S7) are both implemented. In the supplement Eq. S5, the final printed radical expression is ambiguous/inconsistent with the preceding cos(theta) expression. The implementation uses the Maxwell-consistent TM normalized admittance gamma = sqrt(epsilon - p^2)/epsilon, with p = nPrism sin(theta). For the exp(-i omega t) convention, take Im(q) >= 0 and propagation factor exp(2i k0 q d).
- Scan 45–89.998 degrees at 0.002 degrees, select the deepest interior minimum above the critical angle, refine with bounded minimization. Plot 60–89.99 degrees (65–90 shown for Fig. 6). If a dip or half-depth crossing is absent, report NaN, not a grazing endpoint or invented value.
- FWHM is measured at R_half = (1+R_min)/2 with interpolated root solving. QF = S/FWHM_high, DA = angular shift/FWHM_high. The authors did not give a detailed half-depth algorithm or raw sampling data.
- Optimization is sequential: Ag 35:5:65 nm with BTO 10 nm and BP 1L; BTO 5:5:40 nm with Ag 50 nm and BP 1L; BP 1:6 with BTO 35 nm and Ag 50 nm. The yellow markers denote the paper's selected design, not necessarily the maximum of the computed metric.
- Fig. 4 uses eight RI samples, 1.335:0.010:1.405, as shown in the paper. Error bars represent the fitted residual standard error, not a measurement uncertainty or a repeat-simulation standard deviation. Fig. 5 uses 1.360 at its calculated resonance because the source does not specify its exact RI or angle. The electric field is the magnitude sqrt(|Ex|^2+|Ez|^2), normalized by its maximum. Its normal component can jump across interfaces (tangential Ex and Hy are continuous). The amplitude penetration depth is 1/Im(kz); intensity penetration depth is half that value.

## Files

- `matlab/run_all.m` — main driver for Figs. 1–6 and CSV data.
- `matlab/spr_config.m` — all central optical constants and scan settings.
- `matlab/spr_reflectance.m` — vectorized two independent formulations of TMM.
- `matlab/spr_metrics.m` — resonance, minimum reflectance and FWHM.
- `matlab/spr_pair.m` — sensitivity, QF and DA.
- `matlab/spr_field.m` — complex field reconstruction inside the stack.
- `matlab/spr_fdtd_tm.m`, `run_fdtd_check.m` — optional exploratory time-domain solver; see below.
- `verify_and_render.py` — independent verification and preview plotting; needs NumPy, SciPy, Matplotlib.
- `figures/` — six pre-generated figures in PNG and SVG formats.
- `data/` — calculated numerical outputs including Table 2 reference comparison.

## Replication discrepancies (do not hide these)

| Metric | Paper | Calculated |
|---|---:|---:|
| Optimized sensitivity (1.360 to 1.401) | 290.49 | 290.58 |
| Optimized QF (using high-RI FWHM) | 68.19 | 67.44 |
| Low-RI resonance (Table S3) | 75.08 deg | 75.08017 deg |
| High-RI resonance (Table S3) | 86.99 deg | 86.99388 deg |
| Low-RI resonance (Table S1) | 74.23 deg | 75.08017 deg |
| High-RI resonance (Table S1) | 85.34 deg | 86.99388 deg |
| MCF-7 sensitivity | 417.86 | 416.80 |
| Jurkat QF | 109.29 | approximately 107.5 |
| Linear regression R^2 | 0.9811 | 0.97490 |
| Regression residual SE | 0.77 deg | 0.96466 deg |
| Fig. 5 penetration depth | 169.3 nm | 185.88 nm (amplitude, RI 1.360); 92.94 nm (intensity) |
| 6L BP QF (Fig. 3) | 8.95 | 40.16 |

Supplement S1 reports 74.23 and 85.34 degrees; these imply (85.34−74.23)/0.041 = 270.98 deg/RIU, not its listed 290.49. Its FDTD angles likewise give 270.98, not 295.61. Table S3's angles are consistent with the model. Fig. 3 and Table S2 also report different six-layer QFs (8.95 versus 10.80), and the shallow 6L dip makes the result particularly sensitive to width definition. Our half-depth convention gives 6.46 degrees at 6L. These discrepancies are retained and documented, not tuned away. Fig. 3(a) calls 50 nm the sensitivity peak despite listing higher sensitivity at 65 nm; the selected 50 nm is justified instead by the reflectance minimum. Fig. 5's plotted quantity is called intensity in the text but the axis says electric field; these have different 1/e depths. The exact field settings and original raw data are not given. No clinical claims are validated by these simulations.

## Optional FDTD validation

The paper's FDTD was performed in Ansys Lumerical, not MATLAB. Its reported setup: 2D TM Bloch/periodic plane wave, 633 nm, 1000 fs, 300 K, 60–89.5 degrees, background index 1, nonuniform mesh with minimum 0.20 nm, steep-angle PML, reflected-power monitor behind source, and field monitor near the structure. The source and supplement do not provide full domain dimensions, mesh override dimensions, fitted material dispersion, number of PML layers, actual angle sampling, original project file, or raw monitor data. A literal reproduction requires those or convergence-tested choices.

The optional MATLAB function implements a *different* reduced-dimensional FDTD model for an infinite planar structure: Fourier factor exp(i*kx*x) in the transverse direction, staggered Yee discretization in normal z, Drude auxiliary-current update for Ag (matched to its complex permittivity at 633 nm), conductivity for BP loss, total-field/scattered-field plane-wave injection, harmonic demodulation and graded matched damping layers rather than Lumerical's steep-angle PML. It does not call TMM to compute the FDTD spectrum. Staircasing, finite time, finite padding and absorber reflections require convergence tests; the MATLAB FDTD code is experimental and has not been executed or validated here. Do not treat it as confirmation of the paper's FDTD results. No fabricated FDTD curves are included.

Start with a single-angle test (may be computationally expensive):

```matlab
run_fdtd_check(75,struct('dz',.53,'time_fs',300))
```

Then refine dz (.53, .265, .20, .1325 nm), increase time and domain padding, and compare spectra independently. A full sweep at 0.20 nm and 1000 fs is computationally expensive in pure MATLAB; use Lumerical for the literal 2-D simulation. The optional driver saves a comparison CSV and plot when run. It is intentionally not invoked by `run_all`.

## Independent Python regeneration

```bash
pip install numpy scipy matplotlib
python verify_and_render.py
```

This regenerates the included previews and reference CSVs. All simulation-dependent lines and annotations derive from computed values; published numbers appear only in comparison tables or documented reference values.
