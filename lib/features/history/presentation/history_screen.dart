import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/services/api_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/providers/auth_provider.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<dynamic> transactions = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final phone = context.read<AuthProvider>().phone;
    if (phone == null) return;
    setState(() => isLoading = true);
    try {
      final data = await ApiService.getTransactions(phone);
      setState(() {
        transactions = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Historique')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Historique des transactions', style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text('Toutes vos opérations récentes sont affichées ici.', style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 18),
                  Expanded(
                    child: ListView.separated(
                      itemCount: transactions.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final tx = transactions[index];
                        final isDebit = tx['type'] == 'debit';
                        return Container(
                          decoration: BoxDecoration(
                            color: AppTheme.surface,
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 16, offset: const Offset(0, 10)),
                            ],
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(18),
                            leading: CircleAvatar(
                              radius: 24,
                              backgroundColor: isDebit ? Colors.red.shade100 : Colors.green.shade100,
                              child: Icon(isDebit ? Icons.arrow_upward : Icons.arrow_downward, color: isDebit ? Colors.red : Colors.green),
                            ),
                            title: Text(tx['description'] ?? 'Transaction', style: const TextStyle(fontWeight: FontWeight.w700)),
                            subtitle: Text(tx['date'] ?? '', style: TextStyle(color: Colors.grey.shade600)),
                            trailing: Text('${tx['amount'] ?? 0} XOF', style: TextStyle(color: isDebit ? Colors.red : Colors.green, fontWeight: FontWeight.bold)),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
