import 'package:flutter/material.dart';
import '../../demo_data/demo_controller.dart';
import '../../design_system/components/swan_design_system.dart';

/// APP-01 Giriş ve APP-02 Adım adım Kayıt ekranları (simülasyon).
class AppLoginScreen extends StatefulWidget {
  const AppLoginScreen({
    super.key,
    required this.controller,
    required this.onSuccess,
    required this.onOpenRegister,
    required this.onGuestAccess,
  });

  final DemoController controller;
  final VoidCallback onSuccess;
  final VoidCallback onOpenRegister;
  final VoidCallback onGuestAccess;

  @override
  State<AppLoginScreen> createState() => _AppLoginScreenState();
}

class _AppLoginScreenState extends State<AppLoginScreen> {
  final _emailCtrl = TextEditingController(text: 'veli.demo@swansport.local');
  final _passCtrl = TextEditingController(text: '••••••••');
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_emailCtrl.text.trim().isEmpty || !_emailCtrl.text.contains('@')) {
      setState(() => _error = 'Lütfen geçerli bir e-posta adresi girin.');
      return;
    }
    setState(() {
      _error = null;
      _loading = true;
    });
    Future<void>.delayed(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      setState(() => _loading = false);
      widget.onSuccess();
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.swanColors;
    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 12),
                  const Center(
                    child: SwanBrandMark(
                      size: 56,
                      subtitle: 'Sporcular, Veliler ve Topluluklar',
                    ),
                  ),
                  const SizedBox(height: 24),
                  SwanCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Tekrar hoş geldiniz', style: Theme.of(context).textTheme.headlineSmall),
                        const SizedBox(height: 4),
                        Text(
                          'Kulüp takviminize, yoklama ve aidat özetinize erişmek için giriş yapın.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 18),
                        TextField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'E-posta',
                            prefixIcon: Icon(Icons.mail_outline, size: 19),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _passCtrl,
                          obscureText: _obscure,
                          decoration: InputDecoration(
                            labelText: 'Şifre',
                            prefixIcon: const Icon(Icons.lock_outline, size: 19),
                            suffixIcon: IconButton(
                              tooltip: _obscure ? 'Şifreyi göster' : 'Şifreyi gizle',
                              icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 19),
                              onPressed: () => setState(() => _obscure = !_obscure),
                            ),
                          ),
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 10),
                          SwanStatusBadge(label: _error!, tone: SwanTone.error, icon: Icons.error_outline),
                        ],
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () => showSwanToast(context, 'Şifre sıfırlama bağlantısı simüle edildi.'),
                            child: const Text('Şifremi unuttum'),
                          ),
                        ),
                        const SizedBox(height: 4),
                        SwanButton(
                          label: 'Giriş yap',
                          expand: true,
                          loading: _loading,
                          onPressed: _submit,
                        ),
                        const SizedBox(height: 10),
                        SwanButton(
                          label: 'Hesap oluştur',
                          variant: SwanButtonVariant.secondary,
                          expand: true,
                          onPressed: widget.onOpenRegister,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  SwanButton(
                    label: 'Misafir olarak keşfet',
                    variant: SwanButtonVariant.ghost,
                    icon: Icons.explore_outlined,
                    onPressed: widget.onGuestAccess,
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      'Önizleme modu • Sentetik veri kullanılır',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// APP-02 Adım adım kayıt ekranı.
class AppRegisterScreen extends StatefulWidget {
  const AppRegisterScreen({super.key, required this.onComplete, required this.onBack});

  final VoidCallback onComplete;
  final VoidCallback onBack;

  @override
  State<AppRegisterScreen> createState() => _AppRegisterScreenState();
}

class _AppRegisterScreenState extends State<AppRegisterScreen> {
  int _step = 0;
  String _role = 'Veli';
  bool _accepted = false;
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.swanColors;
    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: widget.onBack),
        title: const Text('Yeni hesap'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SwanProgressBar(
            value: (_step + 1) / 3,
            label: 'Adım ${_step + 1} / 3',
            trailingLabel: _step == 0
                ? 'Profil türü'
                : _step == 1
                    ? 'Bilgiler'
                    : 'Onay',
          ),
          const SizedBox(height: 20),
          SwanCard(
            padding: const EdgeInsets.all(20),
            child: _step == 0
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('SwanSport’u nasıl kullanacaksınız?', style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 12),
                      for (final option in const [
                        ('Sporcu', 'Antrenman programı, yoklama ve gelişim takibi'),
                        ('Veli', 'Çocuğumun katılımı, duyurular ve aidat durumu'),
                        ('Topluluk Üyesi', 'Kulüpleri keşfetme ve spor akışını izleme'),
                      ]) ...[
                        SwanCard(
                          onTap: () => setState(() => _role = option.$1),
                          borderColor: _role == option.$1 ? c.brandPrimary : c.border,
                          color: _role == option.$1 ? c.selectedBg : c.surface,
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Icon(
                                _role == option.$1 ? Icons.radio_button_checked : Icons.radio_button_off,
                                color: _role == option.$1 ? c.brandPrimary : c.textMuted,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(option.$1, style: Theme.of(context).textTheme.titleSmall),
                                    Text(option.$2, style: Theme.of(context).textTheme.bodySmall),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],
                  )
                : _step == 1
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Temel bilgiler', style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _nameCtrl,
                            decoration: const InputDecoration(labelText: 'Ad Soyad'),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _emailCtrl,
                            decoration: const InputDecoration(labelText: 'E-posta'),
                          ),
                          const SizedBox(height: 12),
                          const TextField(
                            decoration: InputDecoration(labelText: 'Telefon (isteğe bağlı)', hintText: '05XX XXX XX XX'),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Kullanım koşulları', style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 8),
                          Text(
                            'Bu ekran yalnızca tasarım simülasyonudur. Gerçek hesap oluşturulmaz veya veri saklanmaz.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 12),
                          CheckboxListTile(
                            value: _accepted,
                            contentPadding: EdgeInsets.zero,
                            onChanged: (v) => setState(() => _accepted = v ?? false),
                            title: const Text('Aydınlatma metni ve kullanım koşullarını kabul ediyorum (simülasyon).'),
                          ),
                        ],
                      ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              if (_step > 0) ...[
                Expanded(
                  child: SwanButton(
                    label: 'Geri',
                    variant: SwanButtonVariant.secondary,
                    onPressed: () => setState(() => _step--),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: SwanButton(
                  label: _step < 2 ? 'Devam et' : 'Kaydı tamamla',
                  onPressed: () {
                    if (_step < 2) {
                      setState(() => _step++);
                    } else if (!_accepted) {
                      showSwanToast(context, 'Lütfen koşulları onaylayın.', isError: true);
                    } else {
                      widget.onComplete();
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
