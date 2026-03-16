import 'package:equatable/equatable.dart';

class HardwareItem extends Equatable {
  final String id;
  final String name;
  final int quantity;
  final String description;
  final String? imagePath;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const HardwareItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.description,
    this.imagePath,
    this.createdAt,
    this.updatedAt,
  });

  HardwareItem copyWith({
    String? id,
    String? name,
    int? quantity,
    String? description,
    String? imagePath,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return HardwareItem(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      description: description ?? this.description,
      imagePath: imagePath ?? this.imagePath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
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
