#include <mpdecimal.h>
#include <stdlib.h>
#include "vendor/linenoise/linenoise.h"

/* mpd_free is a C global (function pointer); wrap it for Kova. */
static inline void mpd_free_str(char *s) {
    mpd_free(s);
}
