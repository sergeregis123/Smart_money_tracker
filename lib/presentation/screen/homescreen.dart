import 'package:flutter/material.dart';
import 'package:budjet_traker/presentation/screen/statistics_screen.dart';
import 'package:budjet_traker/presentation/screen/add_transaction_screen.dart';
import 'package:budjet_traker/presentation/screen/wallet_screen.dart';
import 'package:budjet_traker/presentation/screen/profile_screen.dart';
import 'package:budjet_traker/services/wallet_service.dart';
import 'package:budjet_traker/services/transaction_service.dart';
import 'package:budjet_traker/services/loan_service.dart';
import 'package:budjet_traker/models/wallet_model.dart';
import 'package:budjet_traker/models/transaction_model.dart' as tx;
import 'package:budjet_traker/utils/theme_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int currentIndex = 0;

  final List<Widget> screens = [
    const _HomeScreenContent(),
    const StatisticsScreen(),
    Container(), // Placeholder for Add button
    const WalletScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final themeProvider = ThemeProvider();

    return AnimatedBuilder(
      animation: themeProvider,
      builder: (context, child) {
        return Scaffold(
          body: screens[currentIndex],
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: BottomNavigationBar(
              currentIndex: currentIndex,
              selectedItemColor: themeProvider.isDarkMode
                  ? Colors.green[400]
                  : Colors.green[700],
              unselectedItemColor: themeProvider.isDarkMode
                  ? Colors.grey[500]
                  : Colors.grey[500],
              backgroundColor: themeProvider.isDarkMode
                  ? Colors.grey[850]
                  : Colors.white,
              elevation: 0,
              type: BottomNavigationBarType.fixed,
              selectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
              unselectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
              onTap: (index) {
                if (index == 2) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AddTransactionScreen(),
                    ),
                  );
                } else {
                  setState(() {
                    currentIndex = index;
                  });
                }
              },
              items: [
                BottomNavigationBarItem(
                  icon: Container(
                    padding: const EdgeInsets.all(4),
                    child: const Icon(Icons.home),
                  ),
                  label: "Home",
                ),
                BottomNavigationBarItem(
                  icon: Container(
                    padding: const EdgeInsets.all(4),
                    child: const Icon(Icons.bar_chart),
                  ),
                  label: "Statistics",
                ),
                BottomNavigationBarItem(
                  icon: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [Colors.green[600]!, Colors.green[400]!],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.green.withOpacity(0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(12),
                    child: const Icon(Icons.add, color: Colors.white, size: 24),
                  ),
                  label: "Add",
                ),
                BottomNavigationBarItem(
                  icon: Container(
                    padding: const EdgeInsets.all(4),
                    child: const Icon(Icons.account_balance_wallet),
                  ),
                  label: "Wallet",
                ),
                BottomNavigationBarItem(
                  icon: Container(
                    padding: const EdgeInsets.all(4),
                    child: const Icon(Icons.person),
                  ),
                  label: "Profile",
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HomeScreenContent extends StatefulWidget {
  const _HomeScreenContent();

  @override
  State<_HomeScreenContent> createState() => _HomeScreenContentState();
}

class _HomeScreenContentState extends State<_HomeScreenContent> {
  String _filter = "all";
  bool _isBalanceVisible = true;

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

  /// Toggle balance visibility
  void _toggleBalanceVisibility() {
    setState(() {
      _isBalanceVisible = !_isBalanceVisible;
    });
  }

  /// Get icon for a category
  IconData _getCategoryIcon(String category) {
    final categoryLower = category.toLowerCase();

    if (categoryLower.contains('food') ||
        categoryLower.contains('groceries') ||
        categoryLower.contains('restaurants') ||
        categoryLower.contains('fast food') ||
        categoryLower.contains('coffee')) {
      return Icons.restaurant;
    }

    if (categoryLower.contains('transport') ||
        categoryLower.contains('gas') ||
        categoryLower.contains('fuel') ||
        categoryLower.contains('parking') ||
        categoryLower.contains('uber') ||
        categoryLower.contains('lyft')) {
      return Icons.directions_car;
    }

    if (categoryLower.contains('shopping') ||
        categoryLower.contains('clothing') ||
        categoryLower.contains('electronics')) {
      return Icons.shopping_bag;
    }

    if (categoryLower.contains('bills') ||
        categoryLower.contains('utilities') ||
        categoryLower.contains('insurance') ||
        categoryLower.contains('subscriptions')) {
      return Icons.receipt;
    }

    if (categoryLower.contains('entertainment') ||
        categoryLower.contains('sports') ||
        categoryLower.contains('hobbies') ||
        categoryLower.contains('travel')) {
      return Icons.movie;
    }

    if (categoryLower.contains('health') ||
        categoryLower.contains('personal care')) {
      return Icons.local_hospital;
    }

    if (categoryLower.contains('salary') ||
        categoryLower.contains('income') ||
        categoryLower.contains('bonus') ||
        categoryLower.contains('freelance') ||
        categoryLower.contains('investment')) {
      return Icons.account_balance;
    }

    if (categoryLower.contains('transfer')) {
      return Icons.swap_horiz;
    }

    if (categoryLower.contains('home') ||
        categoryLower.contains('gifts') ||
        categoryLower.contains('education')) {
      return Icons.home;
    }

    return Icons.category;
  }

  /// Get icon color based on category and transaction type
  Color _getCategoryColor(String category, bool isIncome) {
    if (isIncome) {
      return const Color(0xFF10B981);
    }

    final categoryLower = category.toLowerCase();

    if (categoryLower.contains('food') ||
        categoryLower.contains('groceries') ||
        categoryLower.contains('restaurants') ||
        categoryLower.contains('fast food') ||
        categoryLower.contains('coffee')) {
      return const Color(0xFFF59E0B);
    }

    if (categoryLower.contains('transport') ||
        categoryLower.contains('gas') ||
        categoryLower.contains('fuel')) {
      return const Color(0xFF3B82F6);
    }

    if (categoryLower.contains('shopping') ||
        categoryLower.contains('clothing') ||
        categoryLower.contains('electronics')) {
      return const Color(0xFF8B5CF6);
    }

    if (categoryLower.contains('bills') ||
        categoryLower.contains('utilities') ||
        categoryLower.contains('insurance')) {
      return const Color(0xFFEF4444);
    }

    if (categoryLower.contains('entertainment') ||
        categoryLower.contains('sports')) {
      return const Color(0xFFEC4899);
    }

    if (categoryLower.contains('health') ||
        categoryLower.contains('personal care')) {
      return const Color(0xFF14B8A6);
    }

    return const Color(0xFF10B981);
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = ThemeProvider();
    final isDark = themeProvider.isDarkMode;

    return AnimatedBuilder(
      animation: themeProvider,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: isDark ? Colors.grey[900] : Colors.grey[50],
          appBar: AppBar(
            backgroundColor: isDark ? Colors.grey[850] : Colors.white,
            elevation: 0,
            leading: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[700] : Colors.grey[100],
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: Icon(
                  Icons.menu,
                  color: isDark ? Colors.white : Colors.grey[700],
                ),
                onPressed: () {},
              ),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Good ${_getGreeting()}!",
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.grey[400] : Colors.grey[500],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  "Dashboard",
                  style: TextStyle(
                    fontSize: 18,
                    color: isDark ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            actions: [
              Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[700] : Colors.grey[100],
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: Icon(
                    Icons.notifications_none,
                    color: isDark ? Colors.white : Colors.grey[700],
                  ),
                  onPressed: () {},
                ),
              ),
            ],
          ),
          body: StreamBuilder<List<Wallet>>(
            stream: _walletService.getAllWallets(),
            builder: (context, walletSnapshot) {
              double totalBalance = 0;

              if (walletSnapshot.hasData) {
                for (final wallet in walletSnapshot.data!) {
                  totalBalance += wallet.balance;
                }
              }

              return StreamBuilder<List<tx.Transaction>>(
                stream: _transactionService.getAllTransactions(),
                builder: (context, transactionSnapshot) {
                  double incomeTotal = 0;
                  double expenseTotal = 0;

                  if (transactionSnapshot.hasData) {
                    for (final transaction in transactionSnapshot.data!) {
                      if (transaction.isIncome) {
                        incomeTotal += transaction.amount;
                      } else {
                        expenseTotal += transaction.amount;
                      }
                    }
                  }

                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Total Balance Card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.green[600]!, Colors.green[800]!],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.green.withOpacity(0.3),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    "Total Balance",
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.white70,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: GestureDetector(
                                      onTap: _toggleBalanceVisibility,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            _isBalanceVisible
                                                ? Icons.visibility
                                                : Icons.visibility_off,
                                            color: Colors.white70,
                                            size: 14,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            _isBalanceVisible
                                                ? "Visible"
                                                : "Hidden",
                                            style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _isBalanceVisible
                                    ? "RWF ${_formatNumber(totalBalance)}"
                                    : "RWF xxxxxx",
                                style: const TextStyle(
                                  fontSize: 32,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 24),
                              // 2x2 Grid Layout
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildStatCard(
                                      icon: Icons.arrow_downward,
                                      label: "Income",
                                      amount: _isBalanceVisible
                                          ? incomeTotal
                                          : 0,
                                      iconColor: Colors.white,
                                      labelColor: Colors.white70,
                                      amountColor: Colors.white,
                                      backgroundColor: Colors.white.withOpacity(
                                        0.15,
                                      ),
                                      hideAmount: !_isBalanceVisible,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: _buildStatCard(
                                      icon: Icons.arrow_upward,
                                      label: "Expenses",
                                      amount: _isBalanceVisible
                                          ? expenseTotal
                                          : 0,
                                      iconColor: const Color(0xFFFF6B6B),
                                      labelColor: const Color(0xFFFFB1B1),
                                      amountColor: Colors.white,
                                      backgroundColor: Colors.white.withOpacity(
                                        0.25,
                                      ),
                                      hideAmount: !_isBalanceVisible,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  // Loans Given
                                  Expanded(
                                    child: StreamBuilder<double>(
                                      stream: _loanService.getLoansGiven().map((
                                        loans,
                                      ) {
                                        return loans
                                            .where(
                                              (loan) => loan.status != 'paid',
                                            )
                                            .fold(
                                              0.0,
                                              (sum, loan) =>
                                                  sum + loan.remainingAmount,
                                            );
                                      }),
                                      builder: (context, loanSnapshot) {
                                        final loansGiven =
                                            loanSnapshot.data ?? 0.0;
                                        return _buildStatCard(
                                          icon: Icons.arrow_forward,
                                          label: "Loans Given",
                                          amount: _isBalanceVisible
                                              ? loansGiven
                                              : 0,
                                          iconColor: Colors.orange[300]!,
                                          labelColor: const Color(0xFFFFE0B2),
                                          amountColor: Colors.white,
                                          backgroundColor: Colors.orange
                                              .withOpacity(0.4),
                                          hideAmount: !_isBalanceVisible,
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  // Borrowed
                                  Expanded(
                                    child: StreamBuilder<double>(
                                      stream: _loanService
                                          .getBorrowedLoans()
                                          .map((loans) {
                                            return loans
                                                .where(
                                                  (loan) =>
                                                      loan.status != 'paid',
                                                )
                                                .fold(
                                                  0.0,
                                                  (sum, loan) =>
                                                      sum +
                                                      loan.remainingAmount,
                                                );
                                          }),
                                      builder: (context, loanSnapshot) {
                                        final borrowed =
                                            loanSnapshot.data ?? 0.0;
                                        return _buildStatCard(
                                          icon: Icons.arrow_back,
                                          label: "Borrowed",
                                          amount: _isBalanceVisible
                                              ? borrowed
                                              : 0,
                                          iconColor: Colors.blue[300]!,
                                          labelColor: const Color(0xFFBBDEFB),
                                          amountColor: Colors.white,
                                          backgroundColor: Colors.blue
                                              .withOpacity(0.4),
                                          hideAmount: !_isBalanceVisible,
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Recent Transactions Section
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Recent Transactions",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: isDark ? Colors.grey[800] : Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isDark
                                      ? Colors.grey[700]!
                                      : Colors.grey[200]!,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.02),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: DropdownButton<String>(
                                value: _filter,
                                underline: const SizedBox.shrink(
                                  child: SizedBox(),
                                ),
                                icon: Icon(
                                  Icons.keyboard_arrow_down,
                                  color: isDark
                                      ? Colors.white
                                      : Colors.grey[600],
                                  size: 20,
                                ),
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isDark
                                      ? Colors.white
                                      : Colors.grey[800],
                                  fontWeight: FontWeight.w600,
                                ),
                                items: [
                                  const DropdownMenuItem(
                                    value: "all",
                                    child: Text("All"),
                                  ),
                                  DropdownMenuItem(
                                    value: "income",
                                    child: Text(
                                      "Income",
                                      style: TextStyle(
                                        color: Colors.green[600],
                                      ),
                                    ),
                                  ),
                                  DropdownMenuItem(
                                    value: "expense",
                                    child: Text(
                                      "Expense",
                                      style: TextStyle(color: Colors.red[600]),
                                    ),
                                  ),
                                ],
                                onChanged: (value) {
                                  setState(() {
                                    _filter = value ?? "all";
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        StreamBuilder<List<tx.Transaction>>(
                          stream: _transactionService.getAllTransactions(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(40),
                                  child: CircularProgressIndicator(
                                    color: Colors.green[400],
                                  ),
                                ),
                              );
                            }
                            if (!snapshot.hasData || snapshot.data!.isEmpty) {
                              return _buildEmptyState(isDark);
                            }

                            final allTransactions = snapshot.data!;
                            final filteredTransactions = allTransactions.where((
                              transaction,
                            ) {
                              if (_filter == "all") return true;
                              return transaction.type == _filter;
                            }).toList();

                            if (filteredTransactions.isEmpty) {
                              return _buildEmptyState(
                                isDark,
                                message: _filter == "income"
                                    ? "No income transactions yet"
                                    : "No expense transactions yet",
                              );
                            }

                            return FutureBuilder<List<Wallet>>(
                              future: _walletService.getAllWalletsOnce(),
                              builder: (context, walletSnapshot) {
                                final wallets = walletSnapshot.data ?? [];

                                return ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: filteredTransactions.length,
                                  itemBuilder: (context, index) {
                                    final transaction =
                                        filteredTransactions[index];

                                    String walletName = "Unknown Wallet";
                                    try {
                                      final wallet = wallets.firstWhere(
                                        (w) => w.id == transaction.walletId,
                                      );
                                      walletName = wallet.name;
                                    } catch (e) {}

                                    return _buildTransactionItem(
                                      isDark: isDark,
                                      docId: transaction.id,
                                      title: transaction.category,
                                      amount: transaction.amount,
                                      dateString: _formatDate(transaction),
                                      isIncome: transaction.isIncome,
                                      walletId: transaction.walletId,
                                      walletName: walletName,
                                    );
                                  },
                                );
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Morning";
    if (hour < 17) return "Afternoon";
    return "Evening";
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required double amount,
    required Color iconColor,
    required Color labelColor,
    required Color amountColor,
    required Color backgroundColor,
    bool hideAmount = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: labelColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              hideAmount ? "••••••" : "RWF ${_formatNumber(amount)}",
              style: TextStyle(
                fontSize: 16,
                color: amountColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(
    bool isDark, {
    String message = "No transactions yet",
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey[800] : Colors.grey[100],
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.receipt_long,
              size: 48,
              color: isDark ? Colors.grey[500] : Colors.grey[400],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 16,
              color: isDark ? Colors.grey[400] : Colors.grey[500],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Tap the + button to add your first transaction",
            style: TextStyle(
              fontSize: 13,
              color: isDark ? Colors.grey[600] : Colors.grey[400],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionItem({
    required bool isDark,
    required String docId,
    required String title,
    required double amount,
    required String dateString,
    required bool isIncome,
    required String walletId,
    required String walletName,
  }) {
    final iconColor = _getCategoryColor(title, isIncome);
    final categoryIcon = _getCategoryIcon(title);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => _showTransactionPopup(
          docId: docId,
          title: title,
          amount: amount,
          isIncome: isIncome,
          walletId: walletId,
        ),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(categoryIcon, color: iconColor, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.schedule,
                          size: 12,
                          color: isDark ? Colors.grey[500] : Colors.grey[400],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          dateString,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.grey[400] : Colors.grey[500],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            color: isDark ? Colors.grey[600] : Colors.grey[300],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            walletName,
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? Colors.grey[400]
                                  : Colors.grey[500],
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: (isIncome ? Colors.green : Colors.red).withOpacity(
                    0.1,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "${isIncome ? '+' : '-'}RWF ${_formatNumber(amount)}",
                  style: TextStyle(
                    fontSize: 14,
                    color: isIncome ? Colors.green[700] : Colors.red[600],
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(tx.Transaction transaction) {
    var dateValue = transaction.date;
    if (dateValue is DateTime) {
      final now = DateTime.now();
      final isToday =
          dateValue.year == now.year &&
          dateValue.month == now.month &&
          dateValue.day == now.day;
      final isYesterday =
          dateValue.year == now.year &&
          dateValue.month == now.month &&
          dateValue.day == now.day - 1;

      String datePart;
      if (isToday) {
        datePart = "Today";
      } else if (isYesterday) {
        datePart = "Yesterday";
      } else {
        final months = [
          "Jan",
          "Feb",
          "Mar",
          "Apr",
          "May",
          "Jun",
          "Jul",
          "Aug",
          "Sep",
          "Oct",
          "Nov",
          "Dec",
        ];
        datePart = "${months[dateValue.month - 1]} ${dateValue.day}";
      }

      final time =
          "${dateValue.hour.toString().padLeft(2, '0')}:${dateValue.minute.toString().padLeft(2, '0')} ${dateValue.hour >= 12 ? 'PM' : 'AM'}";

      return "$datePart, $time";
    }
    return "";
  }

  void _showTransactionPopup({
    required String docId,
    required String title,
    required double amount,
    required bool isIncome,
    required String walletId,
  }) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: (isIncome ? Colors.green : Colors.red).withOpacity(
                    0.1,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                  color: isIncome ? Colors.green[600] : Colors.red[600],
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "${isIncome ? '+' : '-'}RWF ${_formatNumber(amount)}",
                style: TextStyle(
                  fontSize: 28,
                  color: isIncome ? Colors.green[600] : Colors.red[600],
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isIncome
                      ? Colors.green.withOpacity(0.1)
                      : Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isIncome ? "Income" : "Expense",
                  style: TextStyle(
                    color: isIncome ? Colors.green[700] : Colors.red[700],
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                      label: const Text("Cancel"),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(color: Colors.grey[300]!),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _deleteTransaction(
                        docId: docId,
                        amount: amount,
                        isIncome: isIncome,
                        walletId: walletId,
                      ),
                      icon: const Icon(Icons.delete),
                      label: const Text("Delete"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[500],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _deleteTransaction({
    required String docId,
    required double amount,
    required bool isIncome,
    required String walletId,
  }) async {
    try {
      Navigator.pop(context);

      await _transactionService.deleteTransaction(
        transactionId: docId,
        walletId: walletId,
        amount: amount,
        isIncome: isIncome,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: const [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Text("Transaction deleted successfully"),
              ],
            ),
            backgroundColor: Colors.green[600],
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error deleting transaction: $e"),
            backgroundColor: Colors.red[600],
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
  }
}
