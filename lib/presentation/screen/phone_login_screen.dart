import 'package:flutter/material.dart';
import 'package:budjet_traker/services/auth_service.dart';
import 'package:budjet_traker/presentation/screen/otp_screen.dart';

class PhoneLoginScreen extends StatefulWidget {
  const PhoneLoginScreen({super.key});

  @override
  State<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends State<PhoneLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final AuthService _authService = AuthService();

  bool _isLoading = false;
  String? _errorMessage;
  String _countryCode = '+1'; // Default to US

  // List of common country codes
  final List<Map<String, String>> _countryCodes = [
    // East Africa
    {'code': '+254', 'name': 'Kenya'},
    {'code': '+255', 'name': 'Tanzania'},
    {'code': '+256', 'name': 'Uganda'},
    {'code': '+250', 'name': 'Rwanda'},
    {'code': '+257', 'name': 'Burundi'},
    {'code': '+211', 'name': 'South Sudan'},
    {'code': '+251', 'name': 'Ethiopia'},
    {'code': '+252', 'name': 'Somalia'},
    {'code': '+291', 'name': 'Eritrea'},
    {'code': '+253', 'name': 'Djibouti'},
    {'code': '+230', 'name': 'Mauritius'},
    {'code': '+248', 'name': 'Seychelles'},
    {'code': '+269', 'name': 'Comoros'},
    {'code': '+261', 'name': 'Madagascar'},
    // Other countries
    {'code': '+1', 'name': 'US/Canada'},
    {'code': '+44', 'name': 'UK'},
    {'code': '+91', 'name': 'India'},
    {'code': '+86', 'name': 'China'},
    {'code': '+81', 'name': 'Japan'},
    {'code': '+49', 'name': 'Germany'},
    {'code': '+33', 'name': 'France'},
    {'code': '+61', 'name': 'Australia'},
    {'code': '+55', 'name': 'Brazil'},
    {'code': '+234', 'name': 'Nigeria'},
  ];

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  String _getFullPhoneNumber() {
    // Remove any spaces or dashes from the phone number
    String phone = _phoneController.text.replaceAll(RegExp(r'[\s\-]'), '');

    // Remove any leading + or country code if already included
    // This prevents double country codes like +250+250...
    if (phone.startsWith('+')) {
      phone = phone.substring(1); // Remove the leading +
    }

    // Check if the phone number already starts with a known country code
    for (var country in _countryCodes) {
      String code = country['code']!.replaceAll('+', '');
      if (phone.startsWith(code)) {
        phone = phone.substring(code.length);
        break;
      }
    }

    // Remove any leading zeros that might conflict with country code
    // (e.g., 0795191841 becomes 795191841 for Rwanda +250)
    phone = phone.replaceFirst(RegExp(r'^0+'), '');

    return '$_countryCode$phone';
  }

  Future<void> _sendOtp() async {
    if (!_formKey.currentState!.validate()) return;

    print('Send OTP button pressed');

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final fullPhoneNumber = _getFullPhoneNumber();
    print('Full phone number: $fullPhoneNumber');

    try {
      await _authService.verifyPhoneNumber(
        phoneNumber: fullPhoneNumber,
        onOtpSent: (verificationId) {
          // Navigate to OTP screen
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => OtpScreen(
                verificationId: verificationId,
                phoneNumber: fullPhoneNumber,
              ),
            ),
          );
        },
        onVerificationFailed: (message) {
          setState(() {
            _isLoading = false;
            _errorMessage = message;
          });
        },
        onVerificationCompleted: (credential) {
          // This is handled automatically, but we navigate on success
          setState(() {
            _isLoading = false;
          });
        },
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to send OTP. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDark ? Colors.white : Colors.black,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [const Color(0xFF1B5E20), Colors.grey[900]!]
                : [const Color(0xFF4CAF50), Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.phone_android_rounded, size: 80, color: Colors.white),
            const SizedBox(height: 40),
            Text(
              "Phone Login",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              "Enter your phone number to receive\nan OTP verification code",
              style: TextStyle(
                fontSize: 16,
                color: isDark ? Colors.grey[300] : Colors.black54,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  // Country Code Selector
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.grey[800] : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _countryCode,
                        isExpanded: true,
                        dropdownColor: isDark ? Colors.grey[800] : Colors.white,
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black87,
                          fontSize: 16,
                        ),
                        items: _countryCodes.map((country) {
                          return DropdownMenuItem(
                            value: country['code'],
                            child: Text(
                              '${country['code']} (${country['name']})',
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _countryCode = value;
                            });
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Phone Number Input
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontSize: 18,
                    ),
                    decoration: InputDecoration(
                      hintText: "Enter phone number (without country code)",
                      hintStyle: TextStyle(
                        color: isDark ? Colors.grey[500] : Colors.grey[400],
                      ),
                      filled: true,
                      fillColor: isDark ? Colors.grey[800] : Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Color(0xFF4CAF50),
                          width: 2,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.red),
                      ),
                      prefixIcon: Icon(
                        Icons.phone,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your phone number';
                      }
                      if (value.length < 7) {
                        return 'Please enter a valid phone number';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  // Error Message
                  if (_errorMessage != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.red.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  // Send OTP Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4CAF50),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        disabledBackgroundColor: Colors.grey,
                      ),
                      onPressed: _isLoading ? null : _sendOtp,
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : const Text(
                              "Send OTP",
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Privacy note
            Text(
              "By continuing, you agree to receive an OTP\non your phone number",
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.grey[400] : Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
