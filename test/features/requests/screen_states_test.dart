import 'dart:async';

import 'package:dono_here/data/seed/seed_data.dart';
import 'package:dono_here/domain/models/blood_request.dart';
import 'package:dono_here/domain/models/donor_profile.dart';
import 'package:dono_here/features/donor/presentation/providers/donor_profile_providers.dart';
import 'package:dono_here/features/donor/presentation/providers/matching_requests_providers.dart';
import 'package:dono_here/features/donor/presentation/widgets/matching_requests_view.dart';
import 'package:dono_here/features/requests/presentation/my_requests_screen.dart';
import 'package:dono_here/features/requests/presentation/providers/requests_providers.dart';
import 'package:dono_here/features/requests/presentation/request_detail_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Requests extends MyRequestsNotifier {
  _Requests(this.load);
  final Future<List<BloodRequest>> Function() load;

  @override
  Future<List<BloodRequest>> build() => load();
}

class _Profile extends MyDonorProfileNotifier {
  _Profile(this.load);
  final Future<DonorProfile?> Function() load;

  @override
  Future<DonorProfile?> build() => load();
}

Future<T> _never<T>() => Completer<T>().future;

Future<T> _fail<T>() async => throw Exception('offline');

final _donor = SeedData.sample().donorProfiles.first;

void main() {
  group('My Requests', () {
    Widget app(Future<List<BloodRequest>> Function() load) => ProviderScope(
      retry: (_, _) => null,
      overrides: [myRequestsProvider.overrideWith(() => _Requests(load))],
      child: const MaterialApp(home: MyRequestsScreen()),
    );

    testWidgets('shows a loading state', (tester) async {
      await tester.pumpWidget(app(_never));
      await tester.pump();

      expect(find.text('Loading your requests...'), findsOneWidget);
    });

    testWidgets('shows an error and Try again reloads', (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        app(() {
          calls++;
          return _fail();
        }),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Could not load your requests. Please try again.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(calls, 2);
    });
  });

  group('Request Detail', () {
    Widget app(Future<BloodRequest?> Function() load) => ProviderScope(
      retry: (_, _) => null,
      overrides: [
        currentRequesterIdProvider.overrideWithValue('user-2'),
        requestDetailProvider.overrideWith((ref, id) => load()),
      ],
      child: const MaterialApp(
        home: RequestDetailScreen(requestId: 'request-1'),
      ),
    );

    testWidgets('shows a loading state', (tester) async {
      await tester.pumpWidget(app(_never));
      await tester.pump();

      expect(find.text('Loading request...'), findsOneWidget);
    });

    testWidgets('shows an error and Try again reloads', (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        app(() {
          calls++;
          return _fail();
        }),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Could not load request details. Please try again.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(calls, 2);
    });
  });

  group('Donor Home list', () {
    Widget app({
      required Future<DonorProfile?> Function() profile,
      required Future<List<MatchingRequestItem>> Function() requests,
    }) => ProviderScope(
      retry: (_, _) => null,
      overrides: [
        myDonorProfileProvider.overrideWith(() => _Profile(profile)),
        matchingRequestsProvider.overrideWith((ref) => requests()),
      ],
      child: const MaterialApp(home: Scaffold(body: MatchingRequestsView())),
    );

    testWidgets('shows a loading state for the profile', (tester) async {
      await tester.pumpWidget(app(profile: _never, requests: _never));
      await tester.pump();

      expect(find.text('Loading your profile...'), findsOneWidget);
    });

    testWidgets('shows a profile error', (tester) async {
      await tester.pumpWidget(app(profile: _fail, requests: _never));
      await tester.pumpAndSettle();

      expect(
        find.text('Could not load your profile. Please try again.'),
        findsOneWidget,
      );
    });

    testWidgets('shows a requests error', (tester) async {
      await tester.pumpWidget(
        app(profile: () async => _donor, requests: _fail),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Could not load matching requests. Please try again.'),
        findsOneWidget,
      );
    });

    testWidgets('shows an empty state when nothing matches', (tester) async {
      await tester.pumpWidget(
        app(profile: () async => _donor, requests: () async => const []),
      );
      await tester.pumpAndSettle();

      expect(
        find.textContaining('No open requests match your blood type'),
        findsOneWidget,
      );
    });
  });
}
