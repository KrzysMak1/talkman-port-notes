# SELinux denials: 353 unique, 305 proposed rules, 48 flagged

| hits | rule | why it needs a different fix |
|---|---|---|
| 131 | `allow thermal-engine default_prop:file { getattr open read };` | forbidden or default target type: fix contexts |
| 118 | `allow qti default_prop:file { getattr open read };` | forbidden or default target type: fix contexts |
| 22 | `allow init-talkman-bootlog-sh self:capability { dac_override };` | dangerous permission dac_override |
| 21 | `allow atfwd default_prop:file { getattr open read };` | forbidden or default target type: fix contexts |
| 18 | `allow camera default_prop:file { getattr open read };` | forbidden or default target type: fix contexts |
| 12 | `allow init self:socket { create ioctl read };` | platform domain: fix a label/type, do not add a rule |
| 12 | `allow surfaceflinger hal_graphics_composer_default:file { getattr open read };` | platform domain: fix a label/type, do not add a rule |
| 9 | `allow rild default_prop:file { getattr open read };` | forbidden or default target type: fix contexts |
| 6 | `allow ims default_prop:file { getattr open read };` | forbidden or default target type: fix contexts |
| 5 | `allow camera untrusted_app:fd { use };` | forbidden or default target type: fix contexts |
| 5 | `allow init vendor_file:file { execute_no_trans };` | platform domain: fix a label/type, do not add a rule |
| 5 | `allow untrusted_app camera:unix_stream_socket { connectto };` | platform domain: fix a label/type, do not add a rule |
| 4 | `allow init-talkman-bootlog-sh default_prop:file { getattr open };` | forbidden or default target type: fix contexts |
| 4 | `allow shell postinstall_mnt_dir:dir { getattr };` | platform domain: fix a label/type, do not add a rule |
| 4 | `allow surfaceflinger hal_graphics_composer_default:dir { search };` | platform domain: fix a label/type, do not add a rule |
| 4 | `allow untrusted_app vendor_default_prop:file { getattr open };` | platform domain: fix a label/type, do not add a rule |
| 4 | `allow vold mmc_block_device:dir { getattr open read search };` | platform domain: fix a label/type, do not add a rule |
| 3 | `allow audioserver vendor_default_prop:file { getattr open read };` | platform domain: fix a label/type, do not add a rule |
| 3 | `allow cameraserver vendor_default_prop:file { getattr open read };` | platform domain: fix a label/type, do not add a rule |
| 3 | `allow cnd default_prop:file { getattr open read };` | forbidden or default target type: fix contexts |
| 3 | `allow hal_audio_default default_prop:file { getattr open read };` | forbidden or default target type: fix contexts |
| 3 | `allow hal_gnss_default default_prop:file { getattr open read };` | forbidden or default target type: fix contexts |
| 3 | `allow hal_graphics_allocator_default default_prop:file { getattr open read };` | forbidden or default target type: fix contexts |
| 3 | `allow hal_graphics_composer_default default_prop:file { getattr open read };` | forbidden or default target type: fix contexts |
| 3 | `allow location default_prop:file { getattr open read };` | forbidden or default target type: fix contexts |
| 3 | `allow mediacodec default_prop:file { getattr open read };` | forbidden or default target type: fix contexts |
| 3 | `allow netmgrd default_prop:file { getattr open read };` | forbidden or default target type: fix contexts |
| 3 | `allow qmux default_prop:file { getattr open read };` | forbidden or default target type: fix contexts |
| 3 | `allow shell sysfs_graphics:dir { search };` | platform domain: fix a label/type, do not add a rule |
| 3 | `allow system_server build_bootimage_prop:file { getattr open read };` | platform domain: fix a label/type, do not add a rule |
| 3 | `allow wcnss_service default_prop:file { getattr open read };` | forbidden or default target type: fix contexts |
| 2 | `allow camera self:process { execmem };` | dangerous permission execmem |
| 2 | `allow init shell_exec:file { execute_no_trans };` | platform domain: fix a label/type, do not add a rule |
| 2 | `allow init socket_device:sock_file { unlink };` | platform domain: fix a label/type, do not add a rule |
| 2 | `allow init sysfs:file { open read };` | platform domain: fix a label/type, do not add a rule |
| 2 | `allow init system_server:binder { call transfer };` | platform domain: fix a label/type, do not add a rule |
| 2 | `allow kernel debugfs_ipc:dir { search };` | platform domain: fix a label/type, do not add a rule |
| 2 | `allow shell kernel:system { syslog_read };` | platform domain: fix a label/type, do not add a rule |
| 2 | `allow talkman-sh system_file:file { ioctl lock };` | forbidden or default target type: fix contexts |
| 2 | `allow untrusted_app self:netlink_route_socket { bind nlmsg_readpriv };` | platform domain: fix a label/type, do not add a rule; forbidden or default target type: fix contexts |
| 2 | `allow vold mmc_block_device:file { open write };` | platform domain: fix a label/type, do not add a rule |
| 1 | `allow camera default_prop:property_service { set };` | forbidden or default target type: fix contexts |
| 1 | `allow init servicemanager:binder { call };` | platform domain: fix a label/type, do not add a rule |
| 1 | `allow init system_file:file { execute_no_trans };` | platform domain: fix a label/type, do not add a rule; forbidden or default target type: fix contexts |
| 1 | `allow servicemanager init:binder { transfer };` | platform domain: fix a label/type, do not add a rule |
| 1 | `allow system_server init:binder { call };` | platform domain: fix a label/type, do not add a rule |
| 1 | `allow system_server init:fifo_file { write };` | platform domain: fix a label/type, do not add a rule |
| 1 | `allow ueventd mmc_block_device:file { getattr };` | platform domain: fix a label/type, do not add a rule |
