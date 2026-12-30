import '../core/json.dart';
import 'enums.dart';

/// Ochiq saytdan kelgan murojaat.
class Lead {
  const Lead({
    required this.id,
    required this.createdAt,
    required this.name,
    required this.phone,
    required this.product,
    required this.message,
    required this.status,
    required this.note,
  });

  factory Lead.fromJson(Map<String, dynamic> json) => Lead(
        id: json['id'] as String,
        createdAt: asDate(json['createdAt']),
        name: asString(json['name']),
        phone: asString(json['phone']),
        product: asString(json['product']),
        message: asString(json['message']),
        status: LeadStatus.parse(json['status']),
        note: asString(json['note']),
      );

  final String id;
  final DateTime createdAt;
  final String name;
  final String phone;
  final String product;
  final String message;
  final LeadStatus status;
  final String note;

  bool get isOpen => status == LeadStatus.open;
}
