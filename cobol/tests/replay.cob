>>SOURCE FORMAT FREE
IDENTIFICATION DIVISION.
PROGRAM-ID. replay.
*> Given the native results of every fixture row, when each row is called from COBOL,
*> then the status, the rejected input and the result bits agree.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT result-file ASSIGN TO result-path
        ORGANIZATION IS LINE SEQUENTIAL
        FILE STATUS IS file-status.
DATA DIVISION.
FILE SECTION.
FD result-file.
01 result-line PIC X(4096).
WORKING-STORAGE SECTION.
COPY "rm-constants.cpy".
COPY "rm-detail.cpy".
COPY "rm-complex.cpy".
01 result-path PIC X(512).
01 file-status PIC XX.
01 env-name PIC X(32) VALUE Z"RICEMATH_OUTDOOR_SOUND_RESULTS".
01 env-ptr USAGE POINTER.
01 env-text PIC X(512) BASED.
01 call-status USAGE BINARY-LONG SIGNED.
01 scalar-1 USAGE COMP-2.
01 scalar-2 USAGE COMP-2.
01 scalar-3 USAGE COMP-2.
01 scalar-4 USAGE COMP-2.
01 scalar-5 USAGE COMP-2.
01 single-1 USAGE COMP-1.
01 single-2 USAGE COMP-1.
01 single-3 USAGE COMP-1.
01 single-4 USAGE COMP-1.
01 single-5 USAGE COMP-1.
01 result-d USAGE COMP-2.
01 result-f USAGE COMP-1.
01 arg-d USAGE COMP-2 OCCURS 32 TIMES.
01 arg-f USAGE COMP-1 OCCURS 32 TIMES.
01 arg-count PIC 9(4) VALUE 0.
01 point-1.
   05 point-1-x USAGE COMP-2.
   05 point-1-y USAGE COMP-2.
01 point-2.
   05 point-2-x USAGE COMP-2.
   05 point-2-y USAGE COMP-2.
01 point-3.
   05 point-3-x USAGE COMP-2.
   05 point-3-y USAGE COMP-2.
01 point-f1.
   05 point-f1-x USAGE COMP-1.
   05 point-f1-y USAGE COMP-1.
01 point-f2.
   05 point-f2-x USAGE COMP-1.
   05 point-f2-y USAGE COMP-1.
01 point-f3.
   05 point-f3-x USAGE COMP-1.
   05 point-f3-y USAGE COMP-1.
01 slice-len USAGE BINARY-DOUBLE UNSIGNED.
01 band-count USAGE BINARY-DOUBLE UNSIGNED.
01 corr-len USAGE BINARY-DOUBLE UNSIGNED.
01 corr-start PIC 9(4) VALUE 0.
01 got-value USAGE COMP-2 OCCURS 2 TIMES.
01 got-count PIC 9 VALUE 0.
01 want-d USAGE COMP-2 OCCURS 4 TIMES.
01 want-count PIC 9 VALUE 0.
01 loaded-d USAGE COMP-2 OCCURS 32 TIMES.
01 loaded-count PIC 9(4) VALUE 0.
01 source-text PIC X(1024).
01 hex-token PIC X(16).
01 decoded-slot.
   05 decoded-byte PIC X OCCURS 8 TIMES.
01 decoded-view REDEFINES decoded-slot.
   05 decoded-value USAGE COMP-2.
01 bit-slot.
   05 bit-value USAGE COMP-2.
   05 bit-bytes REDEFINES bit-value PIC X(8).
01 want-slot.
   05 want-hold USAGE COMP-2.
   05 want-bytes REDEFINES want-hold PIC X(8).
01 pair-index PIC 9(2).
01 byte-index PIC 9(2).
01 high-nibble PIC 9(2).
01 low-nibble PIC 9(2).
01 byte-value PIC 9(3).
01 one-char PIC X.
01 src-pos PIC 9(4) VALUE 1.
01 col-1 PIC X(8).
01 col-2 PIC X(8).
01 col-3 PIC X(8).
01 col-4 PIC X(32).
01 col-5 PIC X(1024).
01 col-6 PIC X(128).
01 col-7 PIC X(16).
01 col-8 PIC X(40).
01 prec-text PIC X(8).
01 function-number PIC 9(2) VALUE 0.
01 is-f64 PIC 9 VALUE 0.
01 expected-status USAGE BINARY-LONG SIGNED.
01 got-field PIC X(32).
01 expected-field PIC X(32).
01 rows PIC 9(8) VALUE 0.
01 rows-f64 PIC 9(8) VALUE 0.
01 rows-f32 PIC 9(8) VALUE 0.
01 differences PIC 9(8) VALUE 0.
01 saw-end PIC 9 VALUE 0.
01 end-count PIC 9(8) VALUE 0.
01 file-ended PIC 9 VALUE 0.
01 row-bad PIC 9 VALUE 0.
01 seen-f64 PIC 9 OCCURS 25 TIMES VALUE 0.
01 seen-f32 PIC 9 OCCURS 25 TIMES VALUE 0.
01 i PIC 9(4) VALUE 0.
01 path-i PIC 9(4) VALUE 0.
01 row-edit PIC Z(7)9.
PROCEDURE DIVISION.
main-para.
    PERFORM prepare-path.
    OPEN INPUT result-file.
    IF file-status NOT = "00"
        DISPLAY "cannot open results"
        MOVE 1 TO RETURN-CODE
        STOP RUN
    END-IF.
    PERFORM UNTIL file-ended = 1
        READ result-file
            AT END
                MOVE 1 TO file-ended
            NOT AT END
                PERFORM handle-line
        END-READ
    END-PERFORM.
    CLOSE result-file.
    PERFORM finish.
    STOP RUN.

