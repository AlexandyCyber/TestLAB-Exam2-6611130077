import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/di/injection_container.dart';
import '../../domain/entities/perfume.dart';
import '../bloc/perfume_bloc.dart';

@RoutePage()
class PerfumeFormPage extends StatefulWidget {
  const PerfumeFormPage({super.key});

  @override
  State<PerfumeFormPage> createState() => _PerfumeFormPageState();
}

class _PerfumeFormPageState extends State<PerfumeFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _brandController = TextEditingController();
  final _volumeController = TextEditingController();
  final _scentNotesController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _imagePath;

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _volumeController.dispose();
    _scentNotesController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: getIt<PerfumeBloc>(),
      child: BlocListener<PerfumeBloc, PerfumeState>(
        listener: (context, state) {
          if (state is AIDescriptionLoaded) {
            setState(() {
              _descriptionController.text = state.description;
            });
          } else if (state is AIImageAnalyzed) {
            setState(() {
              _nameController.text = state.name;
              _brandController.text = state.brand;
              _scentNotesController.text = state.scentNotes;
              _descriptionController.text = state.description;
            });
          } else if (state is Loaded) {
            if (mounted) {
              context.router.pop();
            }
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
            title: const Text('เพิ่มน้ำหอมใหม่'),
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
                        labelText: 'ชื่อน้ำหอม',
                        prefixIcon: Icon(Icons.spa),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'กรุณาระบุชื่อน้ำหอม';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _brandController,
                      decoration: const InputDecoration(
                        labelText: 'แบรนด์',
                        prefixIcon: Icon(Icons.business),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'กรุณาระบุแบรนด์';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _volumeController,
                      decoration: const InputDecoration(
                        labelText: 'ขนาด (ml)',
                        prefixIcon: Icon(Icons.water_drop),
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'กรุณาระบุขนาด';
                        }
                        if (int.tryParse(value) == null) {
                          return 'กรุณาระบุตัวเลขที่ถูกต้อง';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _scentNotesController,
                      decoration: const InputDecoration(
                        labelText: 'โน้ตกลิ่น (เช่น กุหลาบ, มะลิ, วานิลลา)',
                        prefixIcon: Icon(Icons.local_florist),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'กรุณาระบุโน้ตกลิ่น';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildImagePicker(),
                    const SizedBox(height: 8),
                    BlocBuilder<PerfumeBloc, PerfumeState>(
                      builder: (context, state) {
                        final isLoading = state is AILoading;
                        return ElevatedButton.icon(
                          onPressed: isLoading || _imagePath == null
                              ? null
                              : () {
                                  context.read<PerfumeBloc>().add(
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
                            backgroundColor: const Color(0xFFF48FB1),
                            foregroundColor: Colors.white,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    BlocBuilder<PerfumeBloc, PerfumeState>(
                      builder: (context, state) {
                        final isLoading = state is AILoading;
                        return ElevatedButton.icon(
                          onPressed: isLoading
                              ? null
                              : () {
                                  if (_nameController.text.isNotEmpty) {
                                    context.read<PerfumeBloc>().add(
                                      GetDescriptionEvent(_nameController.text),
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
                                ? 'กำลังสร้างรายละเอียด...'
                                : 'สร้างรายละเอียดด้วย AI',
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.all(16),
                            backgroundColor: const Color(0xFFF06292),
                            foregroundColor: Colors.white,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'รายละเอียด',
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
                          backgroundColor: const Color(0xFFE91E63),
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
      final perfume = Perfume(
        id: const Uuid().v4(),
        name: _nameController.text,
        brand: _brandController.text,
        volumeMl: int.parse(_volumeController.text),
        scentNotes: _scentNotesController.text,
        description: _descriptionController.text,
        imagePath: _imagePath,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      context.read<PerfumeBloc>().add(AddPerfumeEvent(perfume));
    }
  }

  Future<void> _pickImage() async {
    if (kIsWeb) {
      // On web, show a text field to enter image URL instead
      final url = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('ใส่ URL รูปภาพ'),
          content: TextField(
            decoration: const InputDecoration(
              hintText: 'https://example.com/perfume.jpg',
            ),
            onChanged: (value) {},
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('ยกเลิก'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, ''),
              child: const Text('ตกลง'),
            ),
          ],
        ),
      );
      if (url != null && url.isNotEmpty) {
        setState(() {
          _imagePath = url;
        });
      }
      return;
    }
    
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
          gradient: const LinearGradient(
            colors: [Color(0xFFFCE4EC), Color(0xFFF8BBD0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFF48FB1)),
        ),
        child: _imagePath != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: kIsWeb
                    ? Image.network(
                        _imagePath!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        errorBuilder: (context, error, stackTrace) =>
                            const Center(child: Icon(Icons.broken_image, color: Color(0xFFE91E63))),
                      )
                    : Image.file(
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
                    color: const Color(0xFFE91E63),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    kIsWeb ? 'แตะเพื่อใส่ URL รูปภาพ' : 'แตะเพื่อเลือกรูปภาพ',
                    style: TextStyle(color: const Color(0xFFC2185B)),
                  ),
                ],
              ),
      ),
    );
  }
}
