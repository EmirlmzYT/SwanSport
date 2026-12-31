"""Prepare QA-only Xcode settings in the CI checkout."""
import plistlib
from pathlib import Path

app = Path(__file__).resolve().parents[1] / 'apps/swansport_app/ios'
info = plistlib.loads((app / 'Runner/Info.plist').read_bytes())
info['CFBundleDisplayName'] = 'SwanSport QA'
info['CFBundleName'] = 'SwanSport QA'
info['CFBundleURLTypes'] = [{
    'CFBundleURLName': 'com.swansport.app.qa',
    'CFBundleURLSchemes': ['swansportqa'],
}]
info['NSAppTransportSecurity'] = {'NSAllowsLocalNetworking': True}
info['NSLocalNetworkUsageDescription'] = 'SwanSport QA yerel test sunucusuna bağlanmak için ağ erişimi kullanır.'
info['NSFaceIDUsageDescription'] = 'Platform yöneticisi QA oturumunu doğrulamak için Face ID kullanılır.'
for key in ('UIBackgroundModes', 'NFCReaderUsageDescription',
            'com.apple.developer.nfc.readersession.iso7816.select-identifiers'):
    info.pop(key, None)
(app / 'Runner/Info-QA.plist').write_bytes(plistlib.dumps(info))
project = app / 'Runner.xcodeproj/project.pbxproj'
source = project.read_text(encoding='utf-8')
for original, replacement in (
    ('PRODUCT_BUNDLE_IDENTIFIER = com.swansport.app;', 'PRODUCT_BUNDLE_IDENTIFIER = com.swansport.app.qa;'),
    ('INFOPLIST_FILE = Runner/Info.plist;', 'INFOPLIST_FILE = Runner/Info-QA.plist;'),
    ('CODE_SIGN_ENTITLEMENTS = Runner/Runner.entitlements;', 'CODE_SIGN_ENTITLEMENTS = "";'),
):
    if source.count(original) != 3:
        raise SystemExit(f'Unexpected Runner configuration for {original}')
    source = source.replace(original, replacement)
project.write_text(source, encoding='utf-8')
