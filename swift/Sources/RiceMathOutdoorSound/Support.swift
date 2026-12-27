// DO NOT EDIT: written by tools/gen_swift.py from the C headers.
import CRiceMathOutdoorSound

/// The kind of an error of the C library.
public enum OutdoorSoundErrorKind: Int32, Sendable, CaseIterable {
    case invalidInput = 1
    case noValue = 2
    case nullPointer = 3
    case panic = 4
    case unknownError = 5
    case badStdDev = 6
    case badCorrelation = 7
    case unavailable = 8
}

/// An error that the C library reported.
public struct OutdoorSoundError: Error, Sendable, CustomStringConvertible {
    public let kind: OutdoorSoundErrorKind
    public let code: Int32
    /// The one-based C position of the input, or zero when unknown.
    public let parameterPosition: Int
    public let field: String
    public let reason: String
    /// The numeric detail that the core sets; nil when absent.
    public let expected: UInt64?
    public let found: UInt64?
    public let index: UInt64?
    public let expectedValue: Double?
    public let foundValue: Double?

    public var description: String { "\(kind): \(field): \(reason)" }

    init(kind: OutdoorSoundErrorKind, field: String, reason: String) {
        self.kind = kind
        code = kind.rawValue
        parameterPosition = 0
        self.field = field
        self.reason = reason
        expected = nil
        found = nil
        index = nil
        expectedValue = nil
        foundValue = nil
    }

    init(code: Int32, detail: rm_outdoorsound_error_detail) {
        self.code = code
        kind = OutdoorSoundErrorKind(rawValue: code & 0xff) ?? .unknownError
        parameterPosition = Int(code >> 8)
        field = readText(detail.field)
        reason = readText(detail.reason)
        expected = detail.set & UInt32(RM_OUTDOORSOUND_DETAIL_EXPECTED) != 0 ? detail.expected : nil
        found = detail.set & UInt32(RM_OUTDOORSOUND_DETAIL_FOUND) != 0 ? detail.found : nil
        index = detail.set & UInt32(RM_OUTDOORSOUND_DETAIL_INDEX) != 0 ? detail.index : nil
        expectedValue = detail.set & UInt32(RM_OUTDOORSOUND_DETAIL_EXPECTED_VALUE) != 0
            ? detail.expected_value : nil
        foundValue = detail.set & UInt32(RM_OUTDOORSOUND_DETAIL_FOUND_VALUE) != 0
            ? detail.found_value : nil
    }
}

func readText<T>(_ chars: T) -> String {
    withUnsafeBytes(of: chars) { raw in String(decoding: raw.prefix { $0 != 0 }, as: UTF8.self) }
}

func check(_ code: Int32, _ detail: rm_outdoorsound_error_detail) throws {
    if code != 0 { throw OutdoorSoundError(code: code, detail: detail) }
}

func requireCount<T>(_ values: [T], _ count: Int, _ name: String) throws {
    if values.count != count {
        throw OutdoorSoundError(
            kind: .invalidInput, field: name,
            reason: "expected \(count) values, found \(values.count)")
    }
}

/// The calculations. Each one throws `OutdoorSoundError` when the C library refuses the input.
public enum OutdoorSound {
    /// The kind of a C return code; nil for success, `unknownError` for an unknown number.
    public static func errorKind(_ code: Int32) -> OutdoorSoundErrorKind? {
        let kind = rm_outdoorsound_error_kind(code)
        return kind == 0 ? nil : OutdoorSoundErrorKind(rawValue: kind) ?? .unknownError
    }

    /// The static name of the kind of a C return code.
    public static func errorKindName(_ code: Int32) -> String {
        String(cString: rm_outdoorsound_error_kind_name(code))
    }

    /// The version of the core library.
    public static func version() -> String {
        String(cString: rm_outdoorsound_version())
    }

    /// The text of a note code of an uncertain result.
    public static func noteText(_ note: UInt32) -> String {
        String(cString: rm_outdoor_sound_note_text(note))
    }
}

