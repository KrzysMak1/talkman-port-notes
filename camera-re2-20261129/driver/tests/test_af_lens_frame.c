#include <assert.h>
#include "af_lens_frame.h"

int main(void)
{
    struct af_lens_frame gate = {0};
    assert(af_lens_frame_accept(&gate, 100));

    af_lens_frame_arm(&gate, 103, 101);
    assert(!af_lens_frame_accept(&gate, 110));
    af_lens_frame_sof(&gate, 103);
    assert(!af_lens_frame_accept(&gate, 110));
    af_lens_frame_sof(&gate, 104);
    assert(!af_lens_frame_accept(&gate, 102));
    assert(!af_lens_frame_accept(&gate, 104));
    assert(af_lens_frame_accept(&gate, 105));
    af_lens_frame_sof(&gate, 105);
    assert(af_lens_frame_accept(&gate, 105));

    af_lens_frame_arm(&gate, 104, 105);
    af_lens_frame_sof(&gate, 105);
    assert(!af_lens_frame_accept(&gate, 106));
    af_lens_frame_sof(&gate, 106);
    assert(af_lens_frame_accept(&gate, 107));

    af_lens_frame_arm(&gate, UINT32_MAX - 1, UINT32_MAX);
    af_lens_frame_sof(&gate, 0);
    assert(!af_lens_frame_accept(&gate, 1));
    af_lens_frame_sof(&gate, 1);
    assert(af_lens_frame_accept(&gate, 2));
    return 0;
}
