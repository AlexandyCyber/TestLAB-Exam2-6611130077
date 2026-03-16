import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../features/hardware_stash/presentation/pages/perfume_detail_page.dart';
import '../../features/hardware_stash/presentation/pages/perfume_form_page.dart';
import '../../features/hardware_stash/presentation/pages/perfume_list_page.dart';

part 'app_router.gr.dart';

@AutoRouterConfig()
class AppRouter extends _$AppRouter {
  @override
  List<AutoRoute> get routes => [
        AutoRoute(
          path: '/',
          page: PerfumeListRoute.page,
          initial: true,
        ),
        AutoRoute(
          path: '/add',
          page: PerfumeFormRoute.page,
        ),
        AutoRoute(
          path: '/detail/:id',
          page: PerfumeDetailRoute.page,
        ),
      ];
}
