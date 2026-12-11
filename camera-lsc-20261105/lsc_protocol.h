#ifndef TALKMAN_LSC_PROTOCOL_H
#define TALKMAN_LSC_PROTOCOL_H
#include <stdint.h>
#ifndef LSC_SOCKET
#define LSC_SOCKET "/data/vendor/camera/talkman-stock-lsc.sock"
#endif
#ifndef LSC_FRONT_SOCKET
#define LSC_FRONT_SOCKET "/data/vendor/camera/talkman-stock-front-lsc.sock"
#endif
#define LSC_MAGIC 0x3143534cU
#define LSC_META_MAGIC 0x324d534cU
#define LINEAR_MAGIC 0x314e494cU
#define COLOR_VIEW_MAGIC 0x31564343U
#define COLOR_STILL_MAGIC 0x31534343U
struct color_request {uint32_t magic,sequence,response_q8,analog_q8,digital_q8;};
struct color_reply {uint32_t magic,sequence,status;int32_t matrix[9];uint32_t desaturation;};
struct linear_request {uint32_t magic,sequence,analog_q8,digital_q8,reserved;};
struct linear_curve {uint16_t knees[8],base[9],padding;float delta[9];};
struct linear_reply {uint32_t magic,sequence,status;uint16_t black[4];struct linear_curve curves[4];};
struct lsc_request {uint32_t magic,sequence,red_q8,blue_q8,gain_q8;};
struct lsc_reply {
 uint32_t magic,sequence,status,cct;
 float strength;
 /* Actual native ISP table layout: R,Gr,B,Gb; 17x13 points per plane. */
 float gains[4*221];
};
#endif
