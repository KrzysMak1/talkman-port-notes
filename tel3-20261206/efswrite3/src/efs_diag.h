// SPDX-License-Identifier: Apache-2.0
#ifndef TALKMAN_EFS_DIAG_H
#define TALKMAN_EFS_DIAG_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

enum { RESPONSE_SIZE = 64 };

const char *efs_diag_start(void);
bool efs_diag_stop(void);
bool efs_diag_can_exchange(unsigned op);
const char *efs_diag_exchange(uint8_t *packet, size_t length,
                              uint8_t result[static RESPONSE_SIZE], size_t *size, int *code);

#endif
