import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthController authController = Get.find();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController otpController = TextEditingController();

  // State variables
  final RxBool otpSent = false.obs;
  final RxString selectedCountryCode = '+91'.obs;
  final RxString selectedCountryFlag = '🇮🇳'.obs;

  // Timer State
  Timer? _timer;
  final RxInt _start = 120.obs; // 2 minutes = 120 seconds
  final RxBool _isResendEnabled = false.obs;

  // Theme
  final Color primaryColor = Colors.deepPurple;

  @override
  void dispose() {
    _timer?.cancel();
    phoneController.dispose();
    otpController.dispose();
    super.dispose();
  }

  void startTimer() {
    _start.value = 120;
    _isResendEnabled.value = false;
    _timer?.cancel();
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (_start.value == 0) {
        _isResendEnabled.value = true;
        timer.cancel();
      } else {
        _start.value--;
      }
    });
  }

  String get timerText {
    int minutes = _start.value ~/ 60;
    int seconds = _start.value % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.deepPurple.shade800, Colors.deepPurple.shade400],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Card(
                elevation: 12,
                shadowColor: Colors.black26,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Obx(() => AnimatedSwitcher(
                    duration: Duration(milliseconds: 300),
                    child: !otpSent.value
                        ? _buildPhoneInputStep()
                        : _buildOtpInputStep(),
                  )),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- Step 1: Phone Input ---

  Widget _buildPhoneInputStep() {
    return Column(
      key: ValueKey(1),
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.deepPurple.shade50,
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.phone_android_rounded, size: 40, color: primaryColor),
        ),
        SizedBox(height: 24),
        Text(
          'Welcome Back',
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.grey[800]),
        ),
        SizedBox(height: 8),
        Text(
          'Enter your number to continue',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey[500], fontSize: 14),
        ),
        SizedBox(height: 32),

        // Phone Field with Country Picker
        Container(

          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Row(
            children: [
              // Country Picker
              InkWell(
                onTap: () => _showCountryPicker(),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                  decoration: BoxDecoration(
                    border: Border(right: BorderSide(color: Colors.grey[300]!)),
                  ),
                  child: Row(
                    children: [
                      Text(selectedCountryFlag.value, style: TextStyle(fontSize: 20)),
                      SizedBox(width: 4),
                      Text(selectedCountryCode.value, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[700])),
                      Icon(Icons.arrow_drop_down, color: Colors.grey[600], size: 18),
                    ],
                  ),
                ),
              ),
              // Phone Input
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 0.5),
                    decoration: InputDecoration(
                      hintText: '1234567890',
                      hintStyle: TextStyle(color: Colors.grey[400]),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 16),
                    ),
                    onChanged: (val) {
                      // Logic: Auto-select India if 10 digits are typed
                      if (val.length == 10) {
                        selectedCountryCode.value = "+91";
                        selectedCountryFlag.value = "🇮🇳";
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 24),

        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: authController.isLoading.value ? null : _sendOTP,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 4,
            ),
            child: authController.isLoading.value
                ? SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Text('Get OTP', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ),
      ],
    );
  }

  // --- Step 2: OTP Input ---

  Widget _buildOtpInputStep() {
    return Column(
      key: ValueKey(2),
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.lock_outline_rounded, size: 40, color: Colors.green),
        ),
        SizedBox(height: 24),
        Text(
          'Verification',
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.grey[800]),
        ),
        SizedBox(height: 8),
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: TextStyle(color: Colors.grey[500], fontSize: 14),
            children: [
              TextSpan(text: 'Enter the code sent to '),
              TextSpan(
                text: "${selectedCountryCode.value} ${phoneController.text}",
                style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        SizedBox(height: 32),

        TextField(
          controller: otpController,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          maxLength: 6,
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 8),
          decoration: InputDecoration(
            counterText: "", // Hides the tiny character counter
            hintText: '------',
            hintStyle: TextStyle(color: Colors.grey[300]),
            fillColor: Colors.grey[100],
            filled: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: primaryColor, width: 2)),
          ),
        ),

        SizedBox(height: 24),

        // Timer & Resend
        Obx(() => Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.timer_outlined, size: 16, color: _isResendEnabled.value ? Colors.grey : primaryColor),
            SizedBox(width: 6),
            Text(
              _isResendEnabled.value ? "Time expired" : timerText,
              style: TextStyle(
                color: _isResendEnabled.value ? Colors.grey : primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        )),

        SizedBox(height: 8),

        Obx(() => TextButton(
          onPressed: _isResendEnabled.value ? _resendOTP : null,
          child: Text(
            "Resend OTP",
            style: TextStyle(
              color: _isResendEnabled.value ? primaryColor : Colors.grey[400],
              fontWeight: FontWeight.bold,
            ),
          ),
        )),

        SizedBox(height: 20),

        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: authController.isLoading.value ? null : _verifyOTP,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 4,
            ),
            child: authController.isLoading.value
                ? SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Text('Verify & Login', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ),
        SizedBox(height: 10),
        TextButton(
          onPressed: () {
            otpSent.value = false;
            _timer?.cancel();
          },
          child: Text('Change Number', style: TextStyle(color: Colors.grey[600])),
        ),
      ],
    );
  }

  // --- Logic Helpers ---

  void _sendOTP() {
    if (phoneController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Please enter a valid phone number', backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }

    // Combine Code + Number
    String fullNumber = "${selectedCountryCode.value}${phoneController.text.trim()}";

    authController.sendOTP(fullNumber);
    otpSent.value = true;
    startTimer();
  }

  void _resendOTP() {
    startTimer();
    String fullNumber = "${selectedCountryCode.value}${phoneController.text.trim()}";
    authController.sendOTP(fullNumber); // Assuming API handles resend same way
    Get.snackbar("Sent", "OTP has been resent successfully", backgroundColor: Colors.green, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
  }

  void _verifyOTP() {
    if (otpController.text.trim().length != 6) {
      Get.snackbar('Error', 'Please enter a valid 6-digit OTP', backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }
    authController.verifyOTP(otpController.text.trim());
  }

  // --- Simple Country Picker Dialog ---

  void _showCountryPicker() {
    final countries = [
      {'code': '+91', 'flag': '🇮🇳', 'name': 'India'},
      {'code': '+1',  'flag': '🇺🇸', 'name': 'USA'},
      {'code': '+44', 'flag': '🇬🇧', 'name': 'UK'},
      {'code': '+81', 'flag': '🇯🇵', 'name': 'Japan'},
      {'code': '+86', 'flag': '🇨🇳', 'name': 'China'},
      {'code': '+49', 'flag': '🇩🇪', 'name': 'Germany'},
      {'code': '+33', 'flag': '🇫🇷', 'name': 'France'},
      {'code': '+7',  'flag': '🇷🇺', 'name': 'Russia'},
      {'code': '+971','flag': '🇦🇪', 'name': 'UAE'},
    ];

    Get.bottomSheet(
      Container(
        padding: EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Select Country", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            SizedBox(height: 10),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: countries.length,
                itemBuilder: (context, index) {
                  final country = countries[index];
                  return ListTile(
                    leading: Text(country['flag']!, style: TextStyle(fontSize: 24)),
                    title: Text(country['name']!),
                    trailing: Text(country['code']!, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                    onTap: () {
                      selectedCountryCode.value = country['code']!;
                      selectedCountryFlag.value = country['flag']!;
                      Get.back();
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}