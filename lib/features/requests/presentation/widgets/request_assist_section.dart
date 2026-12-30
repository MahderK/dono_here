import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/blood_request.dart';
import '../providers/request_assist_providers.dart';

/// "Request Assist": drafts a message the requester can edit and copy.
/// It never posts, sends or saves anything.
class RequestAssistSection extends ConsumerStatefulWidget {
  const RequestAssistSection({super.key, required this.request});

  final BloodRequest request;

  @override
  ConsumerState<RequestAssistSection> createState() =>
      _RequestAssistSectionState();
}

class _RequestAssistSectionState extends ConsumerState<RequestAssistSection> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<bool> _askConsent() async {
    final service = ref.read(aiAssistServiceProvider);
    final offDevice = service.sendsDataOffDevice;
    const fields = 'Blood type, units, hospital, urgency and area';
    final agreed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Use the drafting assistant?'),
        content: Text(
          offDevice
              ? '$fields will be sent to ${service.recipientName}. Do not '
                    'include names, phone numbers or medical history.'
              : '$fields will be used to draft a message on this phone. '
                    'Nothing is sent.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
    return agreed ?? false;
  }

  Future<void> _useText() async {
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(
      requestAssistProvider(widget.request.id).notifier,
    );
    await Clipboard.setData(ClipboardData(text: _text.text));
    controller.dismiss();
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Copied. Paste it where you want to share.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = requestAssistProvider(widget.request.id);
    ref.listen(provider, (previous, next) {
      if (next.status == AssistStatus.preview) _text.text = next.draft;
    });
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);

    void generate() =>
        controller.generate(widget.request, askConsent: _askConsent);

    Widget failure(String message) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(liveRegion: true, child: Text(message)),
        Wrap(
          spacing: 8,
          children: [
            TextButton(onPressed: generate, child: const Text('Try again')),
            TextButton(
              onPressed: controller.writeOwn,
              child: const Text('Write my own'),
            ),
          ],
        ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: switch (state.status) {
        AssistStatus.idle => OutlinedButton.icon(
          onPressed: generate,
          icon: const Icon(Icons.auto_awesome),
          label: const Text('Draft outreach message'),
        ),
        AssistStatus.loading => const Column(
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 8),
            Text('Drafting your message...'),
          ],
        ),
        AssistStatus.preview => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _text,
              minLines: 3,
              maxLines: 8,
              decoration: const InputDecoration(
                labelText: 'Outreach message',
                border: OutlineInputBorder(),
              ),
            ),
            if (state.generated)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, size: 16),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'AI-generated suggestion - review before sharing',
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              alignment: WrapAlignment.end,
              children: [
                TextButton(
                  onPressed: controller.dismiss,
                  child: const Text('Dismiss'),
                ),
                FilledButton(
                  onPressed: _useText,
                  child: const Text('Use text'),
                ),
              ],
            ),
          ],
        ),
        AssistStatus.slow => failure(
          'The draft is taking too long. Nothing was changed.',
        ),
        AssistStatus.refused => failure(
          'The assistant would not write this draft. Nothing was changed.',
        ),
        AssistStatus.noConsent => failure(
          'You did not agree, so no draft was made.',
        ),
        AssistStatus.invalid => failure(
          'The draft did not match this request, so it was discarded.',
        ),
        AssistStatus.failed => failure('Drafting failed. Nothing was changed.'),
      },
    );
  }
}
