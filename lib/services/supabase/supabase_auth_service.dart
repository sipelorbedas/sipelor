import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../config/build_config.dart';
import '../../main.dart';
import '../../models/user_role.dart';
import '../../utils/secure_logger.dart';

class SupabaseAuthService {
  static SupabaseClient get _client => Supabase.instance.client;

  // Cache for user profiles to avoid repeated database queries
  static final Map<String, Map<String, dynamic>> _profileCache = {};
  static const Duration _cacheDuration = Duration(minutes: 5);
  static final Map<String, DateTime> _cacheTimestamps = {};

  // Get current user
  static User? get currentUser {
    if (!isSupabaseInitialized) return null;
    return _client.auth.currentUser;
  }

  // Check if user is logged in
  static bool get isLoggedIn {
    if (!isSupabaseInitialized) return false;
    return currentUser != null;
  }

  // Clear profile cache (call when profile is updated)
  static void clearProfileCache([String? userId]) {
    if (userId != null) {
      _profileCache.remove(userId);
      _cacheTimestamps.remove(userId);
    } else {
      _profileCache.clear();
      _cacheTimestamps.clear();
    }
  }

  // Get current user role
  static Future<UserRole> getCurrentUserRole() async {
    try {
      final user = currentUser;
      if (user == null) {
        if (kDebugMode) print('⚠️  [GetUserRole] No current user');
        return UserRole.user;
      }

      if (kDebugMode) {
        print('🔍 [GetUserRole] Fetching role for user: ${user.id}');
      }

      // ATTEMPT 1: Try using RPC function to bypass RLS policies
      try {
        if (kDebugMode) {
          print('📝 [GetUserRole] Attempting RPC function to get role...');
        }

        final roleResult = await _client.rpc(
          'get_role_by_user_id',
          params: {'input_user_id': user.id},
        );

        final roleString = roleResult as String?;

        if (roleString != null) {
          final role = UserRole.fromString(roleString);
          if (kDebugMode) {
            print(
              '✅ [GetUserRole] Got role via RPC: $roleString (isAdmin: ${role.isAdmin})',
            );
          }
          return role;
        }
      } catch (rpcError) {
        if (kDebugMode) {
          print('⚠️  [GetUserRole] RPC function failed: $rpcError');
          print('📝 [GetUserRole] Falling back to direct query...');
        }
      }

      // ATTEMPT 2: Try getting user metadata from auth
      try {
        if (kDebugMode) print('📝 [GetUserRole] Checking user metadata...');

        final metadata = user.userMetadata;
        if (metadata != null && metadata.containsKey('role')) {
          final roleString = metadata['role'] as String?;
          if (roleString != null) {
            final role = UserRole.fromString(roleString);
            if (kDebugMode) {
              print(
                '✅ [GetUserRole] Got role from metadata: $roleString (isAdmin: ${role.isAdmin})',
              );
            }
            return role;
          }
        }
      } catch (metadataError) {
        if (kDebugMode) {
          print('⚠️  [GetUserRole] Metadata check failed: $metadataError');
        }
      }

      // ATTEMPT 3: Fallback to direct database query
      if (kDebugMode) {
        print('📝 [GetUserRole] Attempting direct database query...');
      }

      final profile = await getUserProfile(user.id);
      if (profile == null) {
        if (kDebugMode) print('⚠️  [GetUserRole] No profile found for user');
        return UserRole.user;
      }

      final roleString = profile['role'] as String?;
      if (kDebugMode) {
        print('🔍 [GetUserRole] Profile data: $profile');
        print('🔍 [GetUserRole] Role string from DB: $roleString');
      }

      final role = UserRole.fromString(roleString ?? 'user');
      if (kDebugMode) {
        print(
          '✅ [GetUserRole] Parsed role: ${role.toString()} (isAdmin: ${role.isAdmin})',
        );
      }

      return role;
    } catch (e) {
      if (kDebugMode) {
        print('❌ [GetUserRole] All attempts failed. Error: $e');
        print(
          '⚠️  [GetUserRole] Defaulting to user role. Please fix database RLS policies!',
        );
      }
      return UserRole.user;
    }
  }

  // Check if current user is admin
  static Future<bool> isAdmin() async {
    final role = await getCurrentUserRole();
    return role.isAdmin;
  }

  // Check if specific user is admin
  static Future<bool> isUserAdmin(String userId) async {
    try {
      final profile = await getUserProfile(userId);
      if (profile == null) return false;

      final roleString = profile['role'] as String?;
      final role = UserRole.fromString(roleString ?? 'user');
      return role.isAdmin;
    } catch (e) {
      if (kDebugMode) print('❌ [IsUserAdmin] Error: $e');
      return false;
    }
  }

