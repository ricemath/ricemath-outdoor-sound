Feature: Python uncertain numbers
  The Python package accepts caller-owned uncertain numbers under the current function names.
  Each scenario is proved by the test named in the comment, in python/tests/test_uncertain.py.

  # test_plain_calls_unchanged, test_plain_path_does_not_inspect_attributes
  Scenario: Preserve plain Python calls
    Given plain inputs to every in-scope Python function
    When the function runs
    Then its signature, errors and result bits are unchanged and no uncertainty attribute is read

  # test_mixed_inputs_match_reference, test_points_and_complex_arguments, test_complex_results_and_inputs
  Scenario: Accept mixed Python uncertain inputs
    Given objects with nominal and std_dev mixed with plain numbers
    When each in-scope function runs
    Then the nominal bits match the plain call and the std_dev matches tests/data/uncertain_reference.tsv

  # test_correlations_across_calls
  Scenario: Preserve Python correlations across calls
    Given inputs with a covariance capability and one input reused across two calls
    When the two results are subtracted
    Then the standard deviation follows the combined derivative and x - x cancels

  # test_errors_are_translated
  Scenario: Translate Python propagation errors
    Given an invalid std_dev, a range failure or a failed propagation
    When Python calls the function
    Then the binding raises its error class with the input name

  # test_near_limit_warning_and_unavailable
  Scenario: Expose Python limits and unavailable outputs
    Given an input near its limit or an output with no slope
    When Python calls the function
    Then NearLimitWarning names the input, or NoValueError is raised when no output remains

  # test_arrays_reject_uncertain_elements, test_stub_overloads_plain_first, test_stub_generator_is_idempotent
  Scenario: Preserve Python array and typing contracts
    Given batch arrays and the generated stubs
    When uncertain elements are supplied and the stubs are read
    Then arrays raise a TypeError and each stub has the plain overload first

  # test_uncertain.py as a whole under tools/gate.sh
  Scenario: Python integration satisfies repository checks
    Given the completed Python change
    When tools/gate.sh runs
    Then the last line is GATE GREEN
