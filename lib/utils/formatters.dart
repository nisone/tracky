import 'package:intl/intl.dart';

String formatCurrency(double amount, String symbol) {
  final formatter = NumberFormat('#,##0.00');
  return '$symbol${formatter.format(amount)}';
}

String formatDateTime(DateTime dt) {
  return DateFormat('MMM d, yyyy h:mm a').format(dt);
}

String formatDate(DateTime dt) {
  return DateFormat('MMM d, yyyy').format(dt);
}

String formatTime(DateTime dt) {
  return DateFormat('h:mm a').format(dt);
}

String formatDuration(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60);
  if (hours > 0) {
    return '${hours}h ${minutes}m';
  }
  return '${minutes}m';
}

String formatPhone(String phone) {
  return phone;
}
