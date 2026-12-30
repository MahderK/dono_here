import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers/local_storage_providers.dart';
import '../../../core/router/routes.dart';
import '../../../core/widgets/stale_cache_banner.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import '../../auth/presentation/providers/current_user_provider.dart';
import '../../donor/presentation/widgets/matching_requests_view.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Home (Open Requests)',
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (user != null)
            TextButton(
              onPressed: () => ref.read(authProvider.notifier).signOut(),
              child: const Text('Sign Out'),
            )
          else
            TextButton(
              onPressed: () => context.go(AppRoutes.signIn),
              child: const Text('Sign In'),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.createRequest),
        icon: const Icon(Icons.add),
        label: const Text('Create Request'),
      ),
      // Donor side: open requests that match the donor's blood type, or a
      // "complete your profile" prompt when the donor has no profile yet.
      body: Column(
        children: [
          if (user != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Signed in as ${user.fullName}',
                  style: Theme.of(context).textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ),
            ),
          StaleCacheBanner(status: ref.watch(bloodRequestCacheStatusProvider)),
          const Expanded(child: MatchingRequestsView()),
        ],
      ),
    );
  }
}
