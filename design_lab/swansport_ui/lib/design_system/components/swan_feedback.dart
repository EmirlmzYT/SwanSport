import 'package:flutter/material.dart';
import '../tokens/swan_color_tokens.dart';
import '../tokens/swan_layout_tokens.dart';
import 'swan_buttons.dart';

/// İskelet yükleme bloğu.
class SwanSkeleton extends StatelessWidget {
  const SwanSkeleton({super.key, this.width, this.height = 14, this.radius = 6});

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final c = context.swanColors;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: c.surfaceSubtle,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Standart boş / hata / başarı durum görünümü.
class SwanStateView extends StatelessWidget {
  const SwanStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.color,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Color? color;

  factory SwanStateView.empty({
    Key? key,
    String title = 'Henüz kayıt yok',
    String message = 'Bu alanda görüntülenecek veri bulunmuyor.',
    String? actionLabel,
    VoidCallback? onAction,
  }) =>
      SwanStateView(
        key: key,
        icon: Icons.inbox_outlined,
        title: title,
        message: message,
        actionLabel: actionLabel,
        onAction: onAction,
      );

  factory SwanStateView.error({
    Key? key,
    String title = 'Bir sorun oluştu',
    String message = 'Veriler yüklenirken hata meydana geldi. Lütfen tekrar deneyin.',
    String actionLabel = 'Tekrar dene',
    VoidCallback? onAction,
  }) =>
      SwanStateView(
        key: key,
        icon: Icons.error_outline,
        title: title,
        message: message,
        actionLabel: actionLabel,
        onAction: onAction,
        color: const Color(0xFFC93636),
      );

  factory SwanStateView.success({
    Key? key,
    String title = 'İşlem tamamlandı',
    String message = 'Değişiklikler başarıyla kaydedildi (simülasyon).',
    String? actionLabel,
    VoidCallback? onAction,
  }) =>
      SwanStateView(
        key: key,
        icon: Icons.check_circle_outline,
        title: title,
        message: message,
        actionLabel: actionLabel,
        onAction: onAction,
        color: const Color(0xFF16855B),
      );

  @override
  Widget build(BuildContext context) {
    final c = context.swanColors;
    final tint = color ?? c.brandPrimary;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, size: 26, color: tint),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: c.textSecondary),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 16),
                SwanButton(label: actionLabel!, onPressed: onAction, variant: SwanButtonVariant.secondary),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Çevrimdışı / senkronizasyon şeridi.
class SwanOfflineBanner extends StatelessWidget {
  const SwanOfflineBanner({
    super.key,
    this.isOffline = true,
    this.pendingCount = 0,
    this.syncing = false,
    this.onSync,
  });

  final bool isOffline;
  final int pendingCount;
  final bool syncing;
  final VoidCallback? onSync;

  @override
  Widget build(BuildContext context) {
    final c = context.swanColors;
    final bg = isOffline ? c.warningBg : c.infoBg;
    final fg = isOffline ? c.warningText : c.infoText;
    final icon = syncing
        ? Icons.sync
        : isOffline
            ? Icons.cloud_off_outlined
            : Icons.cloud_done_outlined;
    final text = syncing
        ? 'Değişiklikler eşitleniyor (simülasyon)...'
        : isOffline
            ? 'Çevrimdışı mod — $pendingCount değişiklik yerel olarak bekliyor'
            : '$pendingCount değişiklik eşitlenmeye hazır';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: SwanRadiusTokens.control,
        border: Border.all(color: fg.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: fg),
            ),
          ),
          if (onSync != null && !syncing)
            TextButton(
              onPressed: onSync,
              style: TextButton.styleFrom(
                foregroundColor: fg,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('Eşitle', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            ),
        ],
      ),
    );
  }
}

/// Standart bildirim toast/snackbar yardımcısı.
void showSwanToast(BuildContext context, String message, {bool isError = false}) {
  final c = context.swanColors;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              size: 18,
              color: isError ? const Color(0xFFFCA5A5) : c.accentMint,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        duration: const Duration(seconds: 3),
      ),
    );
}

/// Standart onay diyaloğu.
Future<bool> showSwanConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Onayla',
  String cancelLabel = 'Vazgeç',
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        SwanButton(
          label: cancelLabel,
          variant: SwanButtonVariant.ghost,
          compact: true,
          onPressed: () => Navigator.of(ctx).pop(false),
        ),
        SwanButton(
          label: confirmLabel,
          variant: destructive ? SwanButtonVariant.destructive : SwanButtonVariant.primary,
          compact: true,
          onPressed: () => Navigator.of(ctx).pop(true),
        ),
      ],
    ),
  );
  return result ?? false;
}
