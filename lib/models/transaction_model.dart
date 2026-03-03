import 'package:cloud_firestore/cloud_firestore.dart';

/// Transaction model representing a transaction in Firestore
class Transaction {
  final String id;
  final double amount;
  final String category;
  final String? note;
  final String type; // 'income' or 'expense'
  final String walletId;
  final DateTime? date;
  final DateTime? createdAt;

  Transaction({
    required this.id,
    required this.amount,
    required this.category,
    this.note,
    required this.type,
    required this.walletId,
    this.date,
    this.createdAt,
  });

  /// Create a Transaction from Firestore document
  factory Transaction.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Transaction(
      id: doc.id,
      amount: (data['amount'] ?? 0).toDouble(),
      category: data['category'] ?? 'Transaction',
      note: data['note'],
      type: data['type'] ?? 'expense',
      walletId: data['walletId'] ?? '',
      date: _parseDate(data['date']),
      createdAt: _parseDate(data['createdAt']),
    );
  }

  /// Create a Transaction from a Map (for creating new transactions)
  factory Transaction.fromMap(Map<String, dynamic> data, {required String id}) {
    return Transaction(
      id: id,
      amount: (data['amount'] ?? 0).toDouble(),
      category: data['category'] ?? 'Transaction',
      note: data['note'],
      type: data['type'] ?? 'expense',
      walletId: data['walletId'] ?? '',
      date: _parseDate(data['date']),
      createdAt: _parseDate(data['createdAt']),
    );
  }

  /// Convert Transaction to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'amount': amount,
      'category': category,
      'note': note,
      'type': type,
      'walletId': walletId,
      'date': date?.toIso8601String(),
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  /// Parse date from various formats
  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  /// Transaction types
  static const String typeIncome = 'income';
  static const String typeExpense = 'expense';

  /// Check if transaction is income
  bool get isIncome => type == typeIncome;

  /// Check if transaction is expense
  bool get isExpense => type == typeExpense;

  /// Get signed amount (positive for income, negative for expense)
  double get signedAmount => isIncome ? amount : -amount;
}
