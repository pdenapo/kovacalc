#include <mpdecimal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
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

/* A plain line without its newline, for Windows, which linenoise doesn't support. */
static inline const char* kova_read_line(const char* prompt) {
    static char line[4096];
    fputs(prompt, stdout);
    fflush(stdout);
    if (!fgets(line, sizeof line, stdin)) return NULL;
    line[strcspn(line, "\r\n")] = '\0';
    return line;
}
