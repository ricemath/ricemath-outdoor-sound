# Generated wrappers: each one checks the shape of its inputs and calls the C library.

saturation_pressure_ratio <- function(temperature) {
  if ((!missing(temperature) && (is.object(temperature) || is.list(temperature)))) {
    r <- .rm_uncertain(0L, "saturation_pressure_ratio", environment(), c("temperature"))
    if (!identical(r, .rm_plain)) return(r)
  }
  temperature <- .rm_scalar(temperature, "temperature")
  .rm_run(0L, "saturation_pressure_ratio", c(temperature))
}

molar_concentration_water_vapour <- function(relative_humidity, temperature, pressure) {
  if ((!missing(relative_humidity) && (is.object(relative_humidity) || is.list(relative_humidity))) || (!missing(temperature) && (is.object(temperature) || is.list(temperature))) || (!missing(pressure) && (is.object(pressure) || is.list(pressure)))) {
    r <- .rm_uncertain(1L, "molar_concentration_water_vapour", environment(), c("relative_humidity", "temperature", "pressure"))
    if (!identical(r, .rm_plain)) return(r)
  }
  relative_humidity <- .rm_scalar(relative_humidity, "relative_humidity")
  temperature <- .rm_scalar(temperature, "temperature")
  pressure <- .rm_scalar(pressure, "pressure")
  .rm_run(1L, "molar_concentration_water_vapour", c(relative_humidity, temperature, pressure))
}

relaxation_frequency_oxygen <- function(molar_concentration, pressure) {
  if ((!missing(molar_concentration) && (is.object(molar_concentration) || is.list(molar_concentration))) || (!missing(pressure) && (is.object(pressure) || is.list(pressure)))) {
    r <- .rm_uncertain(2L, "relaxation_frequency_oxygen", environment(), c("molar_concentration", "pressure"))
    if (!identical(r, .rm_plain)) return(r)
  }
  molar_concentration <- .rm_scalar(molar_concentration, "molar_concentration")
  pressure <- .rm_scalar(pressure, "pressure")
  .rm_run(2L, "relaxation_frequency_oxygen", c(molar_concentration, pressure))
}

relaxation_frequency_nitrogen <- function(molar_concentration, temperature, pressure) {
  if ((!missing(molar_concentration) && (is.object(molar_concentration) || is.list(molar_concentration))) || (!missing(temperature) && (is.object(temperature) || is.list(temperature))) || (!missing(pressure) && (is.object(pressure) || is.list(pressure)))) {
    r <- .rm_uncertain(3L, "relaxation_frequency_nitrogen", environment(), c("molar_concentration", "temperature", "pressure"))
    if (!identical(r, .rm_plain)) return(r)
  }
  molar_concentration <- .rm_scalar(molar_concentration, "molar_concentration")
  temperature <- .rm_scalar(temperature, "temperature")
  pressure <- .rm_scalar(pressure, "pressure")
  .rm_run(3L, "relaxation_frequency_nitrogen", c(molar_concentration, temperature, pressure))
}

attenuation_coefficient <- function(frequency, temperature, relative_humidity, pressure) {
  if ((!missing(frequency) && (is.object(frequency) || is.list(frequency))) || (!missing(temperature) && (is.object(temperature) || is.list(temperature))) || (!missing(relative_humidity) && (is.object(relative_humidity) || is.list(relative_humidity))) || (!missing(pressure) && (is.object(pressure) || is.list(pressure)))) {
    r <- .rm_uncertain(4L, "attenuation_coefficient", environment(), c("frequency", "temperature", "relative_humidity", "pressure"))
    if (!identical(r, .rm_plain)) return(r)
  }
  frequency <- .rm_scalar(frequency, "frequency")
  temperature <- .rm_scalar(temperature, "temperature")
  relative_humidity <- .rm_scalar(relative_humidity, "relative_humidity")
  pressure <- .rm_scalar(pressure, "pressure")
  .rm_run(4L, "attenuation_coefficient", c(frequency, temperature, relative_humidity, pressure))
}

