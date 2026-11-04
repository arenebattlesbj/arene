String normalizeAuthPhone(String phone) {
  final normalized = phone.replaceAll(RegExp(r'[\s.-]'), '');
  if (RegExp(r'^00229\d+$').hasMatch(normalized)) {
    return '+${normalized.substring(2)}';
  }
  if (RegExp(r'^229\d+$').hasMatch(normalized)) return '+$normalized';
  if (RegExp(r'^0\d{9}$').hasMatch(normalized)) return '+229$normalized';
  return normalized;
}

bool isValidAuthPhone(String phone) =>
    RegExp(r'^\+?[0-9]{7,15}$').hasMatch(normalizeAuthPhone(phone));
