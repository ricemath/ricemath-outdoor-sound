/* C99 example: values from five modules and one input error. */
#include <inttypes.h>
#include <stdio.h>
#include <stdlib.h>

#include "ricemath_outdoorsound.h"

int main(void)
{
    double value = 0.0;
    float single = 0.0F;
    rm_outdoorsound_error_detail detail;
    int32_t code = 0;

    if (rm_outdoorsound_molar_concentration_water_vapour(50.0, 293.15, 101325.0,
                                                           &value, NULL) != RM_OUTDOORSOUND_OK) {
        return EXIT_FAILURE;
    }
    (void)printf("water vapour: %.15g percent\n", value);
    if (rm_outdoorsound_point_source_level(100.0, 1.0, 50.0, &value, NULL) != RM_OUTDOORSOUND_OK) {
        return EXIT_FAILURE;
    }
    (void)printf("point source: %.15g dB\n", value);
    if (rm_outdoorsound_path_length_difference(2.0, 1.5, 100.0, &value, NULL) != RM_OUTDOORSOUND_OK) {
        return EXIT_FAILURE;
    }
    (void)printf("ground path: %.15g m\n", value);
    if (rm_outdoorsound_kurze_anderson_attenuation(2.0, &value, NULL) != RM_OUTDOORSOUND_OK) {
        return EXIT_FAILURE;
    }
    (void)printf("barrier: %.15g dB\n", value);
    if (rm_outdoorsound_ray_radius_of_curvature_f32(340.0F, -0.1F, 0.0F, &single, NULL)
        != RM_OUTDOORSOUND_OK) {
        return EXIT_FAILURE;
    }
    (void)printf("ray radius f32: %.6g m\n", (double)single);
    code = rm_outdoorsound_molar_concentration_water_vapour(150.0, 293.15, 101325.0,
                                                           &value, &detail);
    (void)printf("error: code=%" PRId32 " kind=%" PRId32 " name=%s position=%" PRId32
                 " field=%s reason=%s\n", code, rm_outdoorsound_error_kind(code),
                 rm_outdoorsound_error_kind_name(code), code / 256 - 1, detail.field, detail.reason);
    return code != RM_OUTDOORSOUND_OK && detail.code == code ? EXIT_SUCCESS : EXIT_FAILURE;
}
