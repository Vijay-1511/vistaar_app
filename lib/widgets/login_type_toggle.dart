import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vistaar_app/screens/login_screen.dart';

class LoginTypeToggle extends StatelessWidget {
  final LoginType loginType;
  final WidgetRef ref;

  const LoginTypeToggle({required this.loginType, required this.ref, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFF0B8F3D)),
      ),
      child: Row(
        children: [
          ToggleButton(
            title: 'Farmer ID',
            selected: loginType == LoginType.farmerId,
            onTap: () => ref.read(loginTypeProvider.notifier).state = LoginType.farmerId,
          ),
          ToggleButton(
            title: 'Mobile No.',
            selected: loginType == LoginType.mobile,
            onTap: () => ref.read(loginTypeProvider.notifier).state = LoginType.mobile,
          ),
        ],
      ),
    );
  }
}

class ToggleButton extends StatelessWidget {
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const ToggleButton({
    required this.title,
    required this.selected,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF0B8F3D) : Colors.white,
            borderRadius: BorderRadius.circular(30),
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: TextStyle(
              color: selected ? Colors.white : const Color(0xFF0B8F3D),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
