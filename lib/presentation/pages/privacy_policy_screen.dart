import 'package:flutter/material.dart';
import 'package:budjet_traker/utils/theme_provider.dart';

class PrivacyPolicyScreen extends StatefulWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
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
              "Privacy Policy",
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Privacy Header
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.indigo[600]!, Colors.indigo[800]!],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.privacy_tip,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Your Privacy Matters",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              "Last updated: January 2024",
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Introduction
                _buildSectionTitle("1. Introduction", isDark),
                const SizedBox(height: 8),
                _buildContent(
                  "Budget Tracker is committed to protecting your privacy. This Privacy Policy explains how we collect, use, disclose, and safeguard your information when you use our mobile application.",
                  isDark,
                ),
                const SizedBox(height: 20),

                // Data Collection
                _buildSectionTitle("2. Information We Collect", isDark),
                const SizedBox(height: 8),
                _buildContent(
                  "We collect the following types of information:\n\n"
                  "• Personal Information: Name, email address, phone number\n"
                  "• Financial Data: Transaction history, wallet balances, loan details\n"
                  "• Device Information: Device type, operating system, unique device identifiers\n"
                  "• Usage Data: App features used, interaction patterns",
                  isDark,
                ),
                const SizedBox(height: 20),

                // How We Use Data
                _buildSectionTitle("3. How We Use Your Information", isDark),
                const SizedBox(height: 8),
                _buildContent(
                  "We use your information to:\n\n"
                  "• Provide and maintain our services\n"
                  "• Process your transactions and manage your finances\n"
                  "• Send you important updates and notifications\n"
                  "• Improve our app and user experience\n"
                  "• Comply with legal obligations",
                  isDark,
                ),
                const SizedBox(height: 20),

                // Data Sharing
                _buildSectionTitle("4. Data Sharing & Disclosure", isDark),
                const SizedBox(height: 8),
                _buildContent(
                  "We may share your information with:\n\n"
                  "• Service Providers: Third-party vendors who help us operate our app\n"
                  "• Firebase: For authentication and cloud storage (see Firebase Privacy Policy)\n"
                  "• Legal Authorities: When required by law or to protect our rights\n\n"
                  "We do NOT sell your personal information to third parties.",
                  isDark,
                ),
                const SizedBox(height: 20),

                // Data Security
                _buildSectionTitle("5. Data Security", isDark),
                const SizedBox(height: 8),
                _buildContent(
                  "We implement appropriate security measures to protect your personal information:\n\n"
                  "• Encryption: Data is encrypted in transit and at rest\n"
                  "• Authentication: Secure Firebase authentication\n"
                  "• Access Control: Limited access to personal data\n"
                  "• Regular Audits: Security practices are reviewed regularly",
                  isDark,
                ),
                const SizedBox(height: 20),

                // User Rights
                _buildSectionTitle("6. Your Rights", isDark),
                const SizedBox(height: 8),
                _buildContent(
                  "You have the following rights regarding your data:\n\n"
                  "• Access: View and download your personal data\n"
                  "• Correction: Request correction of inaccurate data\n"
                  "• Deletion: Request deletion of your account and data\n"
                  "• Export: Export your data in a portable format\n"
                  "• Opt-out: Unsubscribe from promotional communications",
                  isDark,
                ),
                const SizedBox(height: 20),

                // Children Privacy
                _buildSectionTitle("7. Children's Privacy", isDark),
                const SizedBox(height: 8),
                _buildContent(
                  "Our app is not intended for children under 13. We do not knowingly collect personal information from children under 13. If you become aware that a child has provided us with personal information, please contact us.",
                  isDark,
                ),
                const SizedBox(height: 20),

                // Changes to Policy
                _buildSectionTitle("8. Changes to This Policy", isDark),
                const SizedBox(height: 8),
                _buildContent(
                  "We may update this Privacy Policy from time to time. We will notify you of any changes by posting the new policy on this page and updating the 'Last updated' date. You are advised to review this Privacy periodically for any changes.",
                  isDark,
                ),
                const SizedBox(height: 20),

                // Contact Us
                _buildSectionTitle("9. Contact Us", isDark),
                const SizedBox(height: 8),
                _buildContent(
                  "If you have any questions about this Privacy Policy, please contact us:\n\n"
                  "• Email: support@budgettracker.com\n"
                  "• Phone: +250 788 000 000\n"
                  "• Address: Kigali, Rwanda",
                  isDark,
                ),
                const SizedBox(height: 32),

                // Consent
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey[800] : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.green.withOpacity(0.3),
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green, size: 48),
                      const SizedBox(height: 12),
                      Text(
                        "By using Budget Tracker, you agree to this Privacy Policy",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: isDark ? Colors.grey[300] : Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: isDark ? Colors.white : Colors.black87,
      ),
    );
  }

  Widget _buildContent(String content, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        content,
        style: TextStyle(
          fontSize: 14,
          color: isDark ? Colors.grey[300] : Colors.grey[600],
          height: 1.6,
        ),
      ),
    );
  }
}
