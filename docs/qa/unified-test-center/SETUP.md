# Kurulum

Windows üzerinde Docker Desktop, Node.js 20 veya üstü, Chrome ve Flutter gerekir. Yerel `ss002qb` konteynerleri ve mevcut Docker volume'u bulunmalıdır.

`tools/SwanSport-Test-Merkezini-Ac.cmd` dosyasını açın. Masaüstündeki SwanSport QA Control Center kısayolu aynı dosyayı çalıştırır. İlk açılış bağımlılıkları kurabilir ve üç Flutter web uygulamasını derleyebilir.

Başlatıcı mevcut ss002qb konteynerlerini kontrol eder. Eksik volume için işlem durur. Eski 55421 ortamına seed veya migration uygulamaz. Yerel yedekler ve DPAPI kasası Git dışında `build/unified-qa/` altında tutulur.
