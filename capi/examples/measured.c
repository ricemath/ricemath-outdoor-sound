/* C99 example: the plain call and the measured call side by side. Read the note of the result. */
#include <stdio.h>
#include <stdlib.h>

#include "ricemath_outdoorsound.h"
#include "ricemath_outdoor_sound_uncertain.h"

int main(void)
{
    double plain = 0.0;
    rm_outdoorsound_uncertain measured;
    rm_outdoorsound_measured temperature = { 293.15, 0.5 };
    rm_outdoorsound_measured humidity = { 50.0, 2.0 };
    rm_outdoorsound_measured pressure = { 101325.0, 0.0 };

    if (rm_outdoorsound_molar_concentration_water_vapour(50.0, 293.15, 101325.0, &plain, NULL)
        != RM_OUTDOORSOUND_OK) {
        return EXIT_FAILURE;
    }
    if (rm_outdoor_sound_molar_concentration_water_vapour_u(humidity, temperature, pressure,
                                                                &measured, NULL) != RM_OUTDOORSOUND_OK) {
        return EXIT_FAILURE;
    }
    (void)printf("plain: %.6g mol/mol\n", plain);
    (void)printf("measured: %.6g mol/mol, std_dev %.3g\n", measured.value, measured.std_dev);
    (void)printf("note: %u (%s)\n", (unsigned)measured.note, rm_outdoor_sound_note_text(measured.note));
    return measured.note == 0U ? EXIT_SUCCESS : EXIT_FAILURE;
}
