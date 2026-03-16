import 'package:equatable/equatable.dart';

import '../../domain/entities/perfume.dart';

class PerfumeModel extends Equatable {
  final String id;
  final String name;
  final String brand;
  final int volumeMl;
  final String scentNotes;
  final String description;
  final String? imagePath;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const PerfumeModel({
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

  factory PerfumeModel.fromJson(Map<String, dynamic> json) {
    return PerfumeModel(
      id: json['id'] as String,
      name: json['name'] as String,
      brand: json['brand'] as String,
      volumeMl: json['volumeMl'] as int,
      scentNotes: json['scentNotes'] as String,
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
      'brand': brand,
      'volumeMl': volumeMl,
      'scentNotes': scentNotes,
      'description': description,
      'imagePath': imagePath,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  Perfume toDomain() {
    return Perfume(
      id: id,
      name: name,
      brand: brand,
      volumeMl: volumeMl,
      scentNotes: scentNotes,
      description: description,
      imagePath: imagePath,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  static PerfumeModel fromDomain(Perfume perfume) {
    return PerfumeModel(
      id: perfume.id,
      name: perfume.name,
      brand: perfume.brand,
      volumeMl: perfume.volumeMl,
      scentNotes: perfume.scentNotes,
      description: perfume.description,
      imagePath: perfume.imagePath,
      createdAt: perfume.createdAt,
      updatedAt: perfume.updatedAt,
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
