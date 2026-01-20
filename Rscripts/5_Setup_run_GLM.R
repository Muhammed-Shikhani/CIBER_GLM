library(glmtools)
library(GLM3r)

setwd(dirname(rstudioapi::getActiveDocumentContext()$path))



Lake_chr <- read.csv("../LakeCharacteristics/LakeCharacteristics.csv")
lake_names_vec <- Lake_chr$Lake.Short.Name
lakename <-  "Mueggelsee" # this step should be choosen in the futre by index, not manually

##
start_year <- 2017
end_year <- 2017

# Set base directory and list Excel files
ERA5_csv_dir <-   paste0( "../MetForcing/LakesMet/", lakename)
hyps_dir <-   paste0( "../LakeHypsography/", lakename)
sim_dir <- paste0( "../LakeSimulation/", lakename)
output_dir <- paste0( "../GLM_Output/", lakename)
# 
# dir.create(sim_dir)
# dir.create(output_dir)

standard_nml <- file.path("../LakeSimulation/glm3.nml")
#############

file.copy(file.path(ERA5_csv_dir, "met.csv"), file.path(sim_dir, "met.csv"), overwrite = TRUE)

hyps_file <- read.csv(paste0(hyps_dir, "/hypsometry.csv"))



nml_vals <- read_nml(standard_nml)

nml_vals$time$start <- paste0(start_year,"-01-01")
nml_vals$time$stop <- paste0(end_year,"-12-31")
nml_vals$light$Kw <- Lake_chr$Light.extinction.coefficient..m.1.[which(lake_names_vec == lakename)]
nml_vals$morphometry$latitude <-  Lake_chr$latitude..dec.deg.[which(lake_names_vec == lakename)]
nml_vals$morphometry$longitude <- Lake_chr$longitude..dec.deg.[which(lake_names_vec == lakename)]
nml_vals$morphometry$lake_name <- lakename
nml_vals$morphometry$bsn_vals <- nrow(hyps_file)
nml_vals$morphometry$crest_elev <-  Lake_chr$elevation..m.[which(lake_names_vec == lakename)]
nml_vals$morphometry$A <- rev(hyps_file$BATHYMETRY_AREA)
nml_vals$morphometry$H <-  rev(Lake_chr$elevation..m.[which(lake_names_vec == lakename)]-hyps_file$DEPTH)
nml_vals$init_profiles$lake_depth <- max(hyps_file$DEPTH)
nml_vals$init_profiles$the_depths <- c(0, max(hyps_file$DEPTH))

write_nml(nml_vals, file.path( file.path(sim_dir, "/glm3.nml")))

run_glm(sim_folder = sim_dir, verbose = T)
#########################

temp <- get_temp(file = file.path(sim_dir,"output/output.nc"), reference = "surface", z_out = c(seq(0,floor(max(hyps_file$DEPTH)),1 ),max(hyps_file$DEPTH)))
write.csv(temp, file.path(output_dir,"Temperature.csv"), quote = F, row.names = F)