barrier_path_difference <- function(source, edge, receiver) {
  if ((!missing(source) && (is.object(source) || is.list(source))) || (!missing(edge) && (is.object(edge) || is.list(edge))) || (!missing(receiver) && (is.object(receiver) || is.list(receiver)))) {
    r <- .rm_uncertain(5L, "barrier_path_difference", environment(), c("source", "edge", "receiver"))
    if (!identical(r, .rm_plain)) return(r)
  }
  source <- .rm_vector(source, "source", 2L)
  edge <- .rm_vector(edge, "edge", 2L)
  receiver <- .rm_vector(receiver, "receiver", 2L)
  .rm_run(5L, "barrier_path_difference", c(source, edge, receiver))
}

fresnel_number <- function(path_difference, wavelength) {
  if ((!missing(path_difference) && (is.object(path_difference) || is.list(path_difference))) || (!missing(wavelength) && (is.object(wavelength) || is.list(wavelength)))) {
    r <- .rm_uncertain(6L, "fresnel_number", environment(), c("path_difference", "wavelength"))
    if (!identical(r, .rm_plain)) return(r)
  }
  path_difference <- .rm_scalar(path_difference, "path_difference")
  wavelength <- .rm_scalar(wavelength, "wavelength")
  .rm_run(6L, "fresnel_number", c(path_difference, wavelength))
}

barrier_attenuation <- function(path_difference, wavelength, c2, c3, meteorological_factor) {
  if ((!missing(path_difference) && (is.object(path_difference) || is.list(path_difference))) || (!missing(wavelength) && (is.object(wavelength) || is.list(wavelength))) || (!missing(c2) && (is.object(c2) || is.list(c2))) || (!missing(c3) && (is.object(c3) || is.list(c3))) || (!missing(meteorological_factor) && (is.object(meteorological_factor) || is.list(meteorological_factor)))) {
    r <- .rm_uncertain(7L, "barrier_attenuation", environment(), c("path_difference", "wavelength", "c2", "c3", "meteorological_factor"))
    if (!identical(r, .rm_plain)) return(r)
  }
  path_difference <- .rm_scalar(path_difference, "path_difference")
  wavelength <- .rm_scalar(wavelength, "wavelength")
  c2 <- .rm_scalar(c2, "c2")
  c3 <- .rm_scalar(c3, "c3")
  meteorological_factor <- .rm_scalar(meteorological_factor, "meteorological_factor")
  .rm_run(7L, "barrier_attenuation", c(path_difference, wavelength, c2, c3, meteorological_factor))
}

kurze_anderson_attenuation <- function(fresnel_number) {
  if ((!missing(fresnel_number) && (is.object(fresnel_number) || is.list(fresnel_number)))) {
    r <- .rm_uncertain(8L, "kurze_anderson_attenuation", environment(), c("fresnel_number"))
    if (!identical(r, .rm_plain)) return(r)
  }
  fresnel_number <- .rm_scalar(fresnel_number, "fresnel_number")
  .rm_run(8L, "kurze_anderson_attenuation", c(fresnel_number))
}

receiver_level <- function(sound_power_level, directivity_correction, attenuations) {
  if ((!missing(sound_power_level) && (is.object(sound_power_level) || is.list(sound_power_level))) || (!missing(directivity_correction) && (is.object(directivity_correction) || is.list(directivity_correction))) || (!missing(attenuations) && (is.object(attenuations) || is.list(attenuations)))) {
    r <- .rm_uncertain(9L, "receiver_level", environment(), c("sound_power_level", "directivity_correction", "attenuations"))
    if (!identical(r, .rm_plain)) return(r)
  }
  sound_power_level <- .rm_scalar(sound_power_level, "sound_power_level")
  directivity_correction <- .rm_scalar(directivity_correction, "directivity_correction")
  attenuations <- .rm_vector(attenuations, "attenuations", NULL)
  .rm_run(9L, "receiver_level", c(sound_power_level, directivity_correction, attenuations))
}

