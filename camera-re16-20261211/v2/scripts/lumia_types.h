typedef unsigned char uint8_t;
typedef signed char int8_t;
typedef unsigned short uint16_t;
typedef short int16_t;
typedef unsigned int uint32_t;
typedef int int32_t;
typedef unsigned long long uint64_t;

typedef struct NipsAccelSample {
    uint8_t valid;
    uint8_t pad[3];
    float x;
    float y;
    float z;
} NipsAccelSample;

typedef struct NipsAfPosture {
    void *vtable;
    int32_t max_pos;
    uint32_t span;
    int32_t ref_pos;
    int32_t adjusted_pos;
    float mean_z;
    int32_t neg_shift;
    void *ring_buf;
} NipsAfPosture;

typedef struct NipsAfRoiRect {
    uint32_t reserved0;
    float x;
    float y;
    float w;
    float h;
    uint32_t roi_type;
    uint32_t priority;
} NipsAfRoiRect;

typedef struct NipsGammaDesc {
    uint32_t field_00;
    uint32_t field_04;
    uint32_t field_08;
    uint8_t ae_valid_flag;
    uint8_t pad[3];
    uint32_t mode_flag;
    uint32_t lut_len;
    uint32_t lut_bits;
    void *lut_ptr;
} NipsGammaDesc;

typedef struct IspCcmFloat {
    uint32_t q_code;
    float m[9];
    int16_t off_r;
    int16_t off_g;
    int16_t off_b;
    int16_t pad;
} IspCcmFloat;

typedef struct IspCcmPacked {
    uint32_t pad0;
    uint32_t pad4;
    uint32_t q_code;
    int16_t mat_gbr[9];
    int16_t off_gbr[3];
} IspCcmPacked;
