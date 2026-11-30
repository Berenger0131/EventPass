import 'package:flutter_test/flutter_test.dart';
import 'package:event_pass/features/auth/domain/entities/user_entity.dart';

void main() {
  group('UserRole enum tests', () {
    test('fromString parses correct roles', () {
      expect(UserRole.fromString('attendee'), UserRole.attendee);
      expect(UserRole.fromString('organizer'), UserRole.organizer);
      expect(UserRole.fromString('door_staff'), UserRole.doorStaff);
      expect(UserRole.fromString('admin'), UserRole.admin);
      expect(UserRole.fromString('unknown'), UserRole.attendee);
    });

    test('toJson serializes correctly', () {
      expect(UserRole.attendee.toJson(), 'attendee');
      expect(UserRole.organizer.toJson(), 'organizer');
      expect(UserRole.doorStaff.toJson(), 'door_staff');
      expect(UserRole.admin.toJson(), 'admin');
    });

    test('UserEntity equality works', () {
      final now = DateTime(2026, 1, 1);
      final u1 = UserEntity(
        id: '1',
        email: 'test@eventpass.edu',
        fullName: 'Test User',
        role: UserRole.attendee,
        createdAt: now,
      );
      final u2 = UserEntity(
        id: '1',
        email: 'test@eventpass.edu',
        fullName: 'Test User',
        role: UserRole.attendee,
        createdAt: now,
      );
      expect(u1, equals(u2));
    });
  });
}
