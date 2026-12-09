import 'package:flutter/material.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_neutral_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/shimmer.dart';
import '../../../create_clips/data/models/social_account_model.dart';

/// Publishing platforms shown on the Social accounts page. [apiKey] matches
/// the API's `platform` field; [isAvailable] flips to true per platform as
/// backend support lands.
enum SocialPlatform {
  youtube('YouTube', 'youtube', Color(0xFFFF0000), isAvailable: true),
  tiktok('TikTok', 'tiktok', Color(0xFF111111)),
  instagram('Instagram', 'instagram', Color(0xFFE1306C)),
  facebook('Facebook', 'facebook', Color(0xFF1877F2)),
  linkedin('LinkedIn', 'linkedin', Color(0xFF0A66C2));

  final String label;
  final String apiKey;
  final Color brandColor;
  final bool isAvailable;
  const SocialPlatform(
    this.label,
    this.apiKey,
    this.brandColor, {
    this.isAvailable = false,
  });
}

class SocialAccountCard extends StatelessWidget {
  final SocialPlatform platform;

  /// The connected account for this platform, or null if not connected.
  final SocialAccountModel? account;

  /// Tapped to connect (when [account] is null) — null disables the button
  /// for platforms that aren't connectable yet.
  final VoidCallback? onConnect;

  /// Tapped to disconnect a connected [account].
  final VoidCallback? onDisconnect;

  const SocialAccountCard({
    super.key,
    required this.platform,
    this.account,
    this.onConnect,
    this.onDisconnect,
  });

  @override
  Widget build(BuildContext context) {
    final neutrals = context.neutrals;
    final connected = account != null;
    final title = connected
        ? ((account!.channelName?.trim().isNotEmpty ?? false)
              ? account!.channelName!
              : platform.label)
        : platform.label;

    final String status;
    if (connected) {
      final parts = [
        if (account!.handle?.trim().isNotEmpty ?? false) account!.handle!,
        if (account!.subscribers != null)
          _subscribersLabel(account!.subscribers!),
      ];
      status = parts.isEmpty ? 'Connected' : parts.join(' · ');
    } else {
      status = platform.isAvailable ? 'Not connected' : 'Coming soon';
    }

    return _CardShell(
      brandColor: platform.brandColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PlatformIcon(platform: platform),
              const Spacer(),
              if (connected) const _ConnectedBadge(),
            ],
          ),
          const SizedBox(height: AppSizes.md),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.inputText(
              neutrals,
            ).copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            status,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.subtitle(
              neutrals,
            ).copyWith(fontSize: AppSizes.fontXs),
          ),
          const SizedBox(height: AppSizes.lg),
          if (connected)
            _DisconnectButton(onTap: onDisconnect)
          else
            _ConnectButton(onTap: platform.isAvailable ? onConnect : null),
        ],
      ),
    );
  }
}

/// Placeholder card shown while `GET /social-accounts` is loading.
class SocialAccountCardSkeleton extends StatelessWidget {
  const SocialAccountCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      child: Shimmer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            ShimmerBox(width: 40, height: 40),
            SizedBox(height: AppSizes.md),
            ShimmerBox(width: 90, height: 14),
            SizedBox(height: AppSizes.xs),
            ShimmerBox(width: 70, height: 10),
            SizedBox(height: AppSizes.lg),
            ShimmerBox(
              width: double.infinity,
              height: 40,
              borderRadius: BorderRadius.all(
                Radius.circular(AppSizes.radiusPill),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _subscribersLabel(int count) {
  final String n;
  if (count >= 1000000) {
    n = '${(count / 1000000).toStringAsFixed(1)}M';
  } else if (count >= 1000) {
    n = '${(count / 1000).toStringAsFixed(1)}K';
  } else {
    n = '$count';
  }
  return '$n ${count == 1 ? 'subscriber' : 'subscribers'}';
}

class _CardShell extends StatelessWidget {
  final Widget child;
  final Color? brandColor;
  const _CardShell({required this.child, this.brandColor});

  @override
  Widget build(BuildContext context) {
    final neutrals = context.neutrals;
    return Container(
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: brandColor == null ? neutrals.cardBackground : null,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: neutrals.cardBorder),
        // Faint brand-tinted wash in the top-right corner, like the web.
        gradient: brandColor == null
            ? null
            : RadialGradient(
                center: Alignment.topRight,
                radius: 1.1,
                colors: [
                  brandColor!.withValues(alpha: 0.07),
                  neutrals.cardBackground,
                ],
              ),
      ),
      child: child,
    );
  }
}

class _PlatformIcon extends StatelessWidget {
  final SocialPlatform platform;
  const _PlatformIcon({required this.platform});

