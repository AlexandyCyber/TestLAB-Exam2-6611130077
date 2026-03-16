import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/hardware_item.dart';
import '../../domain/usecases/add_hardware_item.dart';
import '../../domain/usecases/analyze_image.dart';
import '../../domain/usecases/delete_hardware_item.dart';
import '../../domain/usecases/get_hardware_items.dart';
import '../../domain/usecases/import_hardware_items.dart';
import '../../domain/usecases/summarize_datasheet.dart';

// Events
abstract class HardwareEvent extends Equatable {
  const HardwareEvent();
  @override
  List<Object?> get props => [];
}

class LoadItems extends HardwareEvent {
  const LoadItems();
}

class AddItem extends HardwareEvent {
  final HardwareItem item;
  const AddItem(this.item);
  @override
  List<Object?> get props => [item];
}

class DeleteItem extends HardwareEvent {
  final String id;
  const DeleteItem(this.id);
  @override
  List<Object?> get props => [id];
}

class ImportItems extends HardwareEvent {
  const ImportItems();
}

class SummarizeItem extends HardwareEvent {
  final String componentName;
  const SummarizeItem(this.componentName);
  @override
  List<Object?> get props => [componentName];
}

class AnalyzeImageEvent extends HardwareEvent {
  final String imagePath;
  const AnalyzeImageEvent(this.imagePath);
  @override
  List<Object?> get props => [imagePath];
}

// States
abstract class HardwareState extends Equatable {
  const HardwareState();
  @override
  List<Object?> get props => [];
}

class Initial extends HardwareState {
  const Initial();
}

class Loading extends HardwareState {
  const Loading();
}

class Loaded extends HardwareState {
  final List<HardwareItem> items;
  const Loaded(this.items);
  @override
  List<Object?> get props => [items];
}

class AILoading extends HardwareState {
  const AILoading();
}

class AISummaryLoaded extends HardwareState {
  final String summary;
  const AISummaryLoaded(this.summary);
  @override
  List<Object?> get props => [summary];
}

class AIImageAnalyzed extends HardwareState {
  final String name;
  final String description;
  const AIImageAnalyzed({required this.name, required this.description});
  @override
  List<Object?> get props => [name, description];
}

class ImportLoading extends HardwareState {
  const ImportLoading();
}

class ErrorState extends HardwareState {
  final String message;
  const ErrorState(this.message);
  @override
  List<Object?> get props => [message];
}

// BLoC
class HardwareBloc extends Bloc<HardwareEvent, HardwareState> {
  final GetHardwareItems getHardwareItems;
  final AddHardwareItem addHardwareItem;
  final DeleteHardwareItem deleteHardwareItem;
  final ImportHardwareItems importHardwareItems;
  final SummarizeDatasheet summarizeDatasheet;
  final AnalyzeImage analyzeImage;

  HardwareBloc({
    required this.getHardwareItems,
    required this.addHardwareItem,
    required this.deleteHardwareItem,
    required this.importHardwareItems,
    required this.summarizeDatasheet,
    required this.analyzeImage,
  }) : super(const Initial()) {
    on<LoadItems>(_onLoadItems);
    on<AddItem>(_onAddItem);
    on<DeleteItem>(_onDeleteItem);
    on<ImportItems>(_onImportItems);
    on<SummarizeItem>(_onSummarizeItem);
    on<AnalyzeImageEvent>(_onAnalyzeImage);
  }

  Future<void> _onLoadItems(
    LoadItems event,
    Emitter<HardwareState> emit,
  ) async {
    emit(const Loading());
    final result = await getHardwareItems();
    result.fold(
      (failure) => emit(ErrorState(failure.message)),
      (items) => emit(Loaded(items)),
    );
  }

  Future<void> _onAddItem(AddItem event, Emitter<HardwareState> emit) async {
    emit(const Loading());
    final result = await addHardwareItem(event.item);
    result.fold(
      (failure) => emit(ErrorState(failure.message)),
      (_) => add(const LoadItems()),
    );
  }

  Future<void> _onDeleteItem(
    DeleteItem event,
    Emitter<HardwareState> emit,
  ) async {
    emit(const Loading());
    final result = await deleteHardwareItem(event.id);
    result.fold(
      (failure) => emit(ErrorState(failure.message)),
      (_) => add(const LoadItems()),
    );
  }

  Future<void> _onSummarizeItem(
    SummarizeItem event,
    Emitter<HardwareState> emit,
  ) async {
    emit(const AILoading());
    final result = await summarizeDatasheet(event.componentName);
    result.fold(
      (failure) => emit(ErrorState(failure.message)),
      (summary) => emit(AISummaryLoaded(summary)),
    );
  }

  Future<void> _onImportItems(
    ImportItems event,
    Emitter<HardwareState> emit,
  ) async {
    emit(const ImportLoading());
    final result = await importHardwareItems();
    result.fold(
      (failure) => emit(ErrorState(failure.message)),
      (count) => add(const LoadItems()),
    );
  }

  Future<void> _onAnalyzeImage(
    AnalyzeImageEvent event,
    Emitter<HardwareState> emit,
  ) async {
    emit(const AILoading());
    final result = await analyzeImage(event.imagePath);
    result.fold(
      (failure) => emit(ErrorState(failure.message)),
      (data) => emit(
        AIImageAnalyzed(
          name: data['name'] ?? 'Unknown',
          description: data['description'] ?? 'ไม่มีรายละเอียด',
        ),
      ),
    );
  }
}
