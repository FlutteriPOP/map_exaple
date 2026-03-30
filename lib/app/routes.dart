import 'package:get/get.dart';

import '../screens/map_screen.dart';
import '../screens/users_screen.dart';

class AppRoutes {
  static const String initial = '/';
  static const String map = '/';
  static const String users = '/users';

  static final routes = [
    GetPage(
      name: map,
      page: () => const MapScreen(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: users,
      page: () => const UsersScreen(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
  ];
}
