import '../../domain/models/blood_request.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/request_response.dart';
import 'map_readers.dart';

/// Document <-> model conversion for blood requests and responses.
///
/// Every document stores its own `id` (the Firestore security rules check
/// `request.resource.data.id == <document id>`), enums are stored by name and
/// dates as ISO-8601 strings, like the other Firestore mappers.

Map<String, dynamic> bloodRequestToFirestore(BloodRequest request) => {
  'id': request.id,
  'requesterId': request.requesterId,
  'hospital': request.hospital,
  'area': request.area,
  'bloodTypeNeeded': request.bloodTypeNeeded.name,
  'unitsNeeded': request.unitsNeeded,
  'latitude': request.latitude,
  'longitude': request.longitude,
  'urgency': request.urgency.name,
  'status': request.status.name,
  'createdAt': request.createdAt.toIso8601String(),
};

BloodRequest bloodRequestFromFirestore(Map<String, dynamic> map) =>
    BloodRequest(
      id: readString(map, 'id'),
      requesterId: readString(map, 'requesterId'),
      hospital: readString(map, 'hospital'),
      area: map['area'] is String ? map['area'] as String : '',
      bloodTypeNeeded: readEnum(map, 'bloodTypeNeeded', BloodType.values),
      unitsNeeded: _readInt(map, 'unitsNeeded'),
      latitude: readDouble(map, 'latitude'),
      longitude: readDouble(map, 'longitude'),
      urgency: readEnum(map, 'urgency', RequestUrgency.values),
      status: readEnum(map, 'status', RequestStatus.values),
      createdAt: readDate(map, 'createdAt'),
    );

Map<String, dynamic> requestResponseToFirestore(RequestResponse response) => {
  'id': response.id,
  'requestId': response.requestId,
  'donorId': response.donorId,
  'status': response.status.name,
  'createdAt': response.createdAt.toIso8601String(),
};

RequestResponse requestResponseFromFirestore(Map<String, dynamic> map) =>
    RequestResponse(
      id: readString(map, 'id'),
      requestId: readString(map, 'requestId'),
      donorId: readString(map, 'donorId'),
      status: readEnum(map, 'status', ResponseStatus.values),
      createdAt: readDate(map, 'createdAt'),
    );

int _readInt(Map<String, dynamic> map, String key) {
  final value = map[key];
  if (value is num) return value.toInt();
  throw FormatException('Missing or invalid "$key"');
}