meteorological_correction <- function(c0, source_height, receiver_height, distance) {
  if ((!missing(c0) && (is.object(c0) || is.list(c0))) || (!missing(source_height) && (is.object(source_height) || is.list(source_height))) || (!missing(receiver_height) && (is.object(receiver_height) || is.list(receiver_height))) || (!missing(distance) && (is.object(distance) || is.list(distance)))) {
    r <- .rm_uncertain(10L, "meteorological_correction", environment(), c("c0", "source_height", "receiver_height", "distance"))
    if (!identical(r, .rm_plain)) return(r)
  }
  c0 <- .rm_scalar(c0, "c0")
  source_height <- .rm_scalar(source_height, "source_height")
  receiver_height <- .rm_scalar(receiver_height, "receiver_height")
  distance <- .rm_scalar(distance, "distance")
  .rm_run(10L, "meteorological_correction", c(c0, source_height, receiver_height, distance))
}

a_weighted_level <- function(band_levels, a_corrections) {
  if ((!missing(band_levels) && (is.object(band_levels) || is.list(band_levels))) || (!missing(a_corrections) && (is.object(a_corrections) || is.list(a_corrections)))) {
    r <- .rm_uncertain(11L, "a_weighted_level", environment(), c("band_levels", "a_corrections"))
    if (!identical(r, .rm_plain)) return(r)
  }
  band_levels <- .rm_vector(band_levels, "band_levels", NULL)
  a_corrections <- .rm_vector(a_corrections, "a_corrections", NULL)
  if (length(band_levels) != length(a_corrections)) stop("band_levels and a_corrections must have the same length", call. = FALSE)
  .rm_run(11L, "a_weighted_level", c(length(band_levels), band_levels, a_corrections))
}

ground_attenuation_alternative <- function(mean_height, distance) {
  if ((!missing(mean_height) && (is.object(mean_height) || is.list(mean_height))) || (!missing(distance) && (is.object(distance) || is.list(distance)))) {
    r <- .rm_uncertain(12L, "ground_attenuation_alternative", environment(), c("mean_height", "distance"))
    if (!identical(r, .rm_plain)) return(r)
  }
  mean_height <- .rm_scalar(mean_height, "mean_height")
  distance <- .rm_scalar(distance, "distance")
  .rm_run(12L, "ground_attenuation_alternative", c(mean_height, distance))
}

path_length_difference <- function(source_height, receiver_height, distance) {
  if ((!missing(source_height) && (is.object(source_height) || is.list(source_height))) || (!missing(receiver_height) && (is.object(receiver_height) || is.list(receiver_height))) || (!missing(distance) && (is.object(distance) || is.list(distance)))) {
    r <- .rm_uncertain(13L, "path_length_difference", environment(), c("source_height", "receiver_height", "distance"))
    if (!identical(r, .rm_plain)) return(r)
  }
  source_height <- .rm_scalar(source_height, "source_height")
  receiver_height <- .rm_scalar(receiver_height, "receiver_height")
  distance <- .rm_scalar(distance, "distance")
  .rm_run(13L, "path_length_difference", c(source_height, receiver_height, distance))
}

specular_cos_angle <- function(source_height, receiver_height, distance) {
  if ((!missing(source_height) && (is.object(source_height) || is.list(source_height))) || (!missing(receiver_height) && (is.object(receiver_height) || is.list(receiver_height))) || (!missing(distance) && (is.object(distance) || is.list(distance)))) {
    r <- .rm_uncertain(14L, "specular_cos_angle", environment(), c("source_height", "receiver_height", "distance"))
    if (!identical(r, .rm_plain)) return(r)
  }
  source_height <- .rm_scalar(source_height, "source_height")
  receiver_height <- .rm_scalar(receiver_height, "receiver_height")
  distance <- .rm_scalar(distance, "distance")
  .rm_run(14L, "specular_cos_angle", c(source_height, receiver_height, distance))
}

