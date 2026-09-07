import 'dart:convert';

class CommunityPost {
  final String id;
  final String userId;
  final String farmerName;
  final String farmerAvatar;
  final String? village;
  final String? mandal;
  final String? district;
  final String? state;
  final String? crop;
  final String? title;
  final String questionText;
  final List<String> photoUrls;
  final String? voiceUrl;
  final int voiceDuration;
  final String? voiceTranscript;
  final String? solvedCommentId;
  final bool isSolved;
  final int helpfulCount;
  final int repliesCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  // V3 Additions
  final bool isLiked;
  final bool isBookmarked;
  final String role; // 'farmer', 'expert', 'officer', 'admin'
  final String? verificationBadge; // 'expert', 'officer', 'progressive', 'verified_farmer'

  CommunityPost({
    required this.id,
    required this.userId,
    required this.farmerName,
    this.farmerAvatar = '👨‍🌾',
    this.village,
    this.mandal,
    this.district,
    this.state,
    this.crop,
    this.title,
    required this.questionText,
    this.photoUrls = const [],
    this.voiceUrl,
    this.voiceDuration = 0,
    this.voiceTranscript,
    this.solvedCommentId,
    this.isSolved = false,
    this.helpfulCount = 0,
    this.repliesCount = 0,
    required this.createdAt,
    required this.updatedAt,
    this.isLiked = false,
    this.isBookmarked = false,
    this.role = 'farmer',
    this.verificationBadge,
  });

