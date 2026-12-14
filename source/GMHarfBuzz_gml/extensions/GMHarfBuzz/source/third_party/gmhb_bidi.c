/* SheenBidi in one file, without showing its functions to other libraries (its header asks for the opposite) */
#include <SheenBidi/SBBase.h>
#undef SB_PUBLIC
#if defined(_WIN32)
#define SB_PUBLIC
#else
#define SB_PUBLIC __attribute__((visibility("hidden")))
#endif
#include "sheenbidi/Source/SheenBidi.c"
