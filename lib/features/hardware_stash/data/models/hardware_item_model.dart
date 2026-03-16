import 'package:equatable/equatable.dart';

import '../../domain/entities/hardware_item.dart';

class HardwareItemModel extends Equatable {
  final String id;
  final String name;
  final int quantity;
  final String description;
  final String? imagePath;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const HardwareItemModel({
    required this.id,
    required this.name,
    required this.quantity,
    required this.description,
    this.imagePath,
    this.createdAt,
    this.updatedAt,
  });

  factory HardwareItemModel.fromJson(Map<String, dynamic> json) {
    return HardwareItemModel(
      id: json['id'] as String,
      name: json['name'] as String,
      quantity: json['quantity'] as int,
      description: json['description'] as String,
      imagePath: json['imagePath'] as String? ?? json['image_path'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'quantity': quantity,
      'description': description,
      'imagePath': imagePath,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  HardwareItem toDomain() {
    return HardwareItem(
      id: id,
      name: name,
      quantity: quantity,
      description: description,
      imagePath: imagePath,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  static HardwareItemModel fromDomain(HardwareItem item) {
    return HardwareItemModel(
      id: item.id,
      name: item.name,
      quantity: item.quantity,
      description: item.description,
      imagePath: item.imagePath,
      createdAt: item.createdAt,
      updatedAt: item.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    quantity,
    description,
    imagePath,
    createdAt,
    updatedAt,
  ];
}
