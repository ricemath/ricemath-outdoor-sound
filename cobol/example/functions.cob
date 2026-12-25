>>SOURCE FORMAT FREE
IDENTIFICATION DIVISION.
PROGRAM-ID. functions.
ENVIRONMENT DIVISION.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "rm-constants.cpy".
COPY "rm-detail.cpy".
COPY "rm-complex.cpy".
01 call-status USAGE BINARY-LONG SIGNED.
01 result USAGE COMP-2 VALUE 0.
01 shown PIC -(5)9.9999.
01 label-text PIC X(24).
*> Inputs of the examples.
01 temperature USAGE COMP-2 VALUE 293.15.
01 frequency USAGE COMP-2 VALUE 1000.
01 humidity USAGE COMP-2 VALUE 50.
01 pressure USAGE COMP-2 VALUE 101325.
01 near-distance USAGE COMP-2 VALUE 10.
01 far-distance USAGE COMP-2 VALUE 100.
01 power-level USAGE COMP-2 VALUE 100.
01 distance USAGE COMP-2 VALUE 50.
01 line-start USAGE COMP-2 VALUE -20.
01 line-end USAGE COMP-2 VALUE 20.
01 flow-resistivity USAGE COMP-2 VALUE 20000.
01 cos-angle USAGE COMP-2 VALUE 0.5.
01 directivity USAGE COMP-2 VALUE 1.
01 kurze-input USAGE COMP-2 VALUE 2.
01 reflection-value.
   05 reflection-re USAGE COMP-2.
   05 reflection-im USAGE COMP-2.
01 source-height USAGE COMP-2 VALUE 2.
01 receiver-height USAGE COMP-2 VALUE 1.5.
01 wavenumber USAGE COMP-2 VALUE 18.3.
01 source-point.
   05 source-x USAGE COMP-2 VALUE 0.
   05 source-y USAGE COMP-2 VALUE 1.
01 edge-point.
   05 edge-x USAGE COMP-2 VALUE 20.
   05 edge-y USAGE COMP-2 VALUE 4.
01 receiver-point.
   05 receiver-x USAGE COMP-2 VALUE 50.
   05 receiver-y USAGE COMP-2 VALUE 1.5.
01 path-difference USAGE COMP-2 VALUE 0.5.
01 wavelength USAGE COMP-2 VALUE 0.343.
01 c2 USAGE COMP-2 VALUE 20.
01 c3 USAGE COMP-2 VALUE 3.
01 meteorological-factor USAGE COMP-2 VALUE 1.
01 sound-speed USAGE COMP-2 VALUE 340.
01 gradient USAGE COMP-2 VALUE -0.1.
01 launch-angle USAGE COMP-2 VALUE 0.05.
01 ray-distance USAGE COMP-2 VALUE 100.
01 zero-gradient USAGE COMP-2 VALUE 0.
01 directivity-correction USAGE COMP-2 VALUE 0.
01 loss-list.
   05 loss-item USAGE COMP-2 OCCURS 3.
01 band-levels.
   05 band-level USAGE COMP-2 OCCURS 3.
01 corrections.
   05 correction USAGE COMP-2 OCCURS 3.
01 list-count USAGE BINARY-DOUBLE UNSIGNED VALUE 3.
PROCEDURE DIVISION.
main-para.
    PERFORM air-group.
    PERFORM spreading-group.
    PERFORM ground-group.
    PERFORM barrier-group.
    PERFORM ray-group.
    PERFORM level-group.
    STOP RUN.

check-status.
    IF call-status NOT = rm-outdoorsound-ok
        DISPLAY "failed: " label-text
        MOVE 1 TO RETURN-CODE
        STOP RUN
    END-IF.

show-result.
    PERFORM check-status.
    MOVE result TO shown.
    DISPLAY FUNCTION TRIM(label-text) " " FUNCTION TRIM(shown).

air-group.
    MOVE "saturation ratio" TO label-text.
    CALL "rm_outdoorsound_saturation_pressure_ratio"
        USING BY VALUE temperature BY REFERENCE result rm-error-detail
        RETURNING call-status END-CALL.
    PERFORM show-result.
    MOVE "air loss dB/m" TO label-text.
    CALL "rm_outdoorsound_attenuation_coefficient"
        USING BY VALUE frequency temperature humidity pressure
              BY REFERENCE result rm-error-detail
        RETURNING call-status END-CALL.
    PERFORM show-result.

spreading-group.
    MOVE "point source level" TO label-text.
    CALL "rm_outdoorsound_point_source_level"
        USING BY VALUE power-level directivity distance
              BY REFERENCE result rm-error-detail
        RETURNING call-status END-CALL.
    PERFORM show-result.
    MOVE "divergence" TO label-text.
    CALL "rm_outdoorsound_divergence_between"
        USING BY VALUE near-distance far-distance
              BY REFERENCE result rm-error-detail
        RETURNING call-status END-CALL.
    PERFORM show-result.
    MOVE "line source level" TO label-text.
    CALL "rm_outdoorsound_line_source_level"
        USING BY VALUE power-level distance
              BY REFERENCE result rm-error-detail
        RETURNING call-status END-CALL.
    PERFORM show-result.
    MOVE "finite line level" TO label-text.
    CALL "rm_outdoorsound_finite_line_source_level"
        USING BY VALUE power-level distance line-start line-end
              BY REFERENCE result rm-error-detail
        RETURNING call-status END-CALL.
    PERFORM show-result.

