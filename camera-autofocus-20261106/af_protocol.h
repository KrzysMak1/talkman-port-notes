#ifndef TALKMAN_AF_PROTOCOL_H
#define TALKMAN_AF_PROTOCOL_H
#include "native_af_abi.h"
#include "original_ae_analysis.h"
#define TALKMAN_AF_MAGIC 0x31464157u
#define TALKMAN_AF_VERSION 2u
/* Explicit original-domain inputs. Unknown optional inputs use the original
 * constructor defaults, never fabricated measurements or native lux_idx as lux.
 * This wire format is private, versioned and has no kernel/hardware operations.
 */
struct af_request {
 uint32_t magic,version,command,sequence,frame,physical,busy,pixels;
 uint32_t mode,range,flags,controls,roi_type,reserved[3];
 float roi[4],viewport[4];
 float motion[2][3],zoom,pad;
 uint32_t ae[5];struct original_ae_analysis analysis;
 struct talkman_bf_frame bf;
};
struct af_reply {
 uint32_t magic,sequence,status,frame;
 uint32_t original_result[8];
 float window[4];uint32_t h,v;
 float scale_window[4];uint32_t scale_h,scale_v;
 uint32_t input_accepted,reserved;
};
_Static_assert(offsetof(struct af_request,bf)==344,"AF wire offset");
_Static_assert(sizeof(struct af_request)==16488,"AF wire request");
_Static_assert(sizeof(struct af_reply)==104,"AF wire reply");
#endif
