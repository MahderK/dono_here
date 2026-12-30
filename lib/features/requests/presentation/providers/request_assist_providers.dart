import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/ai_assist_service.dart';
import '../../../../core/services/ai_output_validator.dart';
import '../../../../data/services/template_ai_assist_service.dart';
import '../../../../domain/models/blood_request.dart';

final aiAssistServiceProvider = Provider<AiAssistService>(
  (ref) => const TemplateAiAssistService(),
);

final aiAssistTimeoutProvider = Provider<Duration>(
  (ref) => const Duration(seconds: 8),
);

enum AssistStatus {
  idle,
  loading,
  preview,
  slow,
  refused,
  noConsent,
  invalid,
  failed,
}

class RequestAssistState {
  const RequestAssistState(
    this.status, {
    this.draft = '',
    this.generated = false,
  });

  final AssistStatus status;
  final String draft;

  /// True only when the text came from the assistant (drives the disclosure).
  final bool generated;
}

class RequestAssistController extends Notifier<RequestAssistState> {
  RequestAssistController(this.requestId);

  final String requestId;

  @override
  RequestAssistState build() => const RequestAssistState(AssistStatus.idle);

  Future<void> generate(
    BloodRequest request, {
    required Future<bool> Function() askConsent,
  }) async {
    if (state.status == AssistStatus.loading) return;
    final service = ref.read(aiAssistServiceProvider);
    final timeout = ref.read(aiAssistTimeoutProvider);

    // Consent is asked every time, on-device or not.
    final agreed = await askConsent();
    if (!ref.mounted) return;
    if (!agreed) {
      state = const RequestAssistState(AssistStatus.noConsent);
      return;
    }

    state = const RequestAssistState(AssistStatus.loading);
    RequestAssistState next;
    try {
      final text = await service.draftRequestBrief(request).timeout(timeout);
      next = isSafeBrief(text, request)
          ? RequestAssistState(
              AssistStatus.preview,
              draft: text.trim(),
              generated: true,
            )
          : const RequestAssistState(AssistStatus.invalid);
    } on TimeoutException {
      next = const RequestAssistState(AssistStatus.slow);
    } on AiAssistRefusedException {
      next = const RequestAssistState(AssistStatus.refused);
    } catch (_) {
      next = const RequestAssistState(AssistStatus.failed);
    }
    if (ref.mounted) state = next;
  }

  void writeOwn() => state = const RequestAssistState(AssistStatus.preview);

  void dismiss() => state = const RequestAssistState(AssistStatus.idle);
}

final requestAssistProvider = NotifierProvider.autoDispose
    .family<RequestAssistController, RequestAssistState, String>(
      RequestAssistController.new,
    );
