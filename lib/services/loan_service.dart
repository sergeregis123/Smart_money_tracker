import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:budjet_traker/models/loan_model.dart';

class LoanService {
  final CollectionReference _loansCollection = FirebaseFirestore.instance
      .collection('loans');

  /// Get all loans as a stream
  Stream<List<Loan>> getAllLoans() {
    return _loansCollection
        .orderBy('loanDate', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Loan.fromDocument(doc)).toList(),
        );
  }

  /// Get all loans once
  Future<List<Loan>> getAllLoansOnce() async {
    final snapshot = await _loansCollection
        .orderBy('loanDate', descending: true)
        .get();
    return snapshot.docs.map((doc) => Loan.fromDocument(doc)).toList();
  }

  /// Get loans given (money you lent) as stream
  /// Note: Uses client-side filtering to handle loans without type field
  Stream<List<Loan>> getLoansGiven() {
    return _loansCollection
        .orderBy('loanDate', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Loan.fromDocument(doc))
              .where((loan) => loan.isLent)
              .toList(),
        );
  }

  /// Get borrowed loans (money you owe) as stream
  /// Note: Uses client-side filtering to handle loans without type field
  Stream<List<Loan>> getBorrowedLoans() {
    return _loansCollection
        .orderBy('loanDate', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Loan.fromDocument(doc))
              .where((loan) => loan.isBorrowed)
              .toList(),
        );
  }

  /// Get pending loans only
  Stream<List<Loan>> getPendingLoans() {
    return _loansCollection
        .where('status', whereIn: ['pending', 'partial'])
        .orderBy('loanDate', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Loan.fromDocument(doc)).toList(),
        );
  }

  /// Get paid loans only
  Stream<List<Loan>> getPaidLoans() {
    return _loansCollection
        .where('status', isEqualTo: 'paid')
        .orderBy('loanDate', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Loan.fromDocument(doc)).toList(),
        );
  }

  /// Get a single loan by ID
  Future<Loan?> getLoanById(String loanId) async {
    final doc = await _loansCollection.doc(loanId).get();
    if (doc.exists) {
      return Loan.fromDocument(doc);
    }
    return null;
  }

  /// Create a new loan (lent or borrowed)
  Future<void> createLoan({
    required String personName,
    required double amount,
    required String type, // 'lent' or 'borrowed'
    DateTime? loanDate,
    DateTime? dueDate,
    String? phoneNumber,
    String? note,
  }) async {
    await _loansCollection.add({
      'personName': personName,
      'amount': amount,
      'paidAmount': 0.0,
      'loanDate':
          loanDate?.toIso8601String() ?? DateTime.now().toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'phoneNumber': phoneNumber,
      'note': note,
      'status': 'pending',
      'type': type,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Update a loan
  Future<void> updateLoan({
    required String loanId,
    String? personName,
    double? amount,
    DateTime? loanDate,
    DateTime? dueDate,
    String? phoneNumber,
    String? note,
    String? status,
    double? paidAmount,
    String? type,
  }) async {
    final Map<String, dynamic> updates = {};

    if (personName != null) updates['personName'] = personName;
    if (amount != null) updates['amount'] = amount;
    if (loanDate != null) updates['loanDate'] = loanDate.toIso8601String();
    if (dueDate != null) updates['dueDate'] = dueDate.toIso8601String();
    if (phoneNumber != null) updates['phoneNumber'] = phoneNumber;
    if (note != null) updates['note'] = note;
    if (status != null) updates['status'] = status;
    if (paidAmount != null) updates['paidAmount'] = paidAmount;
    if (type != null) updates['type'] = type;

    await _loansCollection.doc(loanId).update(updates);
  }

  /// Record a payment for a loan
  Future<void> recordPayment({
    required String loanId,
    required double paymentAmount,
  }) async {
    final loan = await getLoanById(loanId);
    if (loan == null) return;

    final newPaidAmount = loan.paidAmount + paymentAmount;
    String status = 'partial';

    if (newPaidAmount >= loan.amount) {
      status = 'paid';
    }

    await _loansCollection.doc(loanId).update({
      'paidAmount': newPaidAmount,
      'status': status,
    });
  }

  /// Delete a loan
  Future<void> deleteLoan(String loanId) async {
    await _loansCollection.doc(loanId).delete();
  }

  /// Get total remaining loans given amount
  Future<double> getTotalLoansGiven() async {
    final loans = await getAllLoansOnce();
    double total = 0.0;
    for (final loan in loans) {
      if (loan.isLent && loan.status != 'paid') {
        total += loan.remainingAmount;
      }
    }
    return total;
  }

  /// Get total remaining borrowed amount
  Future<double> getTotalBorrowed() async {
    final loans = await getAllLoansOnce();
    double total = 0.0;
    for (final loan in loans) {
      if (loan.isBorrowed && loan.status != 'paid') {
        total += loan.remainingAmount;
      }
    }
    return total;
  }

  /// Get total remaining loans amount (lent - borrowed)
  Future<double> getTotalRemainingLoans() async {
    final loansGiven = await getTotalLoansGiven();
    final borrowed = await getTotalBorrowed();
    return loansGiven - borrowed;
  }

  /// Get total pending loans count
  Future<int> getPendingLoansCount() async {
    final loans = await getAllLoansOnce();
    int count = 0;
    for (final loan in loans) {
      if (loan.isPending) {
        count++;
      }
    }
    return count;
  }
}
