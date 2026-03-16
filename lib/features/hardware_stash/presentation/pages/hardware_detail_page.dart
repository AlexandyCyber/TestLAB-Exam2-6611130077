import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../domain/entities/hardware_item.dart';
import '../bloc/hardware_bloc.dart';

@RoutePage()
class HardwareDetailPage extends StatelessWidget {
  final String id;

  const HardwareDetailPage({super.key, @PathParam('id') required this.id});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<HardwareBloc>(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('รายละเอียดอุปกรณ์'),
          centerTitle: true,
        ),
        body: const _HardwareDetailBody(),
      ),
    );
  }
}

class _HardwareDetailBody extends StatefulWidget {
  const _HardwareDetailBody();

  @override
  State<_HardwareDetailBody> createState() => _HardwareDetailBodyState();
}

class _HardwareDetailBodyState extends State<_HardwareDetailBody> {
  @override
  void initState() {
    super.initState();
    context.read<HardwareBloc>().add(const LoadItems());
  }

  @override
  Widget build(BuildContext context) {
    final id = (context
        .findAncestorWidgetOfExactType<HardwareDetailPage>()
        ?.id)!;

    return BlocBuilder<HardwareBloc, HardwareState>(
      builder: (context, state) {
        if (state is Initial) {
          return const SizedBox.shrink();
        } else if (state is Loading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is Loaded) {
          final item = state.items.firstWhere(
            (item) => item.id == id,
            orElse: () => const HardwareItem(
              id: '',
              name: 'ไม่พบข้อมูล',
              quantity: 0,
              description: '',
            ),
          );
          return _buildDetail(context, item);
        } else if (state is AILoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is AISummaryLoaded) {
          return const SizedBox.shrink();
        } else if (state is ErrorState) {
          return Center(child: Text('Error: ${state.message}'));
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildDetail(BuildContext context, HardwareItem item) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Hero(
            tag: 'item_icon_${item.id}',
            child: Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                borderRadius: BorderRadius.circular(16),
                image: item.imagePath != null
                    ? DecorationImage(
                        image: FileImage(File(item.imagePath!)),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: item.imagePath == null
                  ? const Icon(Icons.memory, size: 100, color: Colors.blue)
                  : null,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            item.name,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.numbers, color: Colors.green),
              title: const Text('จำนวน'),
              trailing: Text(
                '${item.quantity}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'รายละเอียด',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                item.description.isEmpty ? 'ไม่มีรายละเอียด' : item.description,
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
          if (item.createdAt != null) ...[
            const SizedBox(height: 16),
            Text(
              'เพิ่มเมื่อ: ${_formatDate(item.createdAt!)}',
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
