import 'package:flutter/material.dart';

class Transaction {
  final String id;
  final String userId;
  final String? categoryId;
  final String? categoryName;
  final String type; // 'debit' | 'credit'
  final double amount;
  final String? note;
  final DateTime date;
  final TimeOfDay? time;
  final DateTime createdAt;

  const Transaction({
    required this.id,
    required this.userId,
    this.categoryId,
    this.categoryName,
    required this.type,
    required this.amount,
    this.note,
    required this.date,
    this.time,
    required this.createdAt,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    final cat = json['categories'];
    TimeOfDay? time;
    final rawTime = json['time'] as String?;
    if (rawTime != null) {
      final parts = rawTime.split(':');
      time = TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      );
    }
    return Transaction(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      categoryId: json['category_id'] as String?,
      categoryName: cat is Map ? cat['name'] as String? : null,
      type: json['type'] as String,
      amount: (json['amount'] as num).toDouble(),
      note: json['note'] as String?,
      date: DateTime.parse(json['date'] as String),
      time: time,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  bool get isDebit => type == 'debit';
  bool get isCredit => type == 'credit';

  String? get timeLabel {
    if (time == null) return null;
    final h = time!.hourOfPeriod == 0 ? 12 : time!.hourOfPeriod;
    final m = time!.minute.toString().padLeft(2, '0');
    final period = time!.period == DayPeriod.am ? 'AM' : 'PM';
    return '$h:$m $period';
  }

  Transaction copyWith({
    String? type,
    double? amount,
    String? categoryId,
    String? categoryName,
    String? note,
    DateTime? date,
    TimeOfDay? time,
    bool clearTime = false,
  }) =>
      Transaction(
        id: id,
        userId: userId,
        categoryId: categoryId ?? this.categoryId,
        categoryName: categoryName ?? this.categoryName,
        type: type ?? this.type,
        amount: amount ?? this.amount,
        note: note ?? this.note,
        date: date ?? this.date,
        time: clearTime ? null : time ?? this.time,
        createdAt: createdAt,
      );
}
