#!/usr/bin/python
import cdsapi

# Initialize the client
c = cdsapi.Client()

# Define the area (North, West, South, East coordinates)
area = [
        55,
        2,
        45,
        18,
        ]

# Retrieve the data
c.retrieve(
    'reanalysis-era5-single-levels',
    {
        'product_type': 'reanalysis',
        'format': 'GRIB',
        'area': area,
        "variable": [
            "10m_u_component_of_wind",
            "10m_v_component_of_wind",
            "2m_temperature",
            "2m_dewpoint_temperature",
            "surface_pressure",
            "total_cloud_cover",
            "total_precipitation",
            'surface_solar_radiation_downwards', 
            'surface_thermal_radiation_downwards'
        ],
        'year': ['2017'],
        'month': [f'{i:02d}' for i in range(1, 13)],  # Months from 01 to 12
        'day': [f'{i:02d}' for i in range(1, 32)],   # Days from 01 to 31
        'time': [f'{i:02d}:00' for i in range(24)]   # Hours from 00:00 to 23:00
    },
    'ERA5_GRIB/ERA5_Germany_N55_W2_S45_E18_2017.grib'  # Output filename
)

