library(ggplot2)
library(lubridate)
library(glmtools)
library(hydroGOF)
library(dplyr)

setwd(dirname(rstudioapi::getActiveDocumentContext()$path))



Lake_chr <- read.csv("../LakeCharacteristics/LakeCharacteristics.csv")
lake_names_vec <- Lake_chr$Lake.Short.Name
lakename <-  "Mueggelsee" # this step should be choosen in the futre by index, not manually
#####
sim_dir <- paste0( "../LakeSimulation/", lakename)
output_dir <- paste0( "../GLM_Output/", lakename)
plot_dir <- paste0( "../Plots/", lakename)
obs_dir <- paste0( "../LakeObservations/", lakename)

nc_file <-  file.path(sim_dir,"output/output.nc")
##########
target_year <- 2017

obs <- read.csv(file.path(obs_dir, "obs.csv"))
temp <- read.csv(file.path(output_dir, "Temperature.csv"))

mod_obs <- resample_to_field(nc_file = nc_file , field_file =file.path(obs_dir, "obs.csv") )
mod_obs <- mod_obs[- which(is.na(mod_obs$Modeled_temp)),]
rmse(mod_obs$Observed_temp, mod_obs$Modeled_temp)

########
compare_to_field(nc_file = nc_file , field_file =file.path(obs_dir, "obs.csv"), metric = 'water.temperature')
validate_sim(nc_file = nc_file , field_file =file.path(obs_dir, "obs.csv"), metric = 'water.temperature')


p0_heatmap <- plot_var_compare(
  nc_file = nc_file, , field_file =file.path(obs_dir, "obs.csv"),
  var_name = "temp")
p0_heatmap
# plot_validate_profiles(
#   nc_file = nc_file, , field_file =file.path(obs_dir, "obs.csv"),
#   var_name = "temp")

p1_surface <- mod_obs %>%
  group_by(DateTime) %>%
  filter(Depth == min(Depth, na.rm = TRUE)) %>%
  ungroup()%>% ggplot( aes(x = DateTime)) +
  geom_line( aes(y = Modeled_temp, color = "Modeled"),
    linewidth = 1) +
  geom_point(aes(y = Observed_temp, color = "Observed"),
    size = 2)  +
  theme_bw()+
  scale_color_manual(    name = "",
    values = c("Modeled" = "steelblue", "Observed" = "firebrick") ) +
  labs(    title = "Surface temperature",
    x = "Date",
    y = "Temperature (°C)" ) +
  theme_bw()
p1_surface

p2_bottom <- mod_obs %>%
  group_by(DateTime) %>%
  filter(Depth == max(Depth, na.rm = TRUE)) %>%
  ungroup()%>% ggplot( aes(x = DateTime)) +
  geom_line(aes(y = Modeled_temp, color = "Modeled"),
                linewidth = 1) +
  geom_point(aes(y = Observed_temp, color = "Observed"),
             size = 2)  +
  theme_bw()+
  scale_color_manual(    name = "",
                         values = c("Modeled" = "steelblue", "Observed" = "firebrick") ) +
  labs(    title = "Bottom temperature",
           x = "Date",
           y = "Temperature (°C)" ) +
  theme_bw()
p2_bottom


chosen_date <- as.Date("2017-06-02")  # <-- change to any date you want
profile_df <- mod_obs %>% filter(as.Date(DateTime )== chosen_date)
p3_profile <- ggplot(profile_df, aes(y = Depth)) +
  geom_line(
    aes(x = Modeled_temp, color = "Modeled"),
    linewidth = 1
  ) +
  geom_point(
    aes(x = Observed_temp, color = "Observed"),
    size = 2
  ) +
  scale_y_reverse() +
  scale_color_manual(
    name = "Temperature source",
    values = c("Modeled" = "steelblue", "Observed" = "firebrick")
  ) +
  labs(
    title = paste("Temperature profile on", chosen_date),
    x = "Temperature",
    y = "Depth"
  ) +
  theme_bw()
p3_profile


p4_scatter <- ggplot(mod_obs, aes(x = Observed_temp, y = Modeled_temp)) +
  geom_point(color = "darkorange", alpha = 0.7, size = 2) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", color = "black") +
  annotate(
    "text",
    x = -Inf, y = Inf,
    label = "RMSE = 1.47 °C",
    hjust = -0.1, vjust = 1.2,
    size = 5
  ) +
  labs(
    title = "Modeled vs Observed temperature",
    x = "Observed",
    y = "Modeled"
  ) +
  theme_bw()
p4_scatter


ggsave(
  filename = file.path(plot_dir, "modeled_vs_observed_heatmap.png"),
  plot = p0_heatmap,
  width = 8, height = 4, dpi = 300
)


ggsave(
  filename = file.path(plot_dir, "surface_temperature_timeseries.png"),
  plot = p1_surface,
  width = 8, height = 4, dpi = 300
)

ggsave(
  filename = file.path(plot_dir, "bottom_temperature_timeseries.png"),
  plot = p2_bottom,
  width = 8, height = 4, dpi = 300
)

ggsave(
  filename = file.path(plot_dir, "temperature_profile.png"),
  plot = p3_profile,
  width = 5, height = 6, dpi = 300
)

ggsave(
  filename = file.path(plot_dir, "modeled_vs_observed_scatter.png"),
  plot = p4_scatter,
  width = 5, height = 5, dpi = 300
)
