>>SOURCE FORMAT FREE
IDENTIFICATION DIVISION.
PROGRAM-ID. errors.
*> Given input the C library rejects, when a function is called,
*> then the caller gets a status and the process does not stop.
ENVIRONMENT DIVISION.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "rm-constants.cpy".
COPY "rm-detail.cpy".
COPY "rm-complex.cpy".
01 call-status USAGE BINARY-LONG SIGNED.
01 kind-status USAGE BINARY-LONG SIGNED.
01 position-num USAGE BINARY-LONG SIGNED.
01 frequency USAGE COMP-2 VALUE 1000.
01 temperature USAGE COMP-2 VALUE 293.15.
01 humidity-bad USAGE COMP-2 VALUE 150.
01 pressure USAGE COMP-2 VALUE 101325.
01 result-d USAGE COMP-2 VALUE -7.
01 saved-d USAGE COMP-2 VALUE -7.
01 speed-f USAGE COMP-1 VALUE 340.
01 grad-f USAGE COMP-1 VALUE 0.
01 angle-f USAGE COMP-1 VALUE 0.
01 result-f USAGE COMP-1 VALUE -7.
01 saved-f USAGE COMP-1 VALUE -7.
01 zero-d USAGE COMP-2 VALUE 0.
01 flow-d USAGE COMP-2 VALUE 1000.
01 power-level USAGE COMP-2 VALUE 100.
01 directivity USAGE COMP-2 VALUE 1.
01 distance USAGE COMP-2 VALUE 50.
01 band USAGE COMP-2 VALUE 0.
01 none-len USAGE BINARY-DOUBLE UNSIGNED VALUE 0.
01 one-len USAGE BINARY-DOUBLE UNSIGNED VALUE 1.
01 field-text PIC X(32).
01 reason-text PIC X(80).
01 version-text PIC X(16).
01 text-ptr USAGE POINTER.
01 text-buf PIC X(64) BASED.
01 i PIC 9(3) VALUE 0.
PROCEDURE DIVISION.
    CALL "rm_outdoorsound_attenuation_coefficient"
        USING BY VALUE frequency
              BY VALUE temperature
              BY VALUE humidity-bad
              BY VALUE pressure
              BY REFERENCE result-d
              BY REFERENCE rm-error-detail
        RETURNING call-status
    END-CALL.
    IF call-status = rm-outdoorsound-ok OR result-d NOT = saved-d
        DISPLAY "failed: humidity above 100 is rejected"
        MOVE 1 TO RETURN-CODE
        STOP RUN
    END-IF.
    CALL "rm_outdoorsound_error_kind"
        USING BY VALUE call-status
        RETURNING kind-status
    END-CALL.
    COMPUTE position-num = call-status / 256.
    PERFORM copy-field.
    IF kind-status NOT = rm-outdoorsound-invalid-input
        OR position-num NOT = 3
        OR FUNCTION TRIM(field-text) NOT = "relative_humidity"
        OR rm-code NOT = call-status
        DISPLAY "failed: status fields"
        MOVE 1 TO RETURN-CODE
        STOP RUN
    END-IF.
    IF rm-reason(1:1) = X"00"
        DISPLAY "failed: reason"
        MOVE 1 TO RETURN-CODE
        STOP RUN
    END-IF.
    CALL "rm_outdoorsound_error_kind_name"
        USING BY VALUE call-status
        RETURNING text-ptr
    END-CALL.
    IF text-ptr = NULL
        DISPLAY "failed: error_kind_name"
        MOVE 1 TO RETURN-CODE
        STOP RUN
    END-IF.
    SET ADDRESS OF text-buf TO text-ptr.
    IF text-buf(1:1) = X"00"
        DISPLAY "failed: kind name empty"
        MOVE 1 TO RETURN-CODE
        STOP RUN
    END-IF.
    CALL "rm_outdoorsound_ray_radius_of_curvature_f32"
        USING BY VALUE speed-f
              BY VALUE grad-f
              BY VALUE angle-f
              BY REFERENCE result-f
              BY REFERENCE rm-error-detail
        RETURNING call-status
    END-CALL.
    IF call-status = rm-outdoorsound-ok OR result-f NOT = saved-f
        DISPLAY "failed: zero gradient"
        MOVE 1 TO RETURN-CODE
        STOP RUN
    END-IF.
    MOVE -7 TO rm-complex-re.
    MOVE -7 TO rm-complex-im.
    CALL "rm_outdoorsound_delany_bazley_impedance"
        USING BY VALUE zero-d
              BY VALUE flow-d
              BY REFERENCE rm-outdoorsound-complex
              BY REFERENCE rm-error-detail
        RETURNING call-status
    END-CALL.
    IF call-status = rm-outdoorsound-ok
        OR rm-complex-re NOT = saved-d
        OR rm-complex-im NOT = saved-d
        DISPLAY "failed: zero frequency"
        MOVE 1 TO RETURN-CODE
        STOP RUN
    END-IF.
    CALL "rm_outdoorsound_a_weighted_level"
        USING BY REFERENCE band
              BY VALUE none-len
              BY REFERENCE band
              BY VALUE none-len
              BY REFERENCE result-d
              BY REFERENCE rm-error-detail
        RETURNING call-status
    END-CALL.
    IF call-status = rm-outdoorsound-ok
        DISPLAY "failed: empty band list"
        MOVE 1 TO RETURN-CODE
        STOP RUN
    END-IF.
    CALL "rm_outdoorsound_a_weighted_level"
        USING BY REFERENCE band
              BY VALUE one-len
              BY REFERENCE band
              BY VALUE none-len
              BY REFERENCE result-d
              BY REFERENCE rm-error-detail
        RETURNING call-status
    END-CALL.
    IF call-status = rm-outdoorsound-ok OR rm-reason(1:1) = X"00"
        DISPLAY "failed: lists of different length"
        MOVE 1 TO RETURN-CODE
        STOP RUN
    END-IF.
    CALL "rm_outdoorsound_point_source_level"
        USING BY VALUE power-level
              BY VALUE directivity
              BY VALUE distance
              BY REFERENCE result-d
              BY REFERENCE rm-error-detail
        RETURNING call-status
    END-CALL.
    PERFORM copy-field.
    IF call-status NOT = rm-outdoorsound-ok
        OR FUNCTION TRIM(field-text) NOT = SPACES
        OR result-d = saved-d
        DISPLAY "failed: success clears status"
        MOVE 1 TO RETURN-CODE
        STOP RUN
    END-IF.
    CALL "rm_outdoorsound_version" RETURNING text-ptr END-CALL.
    SET ADDRESS OF text-buf TO text-ptr.
    MOVE SPACES TO version-text.
    PERFORM VARYING i FROM 1 BY 1 UNTIL i > 16
        IF text-buf(i:1) = X"00"
            EXIT PERFORM
        END-IF
        MOVE text-buf(i:1) TO version-text(i:1)
    END-PERFORM.
    IF FUNCTION TRIM(version-text) NOT = "0.1.2"
        DISPLAY "failed: version"
        MOVE 1 TO RETURN-CODE
        STOP RUN
    END-IF.
    DISPLAY "cobol errors: passed".
    STOP RUN.

copy-field.
    MOVE SPACES TO field-text.
    PERFORM VARYING i FROM 1 BY 1 UNTIL i > 32
        IF rm-field(i:1) = X"00"
            EXIT PERFORM
        END-IF
        MOVE rm-field(i:1) TO field-text(i:1)
    END-PERFORM.

END PROGRAM errors.
