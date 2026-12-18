#include <cassert>
#include <cstdio>

#include "QCamera3CropRegionMapper.h"
#include "sensors/imx230_long_exposure/native_roi_profile.h"
extern "C" int check_af_region(int x, int y, int width, int height,
        unsigned camif_width, unsigned camif_height);

struct Region { int32_t x, y, width, height; };

using qcamera::QCamera3CropRegionMapper;

static void check_taps(const char *label, const struct talkman_native_mode *mode,
        unsigned camifWidth, unsigned camifHeight, const Region (&expected)[3],
        const bool (&inside)[3], bool centered = true)
{
    const Region taps[] = {
        {2140, 1216, 1069, 1310},
        {1079, 0, 1068, 1310},
        {3950, 2125, 1069, 1310},
    };
    QCamera3CropRegionMapper mapper;
    mapper.update(5344, 3744, mode ? mode->width : 4992, mode ? mode->height : 3744,
            centered, mode ? mode->binning : 1);
    for (unsigned i = 0; i < 3; ++i) {
        Region roi = taps[i];
        mapper.toSensor(roi.x, roi.y, roi.width, roi.height);
        const bool ok = check_af_region(roi.x, roi.y, roi.width, roi.height,
                camifWidth, camifHeight);
        assert(roi.x == expected[i].x && roi.y == expected[i].y &&
                roi.width == expected[i].width && roi.height == expected[i].height);
        assert(ok == inside[i]);
        std::printf("%s tap %u ROI=%d/%d/%d/%d inside=%d\n",
                label, i, roi.x, roi.y, roi.width, roi.height, ok);
    }
}

int main()
{
    talkman_roi_profile report = {120, 10, 8};
    const Region legacy[] = {
        {1964, 1216, 1069, 1310}, {903, 0, 1068, 1310}, {3774, 2125, 1069, 1310},
    };
    const Region dcc12[] = {
        {982, 608, 535, 655}, {451, 0, 535, 655}, {1887, 1062, 535, 656},
    };
    const bool allInside[] = {true, true, true};
    const auto *selected = talkman_roi_mode(&report, 10, 100, 140);
    assert(selected && selected->dcc == 12);
    check_taps("DCC12", selected, 2496, 1872, dcc12, allInside);
    check_taps("DCC12 property off", nullptr, 2496, 1872, legacy, {false, true, false});
    check_taps("legacy centered 4992x3744", nullptr, 4992, 3744, legacy, allInside);
    const Region proportional[] = {
        {1999, 1216, 998, 1310}, {1007, 0, 997, 1310}, {3689, 2125, 998, 1310},
    };
    check_taps("nativemodes off 4992x3744", nullptr, 4992, 3744,
            proportional, allInside, false);

    assert(!talkman_roi_mode(&report, 10, 121, 140)); // old stream generation
    assert(!talkman_roi_mode(&report, 10, 100, 119)); // outside start transaction
    assert(!talkman_roi_mode(&report, 11, 100, 140)); // replaced daemon
    assert(!talkman_roi_mode(&report, 0, 100, 140));  // daemon absent
    report.slot = 0;
    assert(!talkman_roi_mode(&report, 10, 100, 140)); // Clark/guard fallback
    report.slot = 9;
    assert(!talkman_roi_mode(&report, 10, 100, 140)); // native still
    report.slot = 7;
    selected = talkman_roi_mode(&report, 10, 100, 140);
    assert(selected && selected->dcc == 11 && selected->width == 2672 &&
            selected->height == 1504 && selected->binning == 2);
}
