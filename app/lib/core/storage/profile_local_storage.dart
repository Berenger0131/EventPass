import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/models/user_model.dart';
import '../../features/auth/domain/entities/user_entity.dart';

/// Reliable local persistence service for user profiles and avatar image files.
///
/// Features:
/// - Persists profile data in local key-value database storage.
/// - Persists image files in the application's persistent documents directory
///   (NOT in temporary cache, so they are never purged automatically by the OS).
/// - Resilient reference management: relative path + base64 fallback so that
///   container UUID migration (iOS / Android) never invalidates the image.
/// - Replaces previous image cleanly when the user selects a new photo.
class ProfileLocalStorage {
  ProfileLocalStorage();

  static const String _keyLastUserId = 'ep_profile_last_user_id';
  static const String _prefixUserProfile = 'ep_profile_user_';
  static const String _prefixAvatarRelPath = 'ep_avatar_rel_path_';
  static const String _prefixAvatarBase64 = 'ep_avatar_base64_';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  /// Returns the persistent directory where avatars are stored.
  Future<Directory?> _getAvatarDirectory() async {
    if (kIsWeb) return null;
    try {
      final docDir = await getApplicationDocumentsDirectory();
      final avatarDir = Directory('${docDir.path}/eventpass_profile_data/avatars');
      if (!await avatarDir.exists()) {
        await avatarDir.create(recursive: true);
      }
      return avatarDir;
    } catch (_) {
      return null;
    }
  }

  /// Saves an avatar file durably to the application documents directory.
  ///
  /// Returns the persistent local absolute file path, or data URI on web.
  Future<String?> saveAvatarImage({
    required String userId,
    required Uint8List bytes,
    required String filename,
  }) async {
    final prefs = await _prefs;

    // 1. Store base64 backup in persistent database
    final base64String = base64Encode(bytes);
    await prefs.setString('$_prefixAvatarBase64$userId', base64String);

    if (kIsWeb) {
      final ext = filename.split('.').last.toLowerCase();
      final mime = (ext == 'png') ? 'image/png' : 'image/jpeg';
      final dataUri = 'data:$mime;base64,$base64String';
      await prefs.setString('$_prefixAvatarRelPath$userId', dataUri);
      return dataUri;
    }

    try {
      final dir = await _getAvatarDirectory();
      if (dir == null) return null;

      final originalExt = filename.contains('.')
          ? filename.split('.').last.toLowerCase()
          : 'jpg';
      final ext = (originalExt == 'png' || originalExt == 'webp')
          ? originalExt
          : 'jpg';

      final file = File('${dir.path}/avatar_$userId.$ext');

      // Overwrite any existing file with new avatar bytes
      await file.writeAsBytes(bytes, flush: true);

      final relPath = 'avatars/avatar_$userId.$ext';
      await prefs.setString('$_prefixAvatarRelPath$userId', relPath);

      return file.path;
    } catch (_) {
      return null;
    }
  }

  /// Resolves the persistent avatar File on disk for a given [userId].
  ///
  /// If the physical file was deleted or container changed, automatically
  /// restores it from the durable base64 database backup.
  Future<File?> getAvatarFile(String userId) async {
    if (kIsWeb) return null;
    try {
      final dir = await _getAvatarDirectory();
      if (dir == null) return null;

      // Check standard extensions
      for (final ext in ['jpg', 'png', 'webp', 'jpeg']) {
        final candidate = File('${dir.path}/avatar_$userId.$ext');
        if (await candidate.exists()) {
          final length = await candidate.length();
          if (length > 0) return candidate;
        }
      }

      // If file does not exist on disk, check if we have durable base64 in db
      final prefs = await _prefs;
      final base64String = prefs.getString('$_prefixAvatarBase64$userId');
      if (base64String != null && base64String.isNotEmpty) {
        final file = File('${dir.path}/avatar_$userId.jpg');
        final bytes = base64Decode(base64String);
        await file.writeAsBytes(bytes, flush: true);
        return file;
      }
    } catch (_) {}

    return null;
  }

  /// Retrieves base64 representation of stored avatar, useful for web or fallback.
  Future<String?> getAvatarBase64(String userId) async {
    final prefs = await _prefs;
    return prefs.getString('$_prefixAvatarBase64$userId');
  }

  /// Deletes the local avatar file and database reference for [userId].
  Future<void> deleteAvatarImage(String userId) async {
    final prefs = await _prefs;
    await prefs.remove('$_prefixAvatarRelPath$userId');
    await prefs.remove('$_prefixAvatarBase64$userId');

    if (!kIsWeb) {
      try {
        final dir = await _getAvatarDirectory();
        if (dir != null) {
          for (final ext in ['jpg', 'png', 'webp', 'jpeg']) {
            final f = File('${dir.path}/avatar_$userId.$ext');
            if (await f.exists()) {
              await f.delete();
            }
          }
        }
      } catch (_) {}
    }
  }

  /// Persists a user profile entity durably into the local database.
  Future<void> saveUserProfile(
    UserEntity user, {
    String? localAvatarPath,
    Uint8List? avatarBytes,
  }) async {
    final prefs = await _prefs;

    String? resolvedLocalPath = localAvatarPath ?? user.avatarLocalPath;

    // If avatar bytes are provided directly, save them permanently to disk
    if (avatarBytes != null && avatarBytes.isNotEmpty) {
      resolvedLocalPath = await saveAvatarImage(
        userId: user.id,
        bytes: avatarBytes,
        filename: 'avatar_${user.id}.jpg',
      );
    } else if (resolvedLocalPath == null) {
      // Check if an existing durable avatar exists
      final existingFile = await getAvatarFile(user.id);
      if (existingFile != null) {
        resolvedLocalPath = existingFile.path;
      }
    }

    final entityToSave = user.copyWith(
      avatarLocalPath: resolvedLocalPath,
    );

    final model = UserModel.fromEntity(entityToSave);
    final jsonStr = jsonEncode(model.toJson());

    await prefs.setString(_keyLastUserId, user.id);
    await prefs.setString('$_prefixUserProfile${user.id}', jsonStr);
  }

  /// Reads a persisted user profile by [userId] from the local database.
  Future<UserEntity?> getUserProfile(String userId) async {
    final prefs = await _prefs;
    final raw = prefs.getString('$_prefixUserProfile$userId');
    if (raw == null) return null;

    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final model = UserModel.fromJson(json);

      // Verify and resolve local avatar file if available
      final avatarFile = await getAvatarFile(model.id);
      final localPath = avatarFile?.path ?? model.avatarLocalPath;

      return model.copyWith(avatarLocalPath: localPath);
    } catch (_) {
      return null;
    }
  }

  /// Reads the last active user profile from persistent storage.
  Future<UserEntity?> getLastUserProfile() async {
    final prefs = await _prefs;
    final lastId = prefs.getString(_keyLastUserId);
    if (lastId == null || lastId.isEmpty) return null;
    return getUserProfile(lastId);
  }

  /// Clears stored profile for [userId].
  Future<void> clearUserProfile(String userId) async {
    final prefs = await _prefs;
    await prefs.remove('$_prefixUserProfile$userId');
    final lastId = prefs.getString(_keyLastUserId);
    if (lastId == userId) {
      await prefs.remove(_keyLastUserId);
    }
    await deleteAvatarImage(userId);
  }
}
