import 'package:cloud_firestore/cloud_firestore.dart' as fs;
import 'package:budjet_traker/models/transaction_model.dart';

/// Service class for centralized transaction operations
class TransactionService {
  final fs.FirebaseFirestore _firestore = fs.FirebaseFirestore.instance;

  /// Get reference to transactions collection (raw, without converter)
  fs.CollectionReference get _transactionsCollection {
    return _firestore.collection("transactions");
  }

  /// Get all transactions as a stream
  Stream<List<Transaction>> getAllTransactions() {
    return _transactionsCollection
        .orderBy("createdAt", descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return Transaction.fromMap(data, id: doc.id);
          }).toList(),
        );
  }

  /// Get all transactions once (non-stream)
  Future<List<Transaction>> getAllTransactionsOnce() async {
    final snapshot = await _transactionsCollection
        .orderBy("createdAt", descending: true)
        .get();
    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return Transaction.fromMap(data, id: doc.id);
    }).toList();
  }

  /// Get transactions for a specific wallet
  Stream<List<Transaction>> getTransactionsByWallet(String walletId) {
    return _transactionsCollection
        .where("walletId", isEqualTo: walletId)
        .orderBy("createdAt", descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return Transaction.fromMap(data, id: doc.id);
          }).toList(),
        );
  }

  /// Get transactions for a specific wallet once
  Future<List<Transaction>> getTransactionsByWalletOnce(String walletId) async {
    final snapshot = await _transactionsCollection
        .where("walletId", isEqualTo: walletId)
        .orderBy("createdAt", descending: true)
        .get();
    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return Transaction.fromMap(data, id: doc.id);
    }).toList();
  }

  /// Get transactions for multiple wallets (by wallet IDs)
  Stream<List<Transaction>> getTransactionsByWalletIds(List<String> walletIds) {
    if (walletIds.isEmpty) {
      return Stream.value([]);
    }
    return getAllTransactions().map((transactions) {
      return transactions
          .where((tx) => walletIds.contains(tx.walletId))
          .toList();
    });
  }

  /// Get transaction by ID
  Future<Transaction?> getTransactionById(String transactionId) async {
    final doc = await _transactionsCollection.doc(transactionId).get();
    if (!doc.exists) return null;
    final data = doc.data() as Map<String, dynamic>;
    return Transaction.fromMap(data, id: doc.id);
  }

  /// Add a new transaction and update wallet balance
  Future<String> addTransaction({
    required String walletId,
    required double amount,
    required String category,
    required String type,
    String? note,
    DateTime? date,
  }) async {
    // Get wallet data for balance update
    final walletDoc = await _firestore
        .collection("wallets")
        .doc(walletId)
        .get();

    if (!walletDoc.exists) {
      throw WalletNotFoundException();
    }

    final walletData = walletDoc.data() as Map<String, dynamic>;
    double currentBalance = walletData["balance"]?.toDouble() ?? 0;

    // Calculate new balance
    double newBalance = type == Transaction.typeIncome
        ? currentBalance + amount
        : currentBalance - amount;

    // Run both operations in a batch
    fs.WriteBatch batch = _firestore.batch();

    // Add transaction
    fs.DocumentReference transactionRef = _transactionsCollection.doc();
    Transaction transaction = Transaction(
      id: transactionRef.id,
      amount: amount,
      category: category,
      note: note,
      type: type,
      walletId: walletId,
      date: date ?? DateTime.now(),
      createdAt: null,
    );
    batch.set(transactionRef, transaction.toMap());

    // Update wallet balance
    fs.DocumentReference walletRef = _firestore
        .collection("wallets")
        .doc(walletId);
    batch.update(walletRef, {"balance": newBalance});

    await batch.commit();
    return transactionRef.id;
  }

  /// Delete a transaction and update wallet balance
  Future<void> deleteTransaction({
    required String transactionId,
    required String walletId,
    required double amount,
    required bool isIncome,
  }) async {
    // Get wallet data for balance update
    final walletDoc = await _firestore
        .collection("wallets")
        .doc(walletId)
        .get();

    if (walletDoc.exists) {
      final walletData = walletDoc.data() as Map<String, dynamic>;
      double currentBalance = walletData["balance"]?.toDouble() ?? 0;
      double newBalance = isIncome
          ? currentBalance - amount
          : currentBalance + amount;

      fs.WriteBatch batch = _firestore.batch();

      batch.delete(_transactionsCollection.doc(transactionId));

      batch.update(_firestore.collection("wallets").doc(walletId), {
        "balance": newBalance,
      });

      await batch.commit();
    } else {
      // Just delete the transaction if wallet doesn't exist
      await _transactionsCollection.doc(transactionId).delete();
    }
  }

  /// Get transaction count for a wallet
  Future<int> getTransactionCount(String walletId) async {
    final snapshot = await _transactionsCollection
        .where("walletId", isEqualTo: walletId)
        .get();
    return snapshot.docs.length;
  }

  /// Get transaction count as stream
  Stream<int> getTransactionCountStream(String walletId) {
    return _transactionsCollection
        .where("walletId", isEqualTo: walletId)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  /// Get total income
  Future<double> getTotalIncome() async {
    final transactions = await getAllTransactionsOnce();
    double sum = 0.0;
    for (final tx in transactions) {
      if (tx.isIncome) {
        sum += tx.amount;
      }
    }
    return sum;
  }

  /// Get total income as stream
  Stream<double> getTotalIncomeStream() {
    return getAllTransactions().map((transactions) {
      double sum = 0.0;
      for (final tx in transactions) {
        if (tx.isIncome) {
          sum += tx.amount;
        }
      }
      return sum;
    });
  }

  /// Get total expenses
  Future<double> getTotalExpenses() async {
    final transactions = await getAllTransactionsOnce();
    double sum = 0.0;
    for (final tx in transactions) {
      if (tx.isExpense) {
        sum += tx.amount;
      }
    }
    return sum;
  }

  /// Get total expenses as stream
  Stream<double> getTotalExpensesStream() {
    return getAllTransactions().map((transactions) {
      double sum = 0.0;
      for (final tx in transactions) {
        if (tx.isExpense) {
          sum += tx.amount;
        }
      }
      return sum;
    });
  }
}

/// Exception thrown when a wallet is not found
class WalletNotFoundException implements Exception {
  @override
  String toString() => 'Wallet not found';
}
