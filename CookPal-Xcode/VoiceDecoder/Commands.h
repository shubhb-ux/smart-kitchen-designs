#pragma once
#include <stdint.h>
#include <stddef.h>

// Returns a matching phrase, or NULL when no single command was detected.
// The caller owns the returned string and releases it with free().
char *cookpal_command(const char *model, const char *dictionary, const char *keywords,
                      const int16_t *samples, size_t count);
