import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/services_provider.dart';
import '../services/access_level_service.dart';

/// Banner widget that shows user's current access level and upgrade options
///
/// This widget can be used throughout the app to inform users about their
/// current access level and provide clear upgrade paths when needed.
class AccessLevelBanner extends ConsumerWidget {
  final String? featureName;
  final bool showUpgradeButton;
  final VoidCallback? onUpgradePressed;

  const AccessLevelBanner({
    super.key,
    this.featureName,
    this.showUpgradeButton = true,
    this.onUpgradePressed,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accessLevelService = ref.watch(accessLevelServiceProvider);

    return FutureBuilder<AccessLevelInfo>(
      future: accessLevelService.getCurrentAccessLevel(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox.shrink();
        }

        final accessInfo = snapshot.data!;

        if (!accessInfo.isAuthenticated) {
          return _buildNotAuthenticatedBanner(context);
        }

        return _buildAccessLevelBanner(context, accessInfo);
      },
    );
  }

  Widget _buildNotAuthenticatedBanner(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        border: Border.all(color: Colors.orange.shade200),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.login, color: Colors.orange.shade700),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sign In Required',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange.shade700,
                  ),
                ),
                const Text('Please sign in to access features'),
              ],
            ),
          ),
          if (showUpgradeButton)
            ElevatedButton(
              onPressed: onUpgradePressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange.shade700,
                foregroundColor: Colors.white,
              ),
              child: const Text('Sign In'),
            ),
        ],
      ),
    );
  }

  Widget _buildAccessLevelBanner(
      BuildContext context, AccessLevelInfo accessInfo) {
    final color = _getLevelColor(accessInfo.level);
    final icon = _getLevelIcon(accessInfo.level);

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.shade50,
        border: Border.all(color: color.shade200),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color.shade700),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      accessInfo.name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: color.shade700,
                      ),
                    ),
                    Text(
                      accessInfo.description,
                      style: TextStyle(color: color.shade600),
                    ),
                  ],
                ),
              ),
              if (showUpgradeButton && accessInfo.level < 4)
                ElevatedButton(
                  onPressed: onUpgradePressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color.shade700,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Upgrade'),
                ),
            ],
          ),
          if (featureName != null) ...[
            const SizedBox(height: 12),
            FutureBuilder<FeatureAccessResult>(
              future: AccessLevelService().canAccessFeature(featureName!),
              builder: (context, featureSnapshot) {
                if (!featureSnapshot.hasData) {
                  return const SizedBox.shrink();
                }

                final featureAccess = featureSnapshot.data!;

                if (!featureAccess.allowed) {
                  return _buildFeatureRestrictedMessage(
                      context, featureAccess, color);
                }

                return const SizedBox.shrink();
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFeatureRestrictedMessage(
    BuildContext context,
    FeatureAccessResult featureAccess,
    MaterialColor color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        border: Border.all(color: Colors.red.shade200),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lock, color: Colors.red.shade700, size: 16),
              const SizedBox(width: 8),
              Text(
                'Feature Restricted',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.red.shade700,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'This feature requires Level ${featureAccess.requiredLevel} access. '
            'Your current level is ${featureAccess.currentLevel}.',
            style: TextStyle(color: Colors.red.shade600, fontSize: 12),
          ),
          if (featureAccess.upgradeSteps?.isNotEmpty == true) ...[
            const SizedBox(height: 8),
            Text(
              'Next step: ${featureAccess.upgradeSteps!.first.title}',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.red.shade700,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }

  MaterialColor _getLevelColor(int level) {
    switch (level) {
      case 1:
        return Colors.blue;
      case 2:
        return Colors.green;
      case 3:
        return Colors.purple;
      case 4:
        return Colors.amber;
      default:
        return Colors.grey;
    }
  }

  IconData _getLevelIcon(int level) {
    switch (level) {
      case 1:
        return Icons.person;
      case 2:
        return Icons.person_add;
      case 3:
        return Icons.verified_user;
      case 4:
        return Icons.business;
      default:
        return Icons.help;
    }
  }
}

/// Compact version of the access level banner for smaller spaces
class CompactAccessLevelBanner extends ConsumerWidget {
  final String? featureName;
  final VoidCallback? onTap;

  const CompactAccessLevelBanner({
    super.key,
    this.featureName,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accessLevelService = ref.watch(accessLevelServiceProvider);

    return FutureBuilder<AccessLevelInfo>(
      future: accessLevelService.getCurrentAccessLevel(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox.shrink();
        }

        final accessInfo = snapshot.data!;
        final color = _getLevelColor(accessInfo.level);
        final icon = _getLevelIcon(accessInfo.level);

        return GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: color.shade100,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: color.shade700, size: 16),
                const SizedBox(width: 6),
                Text(
                  accessInfo.name,
                  style: TextStyle(
                    color: color.shade700,
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  MaterialColor _getLevelColor(int level) {
    switch (level) {
      case 1:
        return Colors.blue;
      case 2:
        return Colors.green;
      case 3:
        return Colors.purple;
      case 4:
        return Colors.amber;
      default:
        return Colors.grey;
    }
  }

  IconData _getLevelIcon(int level) {
    switch (level) {
      case 1:
        return Icons.person;
      case 2:
        return Icons.person_add;
      case 3:
        return Icons.verified_user;
      case 4:
        return Icons.business;
      default:
        return Icons.help;
    }
  }
}
