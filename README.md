# Experimental Modal Analysis of a Cantilever Beam

MATLAB implementation of experimental modal analysis using impact-hammer excitation and acceleration measurements from ten equally spaced accelerometers mounted along a cantilever beam.

## Methodology
- Estimated ten frequency response functions (FRFs) using auto-spectral density (ASD) and cross-spectral density (CSD) functions.
- Identified the first five natural frequencies using peak detection (findpeaks) and estimated the corresponding damping ratios using the Peak-Amplitude method.
- Extracted the first four mode shapes from the imaginary part of the selected FRF.
- Performed modal analysis using MATLAB's modalfrf, modalsd, and modalfit functions, including stabilization diagram construction and model order selection.
- Compared the modal parameters and reconstructed FRF obtained through MATLAB's built-in functions with those from the independently implemented procedure to assess the consistency of the results.

## Repository Contents
- Experimental_Data.dat – Experimental force and acceleration measurements.
- Modal_Analysis.m – Main MATLAB script for FRF estimation, modal parameter identification, and result visualization.

## How to Run
1. Download intersections.m from MATLAB Central File Exchange.
2. Place Experimental_Data.dat, Modal_Analysis.m, and intersections.m in the same directory.
3. Open and run Modal_Analysis.m in MATLAB.

## External Reference
Douglas Schwarz (2026). Fast and Robust Curve Intersections (https://www.mathworks.com/matlabcentral/fileexchange/11837-fast-and-robust-curve-intersections), MATLAB Central File Exchange.
