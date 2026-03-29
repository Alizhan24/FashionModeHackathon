import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_provider.g.dart';

/// Exposes the current Auth Session stream from Supabase.
@riverpod
Stream<AuthState> authState(Ref ref) {
  return Supabase.instance.client.auth.onAuthStateChange;
}

/// Provides the current user role parsed from metadata in JWT.
/// Checks app_metadata first (set by admin/trigger), then user_metadata (set on sign-up).
@riverpod
String? userRole(Ref ref) {
  final session = Supabase.instance.client.auth.currentSession;
  if (session == null) return null;

  final appMeta = session.user.appMetadata;
  final userMeta = session.user.userMetadata;

  final role = appMeta['role'] as String? ?? userMeta?['role'] as String?;
  return role;
}

/// Provides the current user ID.
@riverpod
String? currentUserId(Ref ref) {
  final session = Supabase.instance.client.auth.currentSession;
  return session?.user.id;
}
