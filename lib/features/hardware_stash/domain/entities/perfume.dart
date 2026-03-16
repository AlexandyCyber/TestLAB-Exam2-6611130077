import 'package:equatable/equatable.dart';

class Perfume extends Equatable {
  final String id;
  final String name;
  final String brand;
  final int volumeMl;
  final String scentNotes;
  final String description;
  final String? imagePath;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Perfume({
    required this.id,
    required this.name,
    required this.brand,
    required this.volumeMl,
    required this.scentNotes,
    required this.description,
    this.imagePath,
    this.createdAt,
    this.updatedAt,
  });

  Perfume copyWith({
    String? id,
    String? name,
    String? brand,
    int? volumeMl,
    String? scentNotes,
    String? description,
    String? imagePath,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Perfume(
      id: id ?? this.id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      volumeMl: volumeMl ?? this.volumeMl,
      scentNotes: scentNotes ?? this.scentNotes,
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
    brand,
    volumeMl,
    scentNotes,
    description,
    imagePath,
    createdAt,
    updatedAt,
  ];
}
