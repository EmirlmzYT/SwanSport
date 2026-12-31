# Mobil hesap seçici

Yalnız QA giriş noktası hesap seçiciyi yükler. Profil avatarına uzun basma ve ayarlardaki Test Merkezi aynı bottom sheet'i açar. Hesaplar rol gruplarıyla gösterilir.

Her origin ve kullanıcı için ayrı oturum FlutterSecureStorage ile saklanır. iOS Keychain kullanılır. Geçişte eski ProviderScope kaldırılır, Auth yenilemesi durdurulur ve Realtime kanalları kapatılır. Yeni oturum sunucuda doğrulanır ve uygulama kapsamı yeniden oluşturulur.

Platform yöneticisi için cihaz doğrulaması istenir. Fiziksel Face ID davranışı henüz doğrulanmadı. Tarayıcı önizlemesi cihaz Keychain testi yerine geçmez.
