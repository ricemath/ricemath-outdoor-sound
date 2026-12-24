>>SOURCE FORMAT FREE
IDENTIFICATION DIVISION.
PROGRAM-ID. notes.
*> Measured calls: pass values and standard deviations, then read the note of the result.
ENVIRONMENT DIVISION.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "rm-constants.cpy".
COPY "rm-detail.cpy".
COPY "rm-uncertain.cpy".
01 call-status USAGE BINARY-LONG SIGNED.
01 values-3.
   05 v3 USAGE COMP-2 OCCURS 3 TIMES.
01 devs-3.
   05 d3 USAGE COMP-2 OCCURS 3 TIMES.
01 values-4.
   05 v4 USAGE COMP-2 OCCURS 4 TIMES.
01 devs-4.
   05 d4 USAGE COMP-2 OCCURS 4 TIMES.
01 grad-4.
   05 g4 USAGE COMP-2 OCCURS 4 TIMES.
01 null-ptr USAGE POINTER VALUE NULL.
01 note-ptr USAGE POINTER.
01 nan-value USAGE COMP-2.
01 note-kind USAGE BINARY-LONG UNSIGNED.
01 note-input USAGE BINARY-LONG UNSIGNED.
01 shown-num PIC -ZZZZ9.9999.
01 text-field PIC X(128).
01 i PIC 9(3).
LINKAGE SECTION.
01 note-line PIC X(128).
PROCEDURE DIVISION.
    *> 1. Independent inputs: level of a point source at 50 m.
    MOVE 100 TO v3(1). MOVE 1 TO v3(2). MOVE 50 TO v3(3).
    MOVE 1 TO d3(1). MOVE 0 TO d3(2). MOVE 0.5 TO d3(3).
    CALL rm-point-source-level-u
        USING BY REFERENCE values-3 devs-3 BY VALUE null-ptr
              BY REFERENCE rm-uncertain BY VALUE null-ptr
              BY REFERENCE rm-error-detail
        RETURNING call-status
    END-CALL.
    MOVE rm-u-value TO shown-num.
    DISPLAY "status " call-status " value " FUNCTION TRIM(shown-num).
    MOVE rm-u-std-dev TO shown-num.
    DISPLAY "std_dev " FUNCTION TRIM(shown-num).
    PERFORM SHOW-NOTE.
    *> 2. All inputs exact: the standard deviation is zero.
    MOVE 0 TO d3(1) d3(3).
    CALL rm-point-source-level-u
        USING BY REFERENCE values-3 devs-3 BY VALUE null-ptr
              BY REFERENCE rm-uncertain BY VALUE null-ptr
              BY REFERENCE rm-error-detail
        RETURNING call-status
    END-CALL.
    MOVE rm-u-std-dev TO shown-num.
    DISPLAY "exact status " call-status " std_dev " FUNCTION TRIM(shown-num).
    *> 3. A negative standard deviation names std_dev.
    MOVE -1 TO d3(1).
    CALL rm-point-source-level-u
        USING BY REFERENCE values-3 devs-3 BY VALUE null-ptr
              BY REFERENCE rm-uncertain BY VALUE null-ptr
              BY REFERENCE rm-error-detail
        RETURNING call-status
    END-CALL.
    DISPLAY "bad std_dev status " call-status.
    PERFORM SHOW-ERROR.
    *> 4. A core error: humidity above 100 percent.
    MOVE 1000 TO v4(1). MOVE 293.15 TO v4(2). MOVE 150 TO v4(3).
    MOVE 101325 TO v4(4).
    MOVE 0 TO d4(1) d4(2) d4(3) d4(4).
    CALL rm-attenuation-coefficient-u
        USING BY REFERENCE values-4 devs-4 BY VALUE null-ptr
              BY REFERENCE rm-uncertain BY REFERENCE grad-4
              BY REFERENCE rm-error-detail
        RETURNING call-status
    END-CALL.
    DISPLAY "core status " call-status.
    PERFORM SHOW-ERROR.
    *> 5. A valid point whose two-sigma interval leaves the range: near_limit.
    MOVE 99 TO v4(3). MOVE 1 TO d4(3).
    CALL rm-attenuation-coefficient-u
        USING BY REFERENCE values-4 devs-4 BY VALUE null-ptr
              BY REFERENCE rm-uncertain BY REFERENCE grad-4
              BY REFERENCE rm-error-detail
        RETURNING call-status
    END-CALL.
    DISPLAY "near status " call-status.
    MOVE rm-u-value TO shown-num.
    DISPLAY "value " FUNCTION TRIM(shown-num).
    PERFORM SHOW-NOTE.
    STOP RUN.

SHOW-NOTE.
    DIVIDE rm-u-note BY 256 GIVING note-input REMAINDER note-kind.
    DISPLAY "note kind " note-kind " input " note-input.
    CALL "rm_outdoor_sound_note_text" USING BY VALUE rm-u-note
        RETURNING note-ptr
    END-CALL.
    SET ADDRESS OF note-line TO note-ptr.
    MOVE SPACES TO text-field.
    PERFORM VARYING i FROM 1 BY 1 UNTIL i > 128
        IF note-line(i:1) = X"00"
            EXIT PERFORM
        END-IF
        MOVE note-line(i:1) TO text-field(i:1)
    END-PERFORM.
    DISPLAY "note: " FUNCTION TRIM(text-field).

SHOW-ERROR.
    MOVE SPACES TO text-field.
    PERFORM VARYING i FROM 1 BY 1 UNTIL i > 128
        IF rm-reason(i:1) = X"00"
            EXIT PERFORM
        END-IF
        MOVE rm-reason(i:1) TO text-field(i:1)
    END-PERFORM.
    DISPLAY "field " FUNCTION TRIM(rm-field) " reason " FUNCTION TRIM(text-field).
END PROGRAM notes.
