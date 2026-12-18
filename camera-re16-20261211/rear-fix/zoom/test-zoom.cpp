#include <cassert>
#include <cstdio>

#include "QCamera3CropRegionMapper.h"
#include "sensors/imx230_long_exposure/native_modes.h"

using qcamera::QCamera3CropRegionMapper;

struct Crop {
    int32_t x, y, width, height;

    Crop map(QCamera3CropRegionMapper &mapper) const {
        Crop result = *this;
        mapper.toSensor(result.x, result.y, result.width, result.height);
        return result;
    }

    // The upper-bound checks in scaler44_parm_crop_region precede programming.
    bool fits(int widthLimit, int heightLimit) const {
        return x >= 0 && y >= 0 && width > 0 && height > 0 &&
                x + width <= widthLimit && y + height <= heightLimit;
    }
};

int main()
{
    const Crop centered[] = {
        {0, 0, 5344, 3744},
        {763, 535, 3818, 2674},  // About 1.4x
        {1336, 936, 2672, 1872},
        {2004, 1404, 1336, 936},
    };
    QCamera3CropRegionMapper legacy;
    legacy.update(5344, 3744, 4992, 3744, true, 1);
    QCamera3CropRegionMapper proportional;
    proportional.update(5344, 3744, 4992, 3744, false, 1);
    const unsigned modes[] = {12, 11};
    for (unsigned dcc : modes) {
        const auto *mode = talkman_native_mode(dcc);
        QCamera3CropRegionMapper native;
        native.update(5344, 3744, mode->width, mode->height, true, mode->binning);
        Crop previous = {};
        for (const Crop &crop : centered) {
            assert(crop.map(legacy).fits(4992, 3744));
            const Crop out = crop.map(native);
            assert(out.fits(mode->width, mode->height));
            if (previous.width) {
                assert(out.width < previous.width && out.height < previous.height);
            } else {
                assert(out.x == 0 && out.y == 0 && out.width == int(mode->width) &&
                        out.height == int(mode->height));
            }
            if (dcc == 12) {
                assert(!crop.map(legacy).fits(mode->width, mode->height));
                assert(!crop.map(proportional).fits(mode->width, mode->height));
            }
            std::printf("DCC%u active=%d,%d %dx%d -> CAMIF=%d,%d %dx%d\n", dcc,
                    crop.x, crop.y, crop.width, crop.height, out.x, out.y, out.width, out.height);
            previous = out;
        }
        assert(previous.width == 668 && previous.height == 468);
        if (dcc == 12) {
            assert(previous.x == 914 && previous.y == 702);
            native.toActiveArray(previous.x, previous.y, previous.width, previous.height);
            assert(previous.x == 2004 && previous.y == 1404 &&
                    previous.width == 1336 && previous.height == 936);
        }
    }

    QCamera3CropRegionMapper front;
    front.update(2592, 1944, 2592, 1944, false, 1);
    const Crop frontZoom = Crop{648, 486, 1296, 972}.map(front);
    assert(frontZoom.x == 648 && frontZoom.y == 486 &&
            frontZoom.width == 1296 && frontZoom.height == 972);
}
