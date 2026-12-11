import pathlib,runpy,subprocess
P=pathlib.Path(__file__).resolve().parent
s=(P/'build_hook_test.py').read_text().replace("['test_native_hook']","['test_front_snapshot','test_awb_bridge','test_async_awb']").replace("'-D_GNU_SOURCE',","'-isystem',str(A/'system/core/liblog/include'),").replace("str(rt),","str(A/'out/soong/.intermediates/system/core/liblog/liblog/android_arm_armv8-a_cortex-a53_shared/liblog.so'),str(rt),")
exec(compile(s,str(P/'build_guard_tests.py'),'exec'))
