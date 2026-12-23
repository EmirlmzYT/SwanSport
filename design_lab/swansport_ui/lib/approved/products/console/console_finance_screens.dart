import 'package:flutter/material.dart';
import '../../components/common/swan_ui.dart';
import '../../foundation/approved_tokens.dart';
import '../../models/approved_models.dart';

/// CONSOLE-18 Tahsilatlar, CONSOLE-20 Toplu Aidat, CONSOLE-21 Gelir & Gider,
/// CONSOLE-22 İşlem Detayı, CONSOLE-23 Finansal Raporlar.
class ConsoleCollectionsView extends StatelessWidget {
  const ConsoleCollectionsView({super.key, required this.transactions, required this.onOpenTransaction});
  final List<ApprovedTransactionModel> transactions;
  final ValueChanged<String> onOpenTransaction;

  @override
  Widget build(BuildContext context) {
    final income = transactions.where((t) => t.isIncome).toList();
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text('Tahsilatlar (${income.length})', style: ApprovedTokens.display(context, size: 19)),
        const SizedBox(height: 12),
        for (final tx in income) ...[
          ApprovedCard(
            onTap: () => onOpenTransaction(tx.id),
            child: Row(
              children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(tx.title, style: ApprovedTokens.body(context, weight: FontWeight.w700)), Text('${tx.party} • ${tx.method} • ${tx.dateLabel}', style: ApprovedTokens.caption(context))])),
                ApprovedPill(label: tx.statusLabel),
                const SizedBox(width: 10),
                Text('+${formatTrLira(tx.amount)}', style: ApprovedTokens.display(context, size: 14, color: ApprovedTokens.success(context))),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class ConsoleBulkDuesView extends StatefulWidget {
  const ConsoleBulkDuesView({super.key, required this.athletes});
  final List<ApprovedAthleteModel> athletes;
  @override
  State<ConsoleBulkDuesView> createState() => _ConsoleBulkDuesViewState();
}

class _ConsoleBulkDuesViewState extends State<ConsoleBulkDuesView> {
  final _amountCtrl = TextEditingController(text: '1000');
  String _period = 'Ocak 2027';

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final unit = double.tryParse(_amountCtrl.text.replaceAll(',', '.')) ?? 0;
    final total = unit * widget.athletes.length;
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text('Toplu Aidat Oluşturma', style: ApprovedTokens.display(context, size: 19)),
        const SizedBox(height: 12),
        ApprovedCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _period,
                decoration: const InputDecoration(labelText: 'Dönem'),
                items: const [
                  DropdownMenuItem(value: 'Aralık 2026', child: Text('Aralık 2026')),
                  DropdownMenuItem(value: 'Ocak 2027', child: Text('Ocak 2027')),
                  DropdownMenuItem(value: 'Şubat 2027', child: Text('Şubat 2027')),
                ],
                onChanged: (v) => setState(() => _period = v ?? _period),
              ),
              const SizedBox(height: 12),
              TextField(controller: _amountCtrl, keyboardType: TextInputType.number, onChanged: (_) => setState(() {}), decoration: const InputDecoration(labelText: 'Sporcu başı tutar (TL)')),
              const SizedBox(height: 12),
              ApprovedPill(label: '${widget.athletes.length} sporcu × ${formatTrLira(unit)} = ${formatTrLira(total)}'),
              const SizedBox(height: 14),
              ApprovedButton(
                label: 'Tahakkuk Önizlemesini Onayla (Simülasyon)',
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$_period için ${formatTrLira(total)} tahakkuk simüle edildi.'))),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ConsoleIncomeExpensesView extends StatelessWidget {
  const ConsoleIncomeExpensesView({super.key, required this.transactions, required this.onOpenTransaction});
  final List<ApprovedTransactionModel> transactions;
  final ValueChanged<String> onOpenTransaction;

  @override
  Widget build(BuildContext context) {
    final income = transactions.where((t) => t.isIncome).fold<double>(0, (s, t) => s + t.amount);
    final expense = transactions.where((t) => !t.isIncome).fold<double>(0, (s, t) => s + t.amount);
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text('Gelir ve Giderler', style: ApprovedTokens.display(context, size: 19)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(width: 220, child: ApprovedCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Toplam Gelir', style: ApprovedTokens.caption(context)), Text(formatTrLira(income), style: ApprovedTokens.display(context, size: 19, color: ApprovedTokens.success(context)))]))),
            SizedBox(width: 220, child: ApprovedCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Toplam Gider', style: ApprovedTokens.caption(context)), Text(formatTrLira(expense), style: ApprovedTokens.display(context, size: 19, color: ApprovedTokens.danger(context)))]))),
            SizedBox(width: 220, child: ApprovedCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Net Bakiye', style: ApprovedTokens.caption(context)), Text(formatTrLira(income - expense), style: ApprovedTokens.display(context, size: 19))]))),
          ],
        ),
        const SizedBox(height: 12),
        for (final tx in transactions) ...[
          ApprovedCard(
            onTap: () => onOpenTransaction(tx.id),
            child: Row(
              children: [
                Expanded(child: Text('${tx.title} • ${tx.party}', style: ApprovedTokens.body(context, weight: FontWeight.w600))),
                Text('${tx.isIncome ? "+" : "-"}${formatTrLira(tx.amount)}', style: ApprovedTokens.display(context, size: 13.5, color: tx.isIncome ? ApprovedTokens.success(context) : ApprovedTokens.danger(context))),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class ConsoleTransactionDetailView extends StatelessWidget {
  const ConsoleTransactionDetailView({super.key, required this.transaction, required this.onBack});
  final ApprovedTransactionModel? transaction;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final tx = transaction;
    if (tx == null) {
      return ApprovedStateView(icon: Icons.receipt_long_outlined, title: 'İşlem seçilmedi', message: 'Detayları görmek için bir finansal işlem seçin.', actionLabel: 'Tahsilatlara dön', onAction: onBack);
    }
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text('İşlem Detayı — ${tx.id}', style: ApprovedTokens.display(context, size: 19)),
        const SizedBox(height: 12),
        ApprovedCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tx.title, style: ApprovedTokens.body(context, size: 16, weight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text('${tx.isIncome ? "+" : "-"}${formatTrLira(tx.amount)}', style: ApprovedTokens.display(context, size: 26, color: tx.isIncome ? ApprovedTokens.success(context) : ApprovedTokens.danger(context))),
              const SizedBox(height: 10),
              ApprovedPill(label: tx.statusLabel),
              const SizedBox(height: 12),
              Text('Karşı Taraf: ${tx.party}'),
              Text('Ödeme Yöntemi: ${tx.method}'),
              Text('Tarih: ${tx.dateLabel}'),
            ],
          ),
        ),
      ],
    );
  }
}

class ConsoleFinancialReportsView extends StatelessWidget {
  const ConsoleFinancialReportsView({super.key, required this.state});
  final ApprovedViewState state;

  @override
  Widget build(BuildContext context) {
    final pct = state.totalAccrued <= 0 ? 0.0 : state.totalCollected / state.totalAccrued;
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text('Finansal Raporlar (Aralık 2026)', style: ApprovedTokens.display(context, size: 19)),
        const SizedBox(height: 12),
        ApprovedCard(
          child: Row(
            children: [
              ApprovedArcGauge(value: pct, centerValue: '%${(pct * 100).toStringAsFixed(1)}', centerLabel: 'Tahsilat', size: 112, color: ApprovedTokens.success(context)),
              const SizedBox(width: 18),
              Expanded(child: ApprovedBarChart(values: state.collectionTrend, labels: state.trendLabels, height: 150, formatValue: (v) => '${(v / 1000).toStringAsFixed(1)}b')),
            ],
          ),
        ),
      ],
    );
  }
}
