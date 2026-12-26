class AuthUser {
  const AuthUser({
    required this.id,
    required this.fullName,
    this.email,
    this.phone,
    this.isEmailVerified = false,
    this.isPhoneVerified = false,
  });

  final String id;
  final String fullName;
  final String? email;
  final String? phone;
  final bool isEmailVerified;
  final bool isPhoneVerified;

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
        id: json['id'] as String,
        fullName: (json['fullName'] as String?) ?? '',
        email: json['email'] as String?,
        phone: json['phone'] as String?,
        isEmailVerified: (json['isEmailVerified'] as bool?) ?? false,
        isPhoneVerified: (json['isPhoneVerified'] as bool?) ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'isEmailVerified': isEmailVerified,
        'isPhoneVerified': isPhoneVerified,
      };
}

class AuthState {
  const AuthState({
    this.user,
    this.isInitialized = false,
    this.isLoading = false,
    this.isOfflineSession = false,
    this.errorMessage,
  });

  final AuthUser? user;
  final bool isInitialized;
  final bool isLoading;
  final bool isOfflineSession;
  final String? errorMessage;

  bool get isAuthenticated => user != null;

  AuthState copyWith({
    AuthUser? user,
    bool clearUser = false,
    bool? isInitialized,
    bool? isLoading,
    bool? isOfflineSession,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isInitialized: isInitialized ?? this.isInitialized,
      isLoading: isLoading ?? this.isLoading,
      isOfflineSession: isOfflineSession ?? this.isOfflineSession,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
