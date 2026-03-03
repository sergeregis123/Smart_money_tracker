import 'package:cloud_firestore/cloud_firestore.dart';

/// Wallet model representing a wallet in Firestore
class Wallet {
  final String id;
  final String name;
  final String type;
  final double balance;
  final DateTime? createdAt;

  Wallet({
    required this.id,
    required this.name,
    required this.type,
    required this.balance,
    this.createdAt,
  });

  /// Create a Wallet from Firestore document
  factory Wallet.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Wallet(
      id: doc.id,
      name: data['name'] ?? 'Unnamed Wallet',
      type: data['type'] ?? 'cash',
      balance: (data['balance'] ?? 0).toDouble(),
      createdAt: _parseDate(data['createdAt']),
    );
  }

  /// Create a Wallet from a Map (for creating new wallets)
  factory Wallet.fromMap(Map<String, dynamic> data, {required String id}) {
    return Wallet(
      id: id,
      name: data['name'] ?? 'Unnamed Wallet',
      type: data['type'] ?? 'cash',
      balance: (data['balance'] ?? 0).toDouble(),
      createdAt: _parseDate(data['createdAt']),
    );
  }

  /// Convert Wallet to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'type': type,
      'balance': balance,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
    };
  }

  /// Parse date from various formats
  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  /// Wallet types
  static const String typeCash = 'cash';
  static const String typeBank = 'bank';
  static const String typeSavings = 'savings';
  static const String typeDeposit = 'deposit';

  /// Check if wallet type is valid
  static bool isValidType(String type) {
    return [typeCash, typeBank, typeSavings, typeDeposit].contains(type);
  }
}
