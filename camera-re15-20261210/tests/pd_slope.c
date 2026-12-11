/* RE15: per-cell defocus vs lens DAC from PDAF_GRID log lines.
 * Usage: pd_slope NVM.bin LAYOUT < grids.txt   (lines: "DAC HEX")
 * For a static scene defocus = DAC - target, so d(defocus)/d(DAC) == 1
 * when the phase->defocus scale is right. */
#include <assert.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "af_pdaf.h"
enum { MAXF = 4000 };
static int ph[MAXF][AF_PD_CELLS], cf[MAXF][AF_PD_CELLS], dac[MAXF];
int main(int argc, char **argv)
{
    uint8_t nvm[1932]; uint16_t slopes[AF_PD_CLARK_SLOPES];
    FILE *f = fopen(argv[1], "rb"); assert(f && fread(nvm, 1, sizeof nvm, f) == sizeof nvm); fclose(f);
    assert(!af_pd_eaca_slopes(slopes, nvm, sizeof nvm));
    enum af_pd_layout layout = (enum af_pd_layout)atoi(argv[2]);
    char hex[2000]; int d, n = 0;
    while (n < MAXF && scanf("%d %1999s", &d, hex) == 2) {
        uint8_t c[AF_PD_COMPACT_BYTES]; struct af_pd_grid g;
        for (unsigned i = 0; i < sizeof c; ++i) { unsigned v; sscanf(hex + 2 * i, "%2x", &v); c[i] = v; }
        af_pd_decode(&g, c, sizeof c);
        for (int i = 0; i < AF_PD_CELLS; ++i) { ph[n][i] = g.cells[i].phase; cf[n][i] = g.cells[i].confidence; }
        dac[n++] = d;
    }
    printf("frames=%d\n", n);
    double ksum = 0, kw = 0;
    for (int row = 0; row < AF_PD_ROWS; ++row)
        for (int col = 0; col < AF_PD_COLUMNS; ++col) {
            int i = row * AF_PD_COLUMNS + col, m = 0;
            double sx = 0, sy = 0, sxx = 0, sxy = 0, sp = 0, sc = 0;
            for (int k = 0; k < n; ++k) {
                if (ph[k][i] == -512 || cf[k][i] < 40) continue;
                double y = af_pd_window_defocus_q14(slopes, ph[k][i], col, row, layout) / 8192.0;
                sx += dac[k]; sy += y; sxx += (double)dac[k] * dac[k]; sxy += dac[k] * y; sp += ph[k][i]; sc += cf[k][i]; ++m;
            }
            if (m < 40) continue;
            double vx = sxx / m - (sx / m) * (sx / m);
            if (vx < 50) continue;
            double k = (sxy / m - sx / m * sy / m) / vx;
            double target = sx / m - sy / m;
            printf("cell r%02d c%02d n=%4d conf=%5.1f phase=%7.1f defocus=%7.1f slope=%6.3f target=%6.0f\n",
                   row, col, m, sc / m, sp / m, sy / m, k, target);
            ksum += k * m; kw += m;
        }
    if (kw) printf("weighted slope d(defocus)/d(DAC) = %.3f  (ideal 1.000)\n", ksum / kw);
    return 0;
}