  factory CommunityPost.fromJson(Map<String, dynamic> json, {String? currentUserId, Set<String>? likedPostIds, Set<String>? bookmarkedPostIds}) {
    final farmersMap = json['farmers'] as Map<String, dynamic>?;
    final String authorRole = farmersMap?['role']?.toString() ?? json['role']?.toString() ?? 'farmer';
    
    // Map role to verification badge
    String? badge;
    if (authorRole == 'admin') {
      badge = 'officer';
    } else if (authorRole == 'expert') {
      badge = 'expert';
    } else if (farmersMap?['experienceYears'] != null && int.tryParse(farmersMap!['experienceYears'].toString()) != null && int.parse(farmersMap['experienceYears'].toString()) > 10) {
      badge = 'progressive';
    } else if (farmersMap?['farmerId'] != null) {
      badge = 'verified_farmer';
    }

    final postId = json['id']?.toString() ?? '';

    return CommunityPost(
      id: postId,
      userId: json['user_id']?.toString() ?? '',
      farmerName: json['farmer_name']?.toString() ?? 'Agroksha Farmer',
      farmerAvatar: json['farmer_avatar']?.toString() ?? '👨‍🌾',
      village: json['village']?.toString() ?? farmersMap?['village']?.toString(),
      mandal: json['mandal']?.toString() ?? farmersMap?['mandal']?.toString(),
      district: json['district']?.toString() ?? farmersMap?['district']?.toString(),
      state: json['state']?.toString() ?? farmersMap?['state']?.toString(),
      crop: json['crop']?.toString(),
      title: json['title']?.toString(),
      questionText: json['question_text']?.toString() ?? '',
      photoUrls: (json['photo_urls'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      voiceUrl: json['voice_url']?.toString(),
      voiceDuration: (json['voice_duration'] as num?)?.toInt() ?? 0,
      voiceTranscript: json['voice_transcript']?.toString(),
      solvedCommentId: json['solved_comment_id']?.toString(),
      isSolved: json['is_solved'] == true,
      helpfulCount: (json['helpful_count'] as num?)?.toInt() ?? 0,
      repliesCount: (json['replies_count'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? '') ?? DateTime.now(),
      isLiked: likedPostIds?.contains(postId) ?? json['is_liked'] == true,
      isBookmarked: bookmarkedPostIds?.contains(postId) ?? json['is_bookmarked'] == true,
      role: authorRole,
      verificationBadge: badge,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'farmer_name': farmerName,
      'farmer_avatar': farmerAvatar,
      'village': village,
      'mandal': mandal,
      'district': district,
      'state': state,
      'crop': crop,
      'title': title,
      'question_text': questionText,
      'photo_urls': photoUrls,
      'voice_url': voiceUrl,
      'voice_duration': voiceDuration,
      'voice_transcript': voiceTranscript,
      'solved_comment_id': solvedCommentId,
      'is_solved': isSolved,
      'helpful_count': helpfulCount,
      'replies_count': repliesCount,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_liked': isLiked,
      'is_bookmarked': isBookmarked,
      'role': role,
    };
  }

  String get timeAgo {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inDays > 365) return '${(diff.inDays / 365).floor()}y ago';
    if (diff.inDays > 30) return '${(diff.inDays / 30).floor()}mo ago';
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }

  String get locationShort {
    if (village != null && village!.isNotEmpty) return village!;
    if (district != null && district!.isNotEmpty) return district!;
    if (state != null && state!.isNotEmpty) return state!;
    return 'India';
  }

  CommunityPost copyWith({
    bool? isLiked,
    bool? isBookmarked,
    int? helpfulCount,
    int? repliesCount,
  }) {
    return CommunityPost(
      id: id,
      userId: userId,
      farmerName: farmerName,
      farmerAvatar: farmerAvatar,
      village: village,
      mandal: mandal,
      district: district,
      state: state,
      crop: crop,
      title: title,
      questionText: questionText,
      photoUrls: photoUrls,
      voiceUrl: voiceUrl,
      voiceDuration: voiceDuration,
      voiceTranscript: voiceTranscript,
      solvedCommentId: solvedCommentId,
      isSolved: isSolved,
      helpfulCount: helpfulCount ?? this.helpfulCount,
      repliesCount: repliesCount ?? this.repliesCount,
      createdAt: createdAt,
      updatedAt: updatedAt,
      isLiked: isLiked ?? this.isLiked,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      role: role,
      verificationBadge: verificationBadge,
    );
  }
}

class CommunityComment {
  final String id;
  final String postId;
  final String? parentCommentId;
  final String userId;
  final String farmerName;
  final String farmerAvatar;
  final String? village;
  final String role;
  final String? text;
  final String? voiceUrl;
  final int voiceDuration;
  final String? voiceTranscript;
  final List<String> mediaUrls;
  final bool isSolution;
  final int helpfulCount;
  final DateTime createdAt;

  CommunityComment({
    required this.id,
    required this.postId,
    this.parentCommentId,
    required this.userId,
    required this.farmerName,
    this.farmerAvatar = '👨‍🌾',
    this.village,
    this.role = 'farmer',
    this.text,
    this.voiceUrl,
    this.voiceDuration = 0,
    this.voiceTranscript,
    this.mediaUrls = const [],
    this.isSolution = false,
    this.helpfulCount = 0,
    required this.createdAt,
  });

  factory CommunityComment.fromJson(Map<String, dynamic> json) {
    final farmersMap = json['farmers'] as Map<String, dynamic>?;
    final String authorRole = farmersMap?['role']?.toString() ?? json['role']?.toString() ?? 'farmer';

    return CommunityComment(
      id: json['id']?.toString() ?? '',
      postId: json['post_id']?.toString() ?? '',
      parentCommentId: json['parent_comment_id']?.toString(),
      userId: json['user_id']?.toString() ?? '',
      farmerName: json['farmer_name']?.toString() ?? 'Agroksha Farmer',
      farmerAvatar: json['farmer_avatar']?.toString() ?? '👨‍🌾',
      village: json['village']?.toString() ?? farmersMap?['village']?.toString(),
      role: authorRole,
      text: json['text']?.toString(),
      voiceUrl: json['voice_url']?.toString(),
      voiceDuration: (json['voice_duration'] as num?)?.toInt() ?? 0,
      voiceTranscript: json['voice_transcript']?.toString(),
      mediaUrls: (json['media_urls'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      isSolution: json['is_solution'] == true,
      helpfulCount: (json['helpful_count'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'post_id': postId,
      'parent_comment_id': parentCommentId,
      'user_id': userId,
      'farmer_name': farmerName,
      'farmer_avatar': farmerAvatar,
      'village': village,
      'role': role,
      'text': text,
      'voice_url': voiceUrl,
      'voice_duration': voiceDuration,
      'voice_transcript': voiceTranscript,
      'media_urls': mediaUrls,
      'is_solution': isSolution,
      'helpful_count': helpfulCount,
      'created_at': createdAt.toIso8601String(),
    };
  }

  String get timeAgo {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inDays > 365) return '${(diff.inDays / 365).floor()}y ago';
    if (diff.inDays > 30) return '${(diff.inDays / 30).floor()}mo ago';
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }
}

class NearbyCropProblemModel {
  final int farmerCount;
  final double distanceKm;
  final String crop;
  final String problem;
  final CommunityPost? matchingPost;

  NearbyCropProblemModel({
    required this.farmerCount,
    required this.distanceKm,
    required this.crop,
    required this.problem,
    this.matchingPost,
  });
}

class CommunityCropAlertModel {
  final String id;
  final String title;
  final String message;
  final String crop;
  final String disease;
  final int affectedFarmersCount;
  final DateTime createdAt;

  CommunityCropAlertModel({
    required this.id,
    this.title = '🚨 Community Crop Alert',
    required this.message,
    required this.crop,
    required this.disease,
    required this.affectedFarmersCount,
    required this.createdAt,
  });
}

class CommunityAiSummary {
  final String id;
  final String summary;
  final List<String> highlights;
  final DateTime createdAt;

  CommunityAiSummary({
    required this.id,
    required this.summary,
    required this.highlights,
    required this.createdAt,
  });

  factory CommunityAiSummary.fromJson(Map<String, dynamic> json) {
    var rawHighlights = json['highlights'];
    List<String> highlightsList = [];
    if (rawHighlights is List) {
      highlightsList = rawHighlights.map((e) => e.toString()).toList();
    } else if (rawHighlights is String) {
      try {
        final decoded = jsonDecode(rawHighlights);
        if (decoded is List) {
          highlightsList = decoded.map((e) => e.toString()).toList();
        }
      } catch (_) {}
    }
    return CommunityAiSummary(
      id: json['id']?.toString() ?? '',
      summary: json['summary']?.toString() ?? 'No summaries generated today.',
      highlights: highlightsList,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}

class GovernmentAnnouncement {
  final String id;
  final String? adminId;
  final String title;
  final String body;
  final String category; // 'Weather', 'Scheme', 'Alert', 'Notice'
  final DateTime createdAt;

  GovernmentAnnouncement({
    required this.id,
    this.adminId,
    required this.title,
    required this.body,
    required this.category,
    required this.createdAt,
  });

  factory GovernmentAnnouncement.fromJson(Map<String, dynamic> json) {
    return GovernmentAnnouncement(
      id: json['id']?.toString() ?? '',
      adminId: json['admin_id']?.toString(),
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      category: json['category']?.toString() ?? 'Notice',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}