prepare-path.
    CALL "getenv" USING BY REFERENCE env-name RETURNING env-ptr END-CALL.
    IF env-ptr = NULL
        DISPLAY "set RICEMATH_OUTDOOR_SOUND_RESULTS"
        MOVE 1 TO RETURN-CODE
        STOP RUN
    END-IF.
    SET ADDRESS OF env-text TO env-ptr.
    MOVE SPACES TO result-path.
    PERFORM VARYING path-i FROM 1 BY 1 UNTIL path-i > 512
        IF env-text(path-i:1) = X"00"
            EXIT PERFORM
        END-IF
        MOVE env-text(path-i:1) TO result-path(path-i:1)
    END-PERFORM.

handle-line.
    IF result-line(1:4) = "END "
        COMPUTE end-count = FUNCTION NUMVAL(result-line(5:20))
        IF end-count = rows
            MOVE 1 TO saw-end
        END-IF
    ELSE
        PERFORM parse-and-call
    END-IF.

parse-and-call.
    MOVE SPACES TO col-1 col-2 col-3 col-4 col-5 col-6 col-7 col-8.
    UNSTRING result-line DELIMITED BY X"09"
        INTO col-1 col-2 col-3 col-4 col-5 col-6 col-7 col-8
    END-UNSTRING.
    IF FUNCTION TRIM(col-1) NOT = "R"
        DISPLAY "bad results line"
        MOVE 1 TO RETURN-CODE
        STOP RUN
    END-IF.
    MOVE FUNCTION TRIM(col-2) TO prec-text.
    COMPUTE function-number = FUNCTION NUMVAL(col-3).
    COMPUTE expected-status = FUNCTION NUMVAL(col-7).
    MOVE FUNCTION TRIM(col-8) TO expected-field.
    MOVE col-5 TO source-text.
    PERFORM load-numbers.
    MOVE loaded-count TO arg-count.
    PERFORM VARYING i FROM 1 BY 1 UNTIL i > loaded-count
        MOVE loaded-d(i) TO arg-d(i)
    END-PERFORM.
    MOVE col-6 TO source-text.
    PERFORM load-numbers.
    MOVE loaded-count TO want-count.
    PERFORM VARYING i FROM 1 BY 1 UNTIL i > loaded-count
        MOVE loaded-d(i) TO want-d(i)
    END-PERFORM.
    MOVE 0 TO is-f64.
    IF prec-text = "f64"
        MOVE 1 TO is-f64
        ADD 1 TO rows-f64
        MOVE 1 TO seen-f64(function-number + 1)
    ELSE
        IF prec-text NOT = "f32"
            DISPLAY "bad precision"
            MOVE 1 TO RETURN-CODE
            STOP RUN
        END-IF
        ADD 1 TO rows-f32
        MOVE 1 TO seen-f32(function-number + 1)
        PERFORM VARYING i FROM 1 BY 1 UNTIL i > arg-count
            MOVE arg-d(i) TO arg-f(i)
        END-PERFORM
    END-IF.
    MOVE 0 TO got-count.
           EVALUATE function-number
               WHEN 0
                   IF is-f64 = 1
                   MOVE arg-d(1) TO scalar-1
                   CALL "rm_outdoorsound_saturation_pressure_ratio"
                       USING BY VALUE scalar-1
                             BY REFERENCE result-d
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-d TO got-value(1)
                   MOVE 1 TO got-count
                   ELSE
                   MOVE arg-d(1) TO single-1
                   CALL "rm_outdoorsound_saturation_pressure_ratio_f32"
                       USING BY VALUE single-1
                             BY REFERENCE result-f
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-f TO got-value(1)
                   MOVE 1 TO got-count
                   END-IF
               WHEN 1
                   IF is-f64 = 1
                   MOVE arg-d(1) TO scalar-1
                   MOVE arg-d(2) TO scalar-2
                   MOVE arg-d(3) TO scalar-3
                   CALL "rm_outdoorsound_molar_concentration_water_vapour"
                       USING BY VALUE scalar-1
                             BY VALUE scalar-2
                             BY VALUE scalar-3
                             BY REFERENCE result-d
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-d TO got-value(1)
                   MOVE 1 TO got-count
                   ELSE
                   MOVE arg-d(1) TO single-1
                   MOVE arg-d(2) TO single-2
                   MOVE arg-d(3) TO single-3
                   CALL "rm_outdoorsound_molar_concentration_water_vapour_f32"
                       USING BY VALUE single-1
                             BY VALUE single-2
                             BY VALUE single-3
                             BY REFERENCE result-f
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-f TO got-value(1)
                   MOVE 1 TO got-count
                   END-IF
               WHEN 2
                   IF is-f64 = 1
                   MOVE arg-d(1) TO scalar-1
                   MOVE arg-d(2) TO scalar-2
                   CALL "rm_outdoorsound_relaxation_frequency_oxygen"
                       USING BY VALUE scalar-1
                             BY VALUE scalar-2
                             BY REFERENCE result-d
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-d TO got-value(1)
                   MOVE 1 TO got-count
                   ELSE
                   MOVE arg-d(1) TO single-1
                   MOVE arg-d(2) TO single-2
                   CALL "rm_outdoorsound_relaxation_frequency_oxygen_f32"
                       USING BY VALUE single-1
                             BY VALUE single-2
                             BY REFERENCE result-f
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-f TO got-value(1)
                   MOVE 1 TO got-count
                   END-IF
               WHEN 3
                   IF is-f64 = 1
                   MOVE arg-d(1) TO scalar-1
                   MOVE arg-d(2) TO scalar-2
                   MOVE arg-d(3) TO scalar-3
                   CALL "rm_outdoorsound_relaxation_frequency_nitrogen"
                       USING BY VALUE scalar-1
                             BY VALUE scalar-2
                             BY VALUE scalar-3
                             BY REFERENCE result-d
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-d TO got-value(1)
                   MOVE 1 TO got-count
                   ELSE
                   MOVE arg-d(1) TO single-1
                   MOVE arg-d(2) TO single-2
                   MOVE arg-d(3) TO single-3
                   CALL "rm_outdoorsound_relaxation_frequency_nitrogen_f32"
                       USING BY VALUE single-1
                             BY VALUE single-2
                             BY VALUE single-3
                             BY REFERENCE result-f
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-f TO got-value(1)
                   MOVE 1 TO got-count
                   END-IF
               WHEN 4
                   IF is-f64 = 1
                   MOVE arg-d(1) TO scalar-1
                   MOVE arg-d(2) TO scalar-2
                   MOVE arg-d(3) TO scalar-3
                   MOVE arg-d(4) TO scalar-4
                   CALL "rm_outdoorsound_attenuation_coefficient"
                       USING BY VALUE scalar-1
                             BY VALUE scalar-2
                             BY VALUE scalar-3
                             BY VALUE scalar-4
                             BY REFERENCE result-d
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-d TO got-value(1)
                   MOVE 1 TO got-count
                   ELSE
                   MOVE arg-d(1) TO single-1
                   MOVE arg-d(2) TO single-2
                   MOVE arg-d(3) TO single-3
                   MOVE arg-d(4) TO single-4
                   CALL "rm_outdoorsound_attenuation_coefficient_f32"
                       USING BY VALUE single-1
                             BY VALUE single-2
                             BY VALUE single-3
                             BY VALUE single-4
                             BY REFERENCE result-f
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-f TO got-value(1)
                   MOVE 1 TO got-count
                   END-IF
               WHEN 5
                   IF is-f64 = 1
                   MOVE arg-d(1) TO point-1-x
                   MOVE arg-d(2) TO point-1-y
                   MOVE arg-d(3) TO point-2-x
                   MOVE arg-d(4) TO point-2-y
                   MOVE arg-d(5) TO point-3-x
                   MOVE arg-d(6) TO point-3-y
                   CALL "rm_outdoorsound_barrier_path_difference"
                       USING BY REFERENCE point-1
                             BY REFERENCE point-2
                             BY REFERENCE point-3
                             BY REFERENCE result-d
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-d TO got-value(1)
                   MOVE 1 TO got-count
                   ELSE
                   MOVE arg-d(1) TO point-f1-x
                   MOVE arg-d(2) TO point-f1-y
                   MOVE arg-d(3) TO point-f2-x
                   MOVE arg-d(4) TO point-f2-y
                   MOVE arg-d(5) TO point-f3-x
                   MOVE arg-d(6) TO point-f3-y
                   CALL "rm_outdoorsound_barrier_path_difference_f32"
                       USING BY REFERENCE point-f1
                             BY REFERENCE point-f2
                             BY REFERENCE point-f3
                             BY REFERENCE result-f
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-f TO got-value(1)
                   MOVE 1 TO got-count
                   END-IF
               WHEN 6
                   IF is-f64 = 1
                   MOVE arg-d(1) TO scalar-1
                   MOVE arg-d(2) TO scalar-2
                   CALL "rm_outdoorsound_fresnel_number"
                       USING BY VALUE scalar-1
                             BY VALUE scalar-2
                             BY REFERENCE result-d
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-d TO got-value(1)
                   MOVE 1 TO got-count
                   ELSE
                   MOVE arg-d(1) TO single-1
                   MOVE arg-d(2) TO single-2
                   CALL "rm_outdoorsound_fresnel_number_f32"
                       USING BY VALUE single-1
                             BY VALUE single-2
                             BY REFERENCE result-f
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-f TO got-value(1)
                   MOVE 1 TO got-count
                   END-IF
               WHEN 7
                   IF is-f64 = 1
                   MOVE arg-d(1) TO scalar-1
                   MOVE arg-d(2) TO scalar-2
                   MOVE arg-d(3) TO scalar-3
                   MOVE arg-d(4) TO scalar-4
                   MOVE arg-d(5) TO scalar-5
                   CALL "rm_outdoorsound_barrier_attenuation"
                       USING BY VALUE scalar-1
                             BY VALUE scalar-2
                             BY VALUE scalar-3
                             BY VALUE scalar-4
                             BY VALUE scalar-5
                             BY REFERENCE result-d
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-d TO got-value(1)
                   MOVE 1 TO got-count
                   ELSE
                   MOVE arg-d(1) TO single-1
                   MOVE arg-d(2) TO single-2
                   MOVE arg-d(3) TO single-3
                   MOVE arg-d(4) TO single-4
                   MOVE arg-d(5) TO single-5
                   CALL "rm_outdoorsound_barrier_attenuation_f32"
                       USING BY VALUE single-1
                             BY VALUE single-2
                             BY VALUE single-3
                             BY VALUE single-4
                             BY VALUE single-5
                             BY REFERENCE result-f
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-f TO got-value(1)
                   MOVE 1 TO got-count
                   END-IF
               WHEN 8
                   IF is-f64 = 1
                   MOVE arg-d(1) TO scalar-1
                   CALL "rm_outdoorsound_kurze_anderson_attenuation"
                       USING BY VALUE scalar-1
                             BY REFERENCE result-d
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-d TO got-value(1)
                   MOVE 1 TO got-count
                   ELSE
                   MOVE arg-d(1) TO single-1
                   CALL "rm_outdoorsound_kurze_anderson_attenuation_f32"
                       USING BY VALUE single-1
                             BY REFERENCE result-f
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-f TO got-value(1)
                   MOVE 1 TO got-count
                   END-IF
               WHEN 9
                   IF is-f64 = 1
                   MOVE arg-d(1) TO scalar-1
                   MOVE arg-d(2) TO scalar-2
                   COMPUTE slice-len = arg-count - 2
                   CALL "rm_outdoorsound_receiver_level"
                       USING BY VALUE scalar-1
                             BY VALUE scalar-2
                             BY REFERENCE arg-d(3)
                             BY VALUE slice-len
                             BY REFERENCE result-d
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-d TO got-value(1)
                   MOVE 1 TO got-count
                   ELSE
                   MOVE arg-d(1) TO single-1
                   MOVE arg-d(2) TO single-2
                   COMPUTE slice-len = arg-count - 2
                   CALL "rm_outdoorsound_receiver_level_f32"
                       USING BY VALUE single-1
                             BY VALUE single-2
                             BY REFERENCE arg-f(3)
                             BY VALUE slice-len
                             BY REFERENCE result-f
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-f TO got-value(1)
                   MOVE 1 TO got-count
                   END-IF
               WHEN 10
                   IF is-f64 = 1
                   MOVE arg-d(1) TO scalar-1
                   MOVE arg-d(2) TO scalar-2
                   MOVE arg-d(3) TO scalar-3
                   MOVE arg-d(4) TO scalar-4
                   CALL "rm_outdoorsound_meteorological_correction"
                       USING BY VALUE scalar-1
                             BY VALUE scalar-2
                             BY VALUE scalar-3
                             BY VALUE scalar-4
                             BY REFERENCE result-d
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-d TO got-value(1)
                   MOVE 1 TO got-count
                   ELSE
                   MOVE arg-d(1) TO single-1
                   MOVE arg-d(2) TO single-2
                   MOVE arg-d(3) TO single-3
                   MOVE arg-d(4) TO single-4
                   CALL "rm_outdoorsound_meteorological_correction_f32"
                       USING BY VALUE single-1
                             BY VALUE single-2
                             BY VALUE single-3
                             BY VALUE single-4
                             BY REFERENCE result-f
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-f TO got-value(1)
                   MOVE 1 TO got-count
                   END-IF
               WHEN 11
                   IF is-f64 = 1
                   COMPUTE band-count = arg-d(1)
                   COMPUTE corr-start = band-count + 2
                   COMPUTE corr-len = arg-count - band-count - 1
                   CALL "rm_outdoorsound_a_weighted_level"
                       USING BY REFERENCE arg-d(2)
                             BY VALUE band-count
                             BY REFERENCE arg-d(corr-start)
                             BY VALUE corr-len
                             BY REFERENCE result-d
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-d TO got-value(1)
                   MOVE 1 TO got-count
                   ELSE
                   COMPUTE band-count = arg-d(1)
                   COMPUTE corr-start = band-count + 2
                   COMPUTE corr-len = arg-count - band-count - 1
                   CALL "rm_outdoorsound_a_weighted_level_f32"
                       USING BY REFERENCE arg-f(2)
                             BY VALUE band-count
                             BY REFERENCE arg-f(corr-start)
                             BY VALUE corr-len
                             BY REFERENCE result-f
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-f TO got-value(1)
                   MOVE 1 TO got-count
                   END-IF
               WHEN 12
                   IF is-f64 = 1
                   MOVE arg-d(1) TO scalar-1
                   MOVE arg-d(2) TO scalar-2
                   CALL "rm_outdoorsound_ground_attenuation_alternative"
                       USING BY VALUE scalar-1
                             BY VALUE scalar-2
                             BY REFERENCE result-d
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-d TO got-value(1)
                   MOVE 1 TO got-count
                   ELSE
                   MOVE arg-d(1) TO single-1
                   MOVE arg-d(2) TO single-2
                   CALL "rm_outdoorsound_ground_attenuation_alternative_f32"
                       USING BY VALUE single-1
                             BY VALUE single-2
                             BY REFERENCE result-f
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-f TO got-value(1)
                   MOVE 1 TO got-count
                   END-IF
               WHEN 13
                   IF is-f64 = 1
                   MOVE arg-d(1) TO scalar-1
                   MOVE arg-d(2) TO scalar-2
                   MOVE arg-d(3) TO scalar-3
                   CALL "rm_outdoorsound_path_length_difference"
                       USING BY VALUE scalar-1
                             BY VALUE scalar-2
                             BY VALUE scalar-3
                             BY REFERENCE result-d
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-d TO got-value(1)
                   MOVE 1 TO got-count
                   ELSE
                   MOVE arg-d(1) TO single-1
                   MOVE arg-d(2) TO single-2
                   MOVE arg-d(3) TO single-3
                   CALL "rm_outdoorsound_path_length_difference_f32"
                       USING BY VALUE single-1
                             BY VALUE single-2
                             BY VALUE single-3
                             BY REFERENCE result-f
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-f TO got-value(1)
                   MOVE 1 TO got-count
                   END-IF
               WHEN 14
                   IF is-f64 = 1
                   MOVE arg-d(1) TO scalar-1
                   MOVE arg-d(2) TO scalar-2
                   MOVE arg-d(3) TO scalar-3
                   CALL "rm_outdoorsound_specular_cos_angle"
                       USING BY VALUE scalar-1
                             BY VALUE scalar-2
                             BY VALUE scalar-3
                             BY REFERENCE result-d
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-d TO got-value(1)
                   MOVE 1 TO got-count
                   ELSE
                   MOVE arg-d(1) TO single-1
                   MOVE arg-d(2) TO single-2
                   MOVE arg-d(3) TO single-3
                   CALL "rm_outdoorsound_specular_cos_angle_f32"
                       USING BY VALUE single-1
                             BY VALUE single-2
                             BY VALUE single-3
                             BY REFERENCE result-f
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-f TO got-value(1)
                   MOVE 1 TO got-count
                   END-IF
               WHEN 15
                   IF is-f64 = 1
                   MOVE arg-d(1) TO scalar-1
                   MOVE arg-d(2) TO scalar-2
                   MOVE arg-d(3) TO scalar-3
                   MOVE arg-d(4) TO scalar-4
                   MOVE arg-d(5) TO rm-complex-re
                   MOVE arg-d(6) TO rm-complex-im
                   CALL "rm_outdoorsound_two_ray_excess_attenuation"
                       USING BY VALUE scalar-1
                             BY VALUE scalar-2
                             BY VALUE scalar-3
                             BY VALUE scalar-4
                             BY REFERENCE rm-outdoorsound-complex
                             BY REFERENCE result-d
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-d TO got-value(1)
                   MOVE 1 TO got-count
                   ELSE
                   MOVE arg-d(1) TO single-1
                   MOVE arg-d(2) TO single-2
                   MOVE arg-d(3) TO single-3
                   MOVE arg-d(4) TO single-4
                   MOVE arg-d(5) TO rm-complex-re-f32
                   MOVE arg-d(6) TO rm-complex-im-f32
                   CALL "rm_outdoorsound_two_ray_excess_attenuation_f32"
                       USING BY VALUE single-1
                             BY VALUE single-2
                             BY VALUE single-3
                             BY VALUE single-4
                             BY REFERENCE rm-outdoorsound-complex-f32
                             BY REFERENCE result-f
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-f TO got-value(1)
                   MOVE 1 TO got-count
                   END-IF
               WHEN 16
                   IF is-f64 = 1
                   MOVE arg-d(1) TO scalar-1
                   MOVE arg-d(2) TO scalar-2
                   CALL "rm_outdoorsound_delany_bazley_impedance"
                       USING BY VALUE scalar-1
                             BY VALUE scalar-2
                             BY REFERENCE rm-outdoorsound-complex
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE rm-complex-re TO got-value(1)
                   MOVE rm-complex-im TO got-value(2)
                   MOVE 2 TO got-count
                   ELSE
                   MOVE arg-d(1) TO single-1
                   MOVE arg-d(2) TO single-2
                   CALL "rm_outdoorsound_delany_bazley_impedance_f32"
                       USING BY VALUE single-1
                             BY VALUE single-2
                             BY REFERENCE rm-outdoorsound-complex-f32
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE rm-complex-re-f32 TO got-value(1)
                   MOVE rm-complex-im-f32 TO got-value(2)
                   MOVE 2 TO got-count
                   END-IF
               WHEN 17
                   IF is-f64 = 1
                   MOVE arg-d(1) TO rm-complex-re
                   MOVE arg-d(2) TO rm-complex-im
                   MOVE arg-d(3) TO scalar-1
                   CALL "rm_outdoorsound_plane_wave_reflection_coefficient"
                       USING BY REFERENCE rm-outdoorsound-complex
                             BY VALUE scalar-1
                             BY REFERENCE rm-outdoorsound-complex
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE rm-complex-re TO got-value(1)
                   MOVE rm-complex-im TO got-value(2)
                   MOVE 2 TO got-count
                   ELSE
                   MOVE arg-d(1) TO rm-complex-re-f32
                   MOVE arg-d(2) TO rm-complex-im-f32
                   MOVE arg-d(3) TO single-1
                   CALL "rm_outdoorsound_plane_wave_reflection_coefficient_f32"
                       USING BY REFERENCE rm-outdoorsound-complex-f32
                             BY VALUE single-1
                             BY REFERENCE rm-outdoorsound-complex-f32
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE rm-complex-re-f32 TO got-value(1)
                   MOVE rm-complex-im-f32 TO got-value(2)
                   MOVE 2 TO got-count
                   END-IF
               WHEN 18
                   IF is-f64 = 1
                   MOVE arg-d(1) TO scalar-1
                   MOVE arg-d(2) TO scalar-2
                   MOVE arg-d(3) TO scalar-3
                   CALL "rm_outdoorsound_ray_radius_of_curvature"
                       USING BY VALUE scalar-1
                             BY VALUE scalar-2
                             BY VALUE scalar-3
                             BY REFERENCE result-d
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-d TO got-value(1)
                   MOVE 1 TO got-count
                   ELSE
                   MOVE arg-d(1) TO single-1
                   MOVE arg-d(2) TO single-2
                   MOVE arg-d(3) TO single-3
                   CALL "rm_outdoorsound_ray_radius_of_curvature_f32"
                       USING BY VALUE single-1
                             BY VALUE single-2
                             BY VALUE single-3
                             BY REFERENCE result-f
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-f TO got-value(1)
                   MOVE 1 TO got-count
                   END-IF
               WHEN 19
                   IF is-f64 = 1
                   MOVE arg-d(1) TO scalar-1
                   MOVE arg-d(2) TO scalar-2
                   MOVE arg-d(3) TO scalar-3
                   MOVE arg-d(4) TO scalar-4
                   CALL "rm_outdoorsound_ray_height"
                       USING BY VALUE scalar-1
                             BY VALUE scalar-2
                             BY VALUE scalar-3
                             BY VALUE scalar-4
                             BY REFERENCE result-d
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-d TO got-value(1)
                   MOVE 1 TO got-count
                   ELSE
                   MOVE arg-d(1) TO single-1
                   MOVE arg-d(2) TO single-2
                   MOVE arg-d(3) TO single-3
                   MOVE arg-d(4) TO single-4
                   CALL "rm_outdoorsound_ray_height_f32"
                       USING BY VALUE single-1
                             BY VALUE single-2
                             BY VALUE single-3
                             BY VALUE single-4
                             BY REFERENCE result-f
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-f TO got-value(1)
                   MOVE 1 TO got-count
                   END-IF
               WHEN 20
                   IF is-f64 = 1
                   MOVE arg-d(1) TO scalar-1
                   MOVE arg-d(2) TO scalar-2
                   MOVE arg-d(3) TO scalar-3
                   MOVE arg-d(4) TO scalar-4
                   CALL "rm_outdoorsound_shadow_zone_distance"
                       USING BY VALUE scalar-1
                             BY VALUE scalar-2
                             BY VALUE scalar-3
                             BY VALUE scalar-4
                             BY REFERENCE result-d
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-d TO got-value(1)
                   MOVE 1 TO got-count
                   ELSE
                   MOVE arg-d(1) TO single-1
                   MOVE arg-d(2) TO single-2
                   MOVE arg-d(3) TO single-3
                   MOVE arg-d(4) TO single-4
                   CALL "rm_outdoorsound_shadow_zone_distance_f32"
                       USING BY VALUE single-1
                             BY VALUE single-2
                             BY VALUE single-3
                             BY VALUE single-4
                             BY REFERENCE result-f
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-f TO got-value(1)
                   MOVE 1 TO got-count
                   END-IF
               WHEN 21
                   IF is-f64 = 1
                   MOVE arg-d(1) TO scalar-1
                   MOVE arg-d(2) TO scalar-2
                   MOVE arg-d(3) TO scalar-3
                   CALL "rm_outdoorsound_point_source_level"
                       USING BY VALUE scalar-1
                             BY VALUE scalar-2
                             BY VALUE scalar-3
                             BY REFERENCE result-d
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-d TO got-value(1)
                   MOVE 1 TO got-count
                   ELSE
                   MOVE arg-d(1) TO single-1
                   MOVE arg-d(2) TO single-2
                   MOVE arg-d(3) TO single-3
                   CALL "rm_outdoorsound_point_source_level_f32"
                       USING BY VALUE single-1
                             BY VALUE single-2
                             BY VALUE single-3
                             BY REFERENCE result-f
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-f TO got-value(1)
                   MOVE 1 TO got-count
                   END-IF
               WHEN 22
                   IF is-f64 = 1
                   MOVE arg-d(1) TO scalar-1
                   MOVE arg-d(2) TO scalar-2
                   CALL "rm_outdoorsound_divergence_between"
                       USING BY VALUE scalar-1
                             BY VALUE scalar-2
                             BY REFERENCE result-d
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-d TO got-value(1)
                   MOVE 1 TO got-count
                   ELSE
                   MOVE arg-d(1) TO single-1
                   MOVE arg-d(2) TO single-2
                   CALL "rm_outdoorsound_divergence_between_f32"
                       USING BY VALUE single-1
                             BY VALUE single-2
                             BY REFERENCE result-f
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-f TO got-value(1)
                   MOVE 1 TO got-count
                   END-IF
               WHEN 23
                   IF is-f64 = 1
                   MOVE arg-d(1) TO scalar-1
                   MOVE arg-d(2) TO scalar-2
                   CALL "rm_outdoorsound_line_source_level"
                       USING BY VALUE scalar-1
                             BY VALUE scalar-2
                             BY REFERENCE result-d
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-d TO got-value(1)
                   MOVE 1 TO got-count
                   ELSE
                   MOVE arg-d(1) TO single-1
                   MOVE arg-d(2) TO single-2
                   CALL "rm_outdoorsound_line_source_level_f32"
                       USING BY VALUE single-1
                             BY VALUE single-2
                             BY REFERENCE result-f
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-f TO got-value(1)
                   MOVE 1 TO got-count
                   END-IF
               WHEN 24
                   IF is-f64 = 1
                   MOVE arg-d(1) TO scalar-1
                   MOVE arg-d(2) TO scalar-2
                   MOVE arg-d(3) TO scalar-3
                   MOVE arg-d(4) TO scalar-4
                   CALL "rm_outdoorsound_finite_line_source_level"
                       USING BY VALUE scalar-1
                             BY VALUE scalar-2
                             BY VALUE scalar-3
                             BY VALUE scalar-4
                             BY REFERENCE result-d
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-d TO got-value(1)
                   MOVE 1 TO got-count
                   ELSE
                   MOVE arg-d(1) TO single-1
                   MOVE arg-d(2) TO single-2
                   MOVE arg-d(3) TO single-3
                   MOVE arg-d(4) TO single-4
                   CALL "rm_outdoorsound_finite_line_source_level_f32"
                       USING BY VALUE single-1
                             BY VALUE single-2
                             BY VALUE single-3
                             BY VALUE single-4
                             BY REFERENCE result-f
                             BY REFERENCE rm-error-detail
                       RETURNING call-status
                   END-CALL
                   MOVE result-f TO got-value(1)
                   MOVE 1 TO got-count
                   END-IF
               WHEN OTHER
                   DISPLAY "unknown function"
                   MOVE 1 TO RETURN-CODE
                   STOP RUN
           END-EVALUATE
    IF call-status NOT = 0
        MOVE 0 TO got-count
    END-IF.
    MOVE SPACES TO got-field.
    PERFORM VARYING i FROM 1 BY 1 UNTIL i > 32
        IF rm-field(i:1) = X"00"
            EXIT PERFORM
        END-IF
        MOVE rm-field(i:1) TO got-field(i:1)
    END-PERFORM.
    IF FUNCTION TRIM(got-field) = SPACES
        MOVE "-" TO got-field
    END-IF.
    MOVE 0 TO row-bad.
    IF call-status NOT = expected-status
        OR FUNCTION TRIM(got-field) NOT = FUNCTION TRIM(expected-field)
        OR got-count NOT = want-count
        MOVE 1 TO row-bad
    END-IF.
    IF row-bad = 0
        PERFORM VARYING i FROM 1 BY 1 UNTIL i > got-count
            MOVE got-value(i) TO bit-value
            MOVE want-d(i) TO want-hold
            IF bit-bytes NOT = want-bytes
                MOVE 1 TO row-bad
            END-IF
        END-PERFORM
    END-IF.
    ADD 1 TO rows.
    IF row-bad = 1
        ADD 1 TO differences
        IF differences = 1
            DISPLAY "first difference at row " rows
            DISPLAY "function " function-number " precision " prec-text
            DISPLAY "status " call-status " expected " expected-status
            DISPLAY "field [" FUNCTION TRIM(got-field) "] expected ["
                FUNCTION TRIM(expected-field) "]"
            DISPLAY "values " got-count " expected " want-count
        END-IF
    END-IF.

