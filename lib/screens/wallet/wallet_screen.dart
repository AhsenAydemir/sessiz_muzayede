import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_enums.dart';
import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_format.dart';
import '../../models/credit_transaction.dart';
import '../../providers/session_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../services/wallet_service.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/neo_box.dart';

/// Cüzdan: harcanabilir ve bloke kredi + tüm kredi hareketleri.
class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  late final Stream<List<CreditTransaction>> _txs;
  late final String _uid;

  @override
  void initState() {
    super.initState();
    _uid = context.read<SessionProvider>().uid ?? '';
    // Sadece okuma: servis doğrudan kullanılabilir (rule.txt A5)
    _txs = context.read<WalletService>().watchTransactions(_uid);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final wallet = context.watch<WalletProvider>().wallet;
    return Scaffold(
      appBar: AppBar(title: const Text('Cüzdan')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: StreamBuilder<List<CreditTransaction>>(
            stream: _txs,
            builder: (context, snapshot) {
              return ListView(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md + 4, 0, AppSpacing.md + 4, AppSpacing.xl),
                children: [
                  NeoBox(
                    color: AppColors.yellow,
                    shadow: 5,
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Harcanabilir kredi',
                            style: TextStyle(
                                color: AppColors.ink, fontWeight: FontWeight.w600)),
                        Text(
                          wallet == null ? '–' : '${wallet.balance}',
                          style: theme.textTheme.displayMedium?.copyWith(
                              color: AppColors.ink, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          wallet == null
                              ? ''
                              : '${wallet.blocked} kredi devam eden anlaşmalarda bloke',
                          style: const TextStyle(color: AppColors.ink),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        const Text(
                          'Her görüşme 1 saat. Öğrettikçe kazanır, öğrendikçe '
                          'harcarsın; kaç kredi olduğunu teklifler belirler.',
                          style: TextStyle(color: AppColors.ink, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('Hareketler', style: theme.textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.sm),
                  ..._txList(context, snapshot),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _txList(
      BuildContext context, AsyncSnapshot<List<CreditTransaction>> snapshot) {
    if (snapshot.hasError) {
      return [const ErrorView(message: 'Hareketler yüklenemedi.')];
    }
    if (!snapshot.hasData) return [const LoadingView()];
    final txs = snapshot.data!;
    if (txs.isEmpty) {
      return [
        const EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'Henüz hareket yok',
          message: 'Kredi kazandıkça ve harcadıkça burada görünür.',
        ),
      ];
    }
    return [
      for (final t in txs)
        Card(
          child: _TxTile(tx: t, uid: _uid),
        ),
    ];
  }
}

/// Bakan kişiye göre hareket satırı: işaret, renk ve açıklama.
class _TxTile extends StatelessWidget {
  const _TxTile({required this.tx, required this.uid});

  final CreditTransaction tx;
  final String uid;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (IconData icon, String label, String amount, Color? color) = switch (tx.type) {
      TxType.welcome => (Icons.card_giftcard, 'Hoş geldin kredisi', '+${tx.amount}', Colors.green.shade700),
      TxType.block => (Icons.lock_outline, 'Bloke edildi', '−${tx.amount}', null),
      TxType.refund => (Icons.undo, 'İade edildi', '+${tx.amount}', Colors.green.shade700),
      TxType.transfer => tx.toUid == uid
          ? (Icons.south_west, 'Kazanıldı', '+${tx.amount}', Colors.green.shade700)
          : (Icons.north_east, 'Blokeden aktarıldı', '${tx.amount}', null),
    };
    return ListTile(
      leading: Icon(icon),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(
        '${tx.description}\n${formatDateTime(tx.createdAt)}',
        maxLines: 3,
      ),
      isThreeLine: true,
      trailing: Text(
        amount,
        style: theme.textTheme.titleLarge?.copyWith(color: color),
      ),
      onTap: tx.agreementId == null
          ? null
          : () => context.push(RoutePaths.agreementDetailPath(tx.agreementId!)),
    );
  }
}
