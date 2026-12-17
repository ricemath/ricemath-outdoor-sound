/* Own Excel C API declarations for 64-bit Windows. Interface facts only. */
#ifndef XLL_ABI_H
#define XLL_ABI_H

#if !defined(_WIN64)
#error "excel-xll is 64-bit Windows only"
#endif

#include <stddef.h>
#include <stdint.h>

typedef uint16_t XCHAR;

/* Value union widened to the public 64-bit layout.
 * Widest documented arm: 2-byte count, 2 bytes of alignment, then four
 * 4-byte row and column indices = 20. Pointer alignment rounds that union
 * to 24. xltype is the next 4 bytes, at offset 24. 8-byte struct alignment
 * rounds the object to 32. pad and type_pad stand in for the unused arms. */
typedef struct xloper12 XLOPER12;
struct xloper12 {
    union {
        double num;
        XCHAR *str;
        int err;
        int w;
        struct {
            XLOPER12 *values;
            int rows;
            int columns;
        } array;
        unsigned char pad[24];
    } val;
    uint32_t xltype;
    unsigned char type_pad[4];
};

_Static_assert(sizeof(XLOPER12) == 32, "64-bit XLOPER12 is 32 bytes");
_Static_assert(offsetof(XLOPER12, xltype) == 24, "xltype follows the 24-byte value");

#define xltypeNum 0x0001u
#define xltypeStr 0x0002u
#define xltypeBool 0x0004u
#define xltypeRef 0x0008u
#define xltypeErr 0x0010u
#define xltypeFlow 0x0020u
#define xltypeMulti 0x0040u
#define xltypeMissing 0x0080u
#define xltypeNil 0x0100u
#define xltypeSRef 0x0400u
#define xltypeInt 0x0800u
#define xlbitXLFree 0x1000u
#define xlbitDLLFree 0x4000u

#define xlerrNull 0
#define xlerrDiv0 7
#define xlerrValue 15
#define xlerrRef 23
#define xlerrName 29
#define xlerrNum 36
#define xlerrNA 42

#define xlretSuccess 0
#define xlretInvXlfn 2
#define xlretInvCount 4
#define xlretInvXloper 8
#define xlretFailed 32

#define xlSpecial 0x4000
#define xlfRegister 149
#define xlfUnregister 201
#define xlFree (0 | xlSpecial)
#define xlCoerce (2 | xlSpecial)
#define xlGetName (9 | xlSpecial)

int Excel12v(int xlfn, XLOPER12 *result, int count, XLOPER12 **args);

__declspec(dllexport) int __stdcall xlAutoOpen(void);
__declspec(dllexport) int __stdcall xlAutoClose(void);
__declspec(dllexport) void __stdcall xlAutoFree12(XLOPER12 *px);
__declspec(dllexport) XLOPER12 *__stdcall xlAddInManagerInfo12(XLOPER12 *action);

#endif
