"""Verify the unsigned physical device QA archive before upload."""
import argparse
import hashlib
import plistlib
import zipfile
from pathlib import Path


def verify(path: Path) -> None:
    with zipfile.ZipFile(path) as archive:
        if archive.testzip():
            raise ValueError('Invalid ZIP member')
        names = set(archive.namelist())
        prefix = 'Payload/Runner.app/'
        info = plistlib.loads(archive.read(prefix + 'Info.plist'))
        if info.get('CFBundleIdentifier') != 'com.swansport.app.qa':
            raise ValueError('Unexpected bundle identifier')
        if 'iPhoneOS' not in info.get('CFBundleSupportedPlatforms', []):
            raise ValueError('Physical iPhone platform required')
        executable = archive.read(prefix + info['CFBundleExecutable'])
        # Mach-O 64-bit ARM, or a universal binary containing ARM64.
        if executable[:4] == b'\xcf\xfa\xed\xfe':
            if int.from_bytes(executable[4:8], 'little') != 0x0100000c:
                raise ValueError('ARM64 executable required')
        elif executable[:4] in (b'\xca\xfe\xba\xbe', b'\xca\xfe\xba\xbf'):
            import struct
            count = struct.unpack_from('>I', executable, 4)[0]
            stride = 32 if executable[3] == 0xbf else 20
            if not any(struct.unpack_from('>I', executable, 8 + i * stride)[0] == 0x0100000c
                       for i in range(count)):
                raise ValueError('ARM64 slice missing')
        else:
            raise ValueError('Invalid Mach-O executable')
        if prefix + 'GoogleService-Info.plist' in names:
            raise ValueError('Firebase configuration must be absent')
        if not any(n.startswith(prefix + 'Frameworks/App.framework/flutter_assets/') for n in names):
            raise ValueError('Flutter assets missing')
        if not any(n.endswith('official_swan_logo.jpg') for n in names):
            raise ValueError('Brand asset missing')
        if info.get('NSAppTransportSecurity', {}).get('NSAllowsArbitraryLoads'):
            raise ValueError('Broad network exception in QA bundle')
        if not info.get('NSLocalNetworkUsageDescription'):
            raise ValueError('Local network usage description missing')
    print(f'QA IPA verified, {path.stat().st_size} bytes, SHA-256 {hashlib.sha256(path.read_bytes()).hexdigest()}')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('ipa', type=Path)
    verify(parser.parse_args().ipa)
