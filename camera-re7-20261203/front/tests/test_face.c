#include <assert.h>
#include <stdio.h>
#include <stdlib.h>
#include "front_face.h"

static void verify_transport(void)
{
 struct talkman_awb_grid grid = {
  .h=64, .v=48, .offset_x=20, .offset_y=16, .region_w=40, .region_h=40
 };
 struct talkman_face_geometry geometry = {.vfe={20,16,2560,1920}, .output_w=1280, .output_h=960};
 struct talkman_face_box boxes[] = {{160,200,400,440}};
 struct talkman_front_face face = {0};
 uint16_t edges[4];
 talkman_front_face_select(&face,boxes,1,&geometry,1000);
 assert(talkman_front_face_edges(&face,&geometry,&grid,251000,edges));
 assert(!memcmp(edges,(uint16_t[]){320,400,1120,1280},sizeof(edges)));
 assert(!talkman_front_face_edges(&face,&geometry,&grid,251001,edges));
 assert(!talkman_front_face_edges(&face,&geometry,&grid,999,edges));
 grid.offset_x=370;
 assert(talkman_front_face_edges(&face,&geometry,&grid,1000,edges)&&edges[0]==0&&edges[2]==770);
 grid.offset_x=1140;
 assert(!talkman_front_face_edges(&face,&geometry,&grid,1000,edges));
 talkman_front_face_select(&face,boxes,0,&geometry,2000);
 assert(!talkman_front_face_edges(&face,&geometry,&grid,2000,edges));
 talkman_front_face_select(&face,boxes,8,&geometry,2000);
 assert(!face.event_us);
}

int main(int argc, char **argv)
{
 struct talkman_front_face face = {0};
 unsigned w,h,count,reset;
 if(argc==2&&!strcmp(argv[1],"roi")){
  struct talkman_aec_request request={.profile=1,.statistics.grid={.h=64,.v=48}};
  int status=scanf("%u %u",&request.statistics.grid.region_w,&request.statistics.grid.region_h);
  uint16_t edges[4];
  status+=scanf("%hu %hu %hu %hu",edges,edges+1,edges+2,edges+3);
  assert(status==6);
  memcpy(request.reserved,edges,sizeof(edges));
  struct talkman_windows_face_roi roi={0};
  assert(talkman_windows_face_input(&request,&roi));
  assert(fwrite(&roi,1,sizeof(roi),stdout)==sizeof(roi));
  request.profile=0;
  assert(!talkman_windows_face_input(&request,&roi));
  return EXIT_SUCCESS;
 }
 verify_transport();
 uint64_t time=1000;
 while(scanf("%u %u %u %u",&w,&h,&count,&reset)==4){
  struct talkman_face_box boxes[TALKMAN_FACE_LIMIT]={0};
  assert(count<=TALKMAN_FACE_LIMIT);
  if(reset)face=(struct talkman_front_face){0};
  for(unsigned i=0;i<count;++i){
   unsigned right,bottom;
   assert(scanf("%u %u %u %u",&boxes[i].x,&boxes[i].y,&right,&bottom)==4);
   boxes[i].w=right-boxes[i].x;
   boxes[i].h=bottom-boxes[i].y;
  }
  struct talkman_face_geometry geometry={.output_w=w,.output_h=h};
  talkman_front_face_select(&face,boxes,count,&geometry,time++);
  int main=-1;
  for(unsigned i=0;face.event_us&&i<count;++i){
   if(!memcmp(boxes+i,&face.box,sizeof(face.box))){main=(int)i;break;}
  }
  printf("%d\n",main);
 }
}
