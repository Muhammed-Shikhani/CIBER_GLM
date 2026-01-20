
setwd(dirname(rstudioapi::getActiveDocumentContext()$path))
met_dir <- "../MetForcing/"
setwd(met_dir)
request_dir <- "ERA5_Requests/"
grib_dir <- "ERA5_GRIB/"
nc_dir <- "ERA5_NETCDF/"

req <- readLines(paste0(request_dir,"era5_standard_request.py"))
req
# the area is given as north, west, south, east, important to keep the request counter clock wise, the standard postive
target_area <- c(55,2,45,18)
target_year <- 2017

########
# Build output filename
base_name <- paste0(
  "ERA5_Germany_",
  "N", target_area[1], "_",
  "W", target_area[2], "_",
  "S", target_area[3], "_",
  "E", target_area[4], "_",
  target_year
)

# Filenames

py_file   <- paste0(request_dir, base_name, ".py")
grib_file <- paste0(grib_dir, base_name, ".grib")

# --- area block (lines 8:13) ---
req[8]  <- "area = ["
req[9]  <- paste0("        ", target_area[1], ",")
req[10] <- paste0("        ", target_area[2], ",")
req[11] <- paste0("        ", target_area[3], ",")
req[12] <- paste0("        ", target_area[4], ",")
req[13] <- "        ]"


# --- year line (line 33) ---
req[33] <- paste0("        'year': ['", target_year, "'],")

# --- output filename (line 38) ---
req[38] <- paste0("    '", grib_file, "'  # Output filename")

# Write the Python request file
writeLines(req, py_file)# write a new file (keep original)


# Call python to download
system2("python3", args = py_file)



# Convert GRIB to NetCDF using cdo, this works only on LINUX OS 

grib_file <- paste0(grib_dir, base_name, ".grib")
nc_file   <- paste0(nc_dir, base_name, ".nc")


system(paste("cdo", "-f nc copy",  normalizePath(grib_file),normalizePath(nc_file)))
