/* Test process only: inject a brief ueventd-style access delay for a real node.
 * Never changes node permissions, hardware, the daemon or installed libraries. */
#include <unistd.h>
#include <fcntl.h>
#include <errno.h>
#include <string.h>
#include <stdlib.h>
int access(const char *path,int mode){static unsigned denied;const char *node=getenv("LUMIA_DELAY_NODE");if(node&&!strcmp(path,node)&&denied++<3){errno=EACCES;return -1;}return faccessat(AT_FDCWD,path,mode,0);}
