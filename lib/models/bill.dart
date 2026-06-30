class Bill {
  final String id;
  final String name;
  final double amount;
  final String due;

  Bill({required this.id, required this.name, required this.amount, required this.due});

  String get amountString => '${amount.toStringAsFixed(0)} XOF';

  factory Bill.fromJson(Map<String, dynamic> json) {
    return Bill(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Facture',
      amount: (json['amount'] is num) ? (json['amount'] as num).toDouble() : double.tryParse(json['amount'].toString()) ?? 0,
      due: json['due']?.toString() ?? '',
    );
  }

  static List<Bill> sampleBills() {
    return [
      Bill(id: '1', name: 'SENELEC', amount: 12500, due: '3 jours'),
      Bill(id: '2', name: 'WOYAFAL', amount: 8200, due: '7 jours'),
      Bill(id: '3', name: 'RAPIDO', amount: 4300, due: 'Aujourd’hui'),
    ];
  }
}
