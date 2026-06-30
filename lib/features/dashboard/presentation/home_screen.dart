import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/services/api_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/providers/auth_provider.dart';
import '../../bills/presentation/bills_screen.dart';
import '../../history/presentation/history_screen.dart';
import '../../transfers/presentation/transfer_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, dynamic>? balanceData;
  List<dynamic> transactions = [];
  bool isLoading = true;
  bool _isBalanceHidden = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final phone = context.read<AuthProvider>().phone;
    if (phone == null) return;
    setState(() => isLoading = true);
    try {
      final balance = await ApiService.getBalance(phone);
      final txs = await ApiService.getTransactions(phone);
      setState(() {
        balanceData = balance;
        transactions = txs;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final balance = balanceData?['balance'] ?? 0;
    final balanceString = NumberFormat.currency(locale: 'fr_FR', symbol: 'XOF', decimalDigits: 0).format(balance);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await auth.logout();
            },
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Bonjour, utilisateur', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.black87)),
                    const SizedBox(height: 6),
                    Text('Votre portefeuille est prêt.', style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: 24),
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [AppTheme.primary, AppTheme.secondary]),
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(color: AppTheme.primary.withOpacity(0.18), blurRadius: 18, offset: const Offset(0, 12)),
                        ],
                      ),
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Solde disponible', style: TextStyle(color: Colors.white70)),
                              IconButton(
                                padding: EdgeInsets.zero,
                                icon: Icon(
                                  _isBalanceHidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                  color: Colors.white70,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _isBalanceHidden = !_isBalanceHidden;
                                  });
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _isBalanceHidden ? '••••••' : balanceString,
                            style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              _pill(label: 'Gagnez +2.3%', icon: Icons.trending_up, color: Colors.white24),
                              const SizedBox(width: 10),
                              _pill(label: 'Issue reçues', icon: Icons.receipt_long, color: Colors.white24),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        _featureCard(icon: Icons.send, label: 'Transférer', onTap: () => _openScreen(const TransferScreen())),
                        const SizedBox(width: 16),
                        _featureCard(icon: Icons.receipt_long, label: 'Factures', onTap: () => _openScreen(const BillsScreen())),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        _featureCard(icon: Icons.history, label: 'Historique', onTap: () => _openScreen(const HistoryScreen())),
                        const SizedBox(width: 16),
                        _featureCard(icon: Icons.pie_chart, label: 'Statistiques', onTap: () {}),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text('Dernières opérations', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    if (transactions.isEmpty)
                      const Center(child: Text('Aucune transaction récente.', style: TextStyle(color: Colors.black54)))
                    else
                      Column(
                        children: transactions.take(5).map((tx) {
                          final isDebit = tx['type'] == 'debit';
                          return _transactionTile(tx, isDebit);
                        }).toList(),
                      ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _pill({required String label, required IconData icon, required Color color}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: Colors.white),
            const SizedBox(width: 8),
            Flexible(child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600))),
          ],
        ),
      ),
    );
  }

  Widget _featureCard({required IconData icon, required String label, required VoidCallback onTap}) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 130,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 18, offset: const Offset(0, 8)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(backgroundColor: AppTheme.primary.withOpacity(0.12), child: Icon(icon, color: AppTheme.primary)),
              const Spacer(),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 6),
              Text('Plus', style: TextStyle(color: Colors.grey.shade600)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _transactionTile(Map<String, dynamic> tx, bool isDebit) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 16, offset: const Offset(0, 10)),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: isDebit ? Colors.red.shade100 : Colors.green.shade100,
            child: Icon(isDebit ? Icons.arrow_upward : Icons.arrow_downward, color: isDebit ? Colors.red : Colors.green),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tx['description'] ?? 'Transaction', style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(tx['date'] ?? '', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
              ],
            ),
          ),
          Text('${tx['amount'] ?? 0} XOF', style: TextStyle(color: isDebit ? Colors.red : Colors.green, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _openScreen(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }
}
