/// Turns known roster eligibility failures into actionable Turkish guidance.
String teamMembershipErrorMessage(Object error) {
  final message = error.toString();
  if (message.contains('branş lisans kaydı gerekli')) {
    return 'Bu sporcu için geçerli branş lisansı olmadan takım üyeliği oluşturulamaz.';
  }
  if (message.contains('kulüp içi branş kaydı gerekli')) {
    return 'Takıma eklemeden önce kulüp içi branş kaydı oluşturun.';
  }
  if (message.contains('Veli') || message.contains('veli')) {
    return 'Reşit olmayan sporcu için doğrulanmış veli bağlantısı gerekli.';
  }
  if (message.contains('yetkisi değişti')) {
    return 'Takım düzenleme yetkiniz değişti. Sayfayı yenileyin.';
  }
  return 'Takım üyeliği güncellenemedi.';
}
