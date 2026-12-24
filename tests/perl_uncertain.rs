//! The Perl binding takes records in the existing names, keeps the plain path first and documents both forms.

const PM: &str = include_str!("../perl/lib/Math/RiceMath/OutdoorSound.pm");
const FFI: &str = include_str!("../perl/lib/Math/RiceMath/OutdoorSound/FFI.pm");
const ERROR: &str = include_str!("../perl/lib/Math/RiceMath/OutdoorSound/Error.pm");
const DOC: &str = include_str!("../docs/perl.md");
const SCOPE: &str = include_str!("../docs/uncertainty-scope.md");
const PERL_TEST: &str = include_str!("../perl/t/04-uncertain.t");

fn in_scope_functions() -> Vec<String> {
    SCOPE
        .lines()
        .filter(|l| l.contains("_propagate` | in scope"))
        .filter_map(|l| l.split('`').nth(1))
        .map(|n| n.trim_end_matches("_propagate").to_string())
        .collect()
}

#[test]
fn every_in_scope_function_has_a_perl_binding_row_and_a_c_propagate_name() {
    let rows = in_scope_functions();
    assert!(rows.len() >= 23, "found {} rows", rows.len());
    for name in rows {
        assert!(
            PM.contains(&format!("'rm_outdoorsound_{name}'")),
            "missing Perl row for {name}"
        );
    }
    // The C name is built from the plain name, so the same table serves both calls.
    assert!(PM.contains("$c_name . '_propagate' . ( $single ? '_f32' : q{} )"));
}

#[test]
fn plain_path_checks_for_a_reference_before_any_record_work() {
    let fast = PM.rfind("push @values, $value;").expect("plain push");
    let call = PM
        .find("return propagate_call( $context, \\@_ ) if has_record")
        .expect("record call");
    assert!(
        call < fast,
        "the record test comes first, in the argument loop"
    );
    assert!(PM.contains("if ref $value"));
    assert!(PM.contains("blessed $item"));
    assert!(PM.contains("would lose correlations") || PM.contains("lose correlations"));
}

#[test]
fn errors_warnings_and_unavailable_outputs_are_wired() {
    assert!(ERROR.contains("BadStdDev BadCorrelation Unavailable"));
    assert!(PM.contains("field     => 'std_dev'"));
    assert!(PM.contains("carp \"near_limit: $label\""));
    assert!(PM.contains("unavailable => Math::RiceMath::OutdoorSound::FFI::note_text"));
    assert!(PM.contains("Error::Unavailable->throw"));
    assert!(FFI.contains("sub bind_propagate"));
    assert!(PM.contains("%no_uncertain") && PM.contains("receiver_level a_weighted_level"));
}

#[test]
fn the_perl_test_reads_the_reference_and_covers_each_scenario() {
    for needle in [
        "uncertain_reference.tsv",
        "Perl matches the uncertainty reference",
        "Perl rejects invalid inputs",
        "Perl warns near input limits",
        "Perl preserves corner results",
        "Plain Perl calls stay unchanged",
    ] {
        assert!(PERL_TEST.contains(needle), "missing: {needle}");
    }
}

#[test]
fn the_page_shows_the_plain_call_first_and_the_uncertain_section_later() {
    let quick = DOC.find("## Quick start").expect("quick start");
    let section = DOC
        .find("## Numbers with an uncertainty")
        .expect("uncertainty section");
    assert!(quick < section);
    let before = &DOC[..section];
    assert!(
        !before.to_lowercase().contains("uncertain"),
        "no uncertainty terms before the section"
    );
    let text = &DOC[section..];
    assert!(text.contains("Plain calls do not change"));
    assert!(text.contains("The inputs are independent"));
    assert!(text.contains("$result->{gradient}"));
    assert!(text.contains("std_dev => 0.5"));
    assert!(text.contains("lose its correlations") || text.contains("lose correlations"));
    assert!(text.contains("near_limit"));
    assert!(text.contains("unavailable"));
}
