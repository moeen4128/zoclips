import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zoclips/core/theme/app_theme.dart';
import 'package:zoclips/features/create_clips/data/datasources/create_clips_remote_datasource.dart';
import 'package:zoclips/features/create_clips/data/models/broll_template_model.dart';
import 'package:zoclips/features/create_clips/data/models/language_model.dart';
import 'package:zoclips/features/create_clips/data/models/music_track_model.dart';
import 'package:zoclips/features/create_clips/data/models/social_account_model.dart';
import 'package:zoclips/features/social_accounts/presentation/pages/social_accounts_page.dart';
import 'package:zoclips/injection_container.dart';

class _FakeCreateClipsRemoteDataSource implements CreateClipsRemoteDataSource {
  List<SocialAccountModel> accounts = const [];
  bool fail = false;

  @override
  Future<List<SocialAccountModel>> getSocialAccounts() async {
    if (fail) throw Exception('boom');
    return accounts;
  }

  @override
  Future<List<LanguageModel>> getLanguages() => throw UnimplementedError();

  @override
  Future<BrollTemplateModel> getBrollTemplate() => throw UnimplementedError();

  @override
  Future<List<MusicTrackModel>> getMusicLibrary() => throw UnimplementedError();
}

final _youtubeAccount = SocialAccountModel.fromJson(const {
  'id': '33512a93-fce8-45ec-abc7-8a6af3c48d48',
  'platform': 'youtube',
  'platform_user_id': 'UCyVscw4w-OTk5QbCSHIkE_A',
  'handle': '@nocommentary-lo7wg',
  'channel_name': 'No commentary',
  'subscribers': 13,
  'connected_at': '2026-10-01T14:02:41.625258Z',
  'last_synced_at': '2026-10-01T14:02:41.624048Z',
});

void main() {
  late _FakeCreateClipsRemoteDataSource fake;

  setUp(() {
    fake = _FakeCreateClipsRemoteDataSource();
    sl.registerLazySingleton<CreateClipsRemoteDataSource>(() => fake);
  });

  tearDown(() => sl.unregister<CreateClipsRemoteDataSource>());

  Future<void> pumpPage(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.darkTheme, home: const SocialAccountsPage()),
    );
    await tester.pump();
    await tester.pump();
  }

  test('SocialAccountModel parses the full API shape', () {
    expect(_youtubeAccount.platform, 'youtube');
    expect(_youtubeAccount.platformUserId, 'UCyVscw4w-OTk5QbCSHIkE_A');
    expect(_youtubeAccount.handle, '@nocommentary-lo7wg');
    expect(_youtubeAccount.channelName, 'No commentary');
    expect(_youtubeAccount.subscribers, 13);
    expect(
      _youtubeAccount.connectedAt,
      DateTime.utc(2026, 10, 1, 14, 2, 41, 625, 258),
    );
    expect(_youtubeAccount.lastSyncedAt, isNotNull);
  });

  testWidgets('not connected: lists all platforms, only YouTube connectable', (
    tester,
  ) async {
    await pumpPage(tester);

    for (final name in [
      'YouTube',
      'TikTok',
      'Instagram',
      'Facebook',
      'LinkedIn',
    ]) {
      expect(find.text(name), findsOneWidget);
    }
    expect(find.text('Not connected'), findsOneWidget);
    expect(find.text('Coming soon'), findsNWidgets(4));
    expect(find.text('Connect'), findsNWidgets(5));

    await tester.tap(find.text('Connect').first);
    await tester.pump();
    expect(find.text('YouTube connection coming soon'), findsOneWidget);
  });

  testWidgets('tapping a coming-soon platform does nothing', (tester) async {
    await pumpPage(tester);

    await tester.ensureVisible(find.text('Connect').last);
    await tester.tap(find.text('Connect').last);
    await tester.pump();

    expect(find.textContaining('connection coming soon'), findsNothing);
  });

  testWidgets('connected YouTube shows the channel, handle and subscribers', (
    tester,
  ) async {
    fake.accounts = [_youtubeAccount];
    await pumpPage(tester);

    expect(find.text('No commentary'), findsOneWidget);
    expect(find.text('@nocommentary-lo7wg · 13 subscribers'), findsOneWidget);
    expect(find.text('Connected'), findsOneWidget);
    expect(find.text('Disconnect'), findsOneWidget);
    expect(find.text('Not connected'), findsNothing);
    // Only the 4 coming-soon platforms still show Connect.
    expect(find.text('Connect'), findsNWidgets(4));

    await tester.tap(find.text('Disconnect'));
    await tester.pump();
    expect(find.text('Disconnecting coming soon'), findsOneWidget);
  });

  testWidgets('shows an error with retry when the fetch fails', (tester) async {
    fake.fail = true;
    await pumpPage(tester);

    expect(find.text('Could not load your social accounts.'), findsOneWidget);

    fake.fail = false;
    fake.accounts = [_youtubeAccount];
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump();

    expect(find.text('No commentary'), findsOneWidget);
  });

  testWidgets('does not overflow on a narrow phone width', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    fake.accounts = [_youtubeAccount];
    await pumpPage(tester);
    expect(tester.takeException(), isNull);
  });
}
