bool isValidPhoneInput(String input) {
  final s = input.replaceAll(RegExp(r'\D'), '');
  return s.length >= 10; // allow 10+ digits
}

String formatPhoneForIndia(String input) {
  final s = input.replaceAll(RegExp(r'\D'), '');
  if (s.startsWith('0')) return '+91${s.substring(1)}';
  if (s.startsWith('91') && s.length == 12) return '+$s';
  if (s.length == 10) return '+91$s';
  if (s.startsWith('+')) return s;
  return '+$s';
}

bool isValidOtp(String otp) => otp.trim().length == 6;
