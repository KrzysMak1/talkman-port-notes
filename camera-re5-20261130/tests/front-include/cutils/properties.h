#ifndef FRONT_TEST_PROPERTIES_H
#define FRONT_TEST_PROPERTIES_H
#include <stdbool.h>
#define PROPERTY_VALUE_MAX 92
int property_get(const char *key, char *value, const char *fallback);
bool property_get_bool(const char *key, bool fallback);
#endif
