import 'package:flutter/material.dart';

import '../../features/bookmark/bookmark_list_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/khatam/create_target_screen.dart';
import '../../features/khatam/target_detail_screen.dart';
import '../../features/khatam/target_list_screen.dart';
import '../../features/reader/reader_screen.dart';
import '../../features/search/search_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/splash/splash_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String dashboard = '/dashboard';
  static const String reader = '/reader';
  static const String bookmarks = '/bookmarks';
  static const String targets = '/targets';
  static const String targetCreate = '/targets/create';
  static const String targetDetail = '/targets/detail';
  static const String search = '/search';
  static const String settings = '/settings';
}

class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return _page(const SplashScreen(), settings);
      case AppRoutes.dashboard:
        return _page(const DashboardScreen(), settings);
      case AppRoutes.reader:
        final args = settings.arguments as ReaderArgs? ?? const ReaderArgs();
        return _page(ReaderScreen(args: args), settings);
      case AppRoutes.bookmarks:
        return _page(const BookmarkListScreen(), settings);
      case AppRoutes.targets:
        return _page(const TargetListScreen(), settings);
      case AppRoutes.targetCreate:
        return _page(const CreateTargetScreen(), settings);
      case AppRoutes.targetDetail:
        final targetId = settings.arguments as int;
        return _page(TargetDetailScreen(targetId: targetId), settings);
      case AppRoutes.search:
        return _page(const SearchScreen(), settings);
      case AppRoutes.settings:
        return _page(const SettingsScreen(), settings);
      default:
        return _page(
          Scaffold(
            body: Center(child: Text('Route tidak ditemukan: ${settings.name}')),
          ),
          settings,
        );
    }
  }

  static MaterialPageRoute<dynamic> _page(Widget child, RouteSettings settings) {
    return MaterialPageRoute<dynamic>(settings: settings, builder: (_) => child);
  }
}
