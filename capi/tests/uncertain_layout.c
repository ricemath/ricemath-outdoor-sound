/* Layout test: both headers in either order, plus a second declaration of the same guarded
 * types. Compiled as C99 and as C++11. */
#ifdef ORDER_SECOND_FIRST
#include "ricemath_outdoor_sound_uncertain.h"
#include "ricemath_outdoorsound.h"
#else
#include "ricemath_outdoorsound.h"
#include "ricemath_outdoor_sound_uncertain.h"
#endif
#include <stddef.h>
#ifndef RM_OUTDOORSOUND_MEASURED_TYPES
#define RM_OUTDOORSOUND_MEASURED_TYPES
typedef struct { double value; double std_dev; } rm_outdoorsound_measured;
typedef struct { float value; float std_dev; } rm_outdoorsound_measured_f32;
typedef struct { double value; double std_dev; uint32_t note; uint32_t reserved; } rm_outdoorsound_uncertain;
typedef struct { float value; float std_dev; uint32_t note; uint32_t reserved; } rm_outdoorsound_uncertain_f32;
#endif
#define CHECK(name, cond) typedef char name[(cond) ? 1 : -1]
CHECK(m64_size, sizeof(rm_outdoorsound_measured) == 16);
CHECK(m64_sd, offsetof(rm_outdoorsound_measured, std_dev) == 8);
CHECK(m32_size, sizeof(rm_outdoorsound_measured_f32) == 8);
CHECK(m32_sd, offsetof(rm_outdoorsound_measured_f32, std_dev) == 4);
CHECK(u64_size, sizeof(rm_outdoorsound_uncertain) == 24);
CHECK(u64_sd, offsetof(rm_outdoorsound_uncertain, std_dev) == 8);
CHECK(u64_note, offsetof(rm_outdoorsound_uncertain, note) == 16);
CHECK(u64_res, offsetof(rm_outdoorsound_uncertain, reserved) == 20);
CHECK(u32_size, sizeof(rm_outdoorsound_uncertain_f32) == 16);
CHECK(u32_sd, offsetof(rm_outdoorsound_uncertain_f32, std_dev) == 4);
CHECK(u32_note, offsetof(rm_outdoorsound_uncertain_f32, note) == 8);
CHECK(u32_res, offsetof(rm_outdoorsound_uncertain_f32, reserved) == 12);
int main(void) { return 0; }
