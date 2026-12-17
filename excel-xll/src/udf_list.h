/* X-macro list, included more than once, so this file has no include guard.
 * UDF_X(shape, c_function, EXCEL_ID, argument_text, help with units). */
UDF_X(B1, saturation_pressure_ratio, SATURATION_PRESSURE_RATIO, "temperature", "Saturation vapour pressure divided by the reference pressure. Temperature in K. Ratio of pressures, dimensionless.")
UDF_X(B3, molar_concentration_water_vapour, MOLAR_CONCENTRATION_WATER_VAPOUR, "relativeHumidity,temperature,pressure", "Molar concentration of water vapour in percent. Relative humidity in percent, temperature in K, pressure in Pa.")
UDF_X(B2, relaxation_frequency_oxygen, RELAXATION_FREQUENCY_OXYGEN, "molarConcentration,pressure", "Relaxation frequency of oxygen in Hz. Molar concentration of water vapour in percent, pressure in Pa.")
UDF_X(B3, relaxation_frequency_nitrogen, RELAXATION_FREQUENCY_NITROGEN, "molarConcentration,temperature,pressure", "Relaxation frequency of nitrogen in Hz. Molar concentration of water vapour in percent, temperature in K, pressure in Pa.")
