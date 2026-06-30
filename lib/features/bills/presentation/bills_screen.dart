import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/services/api_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/bill.dart';
import '../../auth/providers/auth_provider.dart';

class BillsScreen extends StatefulWidget {
  const BillsScreen({super.key});

  @override
  State<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends State<BillsScreen> {
  List<Bill> bills = [];
  bool isLoading = true;
  String? errorMessage;
  String? paymentMessage;

  @override
  void initState() {
    super.initState();
    _loadBills();
  }

  Future<void> _loadBills() async {
    final phone = context.read<AuthProvider>().phone;
    if (phone == null) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
      paymentMessage = null;
    });

    try {
      bills = await ApiService.getBills(phone);
    } catch (e) {
      errorMessage = 'Impossible de récupérer les factures';
      bills = Bill.sampleBills();
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _payBill(Bill bill) async {
    final phone = context.read<AuthProvider>().phone;
    if (phone == null) return;

    setState(() {
      isLoading = true;
      paymentMessage = null;
    });

    try {
      await ApiService.payBill(phone: phone, billId: bill.id, amount: bill.amount);
      setState(() {
        paymentMessage = 'Facture ${bill.name} payée avec succès';
        bills.removeWhere((item) => item.id == bill.id);
      });
    } catch (e) {
      setState(() {
        paymentMessage = 'Le paiement a échoué. Vérifiez votre connexion.';
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Factures')),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Factures à régler', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text('Règle tes factures en un clic pour éviter les pénalités.', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 20),
            if (isLoading)
              const Expanded(child: Center(child: CircularProgressIndicator()))
            else ...[
              if (paymentMessage != null) ...[
                Text(paymentMessage!, style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w600)),
                const SizedBox(height: 16),
              ],
              if (errorMessage != null) ...[
                Text(errorMessage!, style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w600)),
                const SizedBox(height: 16),
              ],
              Expanded(
                child: ListView.separated(
                  itemCount: bills.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final bill = bills[index];
                    return Container(
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 16, offset: const Offset(0, 10)),
                        ],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(18),
                        leading: CircleAvatar(backgroundColor: AppTheme.secondary.withOpacity(0.16), child: const Icon(Icons.receipt_long, color: AppTheme.secondary)),
                        title: Text(bill.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 6),
                            Text('Montant à payer', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                            Text('${bill.amountString}', style: const TextStyle(fontWeight: FontWeight.w600)),
                          ],
                        ),
                        trailing: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: AppTheme.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(bill.due, style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w600, fontSize: 12)),
                            ),
                            const SizedBox(height: 10),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                              onPressed: () => _payBill(bill),
                              child: const Text('Payer'),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
