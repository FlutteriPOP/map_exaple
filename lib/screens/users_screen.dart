import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/map_controller.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MapController controller = Get.find<MapController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Obx(() {
        // Access observables to ensure proper tracking
        final displayedUsers = controller.displayedUsers;
        final routeStartUser = controller.routeStartUser.value;
        final routeEndUser = controller.routeEndUser.value;

        return Column(
          children: [
            // Route selection info
            Obx(() {
              final startUser = controller.routeStartUser.value;
              final endUser = controller.routeEndUser.value;
              if (startUser != null || endUser != null) {
                return Card(
                  margin: const EdgeInsets.all(16),
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.route, size: 16, color: Colors.blue),
                              SizedBox(width: 4),
                              Text(
                                'Route Selection',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: Colors.blue,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (startUser != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 12,
                                  backgroundColor: Colors.green.withOpacity(
                                    0.2,
                                  ),
                                  child: const Icon(
                                    Icons.play_arrow,
                                    color: Colors.green,
                                    size: 14,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Start: ${startUser.name}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (endUser != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 12,
                                  backgroundColor: Colors.red.withOpacity(0.2),
                                  child: const Icon(
                                    Icons.flag,
                                    color: Colors.red,
                                    size: 14,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'End: ${endUser.name}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            if (startUser != null && endUser != null)
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () =>
                                      controller.showRouteBetweenUsers(
                                        startUser,
                                        endUser,
                                      ),
                                  child: const Text('Show Route'),
                                ),
                              ),
                            if (startUser != null || endUser != null)
                              const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: controller.clearRoute,
                                child: const Text('Clear'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            }),
            // Users list
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: displayedUsers.length,
                itemBuilder: (context, index) {
                  final user = displayedUsers.elementAt(index);
                  final isStartUser = routeStartUser?.id == user.id;
                  final isEndUser = routeEndUser?.id == user.id;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: Stack(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundImage: NetworkImage(user.profileImageUrl),
                          ),
                          if (isStartUser)
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                width: 20,
                                height: 20,
                                decoration: const BoxDecoration(
                                  color: Colors.green,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.play_arrow,
                                  color: Colors.white,
                                  size: 14,
                                ),
                              ),
                            ),
                          if (isEndUser)
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                width: 20,
                                height: 20,
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.flag,
                                  color: Colors.white,
                                  size: 14,
                                ),
                              ),
                            ),
                        ],
                      ),
                      title: Text(
                        user.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'ID: ${user.id}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.location_on,
                                size: 14,
                                color: Colors.grey[600],
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${user.latitude.toStringAsFixed(4)}, ${user.longitude.toStringAsFixed(4)}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      trailing: Obx(() {
                        // Route selection buttons
                        if (controller.routeStartUser.value == null ||
                            controller.routeEndUser.value == null) {
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  color: isStartUser
                                      ? Colors.green
                                      : Colors.grey.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: IconButton(
                                  icon: Icon(
                                    isStartUser
                                        ? Icons.radio_button_checked
                                        : Icons.radio_button_unchecked,
                                    color: isStartUser
                                        ? Colors.white
                                        : Colors.grey,
                                    size: 20,
                                  ),
                                  onPressed: () {
                                    if (routeStartUser?.id == user.id) {
                                      controller.routeStartUser.value = null;
                                    } else if (routeStartUser == null) {
                                      controller.routeStartUser.value = user;
                                    } else {
                                      controller.routeEndUser.value = user;
                                    }
                                  },
                                  tooltip: 'Select as start point',
                                ),
                              ),
                              const SizedBox(width: 4),
                              Container(
                                decoration: BoxDecoration(
                                  color: isEndUser
                                      ? Colors.red
                                      : Colors.grey.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: IconButton(
                                  icon: Icon(
                                    isEndUser
                                        ? Icons.radio_button_checked
                                        : Icons.radio_button_unchecked,
                                    color: isEndUser
                                        ? Colors.white
                                        : Colors.grey,
                                    size: 20,
                                  ),
                                  onPressed: () {
                                    if (routeEndUser?.id == user.id) {
                                      controller.routeEndUser.value = null;
                                    } else if (routeEndUser == null) {
                                      controller.routeEndUser.value = user;
                                    } else {
                                      controller.routeStartUser.value = user;
                                    }
                                  },
                                  tooltip: 'Select as end point',
                                ),
                              ),
                            ],
                          );
                        } else {
                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              icon: const Icon(
                                Icons.directions,
                                color: Colors.white,
                                size: 20,
                              ),
                              onPressed: () {
                                Get.back();
                                controller.centerOnUser(user);
                              },
                              tooltip: 'Center on map',
                            ),
                          );
                        }
                      }),
                      onTap: () {
                        Get.back();
                        controller.centerOnUser(user);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        );
      }),
    );
  }
}
