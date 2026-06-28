import 'package:intl/intl.dart';

class Transaction {
  final int id;
  final String title;
  final double amount;
  final String type; // 'income' atau 'expense'
  final String category;
  final DateTime date;
  final String? note;

  Transaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    this.note,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      title: json['title'],
      amount: double.tryParse(json['amount'].toString()) ?? 0.0,
      type: json['type'],
      category: json['category'],
      date: DateTime.parse(json['date'].toString()),
      note: json['note'],
    );
  }

  bool get isExpense => type == 'expense';
  bool get isIncome => type == 'income';
  
  String get formattedAmount {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }
}