load-numbers.
    MOVE 0 TO loaded-count.
    MOVE 1 TO src-pos.
    PERFORM UNTIL source-text(src-pos:1) = SPACE
        IF source-text(src-pos:1) = "-" AND src-pos = 1
            EXIT PERFORM
        END-IF
        MOVE FUNCTION LOWER-CASE(source-text(src-pos:16)) TO hex-token
        PERFORM decode-hex
        ADD 1 TO loaded-count
        MOVE decoded-value TO loaded-d(loaded-count)
        ADD 17 TO src-pos
    END-PERFORM.

decode-hex.
    PERFORM VARYING pair-index FROM 1 BY 1 UNTIL pair-index > 8
        MOVE hex-token((pair-index * 2) - 1:1) TO one-char
        PERFORM nibble-value
        MOVE high-nibble TO byte-value
        MOVE hex-token(pair-index * 2:1) TO one-char
        PERFORM nibble-value
        COMPUTE byte-value = (byte-value * 16) + high-nibble
        COMPUTE byte-index = 9 - pair-index
        MOVE FUNCTION CHAR(byte-value + 1) TO decoded-byte(byte-index)
    END-PERFORM.

nibble-value.
    IF one-char >= "a"
        COMPUTE high-nibble = FUNCTION ORD(one-char) - FUNCTION ORD("a") + 10
    ELSE
        COMPUTE high-nibble = FUNCTION ORD(one-char) - FUNCTION ORD("0")
    END-IF.

finish.
    IF saw-end NOT = 1
        DISPLAY "the results file is not complete"
        MOVE 1 TO RETURN-CODE
        STOP RUN
    END-IF.
    IF rows-f64 = 0 OR rows-f32 = 0
        DISPLAY "a function has no row"
        MOVE 1 TO RETURN-CODE
        STOP RUN
    END-IF.
    PERFORM VARYING i FROM 1 BY 1 UNTIL i > 25
        IF i = 1 OR i = 3 OR i = 4 OR i = 5 OR i = 11
            CONTINUE
        ELSE IF seen-f64(i) NOT = 1 OR seen-f32(i) NOT = 1
            DISPLAY "a function has no row"
            MOVE 1 TO RETURN-CODE
            STOP RUN
        END-IF
        END-IF
    END-PERFORM.
    IF differences NOT = 0
        DISPLAY differences " rows differ"
        MOVE 1 TO RETURN-CODE
        STOP RUN
    END-IF.
    MOVE rows TO row-edit.
    DISPLAY "cobol replay: " FUNCTION TRIM(row-edit) " fixture rows with equal bits".

END PROGRAM replay.
