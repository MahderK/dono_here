import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/providers/local_storage_providers.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/utils/enum_labels.dart';
import '../../../../core/widgets/async_state_views.dart';
import '../../../../core/widgets/stale_cache_banner.dart';
import '../providers/donor_profile_providers.dart';
import '../providers/matching_requests_providers.dart';
import 'complete_profile_prompt.dart';

/// The donor's Home list: open requests that match the donor's blood type,
/// or the "complete your profile" prompt when there is no profile yet.
/// It has no Scaffold, so it can be used as (part of) the Home screen body.
class MatchingRequestsView extends ConsumerWidget {
  const MatchingRequestsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(myDonorProfileProvider);

    return Column(
      children: [
        StaleCacheBanner(status: ref.watch(donorCacheStatusProvider)),
        Expanded(
          child: profile.when(
            loading: () =>
                const LoadingStateView(label: 'Loading your profile...'),
            error: (_, _) => ErrorStateView(
              message: 'Could not load your profile. Please try again.',
              onRetry: () => ref.invalidate(myDonorProfileProvider),
            ),
            data: (donor) => donor == null
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CompleteProfilePrompt()),
                  )
                : const _MatchingList(),
          ),
        ),
      ],
    );
  }
}

class _MatchingList extends ConsumerWidget {
  const _MatchingList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requests = ref.watch(matchingRequestsProvider);

    return requests.when(
      loading: () => const LoadingStateView(label: 'Loading requests...'),
      error: (_, _) => ErrorStateView(
        message: 'Could not load matching requests. Please try again.',
        onRetry: () => ref.invalidate(matchingRequestsProvider),
      ),
      data: (items) => RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(matchingRequestsProvider);
          await ref.read(matchingRequestsProvider.future);
        },
        child: items.isEmpty
            ? ListView(
                children: const [
                  SizedBox(height: 100),
                  EmptyStateView(
                    icon: Icons.bloodtype_outlined,
                    message: 'No open requests match your blood type right now.\nPull down to refresh.',
                  ),
                ],
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final item = items[index];
                  final request = item.request;
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        radius: 24,
                        child: Text(
                          request.bloodTypeNeeded.label,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      title: Text(request.hospital),
                      subtitle: Text(
                        '${request.unitsNeeded} unit(s) needed · ${request.urgency.label} urgency',
                      ),
                      trailing: item.hasResponded
                          ? const Chip(label: Text('Responded'))
                          : const Icon(Icons.chevron_right),
                      onTap: () =>
                          context.push(AppRoutes.requestDetailPath(request.id)),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
