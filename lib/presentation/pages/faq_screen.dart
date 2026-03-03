import 'package:flutter/material.dart';
import 'package:budjet_traker/utils/theme_provider.dart';

class FAQScreen extends StatefulWidget {
  const FAQScreen({super.key});

  @override
  State<FAQScreen> createState() => _FAQScreenState();
}

class _FAQScreenState extends State<FAQScreen> {
  final List<Map<String, String>> _faqs = [
    {
      'question': 'How do I add a new transaction?',
      'answer':
          'Tap the green + button in the bottom navigation bar. Select either Income or Expense, enter the amount, category, and other details, then save.',
    },
    {
      'question': 'How do I create a wallet?',
      'answer':
          'Go to the Wallet tab and tap the + button. Enter your wallet name, initial balance, and select a type (Cash, Bank, Savings, or Deposit).',
    },
    {
      'question': 'How do I track loans I gave?',
      'answer':
          'In the Wallet tab, scroll to the Loans section. Tap the orange "Loans Given" card and add a new loan with the person\'s name and amount.',
    },
    {
      'question': 'How do I record a payment for a loan?',
      'answer':
          'Find the loan in the Loans section and tap "Payment" to record the amount received from the borrower.',
    },
    {
      'question': 'How does the statistics work?',
      'answer':
          'The Statistics tab shows your income, expenses, and savings over different time periods (Week, Month, Year, or All time). Use the tabs to switch between periods.',
    },
    {
      'question': 'Can I delete a transaction?',
      'answer':
          'Yes, tap on any transaction in the Recent Transactions list to see its details, then tap the Delete button.',
    },
    {
      'question': 'Is my data secure?',
      'answer':
          'Yes, all your data is stored securely in Firebase cloud. Your information is encrypted and protected.',
    },
    {
      'question': 'How do I change the app theme?',
      'answer':
          'Go to Profile > Settings and toggle the Dark Mode switch to enable or disable dark theme.',
    },
  ];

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
            backgroundColor: isDark ? Colors.grey[850] : Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back,
                color: isDark ? Colors.white : Colors.black,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              "FAQ",
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _faqs.length,
            itemBuilder: (context, index) {
              final faq = _faqs[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[800] : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  iconColor: Colors.green,
                  collapsedIconColor: isDark
                      ? Colors.grey[400]!
                      : Colors.grey[600]!,
                  title: Text(
                    faq['question']!,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black87,
                      fontSize: 15,
                    ),
                  ),
                  children: [
                    Text(
                      faq['answer']!,
                      style: TextStyle(
                        color: isDark ? Colors.grey[300] : Colors.grey[600],
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
