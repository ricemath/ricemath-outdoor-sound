import com.ricemath.outdoorsound.kotlin.Complex
import com.ricemath.outdoorsound.kotlin.ComplexF32
import com.ricemath.outdoorsound.kotlin.ErrorKind
import com.ricemath.outdoorsound.kotlin.Measured
import com.ricemath.outdoorsound.kotlin.OutdoorSoundException
import com.ricemath.outdoorsound.kotlin.aWeightedLevel
import com.ricemath.outdoorsound.kotlin.errorKind
import com.ricemath.outdoorsound.kotlin.errorKindName
import com.ricemath.outdoorsound.kotlin.kurzeAndersonAttenuation
import com.ricemath.outdoorsound.kotlin.pointSourceLevel
import com.ricemath.outdoorsound.kotlin.pointSourceLevelPropagate
import com.ricemath.outdoorsound.kotlin.version
import java.lang.reflect.InvocationTargetException
import java.lang.reflect.Method
import java.nio.file.Files
import java.nio.file.Path
import kotlin.math.abs

/** Acceptance tests of the Kotlin package. Run with one name: coverage, replay, errors or page. */

private const val WRAPPER_CLASS = "com.ricemath.outdoorsound.kotlin.FunctionsKt"

private fun fail(message: String): Nothing = throw IllegalStateException(message)

private fun expect(condition: Boolean, message: String) {
    if (!condition) fail(message)
}

private fun camel(name: String): String {
    val parts = name.split("_")
    return parts[0] + parts.drop(1).joinToString("") { it.replaceFirstChar(Char::uppercase) }
}

private fun wrapperDir(): Path = Path.of("kotlin/src/main/kotlin/com/ricemath/outdoorsound/kotlin")

private fun wrapperSource(): String =
    Files.list(wrapperDir()).use { files ->
        files.filter { it.toString().endsWith(".kt") }.sorted().toList().joinToString("\n") { Files.readString(it) }
    }

private fun headerFunctions(): Set<String> {
    val pattern = Regex("""\b(rm_[a-z0-9_]+)\s*\(""")
    val names = sortedSetOf<String>()
    Files.list(Path.of("capi/include")).use { files ->
        files.filter { it.toString().endsWith(".h") }.forEach { file ->
            pattern.findAll(Files.readString(file)).forEach { names.add(it.groupValues[1]) }
        }
    }
    return names
}

private fun coverage() {
    val names = headerFunctions()
    expect(names.isNotEmpty(), "the C headers have no function names")
    val called = Regex("""C function: `(rm_[a-z0-9_]+)`""").findAll(wrapperSource())
        .map { it.groupValues[1] }.toSet()
    val excluded = Files.readAllLines(Path.of("kotlin/not-in-this-package.tsv"))
        .filter { it.isNotBlank() }
        .associate { line ->
            val cells = line.split("\t")
            expect(cells.size == 2 && cells[1].isNotBlank(), "tsv line has no reason: $line")
            cells[0] to cells[1]
        }
    val missing = names.filter { it !in called && it !in excluded }
    expect(missing.isEmpty(), "C function with no Kotlin call and no line in not-in-this-package.tsv: $missing")
    val unknown = (called + excluded.keys).filter { it !in names }
    expect(unknown.isEmpty(), "name that is not in the C headers: $unknown")
    val both = called.filter { it in excluded }
    expect(both.isEmpty(), "function with a call and a line in not-in-this-package.tsv: $both")
    println("coverage: ${called.size} C functions called, ${excluded.size} with a reason, of ${names.size}")
}

private fun number(text: String): Double = when (text) {
    "nan" -> Double.NaN
    "inf" -> Double.POSITIVE_INFINITY
    "-inf" -> Double.NEGATIVE_INFINITY
    else -> text.toDouble()
}

private fun findMethod(name: String, single: Boolean, count: Int): Method? {
    val wrapper = Class.forName(WRAPPER_CLASS)
    val wanted = if (single) Float::class.javaPrimitiveType else Double::class.javaPrimitiveType
    val arrays = if (single) FloatArray::class.java else DoubleArray::class.java
    return wrapper.methods.firstOrNull { m ->
        m.name == name && m.parameterTypes.isNotEmpty() && m.parameterTypes.all { it == wanted || it == arrays } &&
            m.parameterCount <= count
    }
}

private fun arrayLength(name: String, total: Int): Int = when (name) {
    "receiverLevel" -> total - 2
    "aWeightedLevel" -> total / 2
    else -> 2
}

private fun arguments(method: Method, values: DoubleArray, single: Boolean): Array<Any> {
    var at = 0
    val out = ArrayList<Any>()
    for (type in method.parameterTypes) {
        if (type.isArray) {
            val count = arrayLength(method.name, values.size)
            val slice = values.copyOfRange(at, at + count)
            out.add(if (single) FloatArray(count) { slice[it].toFloat() } else slice)
            at += count
        } else {
            out.add(if (single) values[at].toFloat() else values[at])
            at += 1
        }
    }
    expect(at == values.size, "unused inputs: ${method.name}")
    return out.toTypedArray()
}

private fun component(result: Any, part: String): Double = when (result) {
    is Complex -> if (part == "re") result.re() else result.im()
    is ComplexF32 -> (if (part == "re") result.re() else result.im()).toDouble()
    else -> (result as Number).toDouble()
}

