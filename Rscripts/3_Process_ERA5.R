library(transformeR)
#library(loadeR.ECOMS)
library(loadeR)
library(downscaleR)
library(lubridate)
library(visualizeR)
library(sp)
library(ncdf4)
library(raster)
# library(drought4R)
# library(loadeR.2nc)
library(convertR)

setwd(dirname(rstudioapi::getActiveDocumentContext()$path))


Lake_chr <- read.csv("../LakeCharacteristics/LakeCharacteristics.csv")
lake_names_vec <- Lake_chr$Lake.Short.Name
lakename <-  "Mueggelsee" # this step should be choosen in the futre by index, not manually
lake_coords <- list(x = Lake_chr$longitude..dec.deg.[which(lake_names_vec == lakename)]  , y = Lake_chr$latitude..dec.deg.[which(lake_names_vec == lakename)])


# Set base directory and list Excel files
ERA5_data_dir <-  "../MetForcing/ERA5_NETCDF/" 
processed_data_dir <-  paste0( "../MetForcing/LakesMet/", lakename)

#########
target_area <- c(55,2,45,18)
target_years <- c(2017) # vector of multiple years normally

nc_files <- list.files(ERA5_data_dir) # here you should find the correct subset of era5 that is of interest

di<- dataInventory( paste0(ERA5_data_dir,nc_files[1]))
names(di)

year_list <- list()
var_list <- list()
c <- 0
for (n in names(di)){
  c<- c+1
  c1<-0
  for (y in target_years){
    c1 <- c1+1
    nc_file <-  file.path(ERA5_data_dir, paste0(
      "ERA5_Germany_",
      "N", target_area[1], "_",
      "W", target_area[2], "_",
      "S", target_area[3], "_",
      "E", target_area[4], "_",
      y,".nc"
    )  ) 
    
    year_list[[c1]] <- loadGridData(nc_file, var = n)
  }
  
 # var_list[[c]] <- bindGrid(year_list, dimension = c("time")) #one you havee more years
  var_list[[c]] <- year_list[[1]] # only if you are reading one year
  
}  
var_list <- year_list # only if you are reading one year


names(var_list) <- names(di) 
ERA5_hourly <-  var_list
ERA5_hourly_org <- ERA5_hourly
names(ERA5_hourly)
names(ERA5_hourly) <- c("u10",  "v10",  "t2m"   ,"d2m"  , "sp"  , "tcc",  "tp"  , "ssrd", "strd")

range(ERA5_hourly$d2m$Dates$start)
length((ERA5_hourly$d2m$Dates$start))

range(ERA5_hourly$u10$Data)
range(ERA5_hourly$v10$Data)
range(ERA5_hourly$d2m$Data)
range(ERA5_hourly$t2m$Data)
range(ERA5_hourly$tcc$Data)
range(ERA5_hourly$tp$Data)
range(ERA5_hourly$ssrd$Data)
range(ERA5_hourly$strd$Data)



ERA5_hourly$rh <- ERA5_hourly$d2m
ERA5_hourly$rh$Data <- tdps2hurs(tas=ERA5_hourly$t2m$Data, tdps=ERA5_hourly$d2m$Data)
range(ERA5_hourly$rh$Data)
ERA5_hourly$rh$Data[which(ERA5_hourly$rh$Data > 100)] <- 100


ERA5_hourly$ssrd$Data <- ERA5_hourly$ssrd$Data/3600
attr(ERA5_hourly$ssrd$Variable,"units") <- "watt m**-2"
ERA5_hourly$strd$Data <- ERA5_hourly$strd$Data/3600
attr(ERA5_hourly$strd$Variable,"units") <- "watt m**-2"
ERA5_hourly$t2m$Data <- ERA5_hourly$t2m$Data-273.15
attr(ERA5_hourly$t2m$Variable,"units") <- "°C"
ERA5_hourly$sp$Data <- ERA5_hourly$sp$Data/100
attr(ERA5_hourly$sp$Variable,"units") <- "millibars"
ERA5_hourly$d2m$Data <- ERA5_hourly$d2m$Data-273.15
attr(ERA5_hourly$d2m$Variable,"units") <- "°C"
ERA5_hourly$tp$Data <- ERA5_hourly$tp$Data*1000
attr(ERA5_hourly$tp$Variable,"units") <- "mm"