two_ray_excess_attenuation <- function(source_height, receiver_height, distance, wavenumber, reflection) {
  if ((!missing(source_height) && (is.object(source_height) || is.list(source_height))) || (!missing(receiver_height) && (is.object(receiver_height) || is.list(receiver_height))) || (!missing(distance) && (is.object(distance) || is.list(distance))) || (!missing(wavenumber) && (is.object(wavenumber) || is.list(wavenumber))) || (!missing(reflection) && (is.object(reflection) || is.list(reflection)))) {
    r <- .rm_uncertain(15L, "two_ray_excess_attenuation", environment(), c("source_height", "receiver_height", "distance", "wavenumber", "reflection"))
    if (!identical(r, .rm_plain)) return(r)
  }
  source_height <- .rm_scalar(source_height, "source_height")
  receiver_height <- .rm_scalar(receiver_height, "receiver_height")
  distance <- .rm_scalar(distance, "distance")
  wavenumber <- .rm_scalar(wavenumber, "wavenumber")
  reflection <- .rm_vector(reflection, "reflection", 2L)
  .rm_run(15L, "two_ray_excess_attenuation", c(source_height, receiver_height, distance, wavenumber, reflection))
}

delany_bazley_impedance <- function(frequency, flow_resistivity) {
  if ((!missing(frequency) && (is.object(frequency) || is.list(frequency))) || (!missing(flow_resistivity) && (is.object(flow_resistivity) || is.list(flow_resistivity)))) {
    r <- .rm_uncertain(16L, "delany_bazley_impedance", environment(), c("frequency", "flow_resistivity"))
    if (!identical(r, .rm_plain)) return(r)
  }
  frequency <- .rm_scalar(frequency, "frequency")
  flow_resistivity <- .rm_scalar(flow_resistivity, "flow_resistivity")
  .rm_run(16L, "delany_bazley_impedance", c(frequency, flow_resistivity), complex = TRUE)
}

plane_wave_reflection_coefficient <- function(impedance, cos_angle) {
  if ((!missing(impedance) && (is.object(impedance) || is.list(impedance))) || (!missing(cos_angle) && (is.object(cos_angle) || is.list(cos_angle)))) {
    r <- .rm_uncertain(17L, "plane_wave_reflection_coefficient", environment(), c("impedance", "cos_angle"))
    if (!identical(r, .rm_plain)) return(r)
  }
  impedance <- .rm_vector(impedance, "impedance", 2L)
  cos_angle <- .rm_scalar(cos_angle, "cos_angle")
  .rm_run(17L, "plane_wave_reflection_coefficient", c(impedance, cos_angle), complex = TRUE)
}

ray_radius_of_curvature <- function(sound_speed, gradient, launch_angle) {
  if ((!missing(sound_speed) && (is.object(sound_speed) || is.list(sound_speed))) || (!missing(gradient) && (is.object(gradient) || is.list(gradient))) || (!missing(launch_angle) && (is.object(launch_angle) || is.list(launch_angle)))) {
    r <- .rm_uncertain(18L, "ray_radius_of_curvature", environment(), c("sound_speed", "gradient", "launch_angle"))
    if (!identical(r, .rm_plain)) return(r)
  }
  sound_speed <- .rm_scalar(sound_speed, "sound_speed")
  gradient <- .rm_scalar(gradient, "gradient")
  launch_angle <- .rm_scalar(launch_angle, "launch_angle")
  .rm_run(18L, "ray_radius_of_curvature", c(sound_speed, gradient, launch_angle))
}

ray_height <- function(sound_speed, gradient, launch_angle, distance) {
  if ((!missing(sound_speed) && (is.object(sound_speed) || is.list(sound_speed))) || (!missing(gradient) && (is.object(gradient) || is.list(gradient))) || (!missing(launch_angle) && (is.object(launch_angle) || is.list(launch_angle))) || (!missing(distance) && (is.object(distance) || is.list(distance)))) {
    r <- .rm_uncertain(19L, "ray_height", environment(), c("sound_speed", "gradient", "launch_angle", "distance"))
    if (!identical(r, .rm_plain)) return(r)
  }
  sound_speed <- .rm_scalar(sound_speed, "sound_speed")
  gradient <- .rm_scalar(gradient, "gradient")
  launch_angle <- .rm_scalar(launch_angle, "launch_angle")
  distance <- .rm_scalar(distance, "distance")
  .rm_run(19L, "ray_height", c(sound_speed, gradient, launch_angle, distance))
}

