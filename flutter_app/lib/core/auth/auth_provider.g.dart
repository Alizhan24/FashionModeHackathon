
part of 'auth_provider.dart';


/// Exposes the current Auth Session stream from Supabase.

@ProviderFor(authState)
final authStateProvider = AuthStateProvider._();

/// Exposes the current Auth Session stream from Supabase.

final class AuthStateProvider extends $FunctionalProvider<AsyncValue<AuthState>,
        AuthState, Stream<AuthState>>
    with $FutureModifier<AuthState>, $StreamProvider<AuthState> {
  /// Exposes the current Auth Session stream from Supabase.
  AuthStateProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'authStateProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$authStateHash();

  @$internal
  @override
  $StreamProviderElement<AuthState> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<AuthState> create(Ref ref) {
    return authState(ref);
  }
}

String _$authStateHash() => r'a3f25f5dd7d362320c01f6303e630f2fec07613a';

/// Provides the current user role parsed from metadata in JWT.
/// Checks app_metadata first (set by admin/trigger), then user_metadata (set on sign-up).

@ProviderFor(userRole)
final userRoleProvider = UserRoleProvider._();

/// Provides the current user role parsed from metadata in JWT.
/// Checks app_metadata first (set by admin/trigger), then user_metadata (set on sign-up).

final class UserRoleProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  /// Provides the current user role parsed from metadata in JWT.
  /// Checks app_metadata first (set by admin/trigger), then user_metadata (set on sign-up).
  UserRoleProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'userRoleProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$userRoleHash();

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    return userRole(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$userRoleHash() => r'e746f45f8cfc7f337f50af1f288e8487037ac5c0';

/// Provides the current user ID.

@ProviderFor(currentUserId)
final currentUserIdProvider = CurrentUserIdProvider._();

/// Provides the current user ID.

final class CurrentUserIdProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  /// Provides the current user ID.
  CurrentUserIdProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'currentUserIdProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$currentUserIdHash();

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    return currentUserId(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$currentUserIdHash() => r'08ebbfac6e9d31edab138b84a1de04447fb9aca1';
