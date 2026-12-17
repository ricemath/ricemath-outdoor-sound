# Generated wrappers: each one checks the shape of its inputs and calls the C library.

saturation_pressure_ratio <- function(temperature) {
  temperature <- .rm_scalar(temperature, "temperature")
  .rm_run(0L, "saturation_pressure_ratio", c(temperature))
}

molar_concentration_water_vapour <- function(relative_humidity, temperature, pressure) {
  relative_humidity <- .rm_scalar(relative_humidity, "relative_humidity")
  temperature <- .rm_scalar(temperature, "temperature")
  pressure <- .rm_scalar(pressure, "pressure")
  .rm_run(1L, "molar_concentration_water_vapour", c(relative_humidity, temperature, pressure))
}

relaxation_frequency_oxygen <- function(molar_concentration, pressure) {
  molar_concentration <- .rm_scalar(molar_concentration, "molar_concentration")
  pressure <- .rm_scalar(pressure, "pressure")
  .rm_run(2L, "relaxation_frequency_oxygen", c(molar_concentration, pressure))
}

relaxation_frequency_nitrogen <- function(molar_concentration, temperature, pressure) {
  molar_concentration <- .rm_scalar(molar_concentration, "molar_concentration")
  temperature <- .rm_scalar(temperature, "temperature")
  pressure <- .rm_scalar(pressure, "pressure")
  .rm_run(3L, "relaxation_frequency_nitrogen", c(molar_concentration, temperature, pressure))
}

attenuation_coefficient <- function(frequency, temperature, relative_humidity, pressure) {
  frequency <- .rm_scalar(frequency, "frequency")
  temperature <- .rm_scalar(temperature, "temperature")
  relative_humidity <- .rm_scalar(relative_humidity, "relative_humidity")
  pressure <- .rm_scalar(pressure, "pressure")
  .rm_run(4L, "attenuation_coefficient", c(frequency, temperature, relative_humidity, pressure))
}

barrier_path_difference <- function(source, edge, receiver) {
  source <- .rm_vector(source, "source", 2L)
  edge <- .rm_vector(edge, "edge", 2L)
  receiver <- .rm_vector(receiver, "receiver", 2L)
  .rm_run(5L, "barrier_path_difference", c(source, edge, receiver))
}

fresnel_number <- function(path_difference, wavelength) {
  path_difference <- .rm_scalar(path_difference, "path_difference")
  wavelength <- .rm_scalar(wavelength, "wavelength")
  .rm_run(6L, "fresnel_number", c(path_difference, wavelength))
}

barrier_attenuation <- function(path_difference, wavelength, c2, c3, meteorological_factor) {
  path_difference <- .rm_scalar(path_difference, "path_difference")
  wavelength <- .rm_scalar(wavelength, "wavelength")
  c2 <- .rm_scalar(c2, "c2")
  c3 <- .rm_scalar(c3, "c3")
  meteorological_factor <- .rm_scalar(meteorological_factor, "meteorological_factor")
  .rm_run(7L, "barrier_attenuation", c(path_difference, wavelength, c2, c3, meteorological_factor))
}

kurze_anderson_attenuation <- function(fresnel_number) {
  fresnel_number <- .rm_scalar(fresnel_number, "fresnel_number")
  .rm_run(8L, "kurze_anderson_attenuation", c(fresnel_number))
}

receiver_level <- function(sound_power_level, directivity_correction, attenuations) {
  sound_power_level <- .rm_scalar(sound_power_level, "sound_power_level")
  directivity_correction <- .rm_scalar(directivity_correction, "directivity_correction")
  attenuations <- .rm_vector(attenuations, "attenuations", NULL)
  .rm_run(9L, "receiver_level", c(sound_power_level, directivity_correction, attenuations))
}

meteorological_correction <- function(c0, source_height, receiver_height, distance) {
  c0 <- .rm_scalar(c0, "c0")
  source_height <- .rm_scalar(source_height, "source_height")
  receiver_height <- .rm_scalar(receiver_height, "receiver_height")
  distance <- .rm_scalar(distance, "distance")
  .rm_run(10L, "meteorological_correction", c(c0, source_height, receiver_height, distance))
}

a_weighted_level <- function(band_levels, a_corrections) {
  band_levels <- .rm_vector(band_levels, "band_levels", NULL)
  a_corrections <- .rm_vector(a_corrections, "a_corrections", NULL)
  if (length(band_levels) != length(a_corrections)) stop("band_levels and a_corrections must have the same length", call. = FALSE)
  .rm_run(11L, "a_weighted_level", c(length(band_levels), band_levels, a_corrections))
}

