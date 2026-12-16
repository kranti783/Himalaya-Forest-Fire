# Himalaya Forest Fire (2001–2024)

This repository contains the processed data and code used to analyse forest-fire activity and its drivers in the Western, Central and Eastern Himalaya from 2001 to 2024.

## Repository contents

The data are given separately for each region in the `Western Himalaya`, `Central Himalaya` and `Eastern Himalaya` folders.

Fire seasons: Western April–June (AMJ), Central March–June (MAMJ), Eastern January–May (JFMAM).

### Temporal Analysis

- `Burned Area` – annual, monthly and fire-season burned area (km²) from MODIS MCD64A1
- `Fire Frequency` – number of fires per year and per month
- `Fire CCI51` – annual and monthly FireCCI51 burned area (2001–2020)

### Spatial Analysis

- `Elevation wise burned area analysis` – fire-season burned area by elevation class and mean burned elevation
- `Forest Ecoregions` – fire-season burned area and share of each forest ecoregion
- `Standard Deviation Ellipse` – standard deviational ellipses, mean centres and migration lines (shapefiles)

### Drivers Analysis

- `SEM` – yearly regional data for structural equation modelling (n = 24)
- `MGWR` – 20 km grid data for multiscale geographically weighted regression

### Code

The `Code` folder contains the analysis scripts:

- `Fire_Frequency.ipynb` – fire frequency from yearly MCD64A1 BurnDate maps (maps not included)
- `Trend_Analysis_MMK_Sens_Slope.ipynb` – modified Mann–Kendall test and Sen's slope
- `SEM_Analysis.R` – structural equation models

## Data sources

MODIS MCD64A1, MOD11A2 and MOD13A2, ESA FireCCI51, TerraClimate and ERA5-Land (via Google Earth Engine); ALOS AW3D30 DEM (JAXA); MODIS active fires (FIRMS); LandScan Global; RESOLVE Ecoregions 2017. The original datasets are not included.