/// A complex number.

public struct Complex: Sendable, Equatable {
    public var re: Double
    public var im: Double
    public init(re: Double, im: Double) { self.re = re; self.im = im }
    init(_ c: rm_outdoorsound_complex) { re = c.re; im = c.im }
}

/// A value with its standard deviation.
public struct Measured: Sendable, Equatable {
    public var value: Double
    public var stdDev: Double
    public init(value: Double, stdDev: Double = 0) { self.value = value; self.stdDev = stdDev }
    var c: rm_outdoorsound_measured { .init(value: value, std_dev: stdDev) }
}

/// A complex input, or a point (x, y), of measured parts.
public struct MeasuredComplex: Sendable, Equatable {
    public var re: Measured
    public var im: Measured
    public init(re: Measured, im: Measured) { self.re = re; self.im = im }
    var c: rm_outdoorsound_measured_complex { .init(re: re.c, im: im.c) }
}

/// A result with its standard deviation and note.
public struct Uncertain: Sendable, Equatable {
    public let value: Double
    public let stdDev: Double
    /// The note code: zero, near limit or unavailable. Read it with `noteText`.
    public let note: UInt32
    init(_ c: rm_outdoorsound_uncertain) { value = c.value; stdDev = c.std_dev; note = c.note }
    /// The text of the note.
    public var noteText: String { OutdoorSound.noteText(note) }
    /// True when the note is not zero.
    public var hasNote: Bool { note != 0 }
}

public struct UncertainComplex: Sendable, Equatable {
    public let re: Uncertain
    public let im: Uncertain
    init(_ c: rm_outdoorsound_uncertain_complex) { re = .init(c.re); im = .init(c.im) }
}

/// The result of a propagate call: the outputs and the gradient (output, input; row-major).
public struct Propagated: Sendable, Equatable {
    public let values: [Uncertain]
    public let gradient: [Double]
}

public struct ComplexF32: Sendable, Equatable {
    public var re: Float
    public var im: Float
    public init(re: Float, im: Float) { self.re = re; self.im = im }
    init(_ c: rm_outdoorsound_complex_f32) { re = c.re; im = c.im }
}

/// A value with its standard deviation.
public struct MeasuredF32: Sendable, Equatable {
    public var value: Float
    public var stdDev: Float
    public init(value: Float, stdDev: Float = 0) { self.value = value; self.stdDev = stdDev }
    var c: rm_outdoorsound_measured_f32 { .init(value: value, std_dev: stdDev) }
}

/// A complex input, or a point (x, y), of measured parts.
public struct MeasuredComplexF32: Sendable, Equatable {
    public var re: MeasuredF32
    public var im: MeasuredF32
    public init(re: MeasuredF32, im: MeasuredF32) { self.re = re; self.im = im }
    var c: rm_outdoorsound_measured_complex_f32 { .init(re: re.c, im: im.c) }
}

/// A result with its standard deviation and note.
public struct UncertainF32: Sendable, Equatable {
    public let value: Float
    public let stdDev: Float
    /// The note code: zero, near limit or unavailable. Read it with `noteText`.
    public let note: UInt32
    init(_ c: rm_outdoorsound_uncertain_f32) { value = c.value; stdDev = c.std_dev; note = c.note }
    /// The text of the note.
    public var noteText: String { OutdoorSound.noteText(note) }
    /// True when the note is not zero.
    public var hasNote: Bool { note != 0 }
}

public struct UncertainComplexF32: Sendable, Equatable {
    public let re: UncertainF32
    public let im: UncertainF32
    init(_ c: rm_outdoorsound_uncertain_complex_f32) { re = .init(c.re); im = .init(c.im) }
}

/// The result of a propagate call: the outputs and the gradient (output, input; row-major).
public struct PropagatedF32: Sendable, Equatable {
    public let values: [UncertainF32]
    public let gradient: [Float]
}
