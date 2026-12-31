# Build report

The QA workflow builds a physical device ARM64 release of SwanSport App using `main_qa.dart`, with Firebase disabled and a separate QA bundle identifier. It packages `Payload/Runner.app` as `SwanSport-QA-Phase1-unsigned.ipa` and verifies the archive, platform, executable, Flutter assets, brand asset and Firebase absence before uploading the artifact.

The workflow is triggered manually or by changes to the QA build files on the Phase 1 branch. It uses no production backend secrets or Apple distribution credentials.

The build result and artifact checksum will be recorded after the GitHub Actions run.
