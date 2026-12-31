# Language coverage

Each language package gives the same functions as the C header. A function that a package does not
show under the C name has a row in the table below, with the reason that you can read. The check
`tools/check_language_functions.py` reads this table. The functions that are not written yet for a
language are in `tools/language_gaps.txt`; that list becomes shorter and gets no new line.

| language | function | reason |
| --- | --- | --- |
| ada | barrier_attenuation | the name is Barrier.Attenuation: the package Barrier holds the function Attenuation |
| ada | barrier_path_difference | the name is Barrier.Path_Difference: the package Barrier holds the function Path_Difference |
| cobol | version | a COBOL program calls rm_outdoorsound_version through cobol/include/rm_call.h, which returns a C string pointer; there is no copybook entry for a pointer result |
| excel-xll | version | a worksheet function returns a number or a text of its own; the library version is not a worksheet function |
