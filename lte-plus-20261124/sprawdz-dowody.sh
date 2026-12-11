#!/usr/bin/env bash
# Czyta lokalne zrzuty i logi, po czym wypisuje wyniki na stdout.
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."

phone=rom-current-20261124/phone-20261120
source_vendor=android/vendor/msft/talkman/proprietary/vendor
firmware=local-resources/extracted/modem-firmware/image
vendor="$phone/vendor-files"
system="$phone/system-files/system"
sdk=android/prebuilts/sdk/tools/linux/bin
config="$system/system_ext/priv-app/CarrierConfig/CarrierConfig.apk"
ui="$system/system_ext/priv-app/SystemUI/SystemUI.apk"
mms_log=mms-network-fix-20261102/private/mms-L2I/live-logcat.txt

printf '\n%s\n' '=== SHA-256 zrzutów i plików źródłowych ==='
sha256sum "$source_vendor"/lib64/{libril-qc-qmi-1,libqmiservices}.so \
    "$vendor"/lib64/{libril-qc-qmi-1,libqmiservices,libril}.so \
    "$firmware/modem.b22" "$system/etc/firmware/talkman/modem.b22"

printf '\n%s\n' '=== HAL, symbole QCRIL i NAS ==='
rg -n 'android.hardware.radio|IRadio/slot1|ISap/slot1|IOemHook/slot1' \
    "$vendor/etc/vintf/manifest.xml"
rg -n '^rild.libpath=' "$system/build.prop"
readelf -d "$vendor/lib64/libril.so" | rg 'NEEDED.*android.hardware.radio'
readelf -Ws "$vendor/lib64/libril-qc-qmi-1.so" |
    rg ' RIL_Init$| qcril_qmi_nas_request_data_registration_state$| qcril_qmi_get_pref_data_tech$'
python3 -B lte-plus-20261124/nas-ca.py idl "$vendor/lib64/libqmiservices.so"
strings -a -t x "$firmware/modem.b22" |
    rg 'qmi_nas_generate_lte_cphy_ca_ind|qmi_nasi_get_lte_cphy_ca_info|rflte_mc_get_lte_ca_band_combo_support'
strings -a -t x "$firmware/modem_pr/mcfg/configs/mcfg_sw/generic/common/row/gen_3gpp/mcfg_sw.mbn" |
    rg 'ROW_Gen_3GPP|/policyman/carrier_policy.xml|<!-- Otherwise, restrict LTE Band 28'

printf '\n%s\n' '=== Zainstalowane APK i warunek z telephony-common.jar ==='
"$sdk/aapt2" dump xmltree --file res/xml/vendor.xml "$config" |
    sed -n '/carrier_config (line=491)/,+8p'
"$sdk/aapt2" dump resources "$ui" |
    sed -nE '/resource .*drawable\/ic_(4g|lte)_plus_mobiledata$/,+1p'
"$sdk/dexdump" -d "$system/framework/telephony-common.jar" |
    awk '/\] com.android.internal.telephony.NetworkTypeController.getLteDisplayType:/ { show = 1 }
         show && /catches/ { show = 0 }
         show { print }'

printf '\n%s\n' '=== Historyczne LTE i CA (wybrane pola) ==='
rg -n -o 'res mcc_mnc 26003|technology 0 rat_value 3 so_mask 0x[0-9a-f]+|\b(DATA|VOICE)_REGISTRATION_STATE \{\.regState = REG_HOME, \.rat = (14|19)' "$mms_log" |
    sed -n '1,22p'
rg -n -o 'mCellBandwidths=\[\]|isUsingCarrierAggregation=true|mIsUsingCarrierAggregation = true' \
    radio-registration-speed-20261102/private/initial-telephony.txt |
    sed -n '1,15p'
