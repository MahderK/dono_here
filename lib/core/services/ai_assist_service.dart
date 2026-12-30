import '../../domain/models/blood_request.dart';

/// Drafts a short outreach message for a blood request.
abstract interface class AiAssistService {
  /// True when request details leave the phone, so consent is required.
  bool get sendsDataOffDevice;

  /// Who receives the data, shown in the consent dialog.
  String get recipientName;

  Future<String> draftRequestBrief(BloodRequest request);
}

/// The service declined to write a draft.
class AiAssistRefusedException implements Exception {
  const AiAssistRefusedException();
}
