import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/date_format.dart';
import '../../../core/utils/enum_labels.dart';
import '../../../data/matching_api/matching_api_exception.dart';
import '../../../domain/models/donor_profile.dart';
import 'providers/nearby_donors_providers.dart';

class NearbyDonorsScreen extends ConsumerWidget {
  const NearbyDonorsScreen({super.key, required this.requestId});

  final String requestId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(nearbyDonorsProvider(requestId));

    return Scaffold(
      appBar: AppBar(title: const Text('Nearby Donors')),
      body: result.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _ErrorState(
          message: error is MatchingApiException
              ? error.userMessage
              : 'Could not load donors. Please try again.',
          onRetry: () => ref.invalidate(nearbyDonorsProvider(requestId)),
        ),
        data: (data) {
          if (data == null) {
            return const Center(child: Text('Request not found'));
          }

          final request = data.request;
          final donors = data.donors;

          if (donors.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No matching donors right now.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Text(
                  '${request.hospital} · ${request.bloodTypeNeeded.label}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Ranked by blood-type compatibility, distance, and '
                  'availability. Availability may be stale — check last '
                  'updated.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  itemCount: donors.length,
                  itemBuilder: (context, index) {
                    final donor = donors[index];
                    return _DonorCard(
                      donor: donor,
                      sameArea: isSameArea(request, donor),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DonorCard extends StatelessWidget {
  const _DonorCard({required this.donor, required this.sameArea});

  final DonorProfile donor;
  final bool sameArea;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        leading: CircleAvatar(child: Text(donor.bloodType.label)),
        title: Text(donor.area),
        subtitle: Text(
          '${donor.isAvailable ? 'Available' : 'Unavailable'}'
          ' • Last updated ${formatDate(donor.updatedAt)}',
        ),
        trailing: sameArea ? const Chip(label: Text('Same area')) : null,
      ),
    );
  }
}
