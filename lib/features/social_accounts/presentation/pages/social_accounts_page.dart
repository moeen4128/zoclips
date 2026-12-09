import 'package:flutter/material.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_neutral_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/responsive_page.dart';
import '../../../../injection_container.dart';
import '../../../create_clips/data/datasources/create_clips_remote_datasource.dart';
import '../../../create_clips/data/models/social_account_model.dart';
import '../widgets/social_account_card.dart';

/// Connect/disconnect publishing platforms. Only YouTube is connectable for
/// now; the rest render as disabled "Coming soon" cards.
///
/// Connected accounts come from `GET /api/v1/social-accounts` (reusing the
/// Create Clips datasource that already wraps it — a one-shot fetch, so no
/// Cubit). There's no connect/disconnect endpoint wired yet, so those two
/// actions are stubs, same as scheduling/publishing elsewhere.
class SocialAccountsPage extends StatefulWidget {
  const SocialAccountsPage({super.key});

  static const List<SocialPlatform> platforms = [
    SocialPlatform.youtube,
    SocialPlatform.tiktok,
    SocialPlatform.instagram,
    SocialPlatform.facebook,
    SocialPlatform.linkedin,
  ];

  @override
  State<SocialAccountsPage> createState() => _SocialAccountsPageState();
}

class _SocialAccountsPageState extends State<SocialAccountsPage> {
  List<SocialAccountModel>? _accounts;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final accounts = await sl<CreateClipsRemoteDataSource>()
          .getSocialAccounts();
      if (!mounted) return;
      setState(() {
        _accounts = accounts;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  SocialAccountModel? _accountFor(SocialPlatform platform) {
    for (final account in _accounts ?? const <SocialAccountModel>[]) {
      if (account.platform.toLowerCase() == platform.apiKey) return account;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final neutrals = context.neutrals;
    return Scaffold(
      backgroundColor: neutrals.background,
      appBar: AppBar(
        backgroundColor: neutrals.background,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        systemOverlayStyle: context.statusBarIconStyle,
        iconTheme: IconThemeData(color: neutrals.textPrimary),
      ),
      body: ResponsivePage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Social accounts',
              style: AppTextStyles.heading(
                neutrals,
              ).copyWith(fontSize: AppSizes.fontXl),
            ),
            const SizedBox(height: 4),
            Text(
              'Connect or disconnect your publishing platforms.',
              style: AppTextStyles.subtitle(neutrals),
            ),
            const SizedBox(height: AppSizes.xl),
            if (_failed)
              _ErrorState(onRetry: _load)
            else
              _PlatformGrid(
                children: [
                  for (final platform in SocialAccountsPage.platforms)
                    _loading
                        ? const SocialAccountCardSkeleton()
                        : SocialAccountCard(
                            platform: platform,
                            account: _accountFor(platform),
                            onConnect: () => AppSnackbar.info(
                              context,
                              '${platform.label} connection coming soon',
                            ),
                            onDisconnect: () => AppSnackbar.info(
                              context,
                              'Disconnecting coming soon',
                            ),
                          ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// 2 columns on phones, 3 on small tablets, 4 on wide screens; a single
/// column only on very narrow widths where 2 cards wouldn't fit.
class _PlatformGrid extends StatelessWidget {
  final List<Widget> children;
  const _PlatformGrid({required this.children});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 900
            ? 4
            : width >= 600
            ? 3
            : width >= 300
            ? 2
            : 1;
        const spacing = AppSizes.md;
        final cardWidth = (width - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final child in children)
              SizedBox(width: cardWidth, child: child),
          ],
        );
      },
    );
  }
}

class _ErrorState extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorState({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final neutrals = context.neutrals;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.xxxl),
      child: Center(
        child: Column(
          children: [
            const Icon(Icons.error_outline, color: AppColors.error, size: 36),
            const SizedBox(height: AppSizes.md),
            Text(
              'Could not load your social accounts.',
              style: AppTextStyles.subtitle(neutrals),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.md),
            TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
