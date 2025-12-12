import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vistaar_app/providers/auth_provider.dart';
import 'package:vistaar_app/widgets/login_header.dart';
import 'package:vistaar_app/widgets/app_input_field.dart';
import 'package:vistaar_app/widgets/action_button.dart';
import 'home_screen.dart';

class SignupScreen extends ConsumerWidget {
  SignupScreen({super.key});

  static const routeName = '/signup';

  final nameController = TextEditingController();
  final mobileController = TextEditingController();
  final otpController = TextEditingController();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final authNotifier = ref.read(authProvider.notifier);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            const LoginHeader(),
            const SizedBox(height: 30),

            AppInputField(
                controller: nameController,
                hintText: 'Enter your name',
                keyboardType: TextInputType.name,
                maxLength: 50,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]')),
                ],
            ),


            const SizedBox(height: 16),

            if (!authState.otpSent)
              AppInputField(
                controller: mobileController,
                hintText: 'Enter mobile number',
                prefixText: '+91 ',
                maxLength: 10,
              ),

            if (authState.otpSent)
              AppInputField(controller: otpController, hintText: 'Enter OTP'),

            const SizedBox(height: 25),

            ActionButton(
              isLoading: authState.isloading,
              title: authState.otpSent ? 'Verify OTP' : 'Send OTP',
              onPressed: () async {
                final name = nameController.text.trim();
                final mobile = mobileController.text.trim();

                if (name.isEmpty) {
                  _showError(context, 'Enter your name');
                  return;
                }

                if (!authState.otpSent) {
                  if (mobile.length != 10) {
                    _showError(context, 'Enter valid 10-digit mobile number');
                    return;
                  }

                  authNotifier.sendOtp('+91$mobile');
                } else {
                  final success = await authNotifier.verifyOtp(
                    otpController.text.trim(),
                  );

                  if (success && context.mounted) {
                    authNotifier.saveUser(name: name, mobile: '+91$mobile');

                    Navigator.pushReplacementNamed(
                      context,
                      HomeScreen.routeName,
                    );
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showError(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}
