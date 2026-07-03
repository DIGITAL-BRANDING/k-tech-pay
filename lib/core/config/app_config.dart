/// Application configuration
/// Supports development, staging, and production environments
class AppConfig {
  AppConfig._();

  // ── Environment ──────────────────────────────────────────
  static const _env = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'production',
  );

  static bool get isDevelopment => _env == 'development';
  static bool get isStaging => _env == 'staging';
  static bool get isProduction => _env == 'production';
  static bool get isDebug => isDevelopment || isStaging;

  // ── App Info ─────────────────────────────────────────────
  static const String appName = 'Kindness Data';
  static const String packageName = 'com.kindnessdata.app';
  static const String appVersion = '1.0.0';
  static const int buildNumber = 1;

  // ── API Config ───────────────────────────────────────────
  static String get baseUrl {
    switch (_env) {
      case 'development':
        return 'https://alrahuzdata.com.ng/api'; // dev/test
      case 'staging':
        return 'https://alrahuzdata.com.ng/api';
      default:
        return 'https://alrahuzdata.com.ng/api';
    }
  }

  static String get apiToken => const String.fromEnvironment(
        'API_TOKEN',
        defaultValue: 'YOUR_ALRAHUZ_API_TOKEN',
      );

  // ── Timeouts ─────────────────────────────────────────────
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);

  // ── Retry ────────────────────────────────────────────────
  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(seconds: 2);

  // ── Token ─────────────────────────────────────────────────
  static const Duration tokenRefreshBuffer = Duration(minutes: 5);

  // ── Cache TTL ─────────────────────────────────────────────
  static const Duration dataPlansCache = Duration(minutes: 15);
  static const Duration walletBalanceCache = Duration(seconds: 30);
  static const Duration profileCache = Duration(minutes: 60);

  // ── Pagination ────────────────────────────────────────────
  static const int transactionPageSize = 20;
  static const int smsContactPageSize = 50;

  // ── Security ─────────────────────────────────────────────
  static const int pinLength = 4;
  static const int otpLength = 6;
  static const int maxPinAttempts = 5;
  static const Duration pinLockoutDuration = Duration(minutes: 30);
  static const Duration sessionTimeout = Duration(hours: 24);

  // ── Wallet Limits ─────────────────────────────────────────
  static const double minFundAmount = 100.0;
  static const double maxFundAmount = 200000.0;
  static const double minTransferAmount = 100.0;
  static const double maxDailyTransfer = 500000.0;

  // ── Referral ─────────────────────────────────────────────
  static const String referralScheme = 'https://kindnessdata.ng/ref/';
  static const double referralCommissionRate = 0.02; // 2%
  static const double minCommissionWithdrawal = 500.0;

  // ── Support ──────────────────────────────────────────────
  static const String supportWhatsApp = '+2348012345678';
  static const String supportEmail = 'support@kindnessdata.ng';
  static const String privacyPolicyUrl =
      'https://kindnessdata.ng/privacy-policy';
  static const String termsUrl = 'https://kindnessdata.ng/terms';

  // ── Play Integrity ────────────────────────────────────────
  static const String playIntegrityCloudProjectNumber = '123456789';

  // ── Feature Flags (overridden by Remote Config) ───────────
  static bool enableBiometric = true;
  static bool enableReferral = true;
  static bool enableLiveChat = true;
  static bool enableAirtimeToCash = true;
  static bool enableBulkSms = true;
  static bool enableRechargeCard = true;

  // ── Networks ─────────────────────────────────────────────
  static const List<String> supportedNetworks = ['MTN', 'GLO', 'AIRTEL', '9MOBILE'];

  // ── Cable TV Providers ───────────────────────────────────
  static const List<String> cableProviders = ['DSTV', 'GOTV', 'STARTIMES'];

  // ── Electricity Providers ─────────────────────────────────
  static const List<String> electricityProviders = [
    'IKEDC',
    'EKEDC',
    'KEDCO',
    'AEDC',
    'PHEDC',
    'EEDC',
    'IBEDC',
    'KAEDCO',
    'JED',
    'BEDC',
  ];
}
