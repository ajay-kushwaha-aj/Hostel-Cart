enum AppEnvironment { dev, staging, prod }

class AppConfig {
  const AppConfig({
    required this.environment,
    required this.appName,
    required this.firebaseProjectId,
    required this.useEmulators,
  });

  final AppEnvironment environment;
  final String appName;
  final String firebaseProjectId;
  final bool useEmulators;

  static AppConfig fromEnvironment() {
    const rawEnv = String.fromEnvironment('APP_ENV', defaultValue: 'dev');
    const useEmulators = bool.fromEnvironment(
      'USE_EMULATORS',
      defaultValue: false,
    );

    switch (rawEnv.toLowerCase()) {
      case 'prod':
        return const AppConfig(
          environment: AppEnvironment.prod,
          appName: 'HostelCart',
          firebaseProjectId: 'hostelcart-prod',
          useEmulators: false,
        );
      case 'staging':
        return const AppConfig(
          environment: AppEnvironment.staging,
          appName: 'HostelCart Staging',
          firebaseProjectId: 'hostelcart-staging',
          useEmulators: false,
        );
      case 'dev':
      default:
        return const AppConfig(
          environment: AppEnvironment.dev,
          appName: 'HostelCart Dev',
          firebaseProjectId: 'hostel-cart-bd70c',
          useEmulators: useEmulators,
        );
    }
  }
}
