import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddScreen extends StatefulWidget {
  const AddScreen({super.key});

  @override
  State<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends State<AddScreen> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  String _type = "expense"; // default type
  String? _selectedWalletId;
  List<QueryDocumentSnapshot> _wallets = [];

  @override
  void initState() {
    super.initState();
    _fetchWallets();
  }

  Future<void> _fetchWallets() async {
    final snapshot = await FirebaseFirestore.instance
        .collection("wallets")
        .get();
    setState(() {
      _wallets = snapshot.docs;
      if (_wallets.isNotEmpty) {
        _selectedWalletId = _wallets.first.id;
      }
    });
  }

  Future<void> _saveTransaction() async {
    if (_amountController.text.isEmpty || _categoryController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all required fields")),
      );
      return;
    }

    if (_selectedWalletId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please create a wallet first")),
      );
      return;
    }

    try {
      double amount = double.parse(_amountController.text);

      // Get current wallet balance
      final walletDoc = await FirebaseFirestore.instance
          .collection("wallets")
          .doc(_selectedWalletId)
          .get();
      double currentBalance = walletDoc.data()?["balance"]?.toDouble() ?? 0;
      double newBalance = _type == "income"
          ? currentBalance + amount
          : currentBalance - amount;

      WriteBatch batch = FirebaseFirestore.instance.batch();

      // Add transaction
      DocumentReference transactionDoc = FirebaseFirestore.instance
          .collection("transactions")
          .doc();
      batch.set(transactionDoc, {
        "amount": amount,
        "category": _categoryController.text,
        "note": _noteController.text,
        "type": _type,
        "walletId": _selectedWalletId,
        "date": DateTime.now().toIso8601String(),
        "createdAt": FieldValue.serverTimestamp(),
        "userId": "userId123",
      });

      // Update wallet balance
      batch.update(
        FirebaseFirestore.instance.collection("wallets").doc(_selectedWalletId),
        {"balance": newBalance},
      );

      await batch.commit();

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("✅ Transaction saved!")));

      _amountController.clear();
      _categoryController.clear();
      _noteController.clear();
      setState(() => _type = "expense");
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("❌ Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Transaction"),
        backgroundColor: Colors.green,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Amount",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _categoryController,
              decoration: const InputDecoration(
                labelText: "Category",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: "Note (optional)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // Wallet Selector
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("wallets")
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const CircularProgressIndicator();
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      "No wallets available. Please create a wallet first.",
                    ),
                  );
                }

                final wallets = snapshot.data!.docs;
                if (_selectedWalletId == null ||
                    !wallets.any((w) => w.id == _selectedWalletId)) {
                  _selectedWalletId = wallets.first.id;
                }

                return DropdownButtonFormField<String>(
                  initialValue: _selectedWalletId,
                  decoration: const InputDecoration(
                    labelText: "Select Wallet",
                    border: OutlineInputBorder(),
                  ),
                  items: wallets.map((wallet) {
                    var data = wallet.data() as Map<String, dynamic>;
                    return DropdownMenuItem<String>(
                      value: wallet.id,
                      child: Text("${data['name']} (RWF ${data['balance']})"),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedWalletId = value;
                    });
                  },
                );
              },
            ),

            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ChoiceChip(
                  label: const Text("Expense"),
                  selected: _type == "expense",
                  onSelected: (_) => setState(() => _type = "expense"),
                  selectedColor: Colors.redAccent,
                ),
                const SizedBox(width: 12),
                ChoiceChip(
                  label: const Text("Income"),
                  selected: _type == "income",
                  onSelected: (_) => setState(() => _type = "income"),
                  selectedColor: Colors.green,
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _saveTransaction,
              icon: const Icon(Icons.save),
              label: const Text("Save Transaction"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
