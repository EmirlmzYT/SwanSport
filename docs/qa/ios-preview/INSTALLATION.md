# Installation

1. Download the SwanSport-QA-Phase1-iOS artifact from the successful QA workflow run and extract its ZIP.
2. Compare the IPA SHA-256 with the included SHA256.txt.
3. Start the existing local QA services with `tools/ios-qa/Start-SwanSportQA.ps1`.
4. On a trusted Wi-Fi network, mark the network Private in Windows if appropriate, then run the start script with `-EnableLan`. Windows requests administrator permission for the scoped firewall rules.
5. Connect the iPhone by USB and open the unsigned IPA in Sideloadly. Sign with your Apple account directly in Sideloadly and trust the developer profile on the iPhone if required.
6. Open SwanSport QA. Enter the gateway address and public key from the local ignored `build/ios-qa/connection.json` file. Test the connection and sign in with the existing SS003 owner account.

Keep the connection file local. Do not send Apple credentials to the app. The unsigned archive has not been verified on a physical device.
