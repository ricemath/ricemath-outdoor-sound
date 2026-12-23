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
static int bad_layout(void) {
  int bad = 0;
  bad += sizeof(rm_outdoorsound_measured) != 16;
  bad += offsetof(rm_outdoorsound_measured, std_dev) != 8;
  bad += sizeof(rm_outdoorsound_measured_f32) != 8;
  bad += offsetof(rm_outdoorsound_measured_f32, std_dev) != 4;
  bad += sizeof(rm_outdoorsound_uncertain) != 24;
  bad += offsetof(rm_outdoorsound_uncertain, std_dev) != 8;
  bad += offsetof(rm_outdoorsound_uncertain, note) != 16;
  bad += offsetof(rm_outdoorsound_uncertain, reserved) != 20;
  bad += sizeof(rm_outdoorsound_uncertain_f32) != 16;
  bad += offsetof(rm_outdoorsound_uncertain_f32, std_dev) != 4;
  bad += offsetof(rm_outdoorsound_uncertain_f32, note) != 8;
  bad += offsetof(rm_outdoorsound_uncertain_f32, reserved) != 12;
  return bad;
}
int main(void) { return bad_layout() == 0 ? 0 : 1; }
