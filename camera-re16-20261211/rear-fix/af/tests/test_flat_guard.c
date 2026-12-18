/* Host test of windows_af/af_flat_guard.h (RE16 B1). Simulated lens + FV curve. */
#include "../../../../android-19/device/msft/talkman/camera/windows_af/af_flat_guard.h"
#include <assert.h>

static int fails;
#define CHECK(c) do{if(!(c)){printf("FAIL %s:%d %s\n",__FILE__,__LINE__,#c);fails++;}}while(0)

static unsigned rs=12345;
static double rnd(void){rs=rs*1103515245u+12345u;return ((rs>>8)&0xffff)/65535.0-0.5;}
static double curve(uint32_t pos,double peak,double amp,double noise){
    const double d=((double)pos-peak)/150.0;
    return 0.05*(1.0+amp*exp(-0.5*d*d))*(1.0+noise*rnd());
}

/* Engine stand-in: walks 901,882,900,918 and "focuses" (state 4) at 902. */
struct sim { uint32_t lens, pending; unsigned frame; };
static void run_scene(const char *name,double peak,double amp,double noise,int expect_accept,int expect_near,
                      int enabled,uint32_t *final_lens,unsigned *sweeps)
{
    struct afg_config c; struct afg_state g; struct sim s={901,901,0};
    afg_defaults(&c,901,1190); c.enabled=enabled; afg_reset(&g,&c);
    const uint32_t path[]={901,882,900,918,902};
    unsigned resets=0,overrides=0; int accepted=-1; uint32_t last_target=0; char note[200];
    for(unsigned f=0;f<400;f++){
        uint32_t r[4]={1,2,0,0};
        if(!g.cfg.enabled||g.phase==AFG_IDLE||g.phase==AFG_LATCHED){
            /* engine-driven: next path point, terminal at the end */
            unsigned i=f<5?f:4; s.pending=path[i]; r[0]=f>=4?4:1; r[1]=2; r[2]=s.pending; r[3]=20;
        }
        s.lens=s.pending;                       /* instant lens in the idle phase */
        const double fv=curve(s.lens,peak,amp,noise);
        const unsigned act=afg_step(&g,s.lens,fv,r,note,sizeof(note));
        if(note[0]){printf("  [%s] f=%u %s\n",name,f,note);
            if(strstr(note,"accept=1"))accepted=1; else if(strstr(note,"accept=0"))accepted=0;}
        if(act&AFG_OVERRIDE){overrides++;if(r[1]==2){s.pending=r[2];last_target=r[2];}}
        if(act&AFG_RESET_ENGINE){resets++;}
        /* in sweep/return phases the lens reaches the commanded target next frame */
        if(g.phase==AFG_SWEEP||g.phase==AFG_RETURN){s.lens=s.pending;}
        if(g.phase==AFG_LATCHED&&resets)break;
    }
    *final_lens=last_target?last_target:s.lens; *sweeps=g.sweeps;
    printf("%s: sweeps=%u overrides=%u resets=%u accepted=%d final=%u\n",name,g.sweeps,overrides,resets,accepted,(unsigned)*final_lens);
    if(enabled){
        CHECK(g.sweeps==1);
        CHECK(resets==1);
        CHECK(accepted==expect_accept);
        if(expect_near>0) CHECK(*final_lens>=(uint32_t)expect_near-25&&*final_lens<=(uint32_t)expect_near+25);
        if(!expect_accept) CHECK(*final_lens==902);
    }else{ CHECK(overrides==0); CHECK(g.sweeps==0); }
}