  @override
  Widget build(BuildContext context) {
    final neutrals = context.neutrals;
    // TikTok's brand tile is near-black — on the dark theme it would vanish
    // into the card, so it gets a neutral tile with a theme-colored glyph.
    final isTikTok = platform == SocialPlatform.tiktok;
    final tileColor = isTikTok ? neutrals.inputBackground : platform.brandColor;
    final glyphColor = isTikTok ? neutrals.textPrimary : Colors.white;

    // Material Icons has no Instagram / LinkedIn / YouTube logos — closest
    // stand-ins without pulling in a brand-icon package.
    final Widget glyph = switch (platform) {
      SocialPlatform.youtube => Icon(
        Icons.play_arrow_rounded,
        color: glyphColor,
        size: 26,
      ),
      SocialPlatform.tiktok => Icon(Icons.tiktok, color: glyphColor, size: 22),
      SocialPlatform.instagram => Icon(
        Icons.camera_alt_outlined,
        color: glyphColor,
        size: 22,
      ),
      SocialPlatform.facebook => Icon(
        Icons.facebook,
        color: glyphColor,
        size: 24,
      ),
      SocialPlatform.linkedin => Text(
        'in',
        style: TextStyle(
          color: glyphColor,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          fontFamily: 'Arial',
          height: 1,
        ),
      ),
    };

    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tileColor,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: isTikTok ? Border.all(color: neutrals.cardBorder) : null,
      ),
      child: glyph,
    );
  }
}

class _ConnectedBadge extends StatelessWidget {
  const _ConnectedBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.sm, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppSizes.radiusPill),
      ),
      child: const Text(
        'Connected',
        style: TextStyle(
          color: AppColors.success,
          fontSize: AppSizes.fontXs,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ConnectButton extends StatelessWidget {
  final VoidCallback? onTap;
  const _ConnectButton({this.onTap});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return _PillButton(
      onTap: onTap,
      icon: Icons.add_rounded,
      label: 'Connect',
      foreground: enabled
          ? Colors.white
          : AppColors.accentGreen.withValues(alpha: 0.6),
      gradient: enabled ? AppColors.primaryButtonGradient : null,
      background: enabled
          ? null
          : AppColors.accentGreen.withValues(alpha: 0.08),
      borderColor: enabled
          ? null
          : AppColors.accentGreen.withValues(alpha: 0.25),
    );
  }
}

class _DisconnectButton extends StatelessWidget {
  final VoidCallback? onTap;
  const _DisconnectButton({this.onTap});

  @override
  Widget build(BuildContext context) {
    return _PillButton(
      onTap: onTap,
      icon: Icons.link_off_rounded,
      label: 'Disconnect',
      foreground: AppColors.error,
      borderColor: AppColors.error.withValues(alpha: 0.4),
    );
  }
}

class _PillButton extends StatelessWidget {
  final VoidCallback? onTap;
  final IconData icon;
  final String label;
  final Color foreground;
  final Gradient? gradient;
  final Color? background;
  final Color? borderColor;

  const _PillButton({
    required this.onTap,
    required this.icon,
    required this.label,
    required this.foreground,
    this.gradient,
    this.background,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusPill),
        child: Ink(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.sm),
          decoration: BoxDecoration(
            gradient: gradient,
            color: gradient == null ? background : null,
            borderRadius: BorderRadius.circular(AppSizes.radiusPill),
            border: borderColor == null
                ? null
                : Border.all(color: borderColor!),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: AppSizes.iconSm, color: foreground),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: foreground,
                    fontSize: AppSizes.fontSm,
                    fontWeight: FontWeight.w600,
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
