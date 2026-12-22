# F4 offline
1. Odtworzyć progi WinCore → WinISP, sprawdzić w logach działanie P3 i w kodzie Clarka maskę włączenia. W tej samej liście ISP włączyć zweryfikowany blok tyłu. Sprawdzić niezmienność przy braku profilu i dopisać raport.
2. Prześledzić wywołanie Icaros i shader z zasobów, zestawić parametry oraz piksele z zapisanymi klatkami. Ograniczyć GPU do buforów NV12 wizjera HAL3. Sprawdzić formaty, granice i zachowanie przy braku GPU.
3. Zbudować moduły, uruchomić F4 i wymagane regresje, opisać ograniczenia, SHA oraz próby A/B w raporcie, mapie luk i kolejce.
