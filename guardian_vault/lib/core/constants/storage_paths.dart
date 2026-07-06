/// Supabase Storage path templates.
///
/// Every bucket enforces `users/{uid}/...` scoping via RLS policies
/// (see supabase/policies/0001_rls_auth.sql and per-phase policy files).
class StoragePaths {
  StoragePaths._();

  /// Bucket names.
  static const String bucketProfile = 'profile';
  static const String bucketPhotos = 'photos';
  static const String bucketVideos = 'videos';
  static const String bucketExports = 'exports';
  static const String bucketTemp = 'temp';

  /// Build a user-scoped path inside a bucket.
  ///
  /// Example:
  ///   StoragePaths.forUser('abc-123', 'photos', 'IMG_001.jpg')
  ///   -> 'users/abc-123/photos/IMG_001.jpg'
  static String forUser(String userId, String resource, String fileName) {
    return 'users/$userId/$resource/$fileName';
  }

  /// Profile avatar path.
  static String avatar(String userId, String fileName) {
    return 'users/$userId/profile/$fileName';
  }

  /// Temp scratch path (auto-cleaned by Supabase lifecycle hook).
  static String temp(String userId, String fileName) {
    return 'users/$userId/temp/$fileName';
  }
}
