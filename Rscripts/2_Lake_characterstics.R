
# here you should make a code that at fills int he LakeCharacteristics.csv with lake coordiantes and light exctination


setwd(dirname(rstudioapi::getActiveDocumentContext()$path))

Lake_chr <- read.csv("../LakeCharacteristics/LakeCharacteristics.csv")
lake_names_vec <- Lake_chr$Lake.Short.Name
lakename <-  "Mueggelsee" # this step should be choosen in the futre by index, not manually


