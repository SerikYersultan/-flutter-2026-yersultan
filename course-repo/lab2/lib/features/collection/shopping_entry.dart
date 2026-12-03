import '../../core/api/json_object.dart';

enum EntryStatus { planned, bought }

class ShoppingEntry {
  const ShoppingEntry({
    required this.id,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.date,
    required this.status,
    this.note,
  });

  final int id;
  final int productId;
  final String productName;
  final int quantity;
  final DateTime date;
  final EntryStatus status;
  final String? note;

  bool get isPlanned => status == EntryStatus.planned;

  factory ShoppingEntry.fromJson(Map<String, dynamic> fields) {
    final json = JsonObject(fields);
    return ShoppingEntry(
      id: json.read<num>('id').toInt(),
      productId: json.read<num>('productId').toInt(),
      productName: json.read<String>('productName'),
      quantity: json.read<num>('quantity').toInt(),
      date:
          DateTime.tryParse(json.read<String>('date')) ??
          (throw const FormatException('date: expected an ISO date')),
      status:
          EntryStatus.values.asNameMap()[json.read<String>('status')] ??
          (throw const FormatException('status: expected planned or bought')),
      note: json.read<String?>('note'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'productId': productId,
    'productName': productName,
    'quantity': quantity,
    'date': date.toIso8601String().split('T').first,
    'status': status.name,
    'note': note,
  };

  ShoppingEntry copyWith({
    int? id,
    int? productId,
    String? productName,
    int? quantity,
    DateTime? date,
    EntryStatus? status,
    String? note,
    bool clearNote = false,
  }) => ShoppingEntry(
    id: id ?? this.id,
    productId: productId ?? this.productId,
    productName: productName ?? this.productName,
    quantity: quantity ?? this.quantity,
    date: date ?? this.date,
    status: status ?? this.status,
    note: clearNote ? null : note ?? this.note,
  );
}
