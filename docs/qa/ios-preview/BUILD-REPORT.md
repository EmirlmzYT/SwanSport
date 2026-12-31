# Build report

The QA workflow builds a physical device ARM64 release of SwanSport App using `main_qa.dart`, with Firebase disabled and a separate QA bundle identifier. It packages `Payload/Runner.app` as `SwanSport-QA-Phase1-unsigned.ipa` and verifies the archive, platform, executable, Flutter assets, brand asset and Firebase absence before uploading the artifact.

The workflow is triggered manually or by changes to the QA build files on the Phase 1 branch. It uses no production backend secrets or Apple distribution credentials.

## Verified build

- Source commit `3317c10c3fcbd165966f68481d7ccdf2e92f819a`
- [Successful macOS workflow](https://github.com/EmirlmzYT/SwanSport/actions/runs/52876839830)
- [SwanSport-QA-Phase1-iOS artifact](https://github.com/EmirlmzYT/SwanSport/actions/runs/52876839830/artifacts/18293154077)
- IPA `SwanSport-QA-Phase1-unsigned.ipa`
- Size 14,331,327 bytes
- SHA-256 `1647bce39989d7af75825f0d59f11090aec0a419658a7ca7290681cd9cdbc65c`

The downloaded archive passed the same verifier locally. The verifier confirmed the QA bundle identifier, physical iPhone platform, ARM64 executable, Flutter assets, brand asset and absence of Firebase configuration. A local byte scan found no hosted Supabase URLs, privileged JWTs, secret key markers or private key markers. This scan is limited to recognizable formats.

Local Auth, REST, Storage and Realtime responded successfully. The existing owner signed in and could read SS003. The club logo returned HTTP 200 through the local gateway. The Windows Wi-Fi profile was Public during verification, so the optional Private firewall rules were not installed. Physical phone reachability and Sideloadly signing remain unverified.