shadow_zone_distance <- function(source_height, receiver_height, sound_speed, gradient) {
  if ((!missing(source_height) && (is.object(source_height) || is.list(source_height))) || (!missing(receiver_height) && (is.object(receiver_height) || is.list(receiver_height))) || (!missing(sound_speed) && (is.object(sound_speed) || is.list(sound_speed))) || (!missing(gradient) && (is.object(gradient) || is.list(gradient)))) {
    r <- .rm_uncertain(20L, "shadow_zone_distance", environment(), c("source_height", "receiver_height", "sound_speed", "gradient"))
    if (!identical(r, .rm_plain)) return(r)
  }
  source_height <- .rm_scalar(source_height, "source_height")
  receiver_height <- .rm_scalar(receiver_height, "receiver_height")
  sound_speed <- .rm_scalar(sound_speed, "sound_speed")
  gradient <- .rm_scalar(gradient, "gradient")
  .rm_run(20L, "shadow_zone_distance", c(source_height, receiver_height, sound_speed, gradient))
}

point_source_level <- function(sound_power_level, directivity_factor, distance) {
  if ((!missing(sound_power_level) && (is.object(sound_power_level) || is.list(sound_power_level))) || (!missing(directivity_factor) && (is.object(directivity_factor) || is.list(directivity_factor))) || (!missing(distance) && (is.object(distance) || is.list(distance)))) {
    r <- .rm_uncertain(21L, "point_source_level", environment(), c("sound_power_level", "directivity_factor", "distance"))
    if (!identical(r, .rm_plain)) return(r)
  }
  sound_power_level <- .rm_scalar(sound_power_level, "sound_power_level")
  directivity_factor <- .rm_scalar(directivity_factor, "directivity_factor")
  distance <- .rm_scalar(distance, "distance")
  .rm_run(21L, "point_source_level", c(sound_power_level, directivity_factor, distance))
}

divergence_between <- function(reference_distance, distance) {
  if ((!missing(reference_distance) && (is.object(reference_distance) || is.list(reference_distance))) || (!missing(distance) && (is.object(distance) || is.list(distance)))) {
    r <- .rm_uncertain(22L, "divergence_between", environment(), c("reference_distance", "distance"))
    if (!identical(r, .rm_plain)) return(r)
  }
  reference_distance <- .rm_scalar(reference_distance, "reference_distance")
  distance <- .rm_scalar(distance, "distance")
  .rm_run(22L, "divergence_between", c(reference_distance, distance))
}

line_source_level <- function(sound_power_level, distance) {
  if ((!missing(sound_power_level) && (is.object(sound_power_level) || is.list(sound_power_level))) || (!missing(distance) && (is.object(distance) || is.list(distance)))) {
    r <- .rm_uncertain(23L, "line_source_level", environment(), c("sound_power_level", "distance"))
    if (!identical(r, .rm_plain)) return(r)
  }
  sound_power_level <- .rm_scalar(sound_power_level, "sound_power_level")
  distance <- .rm_scalar(distance, "distance")
  .rm_run(23L, "line_source_level", c(sound_power_level, distance))
}

finite_line_source_level <- function(sound_power_level, distance, start, end) {
  if ((!missing(sound_power_level) && (is.object(sound_power_level) || is.list(sound_power_level))) || (!missing(distance) && (is.object(distance) || is.list(distance))) || (!missing(start) && (is.object(start) || is.list(start))) || (!missing(end) && (is.object(end) || is.list(end)))) {
    r <- .rm_uncertain(24L, "finite_line_source_level", environment(), c("sound_power_level", "distance", "start", "end"))
    if (!identical(r, .rm_plain)) return(r)
  }
  sound_power_level <- .rm_scalar(sound_power_level, "sound_power_level")
  distance <- .rm_scalar(distance, "distance")
  start <- .rm_scalar(start, "start")
  end <- .rm_scalar(end, "end")
  .rm_run(24L, "finite_line_source_level", c(sound_power_level, distance, start, end))
}