ground-group.
    MOVE "path length difference" TO label-text.
    CALL "rm_outdoorsound_path_length_difference"
        USING BY VALUE source-height receiver-height far-distance
              BY REFERENCE result rm-error-detail
        RETURNING call-status END-CALL.
    PERFORM show-result.
    MOVE "specular cosine" TO label-text.
    CALL "rm_outdoorsound_specular_cos_angle"
        USING BY VALUE source-height receiver-height far-distance
              BY REFERENCE result rm-error-detail
        RETURNING call-status END-CALL.
    PERFORM show-result.
    CALL "rm_outdoorsound_delany_bazley_impedance"
        USING BY VALUE frequency flow-resistivity
              BY REFERENCE rm-outdoorsound-complex rm-error-detail
        RETURNING call-status END-CALL.
    MOVE "impedance" TO label-text.
    PERFORM check-status.
    MOVE rm-complex-re TO shown.
    DISPLAY "impedance real " FUNCTION TRIM(shown).
    MOVE rm-complex-im TO shown.
    DISPLAY "impedance imaginary " FUNCTION TRIM(shown).
    CALL "rm_outdoorsound_plane_wave_reflection_coefficient"
        USING BY REFERENCE rm-outdoorsound-complex
              BY VALUE cos-angle
              BY REFERENCE reflection-value rm-error-detail
        RETURNING call-status END-CALL.
    MOVE "reflection" TO label-text.
    PERFORM check-status.
    MOVE reflection-re TO shown.
    DISPLAY "reflection real " FUNCTION TRIM(shown).
    CALL "rm_outdoorsound_two_ray_excess_attenuation"
        USING BY VALUE source-height receiver-height far-distance wavenumber
              BY REFERENCE reflection-value result rm-error-detail
        RETURNING call-status END-CALL.
    MOVE "two ray dB" TO label-text.
    PERFORM show-result.

barrier-group.
    MOVE "barrier path difference" TO label-text.
    CALL "rm_outdoorsound_barrier_path_difference"
        USING BY REFERENCE source-point edge-point receiver-point
              result rm-error-detail
        RETURNING call-status END-CALL.
    PERFORM show-result.
    MOVE "fresnel number" TO label-text.
    CALL "rm_outdoorsound_fresnel_number"
        USING BY VALUE path-difference wavelength
              BY REFERENCE result rm-error-detail
        RETURNING call-status END-CALL.
    PERFORM show-result.
    MOVE "barrier dB" TO label-text.
    CALL "rm_outdoorsound_barrier_attenuation"
        USING BY VALUE path-difference wavelength c2 c3 meteorological-factor
              BY REFERENCE result rm-error-detail
        RETURNING call-status END-CALL.
    PERFORM show-result.
    MOVE "kurze anderson dB" TO label-text.
    CALL "rm_outdoorsound_kurze_anderson_attenuation"
        USING BY VALUE kurze-input BY REFERENCE result rm-error-detail
        RETURNING call-status END-CALL.
    PERFORM show-result.

ray-group.
    MOVE "ray radius m" TO label-text.
    CALL "rm_outdoorsound_ray_radius_of_curvature"
        USING BY VALUE sound-speed gradient zero-gradient
              BY REFERENCE result rm-error-detail
        RETURNING call-status END-CALL.
    PERFORM show-result.
    MOVE "ray height m" TO label-text.
    CALL "rm_outdoorsound_ray_height"
        USING BY VALUE sound-speed gradient launch-angle ray-distance
              BY REFERENCE result rm-error-detail
        RETURNING call-status END-CALL.
    PERFORM show-result.
    MOVE "shadow zone m" TO label-text.
    CALL "rm_outdoorsound_shadow_zone_distance"
        USING BY VALUE source-height receiver-height sound-speed gradient
              BY REFERENCE result rm-error-detail
        RETURNING call-status END-CALL.
    PERFORM show-result.
    MOVE "weather correction dB" TO label-text.
    CALL "rm_outdoorsound_meteorological_correction"
        USING BY VALUE kurze-input source-height receiver-height far-distance
              BY REFERENCE result rm-error-detail
        RETURNING call-status END-CALL.
    PERFORM show-result.

level-group.
    MOVE 20 TO loss-item(1).
    MOVE 1 TO loss-item(2).
    MOVE 3 TO loss-item(3).
    MOVE "receiver level dB" TO label-text.
    CALL "rm_outdoorsound_receiver_level"
        USING BY VALUE power-level directivity-correction
              BY REFERENCE loss-list
              BY VALUE list-count
              BY REFERENCE result rm-error-detail
        RETURNING call-status END-CALL.
    PERFORM show-result.
    MOVE 60 TO band-level(1).
    MOVE 65 TO band-level(2).
    MOVE 70 TO band-level(3).
    MOVE -26.2 TO correction(1).
    MOVE -16.1 TO correction(2).
    MOVE -8.6 TO correction(3).
    MOVE "a weighted level dB" TO label-text.
    CALL "rm_outdoorsound_a_weighted_level"
        USING BY REFERENCE band-levels
              BY VALUE list-count
              BY REFERENCE corrections
              BY VALUE list-count
              BY REFERENCE result rm-error-detail
        RETURNING call-status END-CALL.
    PERFORM show-result.
    MOVE "ground alternative dB" TO label-text.
    CALL "rm_outdoorsound_ground_attenuation_alternative"
        USING BY VALUE receiver-height far-distance
              BY REFERENCE result rm-error-detail
        RETURNING call-status END-CALL.
    PERFORM show-result.
END PROGRAM functions.