ground_attenuation_alternative <- function(mean_height, distance) {
  mean_height <- .rm_scalar(mean_height, "mean_height")
  distance <- .rm_scalar(distance, "distance")
  .rm_run(12L, "ground_attenuation_alternative", c(mean_height, distance))
}

path_length_difference <- function(source_height, receiver_height, distance) {
  source_height <- .rm_scalar(source_height, "source_height")
  receiver_height <- .rm_scalar(receiver_height, "receiver_height")
  distance <- .rm_scalar(distance, "distance")
  .rm_run(13L, "path_length_difference", c(source_height, receiver_height, distance))
}

specular_cos_angle <- function(source_height, receiver_height, distance) {
  source_height <- .rm_scalar(source_height, "source_height")
  receiver_height <- .rm_scalar(receiver_height, "receiver_height")
  distance <- .rm_scalar(distance, "distance")
  .rm_run(14L, "specular_cos_angle", c(source_height, receiver_height, distance))
}

two_ray_excess_attenuation <- function(source_height, receiver_height, distance, wavenumber, reflection) {
  source_height <- .rm_scalar(source_height, "source_height")
  receiver_height <- .rm_scalar(receiver_height, "receiver_height")
  distance <- .rm_scalar(distance, "distance")
  wavenumber <- .rm_scalar(wavenumber, "wavenumber")
  reflection <- .rm_vector(reflection, "reflection", 2L)
  .rm_run(15L, "two_ray_excess_attenuation", c(source_height, receiver_height, distance, wavenumber, reflection))
}

delany_bazley_impedance <- function(frequency, flow_resistivity) {
  frequency <- .rm_scalar(frequency, "frequency")
  flow_resistivity <- .rm_scalar(flow_resistivity, "flow_resistivity")
  .rm_run(16L, "delany_bazley_impedance", c(frequency, flow_resistivity), complex = TRUE)
}

plane_wave_reflection_coefficient <- function(impedance, cos_angle) {
  impedance <- .rm_vector(impedance, "impedance", 2L)
  cos_angle <- .rm_scalar(cos_angle, "cos_angle")
  .rm_run(17L, "plane_wave_reflection_coefficient", c(impedance, cos_angle), complex = TRUE)
}

ray_radius_of_curvature <- function(sound_speed, gradient, launch_angle) {
  sound_speed <- .rm_scalar(sound_speed, "sound_speed")
  gradient <- .rm_scalar(gradient, "gradient")
  launch_angle <- .rm_scalar(launch_angle, "launch_angle")
  .rm_run(18L, "ray_radius_of_curvature", c(sound_speed, gradient, launch_angle))
}

ray_height <- function(sound_speed, gradient, launch_angle, distance) {
  sound_speed <- .rm_scalar(sound_speed, "sound_speed")
  gradient <- .rm_scalar(gradient, "gradient")
  launch_angle <- .rm_scalar(launch_angle, "launch_angle")
  distance <- .rm_scalar(distance, "distance")
  .rm_run(19L, "ray_height", c(sound_speed, gradient, launch_angle, distance))
}

shadow_zone_distance <- function(source_height, receiver_height, sound_speed, gradient) {
  source_height <- .rm_scalar(source_height, "source_height")
  receiver_height <- .rm_scalar(receiver_height, "receiver_height")
  sound_speed <- .rm_scalar(sound_speed, "sound_speed")
  gradient <- .rm_scalar(gradient, "gradient")
  .rm_run(20L, "shadow_zone_distance", c(source_height, receiver_height, sound_speed, gradient))
}

point_source_level <- function(sound_power_level, directivity_factor, distance) {
  sound_power_level <- .rm_scalar(sound_power_level, "sound_power_level")
  directivity_factor <- .rm_scalar(directivity_factor, "directivity_factor")
  distance <- .rm_scalar(distance, "distance")
  .rm_run(21L, "point_source_level", c(sound_power_level, directivity_factor, distance))
}

divergence_between <- function(reference_distance, distance) {
  reference_distance <- .rm_scalar(reference_distance, "reference_distance")
  distance <- .rm_scalar(distance, "distance")
  .rm_run(22L, "divergence_between", c(reference_distance, distance))
}

line_source_level <- function(sound_power_level, distance) {
  sound_power_level <- .rm_scalar(sound_power_level, "sound_power_level")
  distance <- .rm_scalar(distance, "distance")
  .rm_run(23L, "line_source_level", c(sound_power_level, distance))
}

finite_line_source_level <- function(sound_power_level, distance, start, end) {
  sound_power_level <- .rm_scalar(sound_power_level, "sound_power_level")
  distance <- .rm_scalar(distance, "distance")
  start <- .rm_scalar(start, "start")
  end <- .rm_scalar(end, "end")
  .rm_run(24L, "finite_line_source_level", c(sound_power_level, distance, start, end))
}
