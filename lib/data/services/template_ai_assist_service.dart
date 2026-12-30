import '../../core/services/ai_assist_service.dart';
import '../../core/utils/enum_labels.dart';
import '../../domain/models/blood_request.dart';
import '../../domain/models/enums.dart';

/// On-device, rule-based drafter. No network, no API key, no cost.
class TemplateAiAssistService implements AiAssistService {
  const TemplateAiAssistService();

  @override
  bool get sendsDataOffDevice => false;

  @override
  String get recipientName => 'this phone only';

  @override
  Future<String> draftRequestBrief(BloodRequest request) async {
    final hospital = request.hospital.trim();
    final area = request.area.trim();
    final place = area.isEmpty ? hospital : '$hospital ($area)';
    final units = request.unitsNeeded == 1
        ? '1 unit'
        : '${request.unitsNeeded} units';
    final lead = switch (request.urgency) {
      RequestUrgency.critical => 'Urgent',
      RequestUrgency.medium => 'Blood needed',
      RequestUrgency.low => 'Planned need',
    };
    return '$lead: $units of ${request.bloodTypeNeeded.label} blood at $place. '
        'If you can donate, please respond in Dono Here or visit the hospital. '
        'Hospital staff confirm eligibility and compatibility.';
  }
}
