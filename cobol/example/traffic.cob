>>SOURCE FORMAT FREE
IDENTIFICATION DIVISION.
PROGRAM-ID. traffic.
ENVIRONMENT DIVISION.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "rm-constants.cpy".
COPY "rm-detail.cpy".
01 call-status USAGE BINARY-LONG SIGNED.
01 power-level USAGE COMP-2 VALUE 100.
01 directivity USAGE COMP-2 VALUE 1.
01 distance USAGE COMP-2 VALUE 50.
01 frequency USAGE COMP-2 VALUE 1000.
01 temperature USAGE COMP-2 VALUE 293.15.
01 humidity USAGE COMP-2 VALUE 50.
01 humidity-bad USAGE COMP-2 VALUE 150.
01 pressure USAGE COMP-2 VALUE 101325.
01 level USAGE COMP-2 VALUE 0.
01 loss USAGE COMP-2 VALUE 0.
01 at-listener USAGE COMP-2 VALUE 0.
01 rounded USAGE COMP-2 VALUE 0.
01 shown-num PIC -ZZZ9.99.
01 field-text PIC X(32).
01 reason-text PIC X(80).
01 i PIC 9(3) VALUE 0.
PROCEDURE DIVISION.
    CALL "rm_outdoorsound_point_source_level"
        USING BY VALUE power-level
              BY VALUE directivity
              BY VALUE distance
              BY REFERENCE level
              BY REFERENCE rm-error-detail
        RETURNING call-status
    END-CALL.
    IF call-status NOT = rm-outdoorsound-ok
        DISPLAY "spreading failed"
        MOVE 1 TO RETURN-CODE
        STOP RUN
    END-IF.
    CALL "rm_outdoorsound_attenuation_coefficient"
        USING BY VALUE frequency
              BY VALUE temperature
              BY VALUE humidity
              BY VALUE pressure
              BY REFERENCE loss
              BY REFERENCE rm-error-detail
        RETURNING call-status
    END-CALL.
    IF call-status NOT = rm-outdoorsound-ok
        DISPLAY "air loss failed"
        MOVE 1 TO RETURN-CODE
        STOP RUN
    END-IF.
    COMPUTE at-listener = level - (loss * 50).
    COMPUTE rounded = level + 0.005.
    MOVE rounded TO shown-num.
    DISPLAY "after spreading: " FUNCTION TRIM(shown-num) " dB".
    COMPUTE rounded = at-listener + 0.005.
    MOVE rounded TO shown-num.
    DISPLAY "at the listener: " FUNCTION TRIM(shown-num) " dB".
    CALL "rm_outdoorsound_attenuation_coefficient"
        USING BY VALUE frequency
              BY VALUE temperature
              BY VALUE humidity-bad
              BY VALUE pressure
              BY REFERENCE loss
              BY REFERENCE rm-error-detail
        RETURNING call-status
    END-CALL.
    MOVE SPACES TO field-text.
    PERFORM VARYING i FROM 1 BY 1 UNTIL i > 32
        IF rm-field(i:1) = X"00"
            EXIT PERFORM
        END-IF
        MOVE rm-field(i:1) TO field-text(i:1)
    END-PERFORM.
    MOVE SPACES TO reason-text.
    PERFORM VARYING i FROM 1 BY 1 UNTIL i > 80
        IF rm-reason(i:1) = X"00"
            EXIT PERFORM
        END-IF
        MOVE rm-reason(i:1) TO reason-text(i:1)
    END-PERFORM.
    DISPLAY "error in " FUNCTION TRIM(field-text) ": " FUNCTION TRIM(reason-text).
    STOP RUN.
END PROGRAM traffic.
