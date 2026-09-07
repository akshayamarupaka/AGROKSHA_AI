import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/community_models.dart';
import 'storage_service.dart';

class CommunityCacheService {
  static const _keyPendingActions = 'community_pending_actions';

  static Future<void> cachePosts(List<CommunityPost> posts) async {
    try {
      final storage = await StorageService.init();
      final jsonList = posts.map((p) => p.toJson()).toList();
      await storage.setCachedGeneric('community_feed_v3', jsonEncode(jsonList));
    } catch (e) {
      // Ignore cache errors silently
    }
  }

  static Future<List<CommunityPost>> getCachedPosts() async {
    try {
      final storage = await StorageService.init();
      final str = storage.getCachedGeneric('community_feed_v3');
      if (str != null && str.isNotEmpty) {
        final List<dynamic> list = jsonDecode(str);
        return list.map((item) => CommunityPost.fromJson(item)).toList();
      }
    } catch (e) {
      // Ignore
    }
    return [];
  }

  // ── Offline Action Queueing ──
  static Future<void> queueAction(String type, Map<String, dynamic> data) async {
    try {
      final storage = await StorageService.init();
      final currentStr = storage.getCachedGeneric(_keyPendingActions) ?? '[]';
      final List<dynamic> list = jsonDecode(currentStr);
      list.add({
        'type': type,
        'data': data,
        'timestamp': DateTime.now().toIso8601String(),
      });
      await storage.setCachedGeneric(_keyPendingActions, jsonEncode(list));
      debugPrint('Queued offline action: $type');
    } catch (e) {
      debugPrint('Error queueing offline action: $e');
    }
  }

  static Future<List<Map<String, dynamic>>> getPendingActions() async {
    try {
      final storage = await StorageService.init();
      final str = storage.getCachedGeneric(_keyPendingActions);
      if (str != null && str.isNotEmpty) {
        final List<dynamic> list = jsonDecode(str);
        return list.cast<Map<String, dynamic>>();
      }
    } catch (e) {
      // Ignore
    }
    return [];
  }

  static Future<void> clearPendingActions() async {
    try {
      final storage = await StorageService.init();
      await storage.setCachedGeneric(_keyPendingActions, '[]');
    } catch (e) {
      // Ignore
    }
  }

  // ── Sync Actions ──
  static Future<void> syncPendingActions(dynamic communityService) async {
    try {
      final connectivityResult = await Connectivity().checkConnectivity();
      if (connectivityResult.contains(ConnectivityResult.none)) {
        return; // Still offline
      }

      final actions = await getPendingActions();
      if (actions.isEmpty) return;

      debugPrint('Syncing ${actions.length} pending community actions...');
      await clearPendingActions(); // Clear early to prevent infinite loops on error

      for (final action in actions) {
        final type = action['type'];
        final data = action['data'];
        try {
          switch (type) {
            case 'create_post':
              await communityService.createPostRaw(data);
              break;
            case 'delete_post':
              await communityService.deletePostRaw(data['post_id']);
              break;
            case 'like_post':
              await communityService.likePostRaw(data['post_id'], data['user_id']);
              break;
            case 'unlike_post':
              await communityService.unlikePostRaw(data['post_id'], data['user_id']);
              break;
            case 'create_comment':
              await communityService.addCommentRaw(data);
              break;
            case 'delete_comment':
              await communityService.deleteCommentRaw(data['comment_id']);
              break;
            default:
              break;
          }
        } catch (e) {
          debugPrint('Error executing offline action $type: $e');
          // Re-queue failed actions
          await queueAction(type, data);
        }
      }
    } catch (e) {
      debugPrint('Error in syncPendingActions: $e');
    }
  }
}
