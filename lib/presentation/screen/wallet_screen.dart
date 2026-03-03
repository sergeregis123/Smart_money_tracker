import 'package:flutter/material.dart';
import 'package:budjet_traker/services/wallet_service.dart';
import 'package:budjet_traker/services/transaction_service.dart';
import 'package:budjet_traker/services/loan_service.dart';
import 'package:budjet_traker/models/wallet_model.dart';
import 'package:budjet_traker/models/loan_model.dart';
import 'package:budjet_traker/models/transaction_model.dart' as tx;
import 'package:budjet_traker/utils/theme_provider.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  String? _expandedWalletId;
  bool _isLinking = false;

  final WalletService _walletService = WalletService();
  final TransactionService _transactionService = TransactionService();
  final LoanService _loanService = LoanService();

  String _formatNumber(double number) {
    return number
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
  }

  Future<void> _linkTransactionsToWallets() async {
    if (!mounted) return;

    setState(() {
      _isLinking = true;
    });

    try {
      final wallets = await _walletService.getAllWalletsOnce();

      if (wallets.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("No wallets found. Create a wallet first."),
            ),
          );
        }
        return;
      }

      final defaultWalletId = wallets.first.id;

      final linkedCount = await _walletService.linkTransactionsToWallet(
        defaultWalletId,
      );

      if (mounted) {
        if (linkedCount > 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("$linkedCount transactions linked to wallet!"),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("All transactions already have walletId."),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLinking = false;
        });
      }
    }
  }

  /// Show tip dialog when user clicks on arrow icon
  void _showTipsDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: const [
              Icon(Icons.lightbulb, color: Colors.amber),
              SizedBox(width: 8),
              Text("Wallet Tips"),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTipItem(
                  icon: Icons.account_balance_wallet,
                  title: "Organize Your Wallets",
                  description:
                      "Use different wallets for different purposes - Cash for daily expenses, Bank for savings, etc.",
                ),
                const SizedBox(height: 12),
                _buildTipItem(
                  icon: Icons.link,
                  title: "Link Transactions",
                  description:
                      "Use the link icon to automatically link unassigned transactions to your wallets.",
                ),
                const SizedBox(height: 12),
                _buildTipItem(
                  icon: Icons.expand_more,
                  title: "View Transactions",
                  description:
                      "Tap the arrow icon on any wallet to see all transactions for that wallet.",
                ),
                const SizedBox(height: 12),
                _buildTipItem(
                  icon: Icons.add_circle,
                  title: "Add Transactions",
                  description:
                      "Tap the + button to add income or expenses to your wallets.",
                ),
              ],
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text("Got it!"),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTipItem({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.green, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = ThemeProvider();

    return AnimatedBuilder(
      animation: themeProvider,
      builder: (context, child) {
        final isDark = themeProvider.isDarkMode;

        return Scaffold(
          backgroundColor: isDark ? Colors.grey[900] : Colors.grey[100],
          appBar: AppBar(
            leading: IconButton(
              icon: Icon(
                Icons.lightbulb_outline,
                color: isDark ? Colors.white : Colors.black,
              ),
              onPressed: _showTipsDialog,
              tooltip: "Wallet Tips",
            ),
            title: Text(
              "Wallet",
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
            ),
            centerTitle: true,
            backgroundColor: isDark ? Colors.grey[850] : Colors.white,
            actions: [
              _isLinking
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : IconButton(
                      icon: Icon(
                        Icons.link,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                      onPressed: _linkTransactionsToWallets,
                      tooltip: "Link transactions to wallets",
                    ),
              Icon(
                Icons.notifications_none,
                color: isDark ? Colors.white : Colors.black,
              ),
              const SizedBox(width: 16),
            ],
          ),
          body: StreamBuilder<List<Wallet>>(
            stream: _walletService.getAllWallets(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.account_balance_wallet,
                        size: 64,
                        color: isDark ? Colors.grey[500] : Colors.grey,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "No wallets yet",
                        style: TextStyle(
                          fontSize: 18,
                          color: isDark ? Colors.grey[400] : Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton.icon(
                        onPressed: () => _showAddWalletDialog(context),
                        icon: const Icon(Icons.add),
                        label: const Text("Add Wallet"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                      ),
                    ],
                  ),
                );
              }

              final wallets = snapshot.data!;

              // Group wallets by type
              final cashWallets = wallets
                  .where((w) => w.type == 'cash')
                  .toList();
              final bankWallets = wallets
                  .where((w) => w.type == 'bank')
                  .toList();
              final savingsWallets = wallets
                  .where((w) => w.type == 'savings')
                  .toList();
              final depositWallets = wallets
                  .where((w) => w.type == 'deposit')
                  .toList();

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Cash Wallets Section
                    if (cashWallets.isNotEmpty) ...[
                      _buildWalletTypeSection(
                        title: "Cash Wallets",
                        icon: Icons.account_balance_wallet,
                        color: Colors.blueAccent,
                        wallets: cashWallets,
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Bank Wallets Section
                    if (bankWallets.isNotEmpty) ...[
                      _buildWalletTypeSection(
                        title: "Bank Accounts",
                        icon: Icons.account_balance,
                        color: Colors.green,
                        wallets: bankWallets,
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Savings Wallets Section
                    if (savingsWallets.isNotEmpty) ...[
                      _buildWalletTypeSection(
                        title: "Savings",
                        icon: Icons.savings,
                        color: Colors.orangeAccent,
                        wallets: savingsWallets,
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Deposit Wallets Section
                    if (depositWallets.isNotEmpty) ...[
                      _buildWalletTypeSection(
                        title: "Deposit",
                        icon: Icons.move_to_inbox,
                        color: Colors.purple,
                        wallets: depositWallets,
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Loans Section
                    _buildLoansSection(isDark),

                    // All Transactions Section
                    // _buildAllTransactionsSection(wallets: wallets),
                  ],
                ),
              );
            },
          ),
          floatingActionButton: FloatingActionButton(
            backgroundColor: Colors.green,
            child: const Icon(Icons.add),
            onPressed: () => _showAddWalletDialog(context),
          ),
        );
      },
    );
  }

  Widget _buildWalletTypeSection({
    required String title,
    required IconData icon,
    required Color color,
    required List<Wallet> wallets,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                "${wallets.length}",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...wallets.map((wallet) => _buildWalletCard(wallet: wallet)),
      ],
    );
  }

  Widget _buildLoansSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Loans Summary Cards
        Row(
          children: [
            // Loans Given Card
            Expanded(
              child: StreamBuilder<List<Loan>>(
                stream: _loanService.getLoansGiven(),
                builder: (context, snapshot) {
                  final loans = snapshot.data ?? [];
                  final activeLoans = loans
                      .where((l) => l.status != 'paid')
                      .toList();
                  final totalRemaining = activeLoans.fold(
                    0.0,
                    (sum, l) => sum + l.remainingAmount,
                  );

                  return _buildLoanSummaryCard(
                    title: "Loans Given",
                    icon: Icons.arrow_forward,
                    totalAmount: totalRemaining,
                    count: activeLoans.length,
                    color: Colors.orange,
                    isDark: isDark,
                    onAdd: () => _showAddLoanDialog(context, 'lent'),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            // Borrowed Card
            Expanded(
              child: StreamBuilder<List<Loan>>(
                stream: _loanService.getBorrowedLoans(),
                builder: (context, snapshot) {
                  final loans = snapshot.data ?? [];
                  final activeLoans = loans
                      .where((l) => l.status != 'paid')
                      .toList();
                  final totalRemaining = activeLoans.fold(
                    0.0,
                    (sum, l) => sum + l.remainingAmount,
                  );

                  return _buildLoanSummaryCard(
                    title: "Borrowed",
                    icon: Icons.arrow_back,
                    totalAmount: totalRemaining,
                    count: activeLoans.length,
                    color: Colors.blue,
                    isDark: isDark,
                    onAdd: () => _showAddLoanDialog(context, 'borrowed'),
                  );
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        // Loans Given List
        _buildLoanListSection(
          title: "Loans Given",
          stream: _loanService.getLoansGiven(),
          color: Colors.orange,
          isDark: isDark,
          emptyMessage: "No loans given yet",
        ),

        const SizedBox(height: 16),

        // Borrowed List
        _buildLoanListSection(
          title: "Borrowed",
          stream: _loanService.getBorrowedLoans(),
          color: Colors.blue,
          isDark: isDark,
          emptyMessage: "No borrowed loans yet",
        ),

        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildLoanSummaryCard({
    required String title,
    required IconData icon,
    required double totalAmount,
    required int count,
    required Color color,
    required bool isDark,
    required VoidCallback onAdd,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withOpacity(0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(icon, color: Colors.white, size: 14),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onAdd,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              "RWF ${_formatNumber(totalAmount)}",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            "$count active",
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildLoanListSection({
    required String title,
    required Stream<List<Loan>> stream,
    required Color color,
    required bool isDark,
    required String emptyMessage,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  title == "Loans Given"
                      ? Icons.arrow_forward
                      : Icons.arrow_back,
                  color: color,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        StreamBuilder<List<Loan>>(
          stream: stream,
          builder: (context, snapshot) {
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[800] : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    emptyMessage,
                    style: TextStyle(
                      color: isDark ? Colors.grey[500] : Colors.grey,
                    ),
                  ),
                ),
              );
            }

            return Column(
              children: snapshot.data!
                  .map((loan) => _buildLoanCard(loan, isDark, color))
                  .toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildLoanCard(Loan loan, bool isDark, Color color) {
    final isPending = loan.status != 'paid';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: isPending
                    ? color.withOpacity(0.1)
                    : Colors.green.withOpacity(0.1),
                child: Icon(
                  loan.isLent ? Icons.arrow_forward : Icons.arrow_back,
                  color: isPending ? color : Colors.green[600],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loan.personName,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      loan.loanDate != null
                          ? "${loan.isLent ? 'Given' : 'Borrowed'}: ${loan.loanDate!.day}/${loan.loanDate!.month}/${loan.loanDate!.year}"
                          : "Date not set",
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.grey[400] : Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isPending
                      ? color.withOpacity(0.1)
                      : Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isPending ? "Pending" : "Paid",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isPending ? color : Colors.green[600],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Progress bar
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Paid: RWF ${_formatNumber(loan.paidAmount)}",
                    style: TextStyle(fontSize: 12, color: Colors.green[600]),
                  ),
                  Text(
                    "Total: RWF ${_formatNumber(loan.amount)}",
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: loan.paymentProgress,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation(
                    isPending ? color : Colors.green,
                  ),
                  minHeight: 6,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Action buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (isPending) ...[
                TextButton.icon(
                  onPressed: () => _showRecordPaymentDialog(context, loan),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text("Payment"),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.green[600],
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _showEditLoanDialog(context, loan),
                  icon: const Icon(Icons.edit, size: 18),
                  label: const Text("Edit"),
                ),
              ],
              TextButton.icon(
                onPressed: () => _confirmDeleteLoan(context, loan.id),
                icon: const Icon(Icons.delete, size: 18),
                label: const Text("Delete"),
                style: TextButton.styleFrom(foregroundColor: Colors.red[400]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Add Loan Dialog
  void _showAddLoanDialog(BuildContext context, String loanType) {
    final nameController = TextEditingController();
    final amountController = TextEditingController();
    final phoneController = TextEditingController();
    final noteController = TextEditingController();
    DateTime? selectedDate;

    final isLent = loanType == 'lent';
    final color = isLent ? Colors.orange : Colors.blue;
    final title = isLent ? "Add Loan Given" : "Add Borrowed";
    final icon = isLent ? Icons.arrow_forward : Icons.arrow_back;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Row(
                children: [
                  Icon(icon, color: color),
                  const SizedBox(width: 8),
                  Text(title),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: isLent ? "Person Name *" : "Lender Name *",
                        prefixIcon: Icon(Icons.person, color: color),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: "Amount (RWF) *",
                        prefixIcon: Icon(Icons.attach_money, color: color),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: "Phone Number (optional)",
                        prefixIcon: Icon(Icons.phone, color: color),
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                        );
                        if (date != null) {
                          setDialogState(() {
                            selectedDate = date;
                          });
                        }
                      },
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: isLent ? "Loan Date" : "Borrow Date",
                          prefixIcon: Icon(Icons.calendar_today, color: color),
                        ),
                        child: Text(
                          selectedDate != null
                              ? "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}"
                              : "Select date",
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: noteController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: "Note (optional)",
                        prefixIcon: Icon(Icons.note, color: color),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (nameController.text.isEmpty ||
                        amountController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Please fill in required fields"),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    await _loanService.createLoan(
                      personName: nameController.text,
                      amount: double.tryParse(amountController.text) ?? 0,
                      type: loanType,
                      loanDate: selectedDate,
                      phoneNumber: phoneController.text.isNotEmpty
                          ? phoneController.text
                          : null,
                      note: noteController.text.isNotEmpty
                          ? noteController.text
                          : null,
                    );

                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isLent
                                ? "Loan given added successfully!"
                                : "Borrowed amount added successfully!",
                          ),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: color),
                  child: const Text("Save"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// Edit Loan Dialog
  void _showEditLoanDialog(BuildContext context, Loan loan) {
    final nameController = TextEditingController(text: loan.personName);
    final amountController = TextEditingController(
      text: loan.amount.toStringAsFixed(0),
    );
    final phoneController = TextEditingController(text: loan.phoneNumber ?? '');
    final noteController = TextEditingController(text: loan.note ?? '');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.edit, color: Colors.orange[600]),
              const SizedBox(width: 8),
              const Text("Edit Loan"),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: "Person Name",
                    prefixIcon: Icon(Icons.person),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Amount (RWF)",
                    prefixIcon: Icon(Icons.attach_money),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: "Phone Number",
                    prefixIcon: Icon(Icons.phone),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: "Note",
                    prefixIcon: Icon(Icons.note),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                await _loanService.updateLoan(
                  loanId: loan.id,
                  personName: nameController.text,
                  amount: double.tryParse(amountController.text) ?? loan.amount,
                  phoneNumber: phoneController.text.isNotEmpty
                      ? phoneController.text
                      : null,
                  note: noteController.text.isNotEmpty
                      ? noteController.text
                      : null,
                );
                if (context.mounted) {
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange[600],
              ),
              child: const Text("Update"),
            ),
          ],
        );
      },
    );
  }

  /// Record Payment Dialog
  void _showRecordPaymentDialog(BuildContext context, Loan loan) {
    final paymentController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.payment, color: Colors.green[600]),
              const SizedBox(width: 8),
              const Text("Record Payment"),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Loan: ${loan.personName}",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                "Remaining: RWF ${_formatNumber(loan.remainingAmount)}",
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: paymentController,
                keyboardType: TextInputType.number,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: "Payment Amount (RWF)",
                  prefixIcon: Icon(Icons.attach_money),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                final amount = double.tryParse(paymentController.text);
                if (amount == null || amount <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Please enter a valid amount"),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                await _loanService.recordPayment(
                  loanId: loan.id,
                  paymentAmount: amount,
                );

                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Payment recorded!"),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[600],
              ),
              child: const Text("Record"),
            ),
          ],
        );
      },
    );
  }

  /// Delete Loan Confirmation
  void _confirmDeleteLoan(BuildContext context, String loanId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Delete Loan"),
          content: const Text(
            "Are you sure you want to delete this loan record?",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                await _loanService.deleteLoan(loanId);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Loan deleted"),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );
  }

  Widget _buildWalletCard({required Wallet wallet}) {
    bool isExpanded = _expandedWalletId == wallet.id;

    return Column(
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                WalletService.getWalletColor(wallet.type).withOpacity(0.9),
                WalletService.getWalletColor(wallet.type).withOpacity(0.6),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: WalletService.getWalletColor(
                  wallet.type,
                ).withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      if (isExpanded) {
                        _expandedWalletId = null;
                      } else {
                        _expandedWalletId = wallet.id;
                      }
                    });
                  },
                  child: Row(
                    children: [
                      Stack(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: Colors.white,
                            child: Icon(
                              WalletService.getWalletIcon(wallet.type),
                              size: 30,
                              color: WalletService.getWalletColor(wallet.type),
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: StreamBuilder<int>(
                              stream: _transactionService
                                  .getTransactionCountStream(wallet.id),
                              builder: (context, snapshot) {
                                int count = snapshot.data ?? 0;
                                if (count == 0) return const SizedBox.shrink();
                                return Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    count > 99 ? "99+" : count.toString(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              wallet.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              "RWF ${_formatNumber(wallet.balance)}",
                              style: const TextStyle(
                                fontSize: 20,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Expand/Collapse indicator
                      Icon(
                        isExpanded
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        size: 32,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
              ),
              // Edit/Delete icons row
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => _showEditWalletDialog(
                        context,
                        wallet.id,
                        wallet.name,
                        wallet.balance.toString(),
                        wallet.type,
                      ),
                      child: const Text(
                        "Edit",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () => _confirmDeleteWallet(context, wallet.id),
                      child: const Text(
                        "Delete",
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Expandable transactions section
        if (isExpanded)
          _buildExpandedTransactionsSection(
            walletId: wallet.id,
            walletName: wallet.name,
          ),
      ],
    );
  }

  Widget _buildExpandedTransactionsSection({
    required String walletId,
    required String walletName,
  }) {
    final themeProvider = ThemeProvider();
    final isDark = themeProvider.isDarkMode;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Transactions - $walletName",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.grey[800],
                  ),
                ),
                StreamBuilder<int>(
                  stream: _transactionService.getTransactionCountStream(
                    walletId,
                  ),
                  builder: (context, snapshot) {
                    int count = snapshot.data ?? 0;
                    return Text(
                      "$count transactions",
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.grey[400] : Colors.grey[500],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          StreamBuilder<List<tx.Transaction>>(
            stream: _transactionService.getTransactionsByWallet(walletId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: Text(
                      "No transactions for this wallet",
                      style: TextStyle(
                        color: isDark ? Colors.grey[400] : Colors.grey,
                      ),
                    ),
                  ),
                );
              }

              final transactions = snapshot.data!;

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: transactions.length,
                itemBuilder: (context, index) {
                  final transaction = transactions[index];

                  return ListTile(
                    leading: CircleAvatar(
                      radius: 16,
                      backgroundColor: transaction.isIncome
                          ? Colors.green[100]
                          : Colors.red[100],
                      child: Icon(
                        transaction.isIncome
                            ? Icons.arrow_downward
                            : Icons.arrow_upward,
                        color: transaction.isIncome ? Colors.green : Colors.red,
                        size: 16,
                      ),
                    ),
                    title: Text(
                      transaction.category,
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    subtitle: _buildDateSubtitle(transaction),
                    trailing: Text(
                      "${transaction.isIncome ? '+' : '-'}RWF ${_formatNumber(transaction.amount)}",
                      style: TextStyle(
                        color: transaction.isIncome ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDateSubtitle(tx.Transaction transaction) {
    String dateStr = "";
    var dateValue = transaction.date;
    if (dateValue != null) {
      dateStr =
          "${dateValue.day}/${dateValue.month} ${dateValue.hour}:${dateValue.minute.toString().padLeft(2, '0')}";
    }

    return Text(
      dateStr.isNotEmpty ? dateStr : "No date",
      style: TextStyle(fontSize: 11, color: Colors.grey[500]),
    );
  }

  Widget _buildAllTransactionsSection({required List<Wallet> wallets}) {
    final themeProvider = ThemeProvider();
    final isDark = themeProvider.isDarkMode;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  Icons.history,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
                const SizedBox(width: 8),
                Text(
                  "All Transactions",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.grey[800],
                  ),
                ),
              ],
            ),
          ),
          StreamBuilder<List<tx.Transaction>>(
            stream: _transactionService.getAllTransactions(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: Text(
                      "No transactions yet",
                      style: TextStyle(
                        color: isDark ? Colors.grey[400] : Colors.grey,
                      ),
                    ),
                  ),
                );
              }

              final transactions = snapshot.data!;

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: transactions.length,
                itemBuilder: (context, index) {
                  final transaction = transactions[index];

                  // Get wallet name
                  String walletName = "Unknown Wallet";
                  try {
                    final wallet = wallets.firstWhere(
                      (w) => w.id == transaction.walletId,
                    );
                    walletName = wallet.name;
                  } catch (e) {
                    // Wallet not found
                  }

                  return ListTile(
                    leading: CircleAvatar(
                      radius: 16,
                      backgroundColor: transaction.isIncome
                          ? Colors.green[100]
                          : Colors.red[100],
                      child: Icon(
                        transaction.isIncome
                            ? Icons.arrow_downward
                            : Icons.arrow_upward,
                        color: transaction.isIncome ? Colors.green : Colors.red,
                        size: 16,
                      ),
                    ),
                    title: Text(
                      transaction.category,
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    subtitle: Text(
                      walletName,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.grey[400] : Colors.grey[500],
                      ),
                    ),
                    trailing: Text(
                      "${transaction.isIncome ? '+' : '-'}RWF ${_formatNumber(transaction.amount)}",
                      style: TextStyle(
                        color: transaction.isIncome ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  /// Add Wallet Dialog
  void _showAddWalletDialog(BuildContext context) {
    final nameController = TextEditingController();
    final balanceController = TextEditingController();
    String type = "cash";

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Add Wallet"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: "Wallet Name"),
              ),
              TextField(
                controller: balanceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Initial Balance"),
              ),
              DropdownButton<String>(
                value: type,
                items: const [
                  DropdownMenuItem(value: "cash", child: Text("Cash")),
                  DropdownMenuItem(value: "bank", child: Text("Bank")),
                  DropdownMenuItem(value: "savings", child: Text("Savings")),
                  DropdownMenuItem(value: "deposit", child: Text("Deposit")),
                ],
                onChanged: (value) => type = value!,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                await _walletService.createWallet(
                  name: nameController.text,
                  type: type,
                  balance: double.tryParse(balanceController.text) ?? 0,
                );
                Navigator.pop(context);
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  /// Edit Wallet Dialog
  void _showEditWalletDialog(
    BuildContext context,
    String docId,
    String title,
    String balance,
    String type,
  ) {
    final nameController = TextEditingController(text: title);
    final balanceController = TextEditingController(
      text: balance.replaceAll(RegExp(r'[^0-9]'), ''),
    );
    String walletType = Wallet.isValidType(type) ? type : "cash";

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Edit Wallet"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: "Wallet Name"),
              ),
              TextField(
                controller: balanceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Balance"),
              ),
              DropdownButton<String>(
                value: walletType,
                items: const [
                  DropdownMenuItem(value: "cash", child: Text("Cash")),
                  DropdownMenuItem(value: "bank", child: Text("Bank")),
                  DropdownMenuItem(value: "savings", child: Text("Savings")),
                  DropdownMenuItem(value: "deposit", child: Text("Deposit")),
                ],
                onChanged: (value) {
                  if (value != null) {
                    walletType = value;
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                await _walletService.updateWallet(
                  walletId: docId,
                  name: nameController.text,
                  type: walletType,
                  balance: double.tryParse(balanceController.text) ?? 0,
                );
                Navigator.pop(context);
              },
              child: const Text("Update"),
            ),
          ],
        );
      },
    );
  }

  /// Delete Wallet Confirmation
  void _confirmDeleteWallet(BuildContext context, String docId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Delete Wallet"),
          content: const Text("Are you sure you want to delete this wallet?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                await _walletService.deleteWallet(docId);
                if (mounted) {
                  setState(() {
                    if (_expandedWalletId == docId) {
                      _expandedWalletId = null;
                    }
                  });
                }
                Navigator.pop(context);
              },
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );
  }
}
