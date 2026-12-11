#ifndef FRONT_TEST_LOG_H
#define FRONT_TEST_LOG_H
int front_test_log(const char *format, ...);
#define ALOGW(...) front_test_log(__VA_ARGS__)
#define ALOGI(...) front_test_log(__VA_ARGS__)
#endif
