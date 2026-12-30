import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/routes.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/enum_labels.dart';
import '../../../core/widgets/async_state_views.dart';
import '../../../domain/models/enums.dart';
import '../../donor/presentation/widgets/respond_section.dart';
import '../../matching/presentation/providers/matching_providers.dart';
import 'providers/requests_providers.dart';
import 'widgets/request_assist_section.dart';

class RequestDetailScreen extends ConsumerWidget {
  const RequestDetailScreen({super.key, required this.requestId});

  final String requestId;

  Future<void> _markFulfilled(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(myRequestsProvider.notifier).fulfillRequest(requestId);
      messenger.showSnackBar(
        const SnackBar(content: Text('Request marked as fulfilled')),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Could not update request. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final request = ref.watch(requestDetailProvider(requestId));
    final currentUserId = ref.watch(currentRequesterIdProvider);
    final responses =
        ref.watch(requestResponsesProvider(requestId)).value ?? const [];

    return Scaffold(
      appBar: AppBar(title: const Text('Request Detail')),
      body: request.when(
        loading: () => const LoadingStateView(label: 'Loading request...'),
        error: (_, _) => ErrorStateView(
          message: 'Could not load request details. Please try again.',
          onRetry: () => ref.invalidate(requestDetailProvider(requestId)),
        ),
        data: (item) {
          if (item == null) {
            return EmptyStateView(
              icon: Icons.search_off,
              message: 'Request not found',
              actionLabel: 'Back to Home',
              onAction: () => context.go(AppRoutes.home),
            );
          }

          final isRequester = currentUserId == item.requesterId;
          final canFulfill =
              isRequester &&
              item.status != RequestStatus.fulfilled &&
              item.status != RequestStatus.cancelled;

          return ListView(
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              16 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              Text(
                item.hospital,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Chip(label: Text(item.status.label)),
              ),
              const SizedBox(height: 16),
              _InfoRow(
                label: 'Blood type needed',
                value: item.bloodTypeNeeded.label,
              ),
              _InfoRow(label: 'Units needed', value: '${item.unitsNeeded}'),
              _InfoRow(label: 'Urgency', value: item.urgency.label),
              _InfoRow(label: 'Posted', value: formatDate(item.createdAt)),
              const SizedBox(height: 24),
              if (canFulfill) ...[
                FilledButton(
                  onPressed: () => _markFulfilled(context, ref),
                  child: const Text('Mark as fulfilled'),
                ),
                const SizedBox(height: 12),
              ],
              if (responses.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    '${responses.length} donor(s) responded',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
              OutlinedButton(
                onPressed: () =>
                    context.push(AppRoutes.nearbyDonorsPath(requestId)),
                child: const Text('View Nearby Donors'),
              ),
              const SizedBox(height: 12),
              RespondSection(request: item),
              if (canFulfill) RequestAssistSection(request: item),
            ],
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(flex: 3, child: Text(value)),
        ],
      ),
    );
  }
}
