import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:vistaar_app/widgets/action_button.dart';
import 'package:vistaar_app/widgets/app_input_field.dart';
import 'package:vistaar_app/widgets/login_header.dart';
import 'package:vistaar_app/widgets/login_type_toggle.dart';
import '../providers/auth_provider.dart';
import 'home_screen.dart';

enum LoginType { farmerId, mobile }

final loginTypeProvider =
    StateProvider<LoginType>((ref) => LoginType.mobile);

class LoginScreen extends ConsumerWidget {
  LoginScreen({super.key});

  static const routeName = '/login';

  final mobileController = TextEditingController();
  final farmerIdController = TextEditingController();
  final otpController = TextEditingController();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loginType = ref.watch(loginTypeProvider);
    final authState = ref.watch(authProvider);
    final authNotifier = ref.read(authProvider.notifier);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            const LoginHeader(),
            const SizedBox(height: 30),
            LoginTypeToggle(loginType: loginType, ref: ref),
            const SizedBox(height: 25),
            if (authState.error != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(authState.error!, style: const TextStyle(color: Colors.red)),
              ),
            const SizedBox(height: 10),
            if (!authState.otpSent)
              AppInputField(
                controller: loginType == LoginType.mobile
                    ? mobileController
                    : farmerIdController,
                hintText: loginType == LoginType.mobile
                    ? 'Enter mobile number'
                    : 'Enter your Farmer ID',
                prefixText: loginType == LoginType.mobile ? '+91 ' : null,
                maxLength: loginType == LoginType.mobile ? 10 : null,
              ),
            if (authState.otpSent)
              AppInputField(controller: otpController, hintText: 'Enter OTP'),
            const SizedBox(height: 25),
            ActionButton(
              isLoading: authState.isloading,
              title: authState.otpSent ? 'Verify OTP' : 'Send OTP',
              onPressed: () async {
                if (loginType == LoginType.mobile && !authState.otpSent) {
                  final mobile = mobileController.text.trim();
                  if (mobile.length != 10) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Enter valid 10-digit mobile number')),
                    );
                    return;
                  }
                  authNotifier.sendOtp('+91$mobile');
                } else if (loginType == LoginType.mobile && authState.otpSent) {
                  final success = await authNotifier.verifyOtp(
                    otpController.text.trim(),
                  );
                  if (success && context.mounted) {
                    Navigator.pushReplacementNamed(context, HomeScreen.routeName);
                  }
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Farmer ID login coming soon')),
                  );
                }
              },
            ),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, '/signup'),
              child: const Text(
                "Don't have an account? Click here for registration",
                style: TextStyle(color: Color(0xFF0B8F3D)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
