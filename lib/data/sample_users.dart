import '../models/user.dart';

class SampleUsers {
  static List<User> getUsers() {
    return [
      User(
        id: '1',
        name: 'Alice Johnson',
        profileImageUrl: 'https://picsum.photos/seed/alice/100/100',
        latitude: 37.7749,
        longitude: -122.4194, // San Francisco
      ),
      User(
        id: '2',
        name: 'Bob Smith',
        profileImageUrl: 'https://picsum.photos/seed/bob/100/100',
        latitude: 40.7128,
        longitude: -74.0060, // New York
      ),
      User(
        id: '3',
        name: 'Carol Davis',
        profileImageUrl: 'https://picsum.photos/seed/carol/100/100',
        latitude: 34.0522,
        longitude: -118.2437, // Los Angeles
      ),
      User(
        id: '4',
        name: 'David Wilson',
        profileImageUrl: 'https://picsum.photos/seed/david/100/100',
        latitude: 41.8781,
        longitude: -87.6298, // Chicago
      ),
      User(
        id: '5',
        name: 'Emma Brown',
        profileImageUrl: 'https://picsum.photos/seed/emma/100/100',
        latitude: 29.7604,
        longitude: -95.3698, // Houston
      ),
      User(
        id: '6',
        name: 'Frank Miller',
        profileImageUrl: 'https://picsum.photos/seed/frank/100/100',
        latitude: 33.4484,
        longitude: -112.0740, // Phoenix
      ),
      User(
        id: '7',
        name: 'Grace Lee',
        profileImageUrl: 'https://picsum.photos/seed/grace/100/100',
        latitude: 39.7392,
        longitude: -104.9903, // Denver
      ),
      User(
        id: '8',
        name: 'Henry Taylor',
        profileImageUrl: 'https://picsum.photos/seed/henry/100/100',
        latitude: 47.6062,
        longitude: -122.3321, // Seattle
      ),
    ];
  }
}
