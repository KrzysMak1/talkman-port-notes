#include "windows_af/af_regions.h"

int check_af_region(int x, int y, int width, int height,
        unsigned camif_width, unsigned camif_height)
{
    if (x < 0 || y < 0 || width < 0 || height < 0 ||
            x > UINT16_MAX || y > UINT16_MAX || width > UINT16_MAX || height > UINT16_MAX)
        return 0;
    const struct af_region roi = {x, y, width, height};
    return af_region_inside(roi, camif_width, camif_height);
}
