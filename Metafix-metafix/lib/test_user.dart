import 'features/user/models/user.dart';

void main() {
  print('Testing User model Timestamp parsing...');

  // Test case 1: Null Timestamp fields (the problematic case)
  final testData1 = {
    'id': 'test1',
    'name': 'John Doe',
    'email': 'john@example.com',
    'createdAt': null,
    'updatedAt': null,
  };

  try {
    final user1 = User.fromMap(testData1);
    print(
      '✅ Test 1 passed: createdAt=${user1.createdAt}, updatedAt=${user1.updatedAt}',
    );
  } catch (e) {
    print('❌ Test 1 failed: $e');
  }

  // Test case 2: Timestamp fields as actual Timestamps
  final testData2 = {
    'id': 'test2',
    'name': 'Jane Doe',
    'email': 'jane@example.com',
    'createdAt': DateTime.now(),
    'updatedAt': DateTime.now(),
  };

  try {
    final user2 = User.fromMap(testData2);
    print(
      '✅ Test 2 passed: createdAt=${user2.createdAt}, updatedAt=${user2.updatedAt}',
    );
  } catch (e) {
    print('❌ Test 2 failed: $e');
  }

  // Test case 3: Timestamp fields as strings
  final testData3 = {
    'id': 'test3',
    'name': 'Bob Smith',
    'email': 'bob@example.com',
    'createdAt': '2024-01-01T00:00:00.000Z',
    'updatedAt': '2024-01-01T00:00:00.000Z',
  };

  try {
    final user3 = User.fromMap(testData3);
    print(
      '✅ Test 3 passed: createdAt=${user3.createdAt}, updatedAt=${user3.updatedAt}',
    );
  } catch (e) {
    print('❌ Test 3 failed: $e');
  }

  // Test case 4: Mixed data types
  final testData4 = {
    'id': 'test4',
    'name': 'Alice Johnson',
    'email': 'alice@example.com',
    'age': '25',
    'latitude': '40.7128',
    'longitude': '-74.0060',
    'appointments': ['app1', 'app2'],
    'orders': ['order1'],
    'reports': [],
  };

  try {
    final user4 = User.fromMap(testData4);
    print(
      '✅ Test 4 passed: age=${user4.age}, lat=${user4.latitude}, lng=${user4.longitude}',
    );
    print(
      '   appointments=${user4.appointments}, orders=${user4.orders}, reports=${user4.reports}',
    );
  } catch (e) {
    print('❌ Test 4 failed: $e');
  }

  print('\nAll tests completed!');
}