private fun replayRow(cells: List<String>, single: Boolean, context: String) {
    val values = if (cells[2] == "-") DoubleArray(0) else cells[2].split(";").map(::number).toDoubleArray()
    val method = findMethod(camel(cells[0]), single, values.size) ?: fail("no wrapper: $context")
    val arguments = arguments(method, values, single)
    try {
        val result = method.invoke(null, *arguments)
        expect(cells[3] == "-", "missing error: $context")
        val actual = component(result, cells[1])
        val oracle = number(cells[4])
        val epsilon = Math.scalb(1.0, if (single) -23 else -52)
        val bound = number(cells[7]) * epsilon * number(cells[6])
        expect(abs(actual - oracle) <= bound, "oracle mismatch: $actual $context")
        if (cells[8] != "-") {
            val mirror = number(cells[8])
            expect(abs(actual - mirror) <= bound + abs(mirror - oracle), "independent value mismatch: $context")
        }
    } catch (failure: InvocationTargetException) {
        val error = failure.cause as? OutdoorSoundException ?: throw failure
        expect(cells[3] != "-", "unexpected error: $context $error")
        if (cells[3].startsWith("InvalidInput:")) {
            expect(error.kind() == ErrorKind.INVALID_INPUT, context)
            expect(error.field() == cells[3].substring(13), "wrong field: $context")
        } else {
            expect(error.kind() == ErrorKind.NO_VALUE, context)
        }
        expect(error.reason().isNotEmpty(), "missing error reason: $context")
    }
}

private fun replay(single: Boolean) {
    val path = Path.of("tests/fixtures/" + if (single) "values_f32.tsv" else "values.tsv")
    val withdrawn = Files.readAllLines(Path.of("docs/withdrawn.txt")).filter { it.isNotBlank() }
        .map { it.split("\t")[0] }.toSet()
    val seen = sortedSetOf<String>()
    var rows = 0
    for (line in Files.readAllLines(path)) {
        if (line.startsWith("#") || line.startsWith("function\t") || line.isBlank()) continue
        val cells = line.split("\t")
        if (cells[0] in withdrawn) continue
        replayRow(cells, single, "$path: $line")
        seen.add(cells[0])
        rows += 1
    }
    expect(seen.size >= 10 && rows > 300, "incomplete replay $path")
    println("replay: $path $rows rows, ${seen.size} functions, same tolerance as the Java test")
    val source = wrapperSource()
    val all = Regex("""(?m)^fun (\w+)\(""").findAll(source).map { it.groupValues[1] }.toSortedSet()
    for (name in all.filter { !it.endsWith("Propagate") && camel(it) !in seen.map(::camel) }) {
        println("no replay data: $name: the data file has no rows for this function (not a failure)")
    }
}

private fun errors() {
    try {
        kurzeAndersonAttenuation(fresnelNumber = -1.0)
        fail("missing invalid input error")
    } catch (error: OutdoorSoundException) {
        expect(error.kind() == ErrorKind.INVALID_INPUT, "kind")
        expect(error.field() == "fresnel_number" && error.reason().isNotBlank(), "texts")
        expect(error.message!!.contains("INVALID_INPUT"), "message")
    }
    try {
        aWeightedLevel(doubleArrayOf(60.0, 70.0), doubleArrayOf(0.0))
        fail("missing length error")
    } catch (error: OutdoorSoundException) {
        expect(error.field() == "a_corrections", "field of a length error")
    }
    try {
        Measured(1.0, -1.0)
        fail("missing standard deviation error")
    } catch (error: OutdoorSoundException) {
        expect(error.kind() == ErrorKind.BAD_STD_DEV, "kind of a standard deviation error")
    }
    expect(pointSourceLevel(100.0, 1.0, 50.0).isFinite(), "the process recovers")
    expect(errorKind(769) == ErrorKind.INVALID_INPUT, "kind query")
    expect(errorKindName(769) == "invalid_input", "kind name")
    expect(version().isNotEmpty(), "version text")
    val plain = pointSourceLevel(soundPowerLevel = 100.0, directivityFactor = 1.0, distance = 50.0)
    val measured = pointSourceLevel(Measured(100.0, 1.0), Measured.exact(1.0), Measured(50.0, 0.5))
    expect(plain.toRawBits() == measured.value.toRawBits(), "nominal value differs from the plain call")
    expect(measured.stdDev > 0.0 && measured.isAvailable, "standard deviation")
    val array = pointSourceLevelPropagate(doubleArrayOf(100.0, 1.0, 50.0), doubleArrayOf(1.0, 0.0, 0.5))
    expect(abs(array.stdDev - measured.stdDev) < 1e-12, "propagate with the default correlation")
    val single = pointSourceLevel(100.0f, 1.0f, 50.0f)
    expect(abs(single - plain) < 1e-3, "float form")
    println("errors: kinds, fields, measured input and recovery passed")
}

private fun page() {
    val text = Files.readString(Path.of("kotlin/README.md"))
    expect(!text.lines().contains("<!-- package: in preparation -->"), "the page says: in preparation")
    for (heading in listOf("## Install and run", "## Example", "## Read an error", "## Uncertainty",
        "## Functions", "## Release notes")) {
        expect(text.lines().contains(heading), "missing heading $heading")
    }
    val table = text.substringAfter("<!-- functions:begin -->").substringBefore("<!-- functions:end -->")
    val names = Regex("""(?m)^fun (\w+)\(""").findAll(wrapperSource()).map { it.groupValues[1] }
        .filter { !it.endsWith("Propagate") }.toSet()
    expect(names.isNotEmpty(), "no wrapper function")
    for (name in names) expect(table.contains("| `$name` |"), "no table line for $name")
    println("page: ${names.size} function lines, headings and no preparation marker")
}

fun main(args: Array<String>) {
    when (args.singleOrNull()) {
        "coverage" -> coverage()
        "replay" -> { replay(false); replay(true) }
        "errors" -> errors()
        "page" -> page()
        else -> fail("give one test name: coverage, replay, errors or page")
    }
}
