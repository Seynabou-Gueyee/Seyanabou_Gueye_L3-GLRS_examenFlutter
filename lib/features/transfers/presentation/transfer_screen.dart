import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/services/api_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/providers/auth_provider.dart';

class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  final phoneController = TextEditingController();
  final amountController = TextEditingController();
  bool isLoading = false;
  String? message;

  Future<void> _submit() async {
    final phone = context.read<AuthProvider>().phone;
    if (phone == null) return;

    setState(() {
      isLoading = true;
      message = null;
    });

    try {
      await ApiService.transferMoney(
        senderPhone: phone,
        receiverPhone: phoneController.text.trim(),
        amount: double.tryParse(amountController.text.trim()) ?? 0,
      );
      setState(() {
        message = 'Transfert effectué avec succès';
      });
    } catch (e) {
      setState(() {
        message = 'Échec du transfert';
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
      appBar: AppBar(title: const Text('Transfert')), 
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Envoyer de l’argent', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text('Remplissez les détails ci-dessous pour effectuer un transfert sécurisé.', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 22),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    TextField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Numéro du destinataire',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: amountController,
                      decoration: const InputDecoration(
                        labelText: 'Montant (XOF)',
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _submit,
                        child: isLoading
                            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Text('Envoyer le paiement'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: 18),
              Text(message!, style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w600)),
            ],
          ],
        ),
      ),
    );
  }
}
