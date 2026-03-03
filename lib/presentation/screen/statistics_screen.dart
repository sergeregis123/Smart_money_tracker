import 'package:flutter/material.dart';
import 'package:budjet_traker/services/transaction_service.dart';
import 'package:budjet_traker/services/wallet_service.dart';
import 'package:budjet_traker/services/loan_service.dart';
import 'package:budjet_traker/models/transaction_model.dart' as tx;
import 'package:budjet_traker/models/loan_model.dart';
import 'package:budjet_traker/utils/theme_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  String _selectedPeriod = 'Month';
  final List<String> _periods = ['Week', 'Month', 'Year', 'All'];

  final TransactionService _transactionService = TransactionService();
  final WalletService _walletService = WalletService();
  final LoanService _loanService = LoanService();

  String _formatNumber(double number) {
    return number
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
  }

  /// Format date for PDF
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  /// Generate PDF document
  Future<pw.Document> _generatePdf({
    required List<tx.Transaction> transactions,
    required double incomeTotal,
    required double expenseTotal,
    required Map<String, double> incomeByCategory,
    required Map<String, double> expenseByCategory,
    required List<Loan> loans,
  }) async {
    final pdf = pw.Document();

    final balance = incomeTotal - expenseTotal;
    final savingsRate = incomeTotal > 0
        ? ((incomeTotal - expenseTotal) / incomeTotal) * 100
        : 0;

    // Calculate loan totals
    double loansGiven = 0;
    double loansBorrowed = 0;
    double loansGivenRemaining = 0;
    double loansBorrowedRemaining = 0;

    for (final loan in loans) {
      if (loan.isLent) {
        loansGiven += loan.amount;
        loansGivenRemaining += loan.remainingAmount;
      } else {
        loansBorrowed += loan.amount;
        loansBorrowedRemaining += loan.remainingAmount;
      }
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          // Title
          pw.Center(
            child: pw.Text(
              'Financial Statistics Report',
              style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Center(
            child: pw.Text(
              'Period: $_selectedPeriod | Generated: ${_formatDate(DateTime.now())}',
              style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700),
            ),
          ),
          pw.SizedBox(height: 24),

          // Summary Section
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey300),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Summary',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Divider(),
                pw.SizedBox(height: 8),
                _buildPdfRow(
                  'Total Income',
                  'RWF ${_formatNumber(incomeTotal)}',
                  PdfColors.green,
                ),
                pw.SizedBox(height: 4),
                _buildPdfRow(
                  'Total Expenses',
                  'RWF ${_formatNumber(expenseTotal)}',
                  PdfColors.red,
                ),
                pw.SizedBox(height: 4),
                _buildPdfRow(
                  'Net Balance',
                  'RWF ${_formatNumber(balance)}',
                  balance >= 0 ? PdfColors.blue : PdfColors.orange,
                ),
                pw.SizedBox(height: 4),
                _buildPdfRow(
                  'Savings Rate',
                  '${savingsRate.toStringAsFixed(1)}%',
                  PdfColors.purple,
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 24),

          // Loans Summary
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey300),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Loans Summary',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Divider(),
                pw.SizedBox(height: 8),
                _buildPdfRow(
                  'Loans Given (Total)',
                  'RWF ${_formatNumber(loansGiven)}',
                  PdfColors.orange,
                ),
                pw.SizedBox(height: 4),
                _buildPdfRow(
                  'Loans Given (Remaining)',
                  'RWF ${_formatNumber(loansGivenRemaining)}',
                  PdfColors.orange,
                ),
                pw.SizedBox(height: 8),
                _buildPdfRow(
                  'Loans Borrowed (Total)',
                  'RWF ${_formatNumber(loansBorrowed)}',
                  PdfColors.blue,
                ),
                pw.SizedBox(height: 4),
                _buildPdfRow(
                  'Loans Borrowed (Remaining)',
                  'RWF ${_formatNumber(loansBorrowedRemaining)}',
                  PdfColors.blue,
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 24),

          // Income by Category
          if (incomeByCategory.isNotEmpty) ...[
            pw.Text(
              'Income by Category',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            pw.Table.fromTextArray(
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.green100,
              ),
              headers: ['Category', 'Amount'],
              data: incomeByCategory.entries
                  .map((e) => [e.key, 'RWF ${_formatNumber(e.value)}'])
                  .toList(),
            ),
            pw.SizedBox(height: 24),
          ],

          // Expenses by Category
          if (expenseByCategory.isNotEmpty) ...[
            pw.Text(
              'Expenses by Category',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            pw.Table.fromTextArray(
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.red100),
              headers: ['Category', 'Amount'],
              data: expenseByCategory.entries
                  .map((e) => [e.key, 'RWF ${_formatNumber(e.value)}'])
                  .toList(),
            ),
            pw.SizedBox(height: 24),
          ],

          // Transaction List
          pw.Text(
            'Recent Transactions (${transactions.length} total)',
            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.Table.fromTextArray(
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
            headers: ['Date', 'Category', 'Type', 'Amount'],
            data: transactions
                .take(20)
                .map(
                  (t) => [
                    t.date != null ? _formatDate(t.date!) : 'N/A',
                    t.category,
                    t.isIncome ? 'Income' : 'Expense',
                    '${t.isIncome ? '+' : '-'}RWF ${_formatNumber(t.amount)}',
                  ],
                )
                .toList(),
          ),
        ],
      ),
    );

    return pdf;
  }

  /// Build a row for PDF
  pw.Widget _buildPdfRow(String label, String value, PdfColor color) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label),
        pw.Text(
          value,
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: color),
        ),
      ],
    );
  }

  /// Get filtered transactions based on selected period
  List<tx.Transaction> _filterTransactions(List<tx.Transaction> transactions) {
    final now = DateTime.now();
    DateTime startDate;

    switch (_selectedPeriod) {
      case 'Week':
        startDate = now.subtract(const Duration(days: 7));
        break;
      case 'Month':
        startDate = DateTime(now.year, now.month, 1);
        break;
      case 'Year':
        startDate = DateTime(now.year, 1, 1);
        break;
      default:
        return transactions;
    }

    return transactions
        .where((tx) => tx.date != null && tx.date!.isAfter(startDate))
        .toList();
  }

  /// Get category color
  Color _getCategoryColor(String category, bool isIncome) {
    if (isIncome) return const Color(0xFF10B981);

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
        categoryLower.contains('fuel') ||
        categoryLower.contains('parking') ||
        categoryLower.contains('uber') ||
        categoryLower.contains('lyft')) {
      return const Color(0xFF3B82F6);
    }
    if (categoryLower.contains('shopping') ||
        categoryLower.contains('clothing') ||
        categoryLower.contains('electronics')) {
      return const Color(0xFF8B5CF6);
    }
    if (categoryLower.contains('bills') ||
        categoryLower.contains('utilities') ||
        categoryLower.contains('insurance') ||
        categoryLower.contains('subscriptions')) {
      return const Color(0xFFEF4444);
    }
    if (categoryLower.contains('entertainment') ||
        categoryLower.contains('sports') ||
        categoryLower.contains('hobbies') ||
        categoryLower.contains('travel')) {
      return const Color(0xFFEC4899);
    }
    if (categoryLower.contains('health') ||
        categoryLower.contains('personal care')) {
      return const Color(0xFF14B8A6);
    }
    return const Color(0xFF6366F1);
  }

  /// Get category icon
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
            title: Text(
              "Statistics",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            centerTitle: true,
            actions: [
              Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[700] : Colors.grey[100],
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: Icon(
                    Icons.file_download_outlined,
                    color: isDark ? Colors.white : Colors.grey[700],
                  ),
                  onPressed: () => _exportData(context),
                ),
              ),
            ],
          ),
          body: StreamBuilder<List<tx.Transaction>>(
            stream: _transactionService.getAllTransactions(),
            builder: (context, transactionSnapshot) {
              if (!transactionSnapshot.hasData) {
                return Center(
                  child: CircularProgressIndicator(color: Colors.green[400]),
                );
              }

              final allTransactions = transactionSnapshot.data!;
              final filteredTransactions = _filterTransactions(allTransactions);

              double incomeTotal = 0;
              double expenseTotal = 0;
              int incomeCount = 0;
              int expenseCount = 0;

              for (final transaction in filteredTransactions) {
                if (transaction.isIncome) {
                  incomeTotal += transaction.amount;
                  incomeCount++;
                } else {
                  expenseTotal += transaction.amount;
                  expenseCount++;
                }
              }

              double balance = incomeTotal - expenseTotal;
              double savingsRate = incomeTotal > 0
                  ? ((incomeTotal - expenseTotal) / incomeTotal) * 100
                  : 0;

              // Group by category
              Map<String, double> incomeByCategory = {};
              Map<String, double> expenseByCategory = {};

              for (final transaction in filteredTransactions) {
                if (transaction.isIncome) {
                  incomeByCategory[transaction.category] =
                      (incomeByCategory[transaction.category] ?? 0) +
                      transaction.amount;
                } else {
                  expenseByCategory[transaction.category] =
                      (expenseByCategory[transaction.category] ?? 0) +
                      transaction.amount;
                }
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Period Selector
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.grey[800] : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: _periods.map((period) {
                          final isSelected = _selectedPeriod == period;
                          return Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedPeriod = period),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.green[600]
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  period,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.grey[600],
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Summary Cards
                    Row(
                      children: [
                        Expanded(
                          child: _buildSummaryCard(
                            title: "Income",
                            amount: incomeTotal,
                            color: Colors.green,
                            icon: Icons.arrow_downward,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildSummaryCard(
                            title: "Expenses",
                            amount: expenseTotal,
                            color: Colors.red,
                            icon: Icons.arrow_upward,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Balance Card
                    _buildBalanceCard(balance, savingsRate),

                    const SizedBox(height: 16),

                    // Budget Information Card
                    StreamBuilder<double>(
                      stream: _loanService.getAllLoans().map((loans) {
                        return loans
                            .where((loan) => loan.status != 'paid')
                            .fold(
                              0.0,
                              (sum, loan) => sum + loan.remainingAmount,
                            );
                      }),
                      builder: (context, loanSnapshot) {
                        final remainingLoans = loanSnapshot.data ?? 0.0;
                        return _buildBudgetInfoCard(
                          incomeTotal: incomeTotal,
                          expenseTotal: expenseTotal,
                          balance: balance,
                          remainingLoans: remainingLoans,
                          isDark: isDark,
                        );
                      },
                    ),

                    const SizedBox(height: 24),

                    // Chart Section
                    _buildChartSection(
                      incomeByCategory,
                      expenseByCategory,
                      isDark,
                    ),

                    const SizedBox(height: 24),

                    // Income by Category
                    if (incomeByCategory.isNotEmpty) ...[
                      _buildSectionHeader("Income by Category", isDark),
                      const SizedBox(height: 12),
                      ...incomeByCategory.entries
                          .map(
                            (e) => _buildCategoryTile(
                              e.key,
                              e.value,
                              true,
                              isDark,
                            ),
                          )
                          .toList(),
                      const SizedBox(height: 16),
                    ],

                    // Expenses by Category
                    if (expenseByCategory.isNotEmpty) ...[
                      _buildSectionHeader("Expenses by Category", isDark),
                      const SizedBox(height: 12),
                      ...expenseByCategory.entries
                          .map(
                            (e) => _buildCategoryTile(
                              e.key,
                              e.value,
                              false,
                              isDark,
                            ),
                          )
                          .toList(),
                    ],

                    const SizedBox(height: 20),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required double amount,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.9), color.withOpacity(0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "RWF ${_formatNumber(amount)}",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceCard(double balance, double savingsRate) {
    final isPositive = balance >= 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isPositive
              ? [Colors.blue[600]!, Colors.blue[800]!]
              : [Colors.orange[600]!, Colors.orange[800]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (isPositive ? Colors.blue : Colors.orange).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Net Balance",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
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
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isPositive ? Icons.trending_up : Icons.trending_down,
                      color: Colors.white,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      "${isPositive ? '+' : ''}${savingsRate.toStringAsFixed(1)}%",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            "RWF ${_formatNumber(balance)}",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isPositive
                ? "Great job! You're saving money"
                : "Consider reducing expenses",
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetInfoCard({
    required double incomeTotal,
    required double expenseTotal,
    required double balance,
    required double remainingLoans,
    required bool isDark,
  }) {
    final isPositive = balance >= 0;
    final difference = incomeTotal - expenseTotal;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.purple.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.account_balance_wallet_outlined,
                  color: Colors.purple[600],
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                "Budget Information",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              // Income Total
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.arrow_downward_rounded,
                        color: Colors.green[600],
                        size: 24,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "RWF ${_formatNumber(incomeTotal)}",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.green[600],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Income",
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Expense Total
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.arrow_upward_rounded,
                        color: Colors.red[600],
                        size: 24,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "RWF ${_formatNumber(expenseTotal)}",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.red[600],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Expenses",
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // Difference
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isPositive
                        ? Colors.green.withOpacity(0.1)
                        : Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        isPositive
                            ? Icons.trending_up_rounded
                            : Icons.trending_down_rounded,
                        color: isPositive ? Colors.green[600] : Colors.red[600],
                        size: 24,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "${isPositive ? '+' : ''}RWF ${_formatNumber(difference)}",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isPositive
                              ? Colors.green[600]
                              : Colors.red[600],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Difference",
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Remaining Loans
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: remainingLoans > 0
                        ? Colors.orange.withOpacity(0.1)
                        : Colors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        remainingLoans > 0
                            ? Icons.person_outline_rounded
                            : Icons.check_circle_outline_rounded,
                        color: remainingLoans > 0
                            ? Colors.orange[600]
                            : Colors.grey[600],
                        size: 24,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        remainingLoans > 0
                            ? "RWF ${_formatNumber(remainingLoans)}"
                            : "RWF 0",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: remainingLoans > 0
                              ? Colors.orange[600]
                              : Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Remaining Loan",
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChartSection(
    Map<String, double> incomeByCategory,
    Map<String, double> expenseByCategory,
    bool isDark,
  ) {
    final totalIncome = incomeByCategory.values.fold(0.0, (a, b) => a + b);
    final totalExpense = expenseByCategory.values.fold(0.0, (a, b) => a + b);
    final maxValue = totalIncome > totalExpense ? totalIncome : totalExpense;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Spending Overview",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              Icon(Icons.insights, color: Colors.green[400]),
            ],
          ),
          const SizedBox(height: 20),

          // Simple Bar Chart
          if (totalIncome > 0 || totalExpense > 0) ...[
            if (totalIncome > 0)
              _buildBarChart(
                label: "Income",
                amount: totalIncome,
                color: Colors.green,
                percentage: totalIncome / maxValue,
                isDark: isDark,
              ),
            const SizedBox(height: 16),
            if (totalExpense > 0)
              _buildBarChart(
                label: "Expenses",
                amount: totalExpense,
                color: Colors.red,
                percentage: totalExpense / maxValue,
                isDark: isDark,
              ),
          ] else
            Center(
              child: Column(
                children: [
                  Icon(Icons.show_chart, size: 60, color: Colors.grey[300]),
                  const SizedBox(height: 12),
                  Text(
                    "No data for this period",
                    style: TextStyle(color: Colors.grey[400]),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBarChart({
    required String label,
    required double amount,
    required Color color,
    required double percentage,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.grey[300] : Colors.grey[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            Text(
              "RWF ${_formatNumber(amount)}",
              style: TextStyle(
                fontSize: 14,
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Stack(
          children: [
            Container(
              height: 12,
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            Container(
              height: 12,
              width: percentage * 200,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color, color.withOpacity(0.7)],
                  begin: Alignment.topLeft,
                  end: Alignment.topRight,
                ),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            _selectedPeriod,
            style: TextStyle(
              color: Colors.green[700],
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryTile(
    String title,
    double amount,
    bool isIncome,
    bool isDark,
  ) {
    final color = _getCategoryColor(title, isIncome);
    final icon = _getCategoryIcon(title);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 24),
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
                Text(
                  "${isIncome ? 'Income' : 'Expense'}",
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.grey[400] : Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
          Text(
            "${isIncome ? '+' : '-'}RWF ${_formatNumber(amount)}",
            style: TextStyle(
              fontSize: 16,
              color: isIncome ? Colors.green[600] : Colors.red[600],
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _exportData(BuildContext context) async {
    // Show loading indicator
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: const [
            CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation(Colors.white),
            ),
            SizedBox(width: 16),
            Text("Generating PDF report..."),
          ],
        ),
        backgroundColor: Colors.green[600],
        duration: const Duration(seconds: 2),
      ),
    );

    try {
      // Get transactions from the stream
      final allTransactions = await _transactionService
          .getAllTransactions()
          .first;
      final filteredTransactions = _filterTransactions(allTransactions);

      // Get loans
      final loans = await _loanService.getAllLoans().first;

      // Calculate totals
      double incomeTotal = 0;
      double expenseTotal = 0;
      Map<String, double> incomeByCategory = {};
      Map<String, double> expenseByCategory = {};

      for (final transaction in filteredTransactions) {
        if (transaction.isIncome) {
          incomeTotal += transaction.amount;
          incomeByCategory[transaction.category] =
              (incomeByCategory[transaction.category] ?? 0) +
              transaction.amount;
        } else {
          expenseTotal += transaction.amount;
          expenseByCategory[transaction.category] =
              (expenseByCategory[transaction.category] ?? 0) +
              transaction.amount;
        }
      }

      // Generate PDF
      final pdf = await _generatePdf(
        transactions: filteredTransactions,
        incomeTotal: incomeTotal,
        expenseTotal: expenseTotal,
        incomeByCategory: incomeByCategory,
        expenseByCategory: expenseByCategory,
        loans: loans,
      );

      // Share/Save PDF
      await Printing.sharePdf(
        bytes: await pdf.save(),
        filename:
            'financial_report_${_selectedPeriod.toLowerCase()}_${DateTime.now().millisecondsSinceEpoch}.pdf',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Text("PDF exported successfully!"),
              ],
            ),
            backgroundColor: Colors.green[600],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 12),
                Text("Error generating PDF: ${e.toString()}"),
              ],
            ),
            backgroundColor: Colors.red[600],
          ),
        );
      }
    }
  }
}
