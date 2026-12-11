import 'package:flutter/material.dart';

/// The kinds of maintenance work the shop records.
enum MaintenanceType {
  repair('Repair', Icons.build_outlined),
  cleaning('Cleaning', Icons.cleaning_services_outlined),
  restocking('Restocking', Icons.local_shipping_outlined);

  const MaintenanceType(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// One maintenance task (a repair, cleaning job or restocking need).
class MaintenanceRecord {
  const MaintenanceRecord({
    this.id,
    required this.title,
    required this.type,
    required this.description,
    required this.cost,
    required this.isDone,
    required this.date,
  });

  final int? id;
  final String title;
  final MaintenanceType type;
  final String description;
  final double cost;
  final bool isDone;
  final DateTime date;

  MaintenanceRecord copyWith({bool? isDone}) {
    return MaintenanceRecord(
      id: id,
      title: title,
      type: type,
      description: description,
      cost: cost,
      isDone: isDone ?? this.isDone,
      date: date,
    );
  }

  factory MaintenanceRecord.fromMap(Map<String, Object?> map) {
    return MaintenanceRecord(
      id: map['id'] as int,
      title: map['title'] as String,
      type: MaintenanceType.values.byName(map['type'] as String),
      description: map['description'] as String,
      cost: (map['cost'] as num).toDouble(),
      isDone: (map['is_done'] as int) == 1,
      date: DateTime.parse(map['date'] as String),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'title': title,
      'type': type.name,
      'description': description,
      'cost': cost,
      'is_done': isDone ? 1 : 0,
      'date': date.toIso8601String(),
    };
  }
}