  // Update user role (admin only)
  static Future<void> updateUserRole({
    required String userId,
    required UserRole role,
  }) async {
    try {
      final currentUserIsAdmin = await isAdmin();
      if (!currentUserIsAdmin) {
        throw Exception('Only admins can update user roles');
      }

      await _client
          .from('profiles')
          .update({
            'role': role.toString(),
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', userId);

      clearProfileCache(userId);
      SecureLogger.success('[UpdateUserRole] Role updated successfully');
    } catch (e) {
      SecureLogger.error('[UpdateUserRole] Error: $e');
      throw Exception('Failed to update user role: $e');
    }
  }

  // Phone OTP functions
  static Future<void> sendPhoneOtpForVerification({
    required String phone,
  }) async {
    try {
      await _client.auth.updateUser(UserAttributes(phone: phone));
      if (kDebugMode) print('✅ [PhoneOTP] OTP sent to $phone via updateUser');
    } catch (e) {
      if (kDebugMode) print('❌ [PhoneOTP] sendPhoneOtp error: $e');
      rethrow;
    }
  }

  static Future<void> signInWithPhoneOtp(String phone) async {
    try {
      await _client.auth.signInWithOtp(phone: phone);
      if (kDebugMode) print('✅ [PhoneOTP] OTP sent to $phone via signInWithOtp');
    } catch (e) {
      if (kDebugMode) print('❌ [PhoneOTP] signInWithPhoneOtp error: $e');
      rethrow;
    }
  }

  static Future<AuthResponse> verifyPhoneChangeOtp({
    required String phone,
    required String token,
  }) async {
    try {
      final res = await _client.auth.verifyOTP(
        phone: phone,
        token: token,
        type: OtpType.phoneChange,
      );
      if (kDebugMode) {
        print('✅ [PhoneOTP] Phone change OTP verified for $phone');
      }
      return res;
    } catch (e) {
      if (kDebugMode) print('❌ [PhoneOTP] verifyPhoneChangeOtp error: $e');
      rethrow;
    }
  }

  static Future<AuthResponse> verifyPhoneSignInOtp({
    required String phone,
    required String token,
  }) async {
    try {
      final res = await _client.auth.verifyOTP(
        phone: phone,
        token: token,
        type: OtpType.sms,
      );
      if (kDebugMode) {
        print('✅ [PhoneOTP] Phone sign-in OTP verified for $phone');
      }
      return res;
    } catch (e) {
      if (kDebugMode) print('❌ [PhoneOTP] verifyPhoneSignInOtp error: $e');
      rethrow;
    }
  }

  // Sign up
  static Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? fullName,
    String? username,
    String? phone,
  }) async {
    try {
      final displayName = fullName ?? username ?? email.split('@').first;
      final emailRedirectTo = kIsWeb
          ? 'https://sipelor.app/verify'
          : BuildConfig.emailRedirectUrl;

      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {
          'username': username ?? displayName,
          'full_name': displayName,
          'phone': ?phone,
        },
        emailRedirectTo: emailRedirectTo,
      );

      final user = response.user;
      if (user != null) {
        try {
          await _client.from('profiles').upsert({
            'id': user.id,
            'username': username ?? displayName,
            'full_name': displayName,
            'email': email,
            'phone': phone,
            'role': 'user',
            'created_at': DateTime.now().toIso8601String(),
            'updated_at': DateTime.now().toIso8601String(),
          });
        } catch (profileError) {
          if (kDebugMode) print('⚠️  [SignUp] Profile creation note: $profileError');
        }
      }

      return response;
    } catch (e) {
      SecureLogger.error('[SignUp] Error: $e');
      throw Exception('Failed to sign up: $e');
    }
  }

  // Sign in
  static Future<AuthResponse> signIn({
    String? email,
    String? identifier,
    required String password,
  }) async {
    try {
      String loginEmail = (identifier ?? email ?? '').trim();

      // If login with username, resolve email via RPC
      if (!loginEmail.contains('@')) {
        try {
          final emailResult = await _client.rpc(
            'get_email_by_username',
            params: {'input_username': loginEmail},
          );
          if (emailResult != null && emailResult.toString().isNotEmpty) {
            loginEmail = emailResult.toString();
          }
        } catch (_) {}
      }

      final response = await _client.auth.signInWithPassword(
        email: loginEmail,
        password: password,
      );

      return response;
    } catch (e) {
      SecureLogger.error('[SignIn] Error: $e');
      throw Exception('Failed to sign in: $e');
    }
  }

  // Sign out
  static Future<void> signOut() async {
    try {
      clearProfileCache();
      await _client.auth.signOut();
    } catch (e) {
      SecureLogger.error('[SignOut] Error: $e');
      throw Exception('Failed to sign out: $e');
    }
  }

  // Get user profile
  static Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    try {
      if (_profileCache.containsKey(userId)) {
        final cachedTime = _cacheTimestamps[userId];
        if (cachedTime != null &&
            DateTime.now().difference(cachedTime) < _cacheDuration) {
          return _profileCache[userId];
        }
      }

      final response = await _client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();

      if (response != null) {
        _profileCache[userId] = response;
        _cacheTimestamps[userId] = DateTime.now();
      }

      return response;
    } catch (e) {
      if (kDebugMode) print('❌ [GetUserProfile] Error: $e');
      return null;
    }
  }

  // Update user profile
  static Future<void> updateUserProfile({
    required String userId,
    String? fullName,
    String? username,
    String? phone,
    String? avatarUrl,
  }) async {
    try {
      final updates = <String, dynamic>{
        'updated_at': DateTime.now().toIso8601String(),
      };
      if (fullName != null) updates['full_name'] = fullName;
      if (username != null) updates['username'] = username;
      if (phone != null) updates['phone'] = phone;
      if (avatarUrl != null) updates['avatar_url'] = avatarUrl;

      await _client.from('profiles').update(updates).eq('id', userId);
      clearProfileCache(userId);
    } catch (e) {
      SecureLogger.error('[UpdateUserProfile] Error: $e');
      throw Exception('Failed to update profile: $e');
    }
  }

  // Upload profile image
  static Future<String> uploadProfileImage({
    required String userId,
    required dynamic imageFile,
    required String fileExtension,
  }) async {
    try {
      final fileName = '$userId/avatar.$fileExtension';
      Uint8List bytes;
      if (imageFile is Uint8List) {
        bytes = imageFile;
      } else {
        bytes = await (imageFile as dynamic).readAsBytes();
      }

      await _client.storage.from('avatars').uploadBinary(
            fileName,
            bytes,
            fileOptions: const FileOptions(upsert: true),
          );

      final imageUrl = _client.storage.from('avatars').getPublicUrl(fileName);
      await updateUserProfile(userId: userId, avatarUrl: imageUrl);
      return imageUrl;
    } catch (e) {
      SecureLogger.error('[UploadProfileImage] Error: $e');
      throw Exception('Failed to upload profile image: $e');
    }
  }

  // Delete profile image
  static Future<void> deleteProfileImage(String imageUrl) async {
    try {
      final uri = Uri.parse(imageUrl);
      final pathSegments = uri.pathSegments;
      final bucketIndex = pathSegments.indexOf('avatars');
      if (bucketIndex != -1 && bucketIndex < pathSegments.length - 1) {
        final path = pathSegments.sublist(bucketIndex + 1).join('/');
        await _client.storage.from('avatars').remove([path]);
      }
    } catch (e) {
      SecureLogger.error('[DeleteProfileImage] Error: $e');
    }
  }

  // Get total users count
  static Future<int> getTotalUsersCount() async {
    try {
      final response = await _client
          .from('profiles')
          .select('id')
          .count(CountOption.exact);
      return response.count;
    } catch (e) {
      if (kDebugMode) print('❌ [GetTotalUsersCount] Error: $e');
      return 0;
    }
  }

  // Get all usernames
  static Future<List<String>> getAllUsernames() async {
    try {
      final response = await _client.from('profiles').select('username');
      return (response as List)
          .map((item) => item['username'] as String? ?? '')
          .where((u) => u.isNotEmpty)
          .toList();
    } catch (e) {
      if (kDebugMode) print('❌ [GetAllUsernames] Error: $e');
      return [];
    }
  }

  // Get OPD Info
  static Future<Map<String, dynamic>?> getOpdInfo() async {
    try {
      final user = currentUser;
      if (user == null) return null;

      final profile = await getUserProfile(user.id);
      if (profile == null) return null;

      final orgId = profile['organization_id'] as String?;
      if (orgId == null) return null;

      final response = await _client
          .from('opd_organizations')
          .select()
          .eq('id', orgId)
          .maybeSingle();

      return response;
    } catch (e) {
      if (kDebugMode) print('❌ [GetOpdInfo] Error: $e');
      return null;
    }
  }

  // Password & Verification Email
  static Future<void> resetPassword(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email);
    } catch (e) {
      SecureLogger.error('[ResetPassword] Error: $e');
      throw Exception('Failed to send reset password email: $e');
    }
  }

  static Future<void> resendVerificationEmail(String email) async {
    try {
      await _client.auth.resend(
        type: OtpType.signup,
        email: email,
      );
    } catch (e) {
      SecureLogger.error('[ResendVerificationEmail] Error: $e');
      throw Exception('Failed to resend verification email: $e');
    }
  }

  // Listen to auth state changes
  static Stream<AuthState> authStateChanges() {
    return _client.auth.onAuthStateChange;
  }
}
