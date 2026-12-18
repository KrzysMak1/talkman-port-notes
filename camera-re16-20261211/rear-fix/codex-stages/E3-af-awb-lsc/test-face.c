#include <assert.h>
#include "front_face.h"

int main(void)
{
    struct talkman_awb_request q = {.windows_mode=0,
        .grid={.h=64, .v=48, .region_w=8, .region_h=8}};
    const struct talkman_face_geometry geometry = {.vfe={0,0,512,384},
        .output_w=512, .output_h=384};
    const struct talkman_face_box boxes[] = {{20,20,80,80}, {180,140,80,80}};
    struct talkman_front_face face = {0};
    talkman_front_face_select(&face, boxes, 2, &geometry, 100);
    uint16_t edges[4];
    assert(talkman_front_face_edges(&face, &geometry, &q.grid, 101, edges));
    assert(edges[0]==180 && edges[1]==140 && edges[2]==260 && edges[3]==220);
    talkman_awb_face_set(&q, edges);
    struct talkman_windows_face_roi roi = {0};
    assert(talkman_awb_face_input(&q, &roi));
    assert(roi.type==1 && roi.left==180.f/512.f && roi.width==80.f/512.f);
    q.reserved = 0;
    assert(!talkman_awb_face_input(&q, &roi));
    assert(!talkman_front_face_edges(&face, &geometry, &q.grid, 250101, edges));
    talkman_front_face_select(&face, boxes, 0, &geometry, 102);
    assert(!talkman_front_face_edges(&face, &geometry, &q.grid, 103, edges));
}
