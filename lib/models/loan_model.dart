import 'package:cloud_firestore/cloud_firestore.dart';

/// Loan model representing money lent to someone or borrowed from someone
class Loan {
  final String id;
  final String personName;
  final double amount;
  final double paidAmount;
  final DateTime? loanDate;
  final DateTime? dueDate;
  final String? phoneNumber;
  final String? note;
  final String status; // 'pending', 'paid', 'partial'
  final String type; // 'lent' = money you gave, 'borrowed' = money you owe
  final DateTime? createdAt;

  Loan({
    required this.id,
    required this.personName,
    required this.amount,
    this.paidAmount = 0,
    this.loanDate,
    this.dueDate,
    this.phoneNumber,
    this.note,
    this.status = 'pending',
    this.type = 'lent',
    this.createdAt,
  });

  /// Get remaining amount to be paid/received
  double get remainingAmount => amount - paidAmount;

  /// Check if loan is fully paid
  bool get isFullyPaid => paidAmount >= amount;

  /// Get payment progress percentage
  double get paymentProgress =>
      amount > 0 ? (paidAmount / amount).clamp(0.0, 1.0) : 0.0;

  /// Create a Loan from Firestore document
  factory Loan.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Loan(
      id: doc.id,
      personName: data['personName'] ?? '',
      amount: (data['amount'] ?? 0).toDouble(),
      paidAmount: (data['paidAmount'] ?? 0).toDouble(),
      loanDate: _parseDate(data['loanDate']),
      dueDate: _parseDate(data['dueDate']),
      phoneNumber: data['phoneNumber'],
      note: data['note'],
      status: data['status'] ?? 'pending',
      type: data['type'] ?? 'lent',
      createdAt: _parseDate(data['createdAt']),
    );
  }

  /// Create a Loan from a Map
  factory Loan.fromMap(Map<String, dynamic> data, {required String id}) {
    return Loan(
      id: id,
      personName: data['personName'] ?? '',
      amount: (data['amount'] ?? 0).toDouble(),
      paidAmount: (data['paidAmount'] ?? 0).toDouble(),
      loanDate: _parseDate(data['loanDate']),
      dueDate: _parseDate(data['dueDate']),
      phoneNumber: data['phoneNumber'],
      note: data['note'],
      status: data['status'] ?? 'pending',
      type: data['type'] ?? 'lent',
      createdAt: _parseDate(data['createdAt']),
    );
  }

  /// Convert Loan to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'personName': personName,
      'amount': amount,
      'paidAmount': paidAmount,
      'loanDate': loanDate?.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'phoneNumber': phoneNumber,
      'note': note,
      'status': status,
      'type': type,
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

  /// Loan type constants
  static const String typeLent = 'lent';
  static const String typeBorrowed = 'borrowed';

  /// Loan status constants
  static const String statusPending = 'pending';
  static const String statusPaid = 'paid';
  static const String statusPartial = 'partial';

  /// Check if loan is pending
  bool get isPending => status == statusPending || status == statusPartial;

  /// Check if loan is paid
  bool get isPaid => status == statusPaid || isFullyPaid;

  /// Check if this is money lent to someone
  bool get isLent => type == typeLent;

  /// Check if this is money borrowed from someone
  bool get isBorrowed => type == typeBorrowed;
}
