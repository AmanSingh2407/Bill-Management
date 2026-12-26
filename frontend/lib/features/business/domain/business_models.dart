class BusinessSummary {
  const BusinessSummary({
    required this.id,
    required this.name,
    required this.category,
    required this.role,
    required this.permissions,
    this.isGstEnabled = false,
    this.gstin,
    this.invoicePrefix = 'INV',
    this.city,
    this.stateCode,
    this.logoUrl,
  });

  final String id;
  final String name;
  final String category;
  final String role;
  final List<String> permissions;
  final bool isGstEnabled;
  final String? gstin;
  final String invoicePrefix;
  final String? city;
  final String? stateCode;
  final String? logoUrl;

  factory BusinessSummary.fromJson(Map<String, dynamic> json) => BusinessSummary(
        id: json['id'] as String,
        name: (json['name'] as String?) ?? '',
        category: (json['category'] as String?) ?? 'RETAIL',
        role: (json['role'] as String?) ??
            ((json['access'] as Map<String, dynamic>?)?['role'] as String?) ??
            'OWNER',
        permissions: ((json['permissions'] as List?) ??
                ((json['access'] as Map<String, dynamic>?)?['permissions'] as List?) ??
                const [])
            .map((e) => e.toString())
            .toList(),
        isGstEnabled: (json['isGstEnabled'] as bool?) ??
            ((json['gst'] as Map<String, dynamic>?)?['isGstEnabled'] as bool?) ??
            false,
        gstin: (json['gstin'] as String?) ??
            ((json['gst'] as Map<String, dynamic>?)?['gstin'] as String?),
        invoicePrefix: (json['invoicePrefix'] as String?) ??
            ((json['settings'] as Map<String, dynamic>?)?['invoicePrefix'] as String?) ??
            'INV',
        city: json['city'] as String?,
        stateCode: (json['stateCode'] as String?) ??
            ((json['gst'] as Map<String, dynamic>?)?['stateCode'] as String?),
        logoUrl: json['logoUrl'] as String?,
      );

  bool hasPermission(String permission) =>
      role == 'OWNER' || permissions.contains(permission);
}

class BusinessState {
  const BusinessState({
    this.businesses = const [],
    this.activeBusiness,
    this.isLoading = false,
    this.errorMessage,
  });

  final List<BusinessSummary> businesses;
  final BusinessSummary? activeBusiness;
  final bool isLoading;
  final String? errorMessage;

  BusinessState copyWith({
    List<BusinessSummary>? businesses,
    BusinessSummary? activeBusiness,
    bool clearActive = false,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return BusinessState(
      businesses: businesses ?? this.businesses,
      activeBusiness: clearActive ? null : (activeBusiness ?? this.activeBusiness),
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
