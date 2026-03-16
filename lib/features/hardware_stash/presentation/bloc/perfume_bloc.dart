import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/perfume.dart';
import '../../domain/usecases/add_perfume.dart';
import '../../domain/usecases/analyze_image.dart';
import '../../domain/usecases/delete_perfume.dart';
import '../../domain/usecases/get_perfumes.dart';
import '../../domain/usecases/import_perfumes.dart';
import '../../domain/usecases/get_perfume_description.dart';

// Events
abstract class PerfumeEvent extends Equatable {
  const PerfumeEvent();
  @override
  List<Object?> get props => [];
}

class LoadPerfumes extends PerfumeEvent {
  const LoadPerfumes();
}

class AddPerfumeEvent extends PerfumeEvent {
  final Perfume perfume;
  const AddPerfumeEvent(this.perfume);
  @override
  List<Object?> get props => [perfume];
}

class DeletePerfumeEvent extends PerfumeEvent {
  final String id;
  const DeletePerfumeEvent(this.id);
  @override
  List<Object?> get props => [id];
}

class ImportPerfumesEvent extends PerfumeEvent {
  const ImportPerfumesEvent();
}

class GetDescriptionEvent extends PerfumeEvent {
  final String perfumeName;
  const GetDescriptionEvent(this.perfumeName);
  @override
  List<Object?> get props => [perfumeName];
}

class AnalyzeImageEvent extends PerfumeEvent {
  final String imagePath;
  const AnalyzeImageEvent(this.imagePath);
  @override
  List<Object?> get props => [imagePath];
}

// States
abstract class PerfumeState extends Equatable {
  const PerfumeState();
  @override
  List<Object?> get props => [];
}

class Initial extends PerfumeState {
  const Initial();
}

class Loading extends PerfumeState {
  const Loading();
}

class Loaded extends PerfumeState {
  final List<Perfume> perfumes;
  const Loaded(this.perfumes);
  @override
  List<Object?> get props => [perfumes];
}

class AILoading extends PerfumeState {
  const AILoading();
}

class AIDescriptionLoaded extends PerfumeState {
  final String description;
  const AIDescriptionLoaded(this.description);
  @override
  List<Object?> get props => [description];
}

class AIImageAnalyzed extends PerfumeState {
  final String name;
  final String brand;
  final String scentNotes;
  final String description;
  const AIImageAnalyzed({
    required this.name,
    required this.brand,
    required this.scentNotes,
    required this.description,
  });
  @override
  List<Object?> get props => [name, brand, scentNotes, description];
}

class ImportLoading extends PerfumeState {
  const ImportLoading();
}

class ErrorState extends PerfumeState {
  final String message;
  const ErrorState(this.message);
  @override
  List<Object?> get props => [message];
}

// BLoC
class PerfumeBloc extends Bloc<PerfumeEvent, PerfumeState> {
  final GetPerfumes getPerfumes;
  final AddPerfume addPerfume;
  final DeletePerfume deletePerfume;
  final ImportPerfumes importPerfumes;
  final GetPerfumeDescription getPerfumeDescription;
  final AnalyzeImage analyzeImage;

  PerfumeBloc({
    required this.getPerfumes,
    required this.addPerfume,
    required this.deletePerfume,
    required this.importPerfumes,
    required this.getPerfumeDescription,
    required this.analyzeImage,
  }) : super(const Initial()) {
    on<LoadPerfumes>(_onLoadPerfumes);
    on<AddPerfumeEvent>(_onAddPerfume);
    on<DeletePerfumeEvent>(_onDeletePerfume);
    on<ImportPerfumesEvent>(_onImportPerfumes);
    on<GetDescriptionEvent>(_onGetDescription);
    on<AnalyzeImageEvent>(_onAnalyzeImage);
  }

  Future<void> _onLoadPerfumes(
    LoadPerfumes event,
    Emitter<PerfumeState> emit,
  ) async {
    emit(const Loading());
    final result = await getPerfumes();
    result.fold(
      (failure) => emit(ErrorState(failure.message)),
      (perfumes) => emit(Loaded(perfumes)),
    );
  }

  Future<void> _onAddPerfume(AddPerfumeEvent event, Emitter<PerfumeState> emit) async {
    emit(const Loading());
    final result = await addPerfume(event.perfume);
    result.fold(
      (failure) => emit(ErrorState(failure.message)),
      (_) => add(const LoadPerfumes()),
    );
  }

  Future<void> _onDeletePerfume(
    DeletePerfumeEvent event,
    Emitter<PerfumeState> emit,
  ) async {
    emit(const Loading());
    final result = await deletePerfume(event.id);
    result.fold(
      (failure) => emit(ErrorState(failure.message)),
      (_) => add(const LoadPerfumes()),
    );
  }

  Future<void> _onGetDescription(
    GetDescriptionEvent event,
    Emitter<PerfumeState> emit,
  ) async {
    emit(const AILoading());
    final result = await getPerfumeDescription(event.perfumeName);
    result.fold(
      (failure) => emit(ErrorState(failure.message)),
      (description) => emit(AIDescriptionLoaded(description)),
    );
  }

  Future<void> _onImportPerfumes(
    ImportPerfumesEvent event,
    Emitter<PerfumeState> emit,
  ) async {
    emit(const ImportLoading());
    final result = await importPerfumes();
    result.fold(
      (failure) => emit(ErrorState(failure.message)),
      (count) => add(const LoadPerfumes()),
    );
  }

  Future<void> _onAnalyzeImage(
    AnalyzeImageEvent event,
    Emitter<PerfumeState> emit,
  ) async {
    emit(const AILoading());
    final result = await analyzeImage(event.imagePath);
    result.fold(
      (failure) => emit(ErrorState(failure.message)),
      (data) => emit(
        AIImageAnalyzed(
          name: data['name'] ?? 'Unknown',
          brand: data['brand'] ?? '',
          scentNotes: data['scentNotes'] ?? '',
          description: data['description'] ?? 'ไม่มีรายละเอียด',
        ),
      ),
    );
  }
}
