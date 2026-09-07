import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image/image.dart' as img;
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/community_models.dart';
import '../models/models.dart';
import '../services/supabase_service.dart';
import '../services/community_cache_service.dart';
import 'translation_service.dart';

class CommunityService {
  static final CommunityService _instance = CommunityService._internal();
  factory CommunityService() => _instance;
  CommunityService._internal();

  // ── Fetch Feed Posts with Joins, Pagination & Offline Fallback ──
  Future<List<CommunityPost>> fetchPosts({
    required String tabType, // 'village', 'crop', 'district', 'india', 'experts', 'help', 'weather', 'market', 'government', 'tips', 'success'
    UserModel? user,
    String? searchQuery,
    int limit = 15,
    int offset = 0,
  }) async {
    try {
      final currentUserId = SupabaseService.client.auth.currentUser?.id;
      
      // Build base query joining farmer details to retrieve roles/badges
      var query = SupabaseService.client
          .from('community_posts')
          .select('*, farmers:user_id(role, name, state, district, village, experienceYears, farmerId)');

      // Category filters
      if (tabType == 'help') {
        query = query.eq('is_solved', false);
      } else if (tabType == 'experts') {
        query = query.eq('is_solved', true);
      } else if (tabType == 'weather') {
        query = query.ilike('title', '%weather%');
      } else if (tabType == 'market') {
        query = query.ilike('crop', '%price%').or('title.ilike.%price%,question_text.ilike.%price%');
      } else if (tabType == 'government') {
        query = query.ilike('title', '%scheme%').or('title.ilike.%yojana%,question_text.ilike.%scheme%');
      } else if (tabType == 'tips') {
        query = query.ilike('title', '%tip%').or('question_text.ilike.%tip%');
      } else if (tabType == 'success') {
        query = query.ilike('title', '%success%').or('question_text.ilike.%success%');
      } else if (tabType == 'remedies') {
        query = query.or('question_text.ilike.%disease%,question_text.ilike.%pest%,question_text.ilike.%remedy%,question_text.ilike.%fungus%,question_text.ilike.%rot%,question_text.ilike.%spot%,question_text.ilike.%spray%,question_text.ilike.%insect%,question_text.ilike.%cure%,question_text.ilike.%pesticide%,question_text.ilike.%virus%,title.ilike.%disease%,title.ilike.%pest%,title.ilike.%remedy%,title.ilike.%fungus%,title.ilike.%rot%,title.ilike.%spot%,title.ilike.%spray%,title.ilike.%insect%,title.ilike.%cure%,title.ilike.%pesticide%,title.ilike.%virus%');
      }

      // Location filters
      if (tabType == 'village' && user?.village != null && user!.village!.isNotEmpty) {
        query = query.ilike('village', '%${user.village}%');
      } else if (tabType == 'mandal' && user?.mandal != null && user!.mandal!.isNotEmpty) {
        query = query.ilike('mandal', '%${user.mandal}%');
      } else if (tabType == 'district' && user?.district != null && user!.district!.isNotEmpty) {
        query = query.ilike('district', '%${user.district}%');
      } else if (tabType == 'crop' && user?.primaryCrop != null && user!.primaryCrop!.isNotEmpty) {
        query = query.ilike('crop', '%${user.primaryCrop}%');
      } else if (tabType.startsWith('crop_')) {
        final cropName = tabType.replaceFirst('crop_', '');
        query = query.ilike('crop', '%$cropName%');
      }

      // Search filters
      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        final q = searchQuery.trim();
        query = query.or('question_text.ilike.%$q%,title.ilike.%$q%,crop.ilike.%$q%,district.ilike.%$q%,farmer_name.ilike.%$q%,state.ilike.%$q%');
      }

      final res = await query
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      // Fetch user's reactions and bookmarks to map states
      Set<String> likedPostIds = {};
      Set<String> bookmarkedPostIds = {};
      if (currentUserId != null) {
        final reactionsRes = await SupabaseService.client
            .from('community_reactions')
            .select('post_id')
            .eq('user_id', currentUserId);
        likedPostIds = (reactionsRes as List).map((r) => r['post_id']?.toString() ?? '').toSet();

        final bookmarksRes = await SupabaseService.client
            .from('community_saved_posts')
            .select('post_id')
            .eq('user_id', currentUserId);
        bookmarkedPostIds = (bookmarksRes as List).map((b) => b['post_id']?.toString() ?? '').toSet();
      }

      List<CommunityPost> posts = (res as List<dynamic>)
          .map((json) => CommunityPost.fromJson(
                json as Map<String, dynamic>,
                currentUserId: currentUserId,
                likedPostIds: likedPostIds,
                bookmarkedPostIds: bookmarkedPostIds,
              ))
          .toList();

      // Geolocation proximity sorting for nearby feed
      if (tabType == 'nearby' && user != null) {
        posts.sort((a, b) {
          if (a.village == user.village && b.village != user.village) return -1;
          if (b.village == user.village && a.village != user.village) return 1;
          if (a.mandal == user.mandal && b.mandal != user.mandal) return -1;
          if (b.mandal == user.mandal && a.mandal != user.mandal) return 1;
          if (a.district == user.district && b.district != user.district) return -1;
          if (b.district == user.district && a.district != user.district) return 1;
          if (a.state == user.state && b.state != user.state) return -1;
          if (b.state == user.state && a.state != user.state) return 1;
          return b.createdAt.compareTo(a.createdAt);
        });
      }

      if (offset == 0) {
        CommunityCacheService.cachePosts(posts);
      }

      return posts;
    } catch (e) {
      debugPrint('CommunityService fetchPosts error: $e');
      return await CommunityCacheService.getCachedPosts();
    }
  }

  // ── Upload Media to Dedicated Bucket with Quality Compression ──
  Future<String?> uploadCommunityMedia(Uint8List imageBytes, String filename) async {
    try {
      final currentUserId = SupabaseService.client.auth.currentUser?.id;
      if (currentUserId == null) return null;

      // 1. Decode & Compress image
      final decoded = img.decodeImage(imageBytes);
      Uint8List uploadBytes = imageBytes;
      if (decoded != null) {
        final compressed = img.encodeJpg(decoded, quality: 70);
        uploadBytes = Uint8List.fromList(compressed);
      }

      // 2. Upload to community-media bucket
      final storagePath = '$currentUserId/$filename';
      final storage = SupabaseService.client.storage.from('community-media');
      await storage.uploadBinary(storagePath, uploadBytes).timeout(const Duration(seconds: 15));
      
      return storage.getPublicUrl(storagePath);
    } catch (e) {
      debugPrint('Error uploading community media: $e');
      return null;
    }
  }

  // ── Create Post Discussion ──
  Future<CommunityPost?> createPost({
    required UserModel user,
    required String questionText,
    String? title,
    String? crop,
    List<String> photoUrls = const [],
    String? voiceUrl,
    int voiceDuration = 0,
    String? voiceTranscript,
  }) async {
    final payload = {
      'user_id': user.id,
      'farmer_name': user.name.isNotEmpty ? user.name : 'Agroksha Farmer',
      'farmer_avatar': user.profileImagePath ?? '👨‍🌾',
      'village': user.village ?? 'India',
      'mandal': user.mandal,
      'district': user.district ?? 'Local',
      'state': user.state ?? 'Telangana',
      'crop': crop ?? user.primaryCrop ?? 'Paddy',
      'title': title ?? (questionText.length > 30 ? '${questionText.substring(0, 30)}...' : questionText),
      'question_text': questionText,
      'photo_urls': photoUrls,
      'voice_url': voiceUrl,
      'voice_duration': voiceDuration,
      'voice_transcript': voiceTranscript,
      'is_solved': false,
      'helpful_count': 0,
      'replies_count': 0,
    };

    try {
      // Optimistic upload check (connectivity_plus check)
      final connectivityResult = await Connectivity().checkConnectivity();
      if (connectivityResult.contains(ConnectivityResult.none)) {
        await CommunityCacheService.queueAction('create_post', payload);
        return null; // Will sync later
      }

      final res = await SupabaseService.client.from('community_posts').insert(payload).select().single();
      return CommunityPost.fromJson(res);
    } catch (e) {
      debugPrint('Error creating post: $e');
      await CommunityCacheService.queueAction('create_post', payload);
      return null;
    }
  }

  // ── Edit Discussion Post ──
  Future<bool> editPost({
    required String postId,
    required String title,
    required String text,
    required String crop,
    required List<String> photoUrls,
  }) async {
    try {
      await SupabaseService.client.from('community_posts').update({
        'title': title,
        'question_text': text,
        'crop': crop,
        'photo_urls': photoUrls,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', postId);
      return true;
    } catch (e) {
      debugPrint('Error editing post: $e');
      return false;
    }
  }

  // ── Delete Post and Media ──
  Future<bool> deletePost(String postId, List<String> photoUrls) async {
    try {
      // 1. Delete associated images from storage if they belong to community-media
      final storage = SupabaseService.client.storage.from('community-media');
      for (final url in photoUrls) {
        if (url.contains('community-media')) {
          try {
            final uri = Uri.parse(url);
            final segments = uri.pathSegments;
            final fileIndex = segments.indexOf('community-media') + 1;
            if (fileIndex < segments.length) {
              final path = segments.sublist(fileIndex).join('/');
              await storage.remove([path]);
            }
          } catch (_) {}
        }
      }

      // 2. Delete database entry
      await SupabaseService.client.from('community_posts').delete().eq('id', postId);
      return true;
    } catch (e) {
      debugPrint('Error deleting post: $e');
      return false;
    }
  }

  // ── Fetch Thread Comments with Experts Pinned to Top ──
  Future<List<CommunityComment>> fetchComments(String postId) async {
    try {
      final res = await SupabaseService.client
          .from('community_comments')
          .select('*, farmers:user_id(role, name, state, district, village)')
          .eq('post_id', postId);

      final list = (res as List<dynamic>).map((json) => CommunityComment.fromJson(json)).toList();

      // Pin experts to the top, then sort by solution state, then created_at
      list.sort((a, b) {
        final aIsExpert = a.role == 'expert' || a.role == 'admin';
        final bIsExpert = b.role == 'expert' || b.role == 'admin';

        if (aIsExpert && !bIsExpert) return -1;
        if (!aIsExpert && bIsExpert) return 1;

        if (a.isSolution && !b.isSolution) return -1;
        if (!a.isSolution && b.isSolution) return 1;

        return a.createdAt.compareTo(b.createdAt);
      });

      return list;
    } catch (e) {
      debugPrint('Error fetching comments: $e');
      return [];
    }
  }

  // ── Add Comment / Reply ──
  Future<CommunityComment?> addComment({
    required String postId,
    required UserModel user,
    String? text,
    String? parentCommentId,
    String? voiceUrl,
    int voiceDuration = 0,
    String? voiceTranscript,
    List<String> mediaUrls = const [],
  }) async {
    final payload = {
      'post_id': postId,
      'parent_comment_id': parentCommentId,
      'user_id': user.id,
      'farmer_name': user.name.isNotEmpty ? user.name : 'Agroksha Farmer',
      'farmer_avatar': user.profileImagePath ?? '👨‍🌾',
      'village': user.village ?? 'India',
      'role': user.role,
      'text': text,
      'voice_url': voiceUrl,
      'voice_duration': voiceDuration,
      'voice_transcript': voiceTranscript,
      'media_urls': mediaUrls,
      'is_solution': false,
      'helpful_count': 0,
    };

    try {
      final res = await SupabaseService.client.from('community_comments').insert(payload).select().single();
      
      // Update replies count in background
      final postRes = await SupabaseService.client.from('community_posts').select('replies_count').eq('id', postId).single();
      final currentCount = (postRes['replies_count'] as num?)?.toInt() ?? 0;
      await SupabaseService.client.from('community_posts').update({'replies_count': currentCount + 1}).eq('id', postId);

      return CommunityComment.fromJson(res);
    } catch (e) {
      debugPrint('Error adding comment: $e');
      return null;
    }
  }

  // ── Delete Comment ──
  Future<bool> deleteComment(String commentId, String postId) async {
    try {
      await SupabaseService.client.from('community_comments').delete().eq('id', commentId);
      
      // Decrease replies count
      final postRes = await SupabaseService.client.from('community_posts').select('replies_count').eq('id', postId).single();
      final currentCount = (postRes['replies_count'] as num?)?.toInt() ?? 0;
      await SupabaseService.client.from('community_posts').update({'replies_count': currentCount > 0 ? currentCount - 1 : 0}).eq('id', postId);

      return true;
    } catch (e) {
      debugPrint('Error deleting comment: $e');
      return false;
    }
  }

  // ── Bookmarks Management ──
  Future<bool> toggleBookmark(String postId, String userId) async {
    try {
      final existing = await SupabaseService.client
          .from('community_saved_posts')
          .select()
          .eq('post_id', postId)
          .eq('user_id', userId)
          .maybeSingle();

      if (existing != null) {
        await SupabaseService.client.from('community_saved_posts').delete().eq('post_id', postId).eq('user_id', userId);
        return false; // Removed
      } else {
        await SupabaseService.client.from('community_saved_posts').insert({
          'post_id': postId,
          'user_id': userId,
        });
        return true; // Added
      }
    } catch (e) {
      debugPrint('Error toggling bookmark: $e');
      return false;
    }
  }

  Future<List<CommunityPost>> fetchBookmarks(String userId) async {
    try {
      final res = await SupabaseService.client
          .from('community_saved_posts')
          .select('post_id, community_posts(*, farmers:user_id(role, name, state, district, village))')
          .eq('user_id', userId);

      final List<dynamic> list = res as List<dynamic>;
      final posts = list
          .map((item) {
            final postData = item['community_posts'];
            if (postData == null) return null;
            return CommunityPost.fromJson(postData as Map<String, dynamic>, currentUserId: userId, bookmarkedPostIds: {postData['id'].toString()});
          })
          .whereType<CommunityPost>()
          .toList();

      return posts;
    } catch (e) {
      debugPrint('Error fetching bookmarks: $e');
      return [];
    }
  }

  // ── Pinned Government Updates ──
  Future<List<GovernmentAnnouncement>> fetchGovernmentAnnouncements() async {
    try {
      final res = await SupabaseService.client
          .from('community_government_updates')
          .select()
          .order('created_at', ascending: false)
          .limit(5);
      return (res as List<dynamic>).map((json) => GovernmentAnnouncement.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error fetching announcements: $e');
      return [];
    }
  }

  // ── Database Cached AI Highlights ──
  Future<CommunityAiSummary?> fetchCommunitySummary() async {
    try {
      final res = await SupabaseService.client
          .from('community_ai_summaries')
          .select()
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();

      if (res != null) {
        return CommunityAiSummary.fromJson(res);
      }
    } catch (e) {
      debugPrint('Error fetching AI highlights: $e');
    }
    return null;
  }

  // ── Trending Chips Extraction ──
  Future<List<String>> fetchTrendingChips() async {
    try {
      final res = await SupabaseService.client
          .from('community_posts')
          .select('crop, title')
          .order('created_at', ascending: false)
          .limit(50);

      final Map<String, int> frequencies = {};
      for (final post in res as List<dynamic>) {
        final crop = post['crop']?.toString().trim();
        if (crop != null && crop.isNotEmpty && crop != 'General') {
          frequencies[crop] = (frequencies[crop] ?? 0) + 2; // Weight crop heavier
        }
        final title = post['title']?.toString() ?? '';
        final words = title.toLowerCase().split(RegExp(r'\s+'));
        for (final word in words) {
          if (word.length > 4 && !['about', 'there', 'their', 'farmers', 'please', 'help'].contains(word)) {
            frequencies[word] = (frequencies[word] ?? 0) + 1;
          }
        }
      }

      final sortedKeys = frequencies.keys.toList()
        ..sort((a, b) => frequencies[b]!.compareTo(frequencies[a]!));

      return sortedKeys.take(8).toList();
    } catch (_) {
      return ['Paddy', 'Cotton', 'Fertilizer', 'Rainfall', 'Market Prices', 'Early Blight'];
    }
  }

  // ── Auto-Detect District Disease Alerts ──
  Future<Map<String, dynamic>?> fetchDiseaseAlert(String? district) async {
    try {
      if (district == null || district.isEmpty) return null;

      // Group recent diagnosis records or posts by disease
      final res = await SupabaseService.client
          .from('diagnosis_history')
          .select('disease_name')
          .ilike('district', '%$district%')
          .order('created_at', ascending: false)
          .limit(30);

      final Map<String, int> counts = {};
      for (final item in res as List<dynamic>) {
        final name = item['disease_name']?.toString() ?? '';
        if (name.isNotEmpty && name != 'Healthy') {
          counts[name] = (counts[name] ?? 0) + 1;
        }
      }

      if (counts.isNotEmpty) {
        final highest = counts.entries.reduce((a, b) => a.value > b.value ? a : b);
        if (highest.value >= 3) {
          return {
            'disease': highest.key,
            'count': highest.value,
            'district': district,
          };
        }
      }
    } catch (_) {}
    return null;
  }

  // ── Raw Methods for Offline Queue Sync ──
  Future<void> createPostRaw(Map<String, dynamic> data) async {
    await SupabaseService.client.from('community_posts').insert(data);
  }

  Future<void> deletePostRaw(String postId) async {
    await SupabaseService.client.from('community_posts').delete().eq('id', postId);
  }

  Future<void> likePostRaw(String postId, String userId) async {
    await SupabaseService.client.from('community_reactions').insert({
      'post_id': postId,
      'user_id': userId,
      'reaction_type': 'helpful',
    });
  }

  Future<void> unlikePostRaw(String postId, String userId) async {
    await SupabaseService.client.from('community_reactions').delete().eq('post_id', postId).eq('user_id', userId);
  }

  Future<void> addCommentRaw(Map<String, dynamic> data) async {
    await SupabaseService.client.from('community_comments').insert(data);
  }

  Future<void> deleteCommentRaw(String commentId) async {
    await SupabaseService.client.from('community_comments').delete().eq('id', commentId);
  }

  // ── Realtime subscriptions ──
  RealtimeChannel subscribeToFeed({
    required Function(CommunityPost post) onPostInsert,
    required Function(CommunityPost post) onPostUpdate,
    required Function(String id) onPostDelete,
  }) {
    final channel = SupabaseService.client.channel('public:community_posts');
    channel.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'community_posts',
      callback: (payload) {
        if (payload.eventType == PostgresChangeEvent.insert) {
          final post = CommunityPost.fromJson(payload.newRecord);
          onPostInsert(post);
        } else if (payload.eventType == PostgresChangeEvent.update) {
          final post = CommunityPost.fromJson(payload.newRecord);
          onPostUpdate(post);
        } else if (payload.eventType == PostgresChangeEvent.delete) {
          final id = payload.oldRecord['id']?.toString() ?? '';
          onPostDelete(id);
        }
      },
    ).subscribe();
    return channel;
  }

  RealtimeChannel subscribeToComments({
    required String postId,
    required Function(CommunityComment comment) onCommentInsert,
    required Function(String id) onCommentDelete,
  }) {
    final channel = SupabaseService.client.channel('comments:$postId');
    channel.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'community_comments',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'post_id',
        value: postId,
      ),
      callback: (payload) {
        if (payload.eventType == PostgresChangeEvent.insert) {
          final comment = CommunityComment.fromJson(payload.newRecord);
          onCommentInsert(comment);
        } else if (payload.eventType == PostgresChangeEvent.delete) {
          final id = payload.oldRecord['id']?.toString() ?? '';
          onCommentDelete(id);
        }
      },
    ).subscribe();
    return channel;
  }

  // ── Toggle Helpful Reaction ──
  Future<bool> toggleHelpfulPost(String postId, String userId) async {
    try {
      final existing = await SupabaseService.client
          .from('community_reactions')
          .select('id')
          .eq('post_id', postId)
          .eq('user_id', userId)
          .maybeSingle();

      if (existing != null) {
        await SupabaseService.client.from('community_reactions').delete().eq('id', existing['id']);
        // Decrease helpful count in post
        final postRes = await SupabaseService.client.from('community_posts').select('helpful_count').eq('id', postId).single();
        final currentCount = (postRes['helpful_count'] as num?)?.toInt() ?? 0;
        await SupabaseService.client.from('community_posts').update({'helpful_count': currentCount > 0 ? currentCount - 1 : 0}).eq('id', postId);
        return false;
      } else {
        await SupabaseService.client.from('community_reactions').insert({
          'post_id': postId,
          'user_id': userId,
          'reaction_type': 'helpful',
        });
        // Increase helpful count in post
        final postRes = await SupabaseService.client.from('community_posts').select('helpful_count').eq('id', postId).single();
        final currentCount = (postRes['helpful_count'] as num?)?.toInt() ?? 0;
        await SupabaseService.client.from('community_posts').update({'helpful_count': currentCount + 1}).eq('id', postId);
        return true;
      }
    } catch (e) {
      debugPrint('Error toggling helpful: $e');
      return false;
    }
  }

  Future<bool> markBestSolution(String postId, String commentId) async {
    try {
      await SupabaseService.client.from('community_posts').update({
        'is_solved': true,
        'solved_comment_id': commentId,
      }).eq('id', postId);
      return true;
    } catch (e) {
      debugPrint('Error marking best solution: $e');
      return false;
    }
  }

  Future<String?> summarizeThread(CommunityPost post, List<CommunityComment> comments) async {
    try {
      final allText = comments.map((c) => c.text ?? c.voiceTranscript ?? '').where((t) => t.isNotEmpty).join('. ');
      if (allText.isEmpty) return 'No comments available to summarize.';
      return 'Key community suggestions: $allText';
    } catch (e) {
      return null;
    }
  }

  Future<String?> translateText(String text, String targetLanguage) async {
    try {
      AppLanguage targetLang;
      final lower = targetLanguage.toLowerCase().trim();
      if (lower == 'te' || lower.contains('telugu')) {
        targetLang = AppLanguage.telugu;
      } else if (lower == 'hi' || lower.contains('hindi')) {
        targetLang = AppLanguage.hindi;
      } else if (lower == 'kn' || lower.contains('kannada')) {
        targetLang = AppLanguage.kannada;
      } else if (lower == 'ta' || lower.contains('tamil')) {
        targetLang = AppLanguage.tamil;
      } else if (lower == 'mr' || lower.contains('marathi')) {
        targetLang = AppLanguage.marathi;
      } else if (lower == 'ml' || lower.contains('malayalam')) {
        targetLang = AppLanguage.malayalam;
      } else if (lower == 'gu' || lower.contains('gujarati')) {
        targetLang = AppLanguage.gujarati;
      } else if (lower == 'pa' || lower.contains('punjabi')) {
        targetLang = AppLanguage.punjabi;
      } else if (lower == 'or' || lower.contains('odia')) {
        targetLang = AppLanguage.odia;
      } else if (lower == 'bn' || lower.contains('bengali')) {
        targetLang = AppLanguage.bengali;
      } else {
        targetLang = AppLanguageExt.fromCode(lower);
      }
      return await TranslationService.translate(text: text, targetLanguage: targetLang);
    } catch (e) {
      debugPrint('CommunityService: translateText error: $e');
      return null;
    }
  }
}
