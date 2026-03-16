// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'app_router.dart';

abstract class _$AppRouter extends RootStackRouter {
  // ignore: unused_element
  _$AppRouter({super.navigatorKey});

  @override
  final Map<String, PageFactory> pagesMap = {
    PerfumeDetailRoute.name: (routeData) {
      final pathParams = routeData.inheritedPathParams;
      final args = routeData.argsAs<PerfumeDetailRouteArgs>(
          orElse: () =>
              PerfumeDetailRouteArgs(id: pathParams.getString('id')));
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: PerfumeDetailPage(
          key: args.key,
          id: args.id,
        ),
      );
    },
    PerfumeFormRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const PerfumeFormPage(),
      );
    },
    PerfumeListRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const PerfumeListPage(),
      );
    },
  };
}

/// generated route for
/// [PerfumeDetailPage]
class PerfumeDetailRoute extends PageRouteInfo<PerfumeDetailRouteArgs> {
  PerfumeDetailRoute({
    Key? key,
    required String id,
    List<PageRouteInfo>? children,
  }) : super(
          PerfumeDetailRoute.name,
          args: PerfumeDetailRouteArgs(
            key: key,
            id: id,
          ),
          rawPathParams: {'id': id},
          initialChildren: children,
        );

  static const String name = 'PerfumeDetailRoute';

  static const PageInfo<PerfumeDetailRouteArgs> page =
      PageInfo<PerfumeDetailRouteArgs>(name);
}

class PerfumeDetailRouteArgs {
  const PerfumeDetailRouteArgs({
    this.key,
    required this.id,
  });

  final Key? key;

  final String id;

  @override
  String toString() {
    return 'PerfumeDetailRouteArgs{key: $key, id: $id}';
  }
}

/// generated route for
/// [PerfumeFormPage]
class PerfumeFormRoute extends PageRouteInfo<void> {
  const PerfumeFormRoute({List<PageRouteInfo>? children})
      : super(
          PerfumeFormRoute.name,
          initialChildren: children,
        );

  static const String name = 'PerfumeFormRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [PerfumeListPage]
class PerfumeListRoute extends PageRouteInfo<void> {
  const PerfumeListRoute({List<PageRouteInfo>? children})
      : super(
          PerfumeListRoute.name,
          initialChildren: children,
        );

  static const String name = 'PerfumeListRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}
