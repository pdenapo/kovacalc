#include <mpdecimal.h>
#include <stdlib.h>
#include <locale.h>
#include "vendor/linenoise/linenoise.h"

/* mpd_free is a C global (function pointer); wrap it for Kova. */
static inline void mpd_free_str(char *s) {
    mpd_free(s);
}

static inline const char* kova_setlocale_numeric(const char* name) {
    return setlocale(LC_NUMERIC, name);
}

static inline const char* kova_locale_decimal_point(void) {
    struct lconv* lc = localeconv();
    return (lc && lc->decimal_point) ? lc->decimal_point : ".";
}

static inline const char* kova_locale_thousands_sep(void) {
    struct lconv* lc = localeconv();
    return (lc && lc->thousands_sep) ? lc->thousands_sep : "";
}
