import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../domain/entities/perfume.dart';
import '../bloc/perfume_bloc.dart';

@RoutePage()
class PerfumeDetailPage extends StatelessWidget {
  final String id;

  const PerfumeDetailPage({super.key, @PathParam('id') required this.id});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<PerfumeBloc>(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('รายละเอียดน้ำหอม'),
          centerTitle: true,
        ),
        body: const _PerfumeDetailBody(),
      ),
    );
  }
}

class _PerfumeDetailBody extends StatefulWidget {
  const _PerfumeDetailBody();

  @override
  State<_PerfumeDetailBody> createState() => _PerfumeDetailBodyState();
}

class _PerfumeDetailBodyState extends State<_PerfumeDetailBody> {
  @override
  void initState() {
    super.initState();
    context.read<PerfumeBloc>().add(const LoadPerfumes());
  }

  @override
  Widget build(BuildContext context) {
    final id = (context
        .findAncestorWidgetOfExactType<PerfumeDetailPage>()
        ?.id)!;

    return BlocBuilder<PerfumeBloc, PerfumeState>(
      builder: (context, state) {
        if (state is Initial) {
          return const SizedBox.shrink();
        } else if (state is Loading) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE91E63)),
            ),
          );
        } else if (state is Loaded) {
          final perfume = state.perfumes.firstWhere(
            (perfume) => perfume.id == id,
            orElse: () => const Perfume(
              id: '',
              name: 'ไม่พบข้อมูล',
              brand: '',
              volumeMl: 0,
              scentNotes: '',
              description: '',
            ),
          );
          return _buildDetail(context, perfume);
        } else if (state is AILoading) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE91E63)),
            ),
          );
        } else if (state is AIDescriptionLoaded) {
          return const SizedBox.shrink();
        } else if (state is ErrorState) {
          return Center(child: Text('Error: ${state.message}'));
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildImage(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return const Icon(Icons.spa, size: 100, color: Color(0xFFE91E63));
    }
    
    final isUrl = imagePath.startsWith('http://') || imagePath.startsWith('https://');
    
    if (kIsWeb || isUrl) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.network(
          imagePath,
          fit: BoxFit.cover,
          width: double.infinity,
          height: 200,
          errorBuilder: (context, error, stackTrace) =>
              const Icon(Icons.spa, size: 100, color: Color(0xFFE91E63)),
        ),
      );
    } else {
      if (File(imagePath).existsSync()) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.file(
            File(imagePath),
            fit: BoxFit.cover,
            width: double.infinity,
            height: 200,
          ),
        );
      }
      return const Icon(Icons.spa, size: 100, color: Color(0xFFE91E63));
    }
  }

  Widget _buildDetail(BuildContext context, Perfume perfume) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Hero(
            tag: 'perfume_icon_${perfume.id}',
            child: Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFCE4EC), Color(0xFFF8BBD0)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: _buildImage(perfume.imagePath),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            perfume.name,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: const Color(0xFFC2185B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            perfume.brand,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(
              color: const Color(0xFFF48FB1),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.water_drop, color: Color(0xFFE91E63)),
              title: const Text('ขนาด'),
              trailing: Text(
                '${perfume.volumeMl} ml',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFE91E63),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.local_florist, color: Color(0xFFE91E63)),
              title: const Text('โน้ตกลิ่น'),
              subtitle: Text(perfume.scentNotes),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'รายละเอียด',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFC2185B)),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                perfume.description.isEmpty ? 'ไม่มีรายละเอียด' : perfume.description,
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
          if (perfume.createdAt != null) ...[
            const SizedBox(height: 16),
            Text(
              'เพิ่มเมื่อ: ${_formatDate(perfume.createdAt!)}',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => context.router.maybePop(),
              icon: const Icon(Icons.arrow_back),
              label: const Text('กลับ'),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
