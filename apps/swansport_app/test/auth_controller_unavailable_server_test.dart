import 'package:flutter_test/flutter_test.dart';
import 'package:swansport_app/features/auth/application/auth_controller.dart';

void main() {
  test('parola sıfırlama sunucu yokken başarı bildirmez', () async {
    final controller = AuthController(null);
    addTearDown(controller.dispose);

    expect(await controller.sendPasswordReset('veli@example.test'), isFalse);
    expect(controller.state.status, AuthStatus.error);
    expect(controller.state.errorMessage, contains('Sunucu bağlantısı'));
  });

  test('şifre güncelleme sunucu yokken başarı bildirmez', () async {
    final controller = AuthController(null);
    addTearDown(controller.dispose);

    expect(await controller.updatePassword('guclu-sifre-123'), isFalse);
    expect(controller.state.status, AuthStatus.error);
    expect(controller.state.errorMessage, contains('Sunucu bağlantısı'));
  });
}
