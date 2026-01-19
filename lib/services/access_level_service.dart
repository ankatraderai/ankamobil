import 'dart:developer' as developer;
import 'auth_service.dart';

/// Service for managing user access levels and providing upgrade guidance
///
/// This service helps users understand their current access level and
/// provides clear guidance on how to upgrade for additional features.
class AccessLevelService {
  static const AccessLevelService _instance = AccessLevelService._internal();
  factory AccessLevelService() => _instance;
  const AccessLevelService._internal();

  /// Get current user access level information
  Future<AccessLevelInfo> getCurrentAccessLevel() async {
    try {
      final authService = AuthService.instance;
      final isAuthenticated = await authService.isAuthenticated();

      if (!isAuthenticated) {
        return AccessLevelInfo.notAuthenticated();
      }

      final currentUser = await authService.getCurrentUser();
      final level = currentUser?.level ?? 1;

      return AccessLevelInfo.fromLevel(level);
    } catch (e) {
      developer.log('Error getting access level: $e',
          name: 'AccessLevelService');
      return AccessLevelInfo.fromLevel(1); // Default to basic level
    }
  }

  /// Check if user can access a specific feature
  Future<FeatureAccessResult> canAccessFeature(String featureName) async {
    final accessInfo = await getCurrentAccessLevel();
    final requiredLevel = _getRequiredLevelForFeature(featureName);

    if (accessInfo.level >= requiredLevel) {
      return FeatureAccessResult.allowed();
    } else {
      return FeatureAccessResult.restricted(
        currentLevel: accessInfo.level,
        requiredLevel: requiredLevel,
        upgradeSteps: _getUpgradeSteps(accessInfo.level, requiredLevel),
      );
    }
  }

  /// Get required access level for a feature
  int _getRequiredLevelForFeature(String featureName) {
    switch (featureName.toLowerCase()) {
      case 'scalping_status':
      case 'scalping_metrics':
      case 'scalping_health':
      case 'trading_view':
      case 'advanced_analytics':
        return 2; // Enhanced level required

      case 'scalping_control':
      case 'strategy_management':
      case 'risk_management':
        return 3; // Financial level required

      case 'enterprise_features':
      case 'white_label':
      case 'api_access':
        return 4; // Enterprise level required

      default:
        return 1; // Basic features
    }
  }

  /// Get upgrade steps from current level to target level
  List<UpgradeStep> _getUpgradeSteps(int currentLevel, int targetLevel) {
    final steps = <UpgradeStep>[];

    if (currentLevel < 2 && targetLevel >= 2) {
      steps.add(const UpgradeStep(
        level: 2,
        title: 'Complete Your Profile',
        description: 'Add your name, company information, and contact details',
        estimatedTime: '2 minutes',
        benefits: [
          'Access to trading analytics',
          'Taxi ride booking',
          'Enhanced features'
        ],
      ));
    }

    if (currentLevel < 3 && targetLevel >= 3) {
      steps.add(const UpgradeStep(
        level: 3,
        title: 'Verify Your Identity',
        description: 'Upload government ID and complete KYC verification',
        estimatedTime: '5-10 minutes',
        benefits: [
          'Full trading access',
          'Higher transaction limits',
          'Advanced analytics'
        ],
      ));
    }

    if (currentLevel < 4 && targetLevel >= 4) {
      steps.add(const UpgradeStep(
        level: 4,
        title: 'Business Verification',
        description: 'Complete enhanced due diligence for enterprise features',
        estimatedTime: '1-2 business days',
        benefits: ['Enterprise features', 'API access', 'White-label options'],
      ));
    }

    return steps;
  }

  /// Get user-friendly explanation for why access is restricted
  String getAccessRestrictedMessage(String featureName) {
    final requiredLevel = _getRequiredLevelForFeature(featureName);

    switch (requiredLevel) {
      case 2:
        return 'This feature requires an Enhanced account. Complete your profile to unlock trading analytics and advanced features.';
      case 3:
        return 'This feature requires identity verification. Complete KYC to access full trading capabilities.';
      case 4:
        return 'This feature is available for Enterprise users. Contact support for business verification.';
      default:
        return 'This feature requires account verification. Please upgrade your account.';
    }
  }
}

/// Information about user's current access level
class AccessLevelInfo {
  final int level;
  final String name;
  final String description;
  final List<String> features;
  final bool isAuthenticated;

  const AccessLevelInfo({
    required this.level,
    required this.name,
    required this.description,
    required this.features,
    required this.isAuthenticated,
  });

  factory AccessLevelInfo.notAuthenticated() {
    return const AccessLevelInfo(
      level: 0,
      name: 'Not Authenticated',
      description: 'Please log in to access features',
      features: [],
      isAuthenticated: false,
    );
  }

  factory AccessLevelInfo.fromLevel(int level) {
    switch (level) {
      case 1:
        return const AccessLevelInfo(
          level: 1,
          name: 'Basic User',
          description: 'Basic access with essential features',
          features: [
            'View market data',
            'Basic portfolio tracking',
            'Price estimates',
            'Account management',
          ],
          isAuthenticated: true,
        );

      case 2:
        return const AccessLevelInfo(
          level: 2,
          name: 'Enhanced User',
          description: 'Enhanced access with trading features',
          features: [
            'All Basic features',
            'Trading analytics',
            'Taxi ride booking',
            'Advanced charts',
            'Real-time data',
          ],
          isAuthenticated: true,
        );

      case 3:
        return const AccessLevelInfo(
          level: 3,
          name: 'Financial User',
          description: 'Full trading access with verified identity',
          features: [
            'All Enhanced features',
            'Full trading access',
            'Strategy management',
            'Risk controls',
            'Higher limits',
          ],
          isAuthenticated: true,
        );

      case 4:
        return const AccessLevelInfo(
          level: 4,
          name: 'Enterprise User',
          description: 'Complete access with enterprise features',
          features: [
            'All Financial features',
            'Enterprise analytics',
            'API access',
            'White-label options',
            'Priority support',
          ],
          isAuthenticated: true,
        );

      default:
        return AccessLevelInfo.fromLevel(1);
    }
  }
}

/// Result of checking feature access
class FeatureAccessResult {
  final bool allowed;
  final int? currentLevel;
  final int? requiredLevel;
  final List<UpgradeStep>? upgradeSteps;

  const FeatureAccessResult({
    required this.allowed,
    this.currentLevel,
    this.requiredLevel,
    this.upgradeSteps,
  });

  factory FeatureAccessResult.allowed() {
    return const FeatureAccessResult(allowed: true);
  }

  factory FeatureAccessResult.restricted({
    required int currentLevel,
    required int requiredLevel,
    required List<UpgradeStep> upgradeSteps,
  }) {
    return FeatureAccessResult(
      allowed: false,
      currentLevel: currentLevel,
      requiredLevel: requiredLevel,
      upgradeSteps: upgradeSteps,
    );
  }
}

/// Step required to upgrade access level
class UpgradeStep {
  final int level;
  final String title;
  final String description;
  final String estimatedTime;
  final List<String> benefits;

  const UpgradeStep({
    required this.level,
    required this.title,
    required this.description,
    required this.estimatedTime,
    required this.benefits,
  });
}