range(ERA5_hourly$u10$Data)
range(ERA5_hourly$v10$Data)
range(ERA5_hourly$tcc$Data)
range(ERA5_hourly$ssrd$Data)
range(ERA5_hourly$strd$Data)
range(ERA5_hourly$t2m$Data)
range(ERA5_hourly$d2m$Data)
range(ERA5_hourly$rh$Data)
range(ERA5_hourly$tp$Data)
range(ERA5_hourly$sp$Data)

ERA5_hourly$ssrd$Data[which(ERA5_hourly$ssrd$Data < 0)] <- 0
range(ERA5_hourly$ssrd$Data)

#save(ERA5_hourly, file="R/ERA5_requests/ERA5_hourly.rda")



###aggragting to daily

ERA5_daily <- lapply(1:length(ERA5_hourly), function(x) aggregateGrid(ERA5_hourly[[x]], aggr.d = list(FUN=mean)))
names(ERA5_daily) <-  names(ERA5_hourly)
ERA5_daily$tp <- aggregateGrid(ERA5_hourly$tp, aggr.d = list(FUN="sum"))#pr in m/d
attr(ERA5_daily$tp$Variable,"units") <- "mm d**-1"
ERA5_daily$tmax <- ERA5_daily$t2m
ERA5_daily$tmin <- ERA5_daily$t2m
ERA5_daily$tmax <- aggregateGrid(ERA5_hourly$t2m, aggr.d = list(FUN="max"))#pr in m/d
ERA5_daily$tmin <- aggregateGrid(ERA5_hourly$t2m, aggr.d = list(FUN="min"))#pr in m/d

range(ERA5_daily$u10$Data)
range(ERA5_daily$v10$Data)
range(ERA5_daily$d2m$Data)
range(ERA5_daily$t2m$Data)
range(ERA5_daily$tmax$Data)
range(ERA5_daily$tmin$Data)
range(ERA5_daily$tcc$Data)
range(ERA5_daily$tp$Data)
range(ERA5_daily$ssrd$Data)
range(ERA5_daily$strd$Data)
range(ERA5_daily$rh$Data)
range(ERA5_daily$sp$Data)


#save(ERA5_daily,file= paste0(processed_data_dir, "ERA5_daily_grid.rda"))

######################Interpolation###
###################################################
#Interpolationlist(x =7.3011, y = 51.1983)
# Bilinear interpolation of the data to the location of the lake
# SAU ot SQD
# ERA5_hourly_interp <- lapply(ERA5_hourly, function(x) interpGrid(x, new.coordinates = lake_coords, 
#                                                                  method = "bilinear", 
#                                                                  bilin.method = "akima"))


#save(ERA5_hourly_interp, file="R/ERA5_requests/ERA5_hourly_interp.rda")


#####
#####
#Interpolationlist(x =7.3011, y = 51.1983)
# Bilinear interpolation of the data to the location of the lake
# SAU ot SQD
ERA5_daily_interp <- lapply(ERA5_daily, function(x) interpGrid(x, new.coordinates = lake_coords, 
                                                               method = "bilinear", 
                                                               bilin.method = "akima"))

range(ERA5_daily_interp$u10$Data)
range(ERA5_daily_interp$v10$Data)
range(ERA5_daily_interp$d2m$Data)
range(ERA5_daily_interp$t2m$Data)
range(ERA5_daily_interp$tmax$Data)
range(ERA5_daily_interp$tmin$Data)
range(ERA5_daily_interp$tcc$Data)
range(ERA5_daily_interp$tp$Data)
range(ERA5_daily_interp$ssrd$Data)
range(ERA5_daily_interp$strd$Data)
range(ERA5_daily_interp$rh$Data)
range(ERA5_daily_interp$sp$Data)

#save(ERA5_daily_interp,file= paste0(processed_data_dir, "ERA5_daily_interpolated.rda"))


my_met <- data.frame( Date = as.Date(ERA5_daily_interp$u10$Dates$start),
                      Airtemp = ERA5_daily_interp$t2m$Data,
                      Shortwave = ERA5_daily_interp$ssrd$Data,
                      Cloud= ERA5_daily_interp$tcc$Data,
                      RelHum= ERA5_daily_interp$rh$Data,
                      WindSpeed=sqrt((ERA5_daily_interp$u10$Data^2)+(ERA5_daily_interp$v10$Data^2)),
                      Longwave = ERA5_daily_interp$strd$Data,
                      Rain = ERA5_daily_interp$tp$Data/1000
)

write.csv(my_met,  file.path(processed_data_dir,"met.csv") , quote = F, row.names = F)
