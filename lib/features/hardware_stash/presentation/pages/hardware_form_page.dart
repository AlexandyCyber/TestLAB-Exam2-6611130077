import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/di/injection_container.dart';
import '../../domain/entities/hardware_item.dart';
import '../bloc/hardware_bloc.dart';

@RoutePage()
class HardwareFormPage extends StatefulWidget {
  const HardwareFormPage({super.key});

  @override
  State<HardwareFormPage> createState() => _HardwareFormPageState();
}

class _HardwareFormPageState extends State<HardwareFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _imagePath;
  // Removed unused _aiSummary field

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: getIt<HardwareBloc>(),
      child: BlocListener<HardwareBloc, HardwareState>(
        listener: (context, state) {
          if (state is AISummaryLoaded) {
            setState(() {
              _descriptionController.text = state.summary;
            });
          } else if (state is AIImageAnalyzed) {
            setState(() {
              _nameController.text = state.name;
              _descriptionController.text = state.description;
            });
          } else if (state is Loaded) {
            context.router.maybePop();
          } else if (state is ErrorState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: Scaffold(
          appBar: AppBar(
            title: const Text('เพิ่มอุปกรณ์ใหม่'),
            centerTitle: true,
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'ชื่ออุปกรณ์ (เช่น ESP32, STM32)',
                        prefixIcon: Icon(Icons.memory),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'กรุณาระบุชื่ออุปกรณ์';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _quantityController,
                      decoration: const InputDecoration(
                        labelText: 'จำนวน',
                        prefixIcon: Icon(Icons.numbers),
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'กรุณาระบุจำนวน';
                        }
                        if (int.tryParse(value) == null) {
                          return 'กรุณาระบุตัวเลขที่ถูกต้อง';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildImagePicker(),
                    const SizedBox(height: 8),
                    BlocBuilder<HardwareBloc, HardwareState>(
                      builder: (context, state) {
                        final isLoading = state is AILoading;
                        return ElevatedButton.icon(
                          onPressed: isLoading || _imagePath == null
                              ? null
                              : () {
                                  context.read<HardwareBloc>().add(
                                    AnalyzeImageEvent(_imagePath!),
                                  );
                                },
                          icon: isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.visibility),
                          label: Text(
                            isLoading
                                ? 'กำลังวิเคราะห์รูป...'
                                : 'วิเคราะห์รูปด้วย AI',
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.all(12),
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    BlocBuilder<HardwareBloc, HardwareState>(
                      builder: (context, state) {
                        final isLoading = state is AILoading;
                        return ElevatedButton.icon(
                          onPressed: isLoading
                              ? null
                              : () {
                                  if (_nameController.text.isNotEmpty) {
                                    context.read<HardwareBloc>().add(
                                      SummarizeItem(_nameController.text),
                                    );
                                  }
                                },
                          icon: isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.auto_awesome),
                          label: Text(
                            isLoading
                                ? 'กำลังสรุปด้วย AI...'
                                : 'สรุปสเปกด้วย AI',
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.all(16),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'รายละเอียด / สเปก',
                        prefixIcon: Icon(Icons.description),
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 5,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'กรุณาระบุรายละเอียด';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    Builder(
                      builder: (context) => ElevatedButton(
                        onPressed: () => _submitForm(context),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.all(16),
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text(
                          'บันทึก',
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _submitForm(BuildContext context) {
    if (_formKey.currentState!.validate()) {
      final item = HardwareItem(
        id: const Uuid().v4(),
        name: _nameController.text,
        quantity: int.parse(_quantityController.text),
        description: _descriptionController.text,
        imagePath: _imagePath,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      context.read<HardwareBloc>().add(AddItem(item));
    }
  }

  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
    );
    if (result != null && result.files.single.path != null) {
      setState(() {
        _imagePath = result.files.single.path;
      });
    }
  }

  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade400),
        ),
        child: _imagePath != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(_imagePath!),
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_photo_alternate,
                    size: 48,
                    color: Colors.grey.shade600,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'แตะเพื่อเลือกรูปภาพ',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
      ),
    );
  }
}
