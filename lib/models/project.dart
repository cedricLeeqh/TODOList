import 'package:flutter/material.dart';

class Project {
  const Project({
    required this.id,
    required this.name,
    required this.color,
    required this.sortOrder,
  });

  final int id;
  final String name;
  final Color color;
  final int sortOrder;

  factory Project.fromMap(Map<String, Object?> map) {
    return Project(
      id: map['id'] as int,
      name: map['name'] as String,
      color: Color(map['color'] as int),
      sortOrder: map['sort_order'] as int,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'color': color.toARGB32(),
      'sort_order': sortOrder,
    };
  }

  Project copyWith({
    int? id,
    String? name,
    Color? color,
    int? sortOrder,
  }) {
    return Project(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}
