import 'package:material_ui/material_ui.dart';

import '../../data/local/cache_status.dart';
import '../utils/date_format.dart';

/// Displays a clear offline/stale indicator when cached fallback data is shown.
class StaleCacheBanner extends StatelessWidget {
  const StaleCacheBanner({super.key, required this.status});

  final CacheStatus status;

  @override
  Widget build(BuildContext context) {
    if (!status.isOffline) return const SizedBox.shrink();

    final timestamp = status.lastCachedAt;
    final label = timestamp != null
        ? 'Offline — showing cached data saved ${formatDate(timestamp)}'
        : 'Offline — showing cached data';

    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      liveRegion: true,
      label: label,
      child: Material(
        color: colorScheme.tertiaryContainer,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Icon(
                Icons.cloud_off,
                size: 18,
                color: colorScheme.onTertiaryContainer,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: colorScheme.onTertiaryContainer,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
