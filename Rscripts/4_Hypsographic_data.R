
# here you should make a code that at the end saves the hypsographic curve into the lake folders

setwd(dirname(rstudioapi::getActiveDocumentContext()$path))


Lake_chr <- read.csv("../LakeCharacteristics/LakeCharacteristics.csv")
lake_names_vec <- Lake_chr$Lake.Short.Name
lakename <-  "Mueggelsee" # this step should be choosen in the futre by index, not manually


hyps_dir <-   paste0( "../LakeHypsography/", lakename)
