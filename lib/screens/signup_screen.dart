// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../providers/auth_provider.dart';
// import 'home_screen.dart';

// class SignupScreen extends ConsumerStatefulWidget {
//   static const routeName = '/signup';
//   const SignupScreen({super.key});

//   @override
//   ConsumerState<SignupScreen> createState() => _SignupScreenState();
// }

// class _SignupScreenState extends ConsumerState<SignupScreen> {
//   final _nameCtrl = TextEditingController();
//   bool _loading = false;

//   @override
//   void dispose() {
//     _nameCtrl.dispose();
//     super.dispose();
//   }

//   Future<void> _save() async {
//     final name = _nameCtrl.text.trim();
//     if (name.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter your name')));
//       return;
//     }
//     setState(() => _loading = true);
//     await ref.read(authProvider.notifier).updateProfile(name);
//     setState(() => _loading = false);
//     Navigator.pushReplacementNamed(context, HomeScreen.routeName);
//   }

//   @override
//   Widget build(BuildContext context) {
//     final profile = ref.watch(authProvider).profile;
//     final phone = profile?['phone'] ?? '';
//     return Scaffold(
//       appBar: AppBar(title: const Text('Complete Profile')),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Card(
//           elevation: 4,
//           child: Padding(
//             padding: const EdgeInsets.all(14),
//             child: Column(
//               children: [
//                 const Text('Tell us about yourself', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//                 const SizedBox(height: 12),
//                 Text('Phone: $phone'),
//                 const SizedBox(height: 12),
//                 TextField(
//                   controller: _nameCtrl,
//                   decoration: const InputDecoration(labelText: 'Full name', border: OutlineInputBorder()),
//                 ),
//                 const SizedBox(height: 14),
//                 SizedBox(
//                   width: double.infinity,
//                   child: ElevatedButton(
//                     onPressed: _loading ? null : _save,
//                     child: _loading ? const CircularProgressIndicator(color: Colors.white) : const Text('Save & Continue'),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vistaar_app/providers/auth_provider.dart';

import '../widgets/login_header.dart';
import '../widgets/app_input_field.dart';
import '../widgets/action_button.dart';
import '../providers/auth_provider.dart';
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
