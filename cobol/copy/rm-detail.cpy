      *> rm_outdoorsound_error_detail. Packed like the C struct: 208 bytes.
       01 rm-error-detail.
          05 rm-code USAGE BINARY-LONG SIGNED.
          05 rm-set USAGE BINARY-LONG UNSIGNED.
          05 rm-expected USAGE BINARY-DOUBLE UNSIGNED.
          05 rm-found USAGE BINARY-DOUBLE UNSIGNED.
          05 rm-index USAGE BINARY-DOUBLE UNSIGNED.
          05 rm-expected-value USAGE COMP-2.
          05 rm-found-value USAGE COMP-2.
          05 rm-field PIC X(32).
          05 rm-reason PIC X(128).
