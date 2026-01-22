import 'package:intl/intl.dart';

extension DateFormatExtension on String {
  String toReadableDate() {
    try {
      final date = DateTime.tryParse(this);
      if(date!=null){
        return DateFormat('MMMM dd, yyyy').format(date);
      }
      return "in Future";
    } catch (e) {
      return this; // fallback if parsing fails
    }
  }
}