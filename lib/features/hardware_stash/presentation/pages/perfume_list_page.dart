import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../domain/entities/perfume.dart';
import '../bloc/perfume_bloc.dart';
import '../widgets/perfume_list_item.dart';

@RoutePage()
class PerfumeListPage extends StatelessWidget {
  const PerfumeListPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Get singleton bloc and trigger load if initial state
    final bloc = getIt<PerfumeBloc>();
    if (bloc.state is Initial) {
      bloc.add(const LoadPerfumes());
    }

    return BlocProvider.value(
      value: bloc,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('คอลเลกชันน้ำหอม'),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.upload_file),
              onPressed: () {
                context.read<PerfumeBloc>().add(const ImportPerfumesEvent());
              },
              tooltip: 'Import จากไฟล์',
            ),
          ],
        ),
        body: const _PerfumeListBody(),
        floatingActionButton: FloatingActionButton(
          onPressed: () => context.router.pushNamed('/add'),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}

class _PerfumeListBody extends StatelessWidget {
  const _PerfumeListBody();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PerfumeBloc, PerfumeState>(
      listener: (context, state) {
        if (state is ErrorState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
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
          return _buildList(context, state.perfumes);
        } else if (state is AILoading) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE91E63)),
            ),
          );
        } else if (state is AIDescriptionLoaded) {
          return const SizedBox.shrink();
        } else if (state is ImportLoading) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE91E63)),
                ),
                SizedBox(height: 16),
                Text('กำลัง import ข้อมูล...'),
              ],
            ),
          );
        } else if (state is ErrorState) {
          return Center(child: Text('Error: ${state.message}'));
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildList(BuildContext context, List<Perfume> perfumes) {
    if (perfumes.isEmpty) {
      return const Center(
        child: Text(
          'ยังไม่มีน้ำหอมในคอลเลกชัน\nแตะ + เพื่อเพิ่มน้ำหอม!',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, color: Color(0xFFC2185B)),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: perfumes.length,
      itemBuilder: (context, index) {
        final perfume = perfumes[index];
        return PerfumeListItem(
          perfume: perfume,
          onTap: () => context.router.pushNamed('/detail/${perfume.id}'),
          onDelete: () {
            context.read<PerfumeBloc>().add(DeletePerfumeEvent(perfume.id));
          },
        );
      },
    );
  }
}
