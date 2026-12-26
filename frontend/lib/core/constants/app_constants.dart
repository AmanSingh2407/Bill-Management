class AppConstants {
  AppConstants._();

  static const String appName = 'SmartBill Pro';

  // Passed at build/run time via --dart-define=API_BASE_URL=http://10.0.2.2:4000/api/v1
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:4000/api/v1',
  );

  static const List<String> businessCategories = [
    'RETAIL',
    'WHOLESALE',
    'DISTRIBUTOR',
    'MANUFACTURER',
    'SERVICE_PROVIDER',
    'FREELANCER',
    'RESTAURANT',
    'SMB',
    'OTHER',
  ];

  static const Map<String, String> categoryLabels = {
    'RETAIL': 'Retail Shop',
    'WHOLESALE': 'Wholesale Business',
    'DISTRIBUTOR': 'Distributor',
    'MANUFACTURER': 'Manufacturer',
    'SERVICE_PROVIDER': 'Service Provider',
    'FREELANCER': 'Freelancer',
    'RESTAURANT': 'Restaurant / Cafe',
    'SMB': 'Small & Medium Business',
    'OTHER': 'Other Establishment',
  };
}
