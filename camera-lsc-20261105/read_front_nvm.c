/* Real sensor ioctls; no firmware or OTP programming command is implemented.
 * The DTI read sequence is from the original secondary SMIApp driver's
 * cam_drv_SMIApp_cache_nvm at0x4140b0. Read enable=1, disable=0; never write=3.
 */
#define MSM_CAMERA_BIONIC
#include <stdio.h>
#include <stdint.h>
#include <string.h>
#include <errno.h>
#include <fcntl.h>
#include <unistd.h>
#include <sys/ioctl.h>
#include <linux/videodev2.h>
#include <media/msm_cam_sensor.h>
static int cfg(int fd,int type,void *data){struct sensorb_cfg_data c;memset(&c,0,sizeof(c));c.cfgtype=type;c.cfg.setting=data;return ioctl(fd,VIDIOC_MSM_SENSOR_CFG,&c);}
static int read_reg(int fd,unsigned reg,int type,uint16_t *out){struct msm_camera_i2c_read_config r={.slave_addr=0x20,.reg_addr=reg,.data_type=type};int rc=cfg(fd,CFG_SLAVE_READ_I2C,&r);if(rc<0)return rc;*out=r.data;return 0;}
static int read_control(int fd,unsigned reg,unsigned value){
 if(!((reg==0xa00&&(value==0||value==1))||(reg==0xa02&&value<64))){errno=EPERM;return -1;}
 struct msm_camera_i2c_reg_array entry={.reg_addr=reg,.reg_data=value};
 struct msm_camera_i2c_reg_setting s={.reg_setting=&entry,.size=1,.addr_type=MSM_CAMERA_I2C_WORD_ADDR,.data_type=MSM_CAMERA_I2C_BYTE_DATA};
 return cfg(fd,CFG_WRITE_I2C_ARRAY,&s);
}
int main(int argc,char **argv){
 setvbuf(stdout,NULL,_IONBF,0);
 if(argc!=2||(strcmp(argv[1],"identify")&&strcmp(argv[1],"page0")&&strcmp(argv[1],"pages")))return 64;
 int fd=open("/dev/v4l-subdev16",O_RDWR|O_CLOEXEC);if(fd<0){perror("front sensor open");return 65;}
 int result=1,powered=0,reading=0;
 if(cfg(fd,CFG_POWER_UP,NULL)<0){perror("front power up");goto done;}powered=1;
 uint16_t model=0,cap=0,status=0;
 if(read_reg(fd,0,MSM_CAMERA_I2C_WORD_DATA,&model)<0||model!=0x2140){fprintf(stderr,"Wrong front model=%04x errno=%d\n",model,errno);goto done;}
 printf("FRONT_MODEL=2140 ioctl_size=%zu\n",sizeof(struct sensorb_cfg_data));
 if(read_reg(fd,0x1800,MSM_CAMERA_I2C_BYTE_DATA,&cap)<0){perror("DTI capability read");goto done;}
 printf("DTI_CAPABILITY=%02x\n",cap);
 if(!strcmp(argv[1],"identify")){result=0;goto done;}
 if(!(cap&1)){fprintf(stderr,"Original DTI read capability is absent\n");goto done;}
 uint8_t raw[32*64];unsigned pages=1,checksum_at=0;
 for(unsigned page=0;page<pages;++page){
  if(read_control(fd,0xa02,page)||read_control(fd,0xa00,1)){perror("DTI read enable");goto done;}reading=1;status=0;
  for(unsigned i=0;i<50;++i){if(read_reg(fd,0xa01,MSM_CAMERA_I2C_BYTE_DATA,&status)<0){perror("DTI read status");goto done;}if(status&1)break;usleep(1000);}
  if(!(status&1)||(status&12)){fprintf(stderr,"DTI not valid status=%02x\n",status);goto done;}
  for(unsigned i=0;i<64;++i){uint16_t v;if(read_reg(fd,0xa04+i,MSM_CAMERA_I2C_BYTE_DATA,&v)<0){perror("NVM read");goto done;}raw[page*64+i]=v;}
  if(read_control(fd,0xa00,0)){perror("DTI read disable");goto done;}reading=0;
  if(!page&&!strcmp(argv[1],"pages")){
   if(raw[0]<0x20){fprintf(stderr,"Unknown NVM map\n");goto done;}
   unsigned index=(raw[1]&8)?3:2;checksum_at=(raw[index]<<5)|(raw[index+1]>>3);
   pages=(checksum_at+2+63)/64;
   if(!checksum_at||pages>32){fprintf(stderr,"Unreasonable NVM length\n");goto done;}
  }
 }
 if(!strcmp(argv[1],"pages")){
  unsigned a=0,b=0;for(unsigned i=0;i<checksum_at;++i){unsigned v=a+raw[i];a=(v+((v>>8)&1))&255;v=b+a;b=(v+((v>>8)&1))&255;}
  unsigned stored=raw[checksum_at]*256+raw[checksum_at+1];if((a|(b<<8))!=stored){fprintf(stderr,"Original Windows NVM checksum mismatch\n");goto done;}
  printf("FRONT_NVM_VALID pages=%u checksum_offset=%u checksum=%04x\n",pages,checksum_at,stored);
 }
 printf("FRONT_NVM_HEX=");for(unsigned i=0;i<pages*64;++i)printf("%02x",raw[i]);puts("");result=0;
done:
 if(reading&&read_control(fd,0xa00,0)){perror("DTI read disable");result=2;}
 if(powered&&cfg(fd,CFG_POWER_DOWN,NULL)<0){perror("front power down");result=3;}
 close(fd);return result;
}
