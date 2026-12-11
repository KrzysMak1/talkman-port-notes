Task: JAK WINDOWS 10 MOBILE WŁĄCZAŁ VoLTE NA TEJ LUMII — I JAK TO ODTWORZYĆ (badanie offline). Output: <out>.

Cel właściciela: "sprawdź jak to robi Windows i tak zrób u nas". Ustal dokładnie, czym Windows 10 Mobile na tym telefonie (ten sam modem) konfigurował VoLTE/IMS, i zaproponuj odtworzenie TEGO SAMEGO mechanizmu na Androidzie. Bez łamania zabezpieczeń.

1. Warstwa modemu (MBN/PDC):
   - Którego profilu mcfg_sw używał Windows dla polskiej karty Orange? Najpewniej common/row/gen_3gpp (brak dedykowanego PL). Rozkoduj mbn_items.py dla row/gen_3gpp, eu/ee/consumer, na/att/volte: które mają IMS_enable, voice_domain_pref, qp_ims_*.
   - Czy aktywacja profilu przez PDC (SELECT_CONFIG) ustawia te pozycje IMS w EFS "legalnie" (to dokumentowany mechanizm Qualcomm, odwracalny)? Czy któryś profil fabryczny z IMS pasuje do Orange PL pasmami/RAT i nie zmienia IMEI/identyfikatorów?
2. Warstwa systemu Windows (jeśli mamy pliki):
   - Poszukaj w naszych zasobach Windows (local-resources, ~/Lumia950/archiwum, obrazy, pliki provisioningu COSA / "CountryAndOperatorSettingsAsset", MBN po stronie OS, rejestr Windows Phone dot. VoLTE/IMS). Ustal, czy Windows włączał VoLTE głównie w swoim stosie IMS/COSA, a nie w modemie.
   - Jeśli Windows robił to w OS: odpowiednik na Androidzie to nasz stos IMS + carrier config (już gotowe) + modem musi tylko wpuścić PDN IMS i raportować rejestrację. Ustal, co dokładnie w modemie musi być włączone, żeby to zadziałało, i czy da się to zrobić przez PDC zamiast surowego zapisu EFS.
3. Szczera konkluzja: czy VoLTE na Orange PL w ogóle działał pod Windowsem na tym telefonie? Jeśli nie ma na to dowodu, powiedz to wprost.
4. Dostarcz:
   - raport (polski): mechanizm Windows (PROVEN vs INFERRED), warstwa modemu vs OS, i KONKRETNY plan odtworzenia na Androidzie — preferując PDC (odwracalne, dokumentowane) nad surowym zapisem EFS;
   - jeśli PDC to droga: narzędzie tylko-do-odczytu, które pokazuje aktywny i dostępne profile oraz ich zawartość IMS, plus plan aktywacji i powrotu do oryginalnego profilu (readback, rollback), do uruchomienia przez Claude po zgodzie właściciela;
   - testy offline.
   Żadnej aktywacji ani zapisu w tym zadaniu.
