import 'package:flutter/material.dart';
import 'package:budjet_traker/utils/theme_provider.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _pushNotifications = true;
  bool _emailNotifications = false;
  bool _smsNotifications = false;
  bool _transactionAlerts = true;
  bool _budgetAlerts = true;
  bool _loanReminders = true;
  bool _promotionalOffers = false;
  String _selectedSound = "Default";

  final List<String> _sounds = ["Default", "Silent", "Vibrate", "Custom"];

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
              "Notifications",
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
                // Notifications Header
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.orange[600]!, Colors.orange[800]!],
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
                          Icons.notifications_active,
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
                              "Stay Notified",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              "Customize your notification preferences",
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

                // Notification Channels
                _buildSectionTitle("Notification Channels", isDark),
                const SizedBox(height: 12),
                _buildToggleCard(
                  isDark: isDark,
                  icon: Icons.notifications,
                  iconColor: Colors.green,
                  title: "Push Notifications",
                  subtitle: "Receive notifications on your device",
                  value: _pushNotifications,
                  onChanged: (value) {
                    setState(() {
                      _pushNotifications = value;
                    });
                  },
                ),
                const SizedBox(height: 12),
                _buildToggleCard(
                  isDark: isDark,
                  icon: Icons.email,
                  iconColor: Colors.blue,
                  title: "Email Notifications",
                  subtitle: "Receive updates via email",
                  value: _emailNotifications,
                  onChanged: (value) {
                    setState(() {
                      _emailNotifications = value;
                    });
                  },
                ),
                const SizedBox(height: 12),
                _buildToggleCard(
                  isDark: isDark,
                  icon: Icons.sms,
                  iconColor: Colors.purple,
                  title: "SMS Notifications",
                  subtitle: "Receive updates via SMS",
                  value: _smsNotifications,
                  onChanged: (value) {
                    setState(() {
                      _smsNotifications = value;
                    });
                  },
                ),
                const SizedBox(height: 24),

                // Alert Types
                _buildSectionTitle("Alert Types", isDark),
                const SizedBox(height: 12),
                _buildToggleCard(
                  isDark: isDark,
                  icon: Icons.swap_horiz,
                  iconColor: Colors.teal,
                  title: "Transaction Alerts",
                  subtitle: "Get notified about new transactions",
                  value: _transactionAlerts,
                  onChanged: (value) {
                    setState(() {
                      _transactionAlerts = value;
                    });
                  },
                ),
                const SizedBox(height: 12),
                _buildToggleCard(
                  isDark: isDark,
                  icon: Icons.account_balance_wallet,
                  iconColor: Colors.orange,
                  title: "Budget Alerts",
                  subtitle: "Alerts when approaching budget limits",
                  value: _budgetAlerts,
                  onChanged: (value) {
                    setState(() {
                      _budgetAlerts = value;
                    });
                  },
                ),
                const SizedBox(height: 12),
                _buildToggleCard(
                  isDark: isDark,
                  icon: Icons.money_off,
                  iconColor: Colors.red,
                  title: "Loan Reminders",
                  subtitle: "Reminders for loan payments",
                  value: _loanReminders,
                  onChanged: (value) {
                    setState(() {
                      _loanReminders = value;
                    });
                  },
                ),
                const SizedBox(height: 12),
                _buildToggleCard(
                  isDark: isDark,
                  icon: Icons.campaign,
                  iconColor: Colors.indigo,
                  title: "Promotional Offers",
                  subtitle: "Receive promotional content",
                  value: _promotionalOffers,
                  onChanged: (value) {
                    setState(() {
                      _promotionalOffers = value;
                    });
                  },
                ),
                const SizedBox(height: 24),

                // Sound Settings
                _buildSectionTitle("Sound Settings", isDark),
                const SizedBox(height: 12),
                _buildSoundCard(isDark),
                const SizedBox(height: 24),

                // Quiet Hours
                _buildSectionTitle("Quiet Hours", isDark),
                const SizedBox(height: 12),
                _buildQuietHoursCard(isDark),
                const SizedBox(height: 32),

                // Save Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Notification settings saved!"),
                          backgroundColor: Colors.green,
                        ),
                      );
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      "Save Preferences",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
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
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: isDark ? Colors.white : Colors.black87,
      ),
    );
  }

  Widget _buildToggleCard({
    required bool isDark,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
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
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeColor: Colors.green,
              activeTrackColor: Colors.green.withOpacity(0.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSoundCard(bool isDark) {
    return Container(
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
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.volume_up, color: Colors.blue),
        ),
        title: Text(
          "Notification Sound",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        subtitle: Text(
          _selectedSound,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? Colors.grey[400] : Colors.grey[600],
          ),
        ),
        trailing: DropdownButton<String>(
          value: _selectedSound,
          underline: const SizedBox(),
          icon: Icon(
            Icons.arrow_drop_down,
            color: isDark ? Colors.grey[400] : Colors.grey[600],
          ),
          items: _sounds.map((sound) {
            return DropdownMenuItem(value: sound, child: Text(sound));
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedSound = value!;
            });
          },
        ),
      ),
    );
  }

  Widget _buildQuietHoursCard(bool isDark) {
    return Container(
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
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.purple.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.bedtime, color: Colors.purple),
        ),
        title: Text(
          "Quiet Hours",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        subtitle: Text(
          "10:00 PM - 7:00 AM",
          style: TextStyle(
            fontSize: 12,
            color: isDark ? Colors.grey[400] : Colors.grey[600],
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: isDark ? Colors.grey[500] : Colors.grey[400],
        ),
        onTap: () {
          // Show quiet hours picker
        },
      ),
    );
  }
}
