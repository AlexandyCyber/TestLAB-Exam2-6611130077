import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../domain/entities/hardware_item.dart';
import '../bloc/hardware_bloc.dart';
import '../widgets/hardware_list_item.dart';

@RoutePage()
class HardwareListPage extends StatelessWidget {
  const HardwareListPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Get singleton bloc and trigger load if initial state
    final bloc = getIt<HardwareBloc>();
    if (bloc.state is Initial) {
      bloc.add(const LoadItems());
    }

    return BlocProvider.value(
      value: bloc,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Hardware Stash'),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.upload_file),
              onPressed: () {
                context.read<HardwareBloc>().add(const ImportItems());
              },
              tooltip: 'Import จากไฟล์',
            ),
          ],
        ),
        body: const _HardwareListBody(),
        floatingActionButton: FloatingActionButton(
          onPressed: () => context.router.pushNamed('/add'),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}

class _HardwareListBody extends StatelessWidget {
  const _HardwareListBody();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<HardwareBloc, HardwareState>(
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
          return const Center(child: CircularProgressIndicator());
        } else if (state is Loaded) {
          return _buildList(context, state.items);
        } else if (state is AILoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is AISummaryLoaded) {
          return const SizedBox.shrink();
        } else if (state is ImportLoading) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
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

  Widget _buildList(BuildContext context, List<HardwareItem> items) {
    if (items.isEmpty) {
      return const Center(
        child: Text(
          'No items yet.\nTap + to add hardware!',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return HardwareListItem(
          item: item,
          onTap: () => context.router.pushNamed('/detail/${item.id}'),
          onDelete: () {
            context.read<HardwareBloc>().add(DeleteItem(item.id));
          },
        );
      },
    );
  }
}
