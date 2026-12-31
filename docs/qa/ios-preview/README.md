# SwanSport iPhone QA preview

The unsigned QA app uses the existing local SS003 environment. The separate entrypoint never falls back to production or fixture data. Configure the gateway and public client key on the device before opening the app.

- [Build report](BUILD-REPORT.md)
- [Installation](INSTALLATION.md)
- [Local network](LOCAL-NETWORK.md)
- [Device checklist](DEVICE-CHECKLIST.md)
- [Data integrity](DATA-INTEGRITY.md)

The QA workflow builds only SwanSport App. The IPA is unsigned and requires signing in Sideloadly. Device acceptance remains a separate step.
