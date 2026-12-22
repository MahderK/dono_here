import '../../domain/models/enums.dart';
import '../../domain/models/user.dart';
import 'map_readers.dart';

Map<String, dynamic> userToFirestore(User user) => {
  'id': user.id,
  'fullName': user.fullName,
  'email': user.email,
  'phoneNumber': user.phoneNumber,
  'role': user.role.name,
  'createdAt': user.createdAt.toIso8601String(),
};

User userFromFirestore(Map<String, dynamic> map) => User(
  id: readString(map, 'id'),
  fullName: readString(map, 'fullName'),
  email: readString(map, 'email'),
  phoneNumber: readString(map, 'phoneNumber'),
  role: readEnum(map, 'role', UserRole.values),
  createdAt: readDate(map, 'createdAt'),
);
