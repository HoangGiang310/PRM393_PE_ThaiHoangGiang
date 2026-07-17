import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/constants.dart';
import '../core/supabase_client.dart';

/// Handles uploading receipt images to the `receipts` Supabase Storage
/// bucket and returning a public URL to store alongside the expense row.
class StorageService {
  final SupabaseClient _client = SupabaseService.client;

  /// Uploads [file] under `<userId>/<fileName>` and returns the public URL.
  Future<String> uploadReceipt({
    required String userId,
    required File file,
  }) async {
    final fileExt = file.path.split('.').last;
    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}.$fileExt';
    final storagePath = '$userId/$fileName';

    await _client.storage.from(AppConstants.receiptsBucket).upload(
          storagePath,
          file,
          fileOptions: const FileOptions(
            cacheControl: '3600',
            upsert: false,
          ),
        );

    return _client.storage
        .from(AppConstants.receiptsBucket)
        .getPublicUrl(storagePath);
  }

  /// Deletes a receipt image given its storage path (userId/fileName).
  Future<void> deleteReceipt(String storagePath) async {
    await _client.storage.from(AppConstants.receiptsBucket).remove(
      [storagePath],
    );
  }

  /// Extracts the `userId/fileName` storage path from a public URL so it
  /// can be passed to [deleteReceipt].
  String? extractStoragePath(String publicUrl) {
    final marker = '${AppConstants.receiptsBucket}/';
    final idx = publicUrl.indexOf(marker);
    if (idx == -1) return null;
    return publicUrl.substring(idx + marker.length);
  }
}