int main(void){
    uint32_t fl; unsigned sw;
    run_scene("peak-1100",1100,0.40,0.01,1,1100,1,&fl,&sw);
    run_scene("peak-1100-noisy",1100,0.40,0.04,1,1100,1,&fl,&sw);
    run_scene("peak-1000",1000,0.60,0.01,1,1000,1,&fl,&sw);
    run_scene("no-peak-flat",1100,0.0,0.01,0,0,1,&fl,&sw);
    run_scene("monotonic-slope",3000,0.9,0.01,0,0,1,&fl,&sw);
    run_scene("disabled",1100,0.40,0.01,0,0,0,&fl,&sw);

    /* non-flat visited FV (engine climbed a real slope): guard must stay out */
    {
        struct afg_config c; struct afg_state g; afg_defaults(&c,901,1190); c.enabled=1; afg_reset(&g,&c);
        char note[200]; uint32_t r[4]; unsigned over=0;
        const uint32_t pos[]={901,920,940,960,980};
        for(unsigned i=0;i<5;i++){r[0]=i==4?4:1;r[1]=2;r[2]=pos[i];r[3]=0;
            over+=afg_step(&g,pos[i],0.05*(1.0+0.5*i),r,note,sizeof(note))&AFG_OVERRIDE;}
        printf("sloped-visit: overrides=%u sweeps=%u\n",over,g.sweeps);
        CHECK(over==0&&g.sweeps==0);
    }
    /* lens never arrives: abort, latch, engine reset once */
    {
        struct afg_config c; struct afg_state g; afg_defaults(&c,901,1190); c.enabled=1; afg_reset(&g,&c);
        char note[200]; uint32_t r[4]; unsigned resets=0,aborted=0;
        const uint32_t pos[]={901,882,900,918,902};
        for(unsigned f=0;f<60;f++){
            const unsigned i=f<5?f:4; r[0]=f>=4?4:1;r[1]=2;r[2]=pos[i];r[3]=0;
            uint32_t phys=f<5?pos[i]:902;           /* stuck at 902 */
            unsigned a=afg_step(&g,phys,0.05,r,note,sizeof(note));
            if(strstr(note,"abort"))aborted++;
            if(a&AFG_RESET_ENGINE)resets++;
        }
        printf("stuck-lens: aborted=%u resets=%u phase=%d\n",aborted,resets,(int)g.phase);
        CHECK(aborted==1&&resets==1&&g.phase==AFG_LATCHED);
    }
    /* latched guard re-arms when the FV level changes by >30% */
    {
        struct afg_config c; struct afg_state g; afg_defaults(&c,901,1190); c.enabled=1; afg_reset(&g,&c);
        char note[200]; uint32_t r[4]={4,0,0,0};
        g.phase=AFG_LATCHED; afg_step(&g,902,0.05,r,note,sizeof(note));
        r[0]=1; afg_step(&g,902,0.051,r,note,sizeof(note)); CHECK(g.phase==AFG_LATCHED);
        r[0]=1; afg_step(&g,902,0.09,r,note,sizeof(note)); CHECK(g.phase==AFG_IDLE);
        printf("rearm: phase=%d note=\"%s\"\n",(int)g.phase,note);
    }

    /* review 6: a small step must still reach hi (plan capped at AFG_MAX_STEPS) */
    {
        struct afg_config c; struct afg_state g; afg_defaults(&c,621,1481); c.step=10; afg_reset(&g,&c);
        afg_build_plan(&g);
        printf("plan step=10 range=621..1481: n=%u first=%u last=%u\n",g.plan_n,(unsigned)g.plan[0],(unsigned)g.plan[g.plan_n-1]);
        CHECK(g.plan_n<=AFG_MAX_STEPS&&g.plan[0]==621&&g.plan[g.plan_n-1]==1481);
        for(unsigned i=1;i<g.plan_n;i++)CHECK(g.plan[i]>g.plan[i-1]);
        afg_defaults(&c,901,1190); afg_reset(&g,&c); afg_build_plan(&g);
        CHECK(g.plan[g.plan_n-1]==1190);
    }
    /* review 7: "focused" seen only on a busy frame (bridge withholds and replays it) */
    {
        struct afg_config c; struct afg_state g; afg_defaults(&c,901,1190); c.enabled=1; afg_reset(&g,&c);
        char note[200]; uint32_t r[4]; unsigned over=0;
        const uint32_t pos[]={901,882,900,918};
        for(unsigned i=0;i<4;i++){r[0]=1;r[1]=2;r[2]=pos[i];r[3]=0;afg_step(&g,pos[i],0.05+0.0005*i,r,note,sizeof(note));}
        afg_busy(&g,4);                              /* busy frame: engine says 4 */
        r[0]=6;r[1]=0;r[2]=0xffffffffu;r[3]=0;       /* next settled frame: monitoring */
        over=afg_step(&g,902,0.0502,r,note,sizeof(note))&AFG_OVERRIDE;
        printf("busy-terminal: override=%u phase=%d note=\"%s\"\n",over,(int)g.phase,note);
        CHECK(over==AFG_OVERRIDE&&g.phase==AFG_SWEEP&&g.sweeps==1);
        /* control: busy 4 but the engine resumes searching (state 1) -> no sweep */
        afg_reset(&g,&c);
        for(unsigned i=0;i<4;i++){r[0]=1;r[1]=2;r[2]=pos[i];r[3]=0;afg_step(&g,pos[i],0.05,r,note,sizeof(note));}
        afg_busy(&g,4);r[0]=1;r[1]=2;r[2]=930;r[3]=0;
        over=afg_step(&g,918,0.05,r,note,sizeof(note))&AFG_OVERRIDE;
        CHECK(!over&&g.sweeps==0);
    }
    printf(fails?"FAILED (%d)\n":"ALL PASS\n",fails);
    return fails?1:0;
}
