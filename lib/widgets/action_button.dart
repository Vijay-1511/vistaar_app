import 'package:flutter/material.dart';

class ActionButton extends StatelessWidget {
  final bool isLoading;
  final String title;
  final VoidCallback onPressed;

  const ActionButton({
    required this.isLoading,
    required this.title,
    required this.onPressed,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0B8F3D),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          ),
          onPressed: isLoading ? null : onPressed,
          child: isLoading
              ? const CircularProgressIndicator(color: Colors.white)
              : Text(title, style: const TextStyle(fontSize: 16, color: Colors.white)),
        ),
      ),
    );
  }
}
