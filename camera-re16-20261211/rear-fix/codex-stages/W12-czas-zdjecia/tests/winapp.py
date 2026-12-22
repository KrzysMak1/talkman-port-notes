"""Confirm local Windows Camera evidence without extracting Microsoft's files."""
import sys
from pathlib import Path
w=Path(__file__).resolve().parents[1]
root=w.parents[3]
sys.path.insert(0,str(root/'windows-ref-tools'))
from pri_strings import pri_resources
apps=root/'camera-parity-20261113/full-plan/windows-apps-20261121'
c=apps/'WindowsCamera'
lang=next(apps.glob('Microsoft.WindowsCamera*language-pl*/resources.pri'))
t=pri_resources(lang.read_bytes(),(c/'resources.pri').read_bytes())
assert t['Resources/NLNokiaCameraProcessingText']=='Trwa zapisywanie...'
manifest=(c/'AppxManifest.xml').read_text()
assert 'windows.backgroundTasks' in manifest and 'RichJpgAppBgTaskEntryPoint' in manifest
dll=(c/'Microsoft.CameraApp.WP.dll').read_bytes()
for name in ['CaptureFocusTask.RunAsync','CaptureFocusState.HandleTimeout','LiveAutoFocusState.HandleCaptureStarting',
             'VariablePhotoSequenceLens.StartCapturingAsync','PhotoCaptureState.SaveBackupFrameAsync',
             'WorkItemProcessor.HandleFinalFileNotFound deleted by user','WorkItemProcessor.PackageItemAsync TempImage File',
             'ThumbnailMaker.CreateIconFromBufferAsync','MediaFileProcessor.FinalizeFileAsync']:
    assert name.encode('utf-16le') in dll,name
print('PASS Windows Camera PL resource, RichJpg task, AF, VPS, backup, deletion, thumbnail and finalization markers')
