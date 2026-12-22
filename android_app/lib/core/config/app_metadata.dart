/// Centralized app metadata used in About Us, Settings, and Support.
abstract final class AppMetadata {
  static const String appName = 'HostelCart';
  static const String tagline = 'Shop Together. Save Together.';
  static const String currentVersion = '1.0.0';
  static const String installedVersion = '1.0.0';
  static const int buildNumber = 1;
  static const String lastUpdatedDate = '22 December 2026';

  static const String contactEmail = 'ajaykushwahaa.aj@gmail.com';
  static const String portfolioDisplay = 'ajaykushwaha.me';
  static const String portfolioUrl = 'https://ajaykushwaha.me';

  static String get mailtoUrl =>
      'mailto:$contactEmail?subject=${Uri.encodeComponent('HostelCart Support / Inquiry')}';
}
