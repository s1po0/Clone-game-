#ifndef BIONIC_MIN_STDIO_H
#define BIONIC_MIN_STDIO_H

#include <stdarg.h>
#include <stddef.h>

typedef struct __sFILE FILE;

int snprintf(char *str, size_t size, const char *format, ...);
int vsnprintf(char *str, size_t size, const char *format, va_list ap);

#endif
