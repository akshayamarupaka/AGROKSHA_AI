import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../models/community_models.dart';
import '../utils/app_provider.dart';
import '../services/community_service.dart';
import '../screens/create_community_post_screen.dart';
import '../screens/community_post_details_screen.dart';
import '../services/supabase_service.dart';
import '../services/translation_service.dart';
import '../data/translations.dart';

class CommunityPostCard extends StatefulWidget {
  final CommunityPost post;
  final VoidCallback? onDelete;
  final VoidCallback? onToggleBookmark;

  const CommunityPostCard({
    super.key,
    required this.post,
    this.onDelete,
    this.onToggleBookmark,
  });

  @override
  State<CommunityPostCard> createState() => _CommunityPostCardState();
}

class _CommunityPostCardState extends State<CommunityPostCard> {
  late bool _isLiked;
  late int _likeCount;
  late bool _isBookmarked;
  final FlutterTts _flutterTts = FlutterTts();
  bool _isPlayingTts = false;
  bool _isTranslated = false;
  String? _translatedTitle;
  String? _translatedText;
  AppLanguage? _translatedForLanguage;
  bool _translating = false;

  Future<void> _translatePost() async {
    final provider = context.read<AppProvider>();
    final targetLang = provider.language;

    if (_translatedText != null && _translatedForLanguage == targetLang) {
      setState(() {
        _isTranslated = !_isTranslated;
      });
      return;
    }

    setState(() {
      _translating = true;
    });

    try {
      final futures = await Future.wait([
        if (widget.post.title != null && widget.post.title!.trim().isNotEmpty)
          TranslationService.translate(text: widget.post.title!, targetLanguage: targetLang)
        else
          Future.value(null),
        TranslationService.translate(text: widget.post.questionText, targetLanguage: targetLang),
      ]);

      final transTitle = futures[0];
      final transText = futures[1];

      if (mounted) {
        setState(() {
          _translatedTitle = transTitle;
          _translatedText = transText ?? widget.post.questionText;
          _translatedForLanguage = targetLang;
          _isTranslated = true;
          _translating = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _translating = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not translate post. Please try again.')),
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _isLiked = widget.post.isLiked;
    _likeCount = widget.post.helpfulCount;
    _isBookmarked = widget.post.isBookmarked;
  }

  @override
  void didUpdateWidget(covariant CommunityPostCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.post.isLiked != widget.post.isLiked ||
        oldWidget.post.helpfulCount != widget.post.helpfulCount ||
        oldWidget.post.isBookmarked != widget.post.isBookmarked) {
      setState(() {
        _isLiked = widget.post.isLiked;
        _likeCount = widget.post.helpfulCount;
        _isBookmarked = widget.post.isBookmarked;
      });
    }
  }

  Future<void> _toggleLike() async {
    final provider = context.read<AppProvider>();
    final userId = provider.currentUser?.id;
    if (userId == null) return;

    // Optimistic UI Update
    setState(() {
      _isLiked = !_isLiked;
      _likeCount = _isLiked ? _likeCount + 1 : (_likeCount > 0 ? _likeCount - 1 : 0);
    });

    try {
      await CommunityService().toggleHelpfulPost(widget.post.id, userId);
    } catch (e) {
      // Revert if error
      setState(() {
        _isLiked = !_isLiked;
        _likeCount = _isLiked ? _likeCount + 1 : (_likeCount > 0 ? _likeCount - 1 : 0);
      });
    }
  }

  Future<void> _toggleBookmark() async {
    final provider = context.read<AppProvider>();
    final userId = provider.currentUser?.id;
    if (userId == null) return;

    // Optimistic UI Update
    setState(() {
      _isBookmarked = !_isBookmarked;
    });

    try {
      final res = await CommunityService().toggleBookmark(widget.post.id, userId);
      if (res != _isBookmarked) {
        setState(() {
          _isBookmarked = res;
        });
      }
      widget.onToggleBookmark?.call();
    } catch (e) {
      setState(() {
        _isBookmarked = !_isBookmarked;
      });
    }
  }

  Future<void> _speakText() async {
    if (_isPlayingTts) {
      await _flutterTts.stop();
      if (mounted) setState(() => _isPlayingTts = false);
    } else {
      if (mounted) setState(() => _isPlayingTts = true);
      final lang = context.read<AppProvider>().langCode;
      final textToSpeak = (_isTranslated && _translatedText != null)
          ? (_translatedTitle != null ? '$_translatedTitle. $_translatedText' : _translatedText!)
          : (widget.post.title != null && widget.post.title!.isNotEmpty
              ? '${widget.post.title}. ${widget.post.questionText}'
              : widget.post.questionText);
      
      String ttsLang = 'en-IN';
      switch (lang) {
        case 'te': ttsLang = 'te-IN'; break;
        case 'hi': ttsLang = 'hi-IN'; break;
        case 'kn': ttsLang = 'kn-IN'; break;
        case 'ta': ttsLang = 'ta-IN'; break;
        case 'mr': ttsLang = 'mr-IN'; break;
        case 'gu': ttsLang = 'gu-IN'; break;
        case 'pa': ttsLang = 'pa-IN'; break;
        case 'bn': ttsLang = 'bn-IN'; break;
        case 'ml': ttsLang = 'ml-IN'; break;
        default: ttsLang = 'en-IN'; break;
      }

      try {
        await _flutterTts.setLanguage(ttsLang);
        await _flutterTts.speak(textToSpeak);
        _flutterTts.setCompletionHandler(() {
          if (mounted) setState(() => _isPlayingTts = false);
        });
      } catch (_) {
        if (mounted) setState(() => _isPlayingTts = false);
      }
    }
  }

  String _loc(String key, String langCode) {
    switch (key) {
      case 'my_post':
        switch (langCode) {
          case 'te': return 'నా పోస్ట్';
          case 'hi': return 'मेरी पोस्ट';
          case 'kn': return 'ನನ್ನ ಪೋಸ್ಟ್';
          case 'ta': return 'என் பதிவு';
          case 'mr': return 'माझी पोस्ट';
          default: return 'My Post';
        }
      case 'edit':
        switch (langCode) {
          case 'te': return 'సవరించండి';
          case 'hi': return 'संपादित करें';
          case 'kn': return 'ತಿದ್ದುಪಡಿ';
          case 'ta': return 'திருத்து';
          case 'mr': return 'संपादित करा';
          default: return 'Edit Post';
        }
      case 'delete':
        switch (langCode) {
          case 'te': return 'తొలగించండి';
          case 'hi': return 'हटाएं';
          case 'kn': return 'ಅಳಿಸಿ';
          case 'ta': return 'நீக்கு';
          case 'mr': return 'हटवा';
          default: return 'Delete Post';
        }
      case 'report':
        switch (langCode) {
          case 'te': return 'నివేదించండి';
          case 'hi': return 'रिपोर्ट करें';
          case 'kn': return 'ವರದಿ ಮಾಡಿ';
          case 'ta': return 'புகாரளி';
          case 'mr': return 'तक्रार करा';
          default: return 'Report Post';
        }
      case 'translating':
        switch (langCode) {
          case 'te': return 'అనువదిస్తోంది...';
          case 'hi': return 'अनुवाद हो रहा है...';
          case 'kn': return 'ಅನುವಾದಿಸಲಾಗುತ್ತಿದೆ...';
          case 'ta': return 'மொழிபெயர்க்கப்படுகிறது...';
          case 'mr': return 'भाषांतर होत आहे...';
          default: return 'Translating...';
        }
      case 'translate':
        switch (langCode) {
          case 'te': return 'అనువాదం';
          case 'hi': return 'अनुवाद';
          case 'kn': return 'ಅನುವಾದ';
          case 'ta': return 'மொழிபெயர்';
          case 'mr': return 'भाषांतर';
          default: return 'Translate';
        }
      case 'show_original':
        switch (langCode) {
          case 'te': return 'అసలు రూపం';
          case 'hi': return 'मूल रूप';
          case 'kn': return 'ಮೂಲ ಪಠ್ಯ';
          case 'ta': return 'அசல் உரை';
          case 'mr': return 'मूळ मजकूर';
          default: return 'Show Original';
        }
      case 'show_translation':
        switch (langCode) {
          case 'te': return 'అనువాదం చూపు';
          case 'hi': return 'अनुवाद देखें';
          case 'kn': return 'ಅನುವಾದ ನೋಡಿ';
          case 'ta': return 'மொழிபெயர்ப்பு காட்டு';
          case 'mr': return 'भाषांतर पहा';
          default: return 'Show Translation';
        }
      case 'listen':
        switch (langCode) {
          case 'te': return 'వినండి';
          case 'hi': return 'सुनें';
          case 'kn': return 'ಕೇಳಿ';
          case 'ta': return 'கேளுங்கள்';
          case 'mr': return 'ऐका';
          default: return 'Listen';
        }
      case 'stop':
        switch (langCode) {
          case 'te': return 'ఆపు';
          case 'hi': return 'रोकें';
          case 'kn': return 'ನಿಲ್ಲಿಸಿ';
          case 'ta': return 'நிறுத்து';
          case 'mr': return 'थांबवा';
          default: return 'Stop';
        }
      default:
        return key;
    }
  }

  Widget _buildVerificationBadge(String? badge) {
    if (badge == null) return const SizedBox.shrink();
    Color color = Colors.green;
    IconData icon = Icons.check_circle_rounded;
    String label = 'Verified';

    if (badge == 'expert') {
      color = Colors.blue;
      icon = Icons.school_rounded;
      label = 'Expert';
    } else if (badge == 'officer') {
      color = Colors.orange;
      icon = Icons.gavel_rounded;
      label = 'Officer';
    } else if (badge == 'progressive') {
      color = Colors.teal;
      icon = Icons.trending_up_rounded;
      label = 'Progressive';
    }

    return Container(
      margin: const EdgeInsets.only(left: 6),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 10),
          const SizedBox(width: 2),
          Text(label, style: TextStyle(color: color, fontSize: 8, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Post?'),
        content: const Text('Are you sure you want to permanently delete this community discussion? This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final scaffoldMessenger = ScaffoldMessenger.of(context);
              Navigator.pop(ctx);
              final res = await CommunityService().deletePost(widget.post.id, widget.post.photoUrls);
              if (res) {
                widget.onDelete?.call();
                if (mounted) {
                  scaffoldMessenger.showSnackBar(
                    const SnackBar(content: Text('Post deleted successfully'), backgroundColor: Colors.red),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showReportDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Report Post', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1A2E1A))),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Why are you reporting this post?',
              style: TextStyle(fontSize: 13, color: Colors.black54),
            ),
            const SizedBox(height: 12),
            ...[
              'Spam or Scams',
              'False Information (Fake Advice)',
              'Harassment or Bullying',
              'Off-topic / Not Agricultural',
              'Offensive Content'
            ].map((reason) => ListTile(
                  title: Text(reason, style: const TextStyle(fontSize: 13, color: Colors.black87)),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: Colors.grey),
                  onTap: () async {
                    Navigator.pop(ctx);
                    await _submitReport(reason);
                  },
                )),
          ],
        ),
      ),
    );
  }

  Future<void> _submitReport(String reason) async {
    final provider = context.read<AppProvider>();
    final userId = provider.currentUser?.id;
    if (userId == null) return;

    try {
      await SupabaseService.client.from('community_reports').insert({
        'post_id': widget.post.id,
        'user_id': userId,
        'reason': reason,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Thank you! This post has been reported and will be reviewed.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint("Error submitting report: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to submit report. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final currentUserId = provider.currentUser?.id;
    final isOwner = currentUserId == widget.post.userId;
    final hasImage = widget.post.photoUrls.isNotEmpty;
    final hasCrop = widget.post.crop != null && widget.post.crop != 'General' && widget.post.crop!.trim().isNotEmpty;
    final langCode = provider.langCode;

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 14, vertical: hasImage ? 5 : 3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: isOwner
            ? const BorderSide(color: Color(0xFFC2EAD0), width: 1.5)
            : BorderSide(color: Colors.grey.withValues(alpha: 0.12), width: 1),
      ),
      elevation: 1.5,
      shadowColor: Colors.black.withValues(alpha: 0.06),
      color: isOwner ? const Color(0xFFF1FAF4) : Colors.white,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => CommunityPostDetailsScreen(post: widget.post)),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(14, hasImage ? 12 : 9, 14, hasImage ? 6 : 3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // User header
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: const Color(0xFFE8F5EE),
                    child: Text(widget.post.farmerAvatar, style: const TextStyle(fontSize: 18)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                widget.post.farmerName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: Color(0xFF1A2E1A)),
                              ),
                            ),
                            _buildVerificationBadge(widget.post.verificationBadge),
                            if (isOwner) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1B6E3D),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  _loc('my_post', langCode),
                                  style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ]
                          ],
                        ),
                        const SizedBox(height: 1),
                        Text(
                          '${widget.post.locationShort} • ${widget.post.timeAgo}',
                          style: const TextStyle(color: Colors.grey, fontSize: 10.5),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: const Icon(Icons.more_vert_rounded, size: 20, color: Colors.black54),
                    onSelected: (val) {
                      if (val == 'edit') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CreateCommunityPostScreen(editPost: widget.post),
                          ),
                        );
                      } else if (val == 'delete') {
                        _showDeleteConfirmation();
                      } else if (val == 'report') {
                        _showReportDialog();
                      }
                    },
                    itemBuilder: (ctx) => [
                      if (isOwner) ...[
                        PopupMenuItem(
                          value: 'edit',
                          child: Text(_loc('edit', langCode)),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text(
                            _loc('delete', langCode),
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      ] else ...[
                        PopupMenuItem(
                          value: 'report',
                          child: Row(
                            children: [
                              const Icon(Icons.flag_outlined, color: Colors.orange, size: 18),
                              const SizedBox(width: 8),
                              Text(
                                _loc('report', langCode),
                                style: const TextStyle(color: Colors.orange),
                              ),
                            ],
                          ),
                        ),
                      ]
                    ],
                  ),
                ],
              ),

              // Crop badge if present
              if (hasCrop) ...[
                const SizedBox(height: 5),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5EE),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    widget.post.crop!,
                    style: const TextStyle(color: Color(0xFF1B6E3D), fontSize: 9.5, fontWeight: FontWeight.bold),
                  ),
                ),
              ],

              // Post Title
              if (widget.post.title != null && widget.post.title!.trim().isNotEmpty) ...[
                const SizedBox(height: 5),
                Text(
                  _isTranslated && _translatedTitle != null ? _translatedTitle! : widget.post.title!,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5, color: Color(0xFF1B6E3D)),
                ),
              ],
              const SizedBox(height: 3),

              // Post Body (Original or Translated)
              if (_isTranslated) ...[
                Container(
                  margin: const EdgeInsets.only(top: 3, bottom: 3),
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFBBF7D0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.g_translate_rounded, size: 13, color: Color(0xFF15803D)),
                          const SizedBox(width: 4),
                          Text(
                            '🌐 ${provider.language.displayName.split('(').first.trim()}:',
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF15803D)),
                          ),
                          const Spacer(),
                          InkWell(
                            onTap: () => setState(() => _isTranslated = false),
                            child: Text(
                              _loc('show_original', langCode),
                              style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _translatedText ?? '',
                        style: const TextStyle(fontSize: 12.5, height: 1.35, color: Color(0xFF14532D), fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                Text(
                  widget.post.questionText,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12.5, height: 1.35, color: Colors.black87),
                ),
              ],

              // Translate & Voice actions row
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    if (_translating) ...[
                      const SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF1B6E3D)),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        _loc('translating', langCode),
                        style: const TextStyle(fontSize: 10.5, color: Color(0xFF1B6E3D)),
                      ),
                    ] else ...[
                      InkWell(
                        onTap: _translatePost,
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.translate_rounded, size: 13, color: Color(0xFF1B6E3D)),
                              const SizedBox(width: 4),
                              Text(
                                _isTranslated
                                    ? _loc('show_original', langCode)
                                    : (_translatedText != null
                                        ? _loc('show_translation', langCode)
                                        : _loc('translate', langCode)),
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1B6E3D)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const Spacer(),
                    // TTS Audio Button
                    InkWell(
                      onTap: _speakText,
                      borderRadius: BorderRadius.circular(6),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _isPlayingTts ? Icons.stop_circle_outlined : Icons.volume_up_outlined,
                              color: const Color(0xFF1B6E3D),
                              size: 15,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              _isPlayingTts
                                  ? _loc('stop', langCode)
                                  : _loc('listen', langCode),
                              style: const TextStyle(fontSize: 10.5, color: Color(0xFF1B6E3D), fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Images grid/preview: Auto-sizes based on image; ZERO height if no image
              if (hasImage) ...[
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxHeight: 280,
                      minHeight: 120,
                    ),
                    child: GestureDetector(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => Dialog(
                            backgroundColor: Colors.transparent,
                            insetPadding: const EdgeInsets.all(12),
                            child: Stack(
                              alignment: Alignment.topRight,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: Image.network(
                                    widget.post.photoUrls.first,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                                IconButton(
                                  icon: const CircleAvatar(
                                    backgroundColor: Colors.black54,
                                    radius: 16,
                                    child: Icon(Icons.close, color: Colors.white, size: 18),
                                  ),
                                  onPressed: () => Navigator.pop(ctx),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      child: Image.network(
                        widget.post.photoUrls.first,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        loadingBuilder: (ctx, child, progress) {
                          if (progress == null) return child;
                          return Container(
                            height: 140,
                            color: const Color(0xFFF3F6F3),
                            child: Center(
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: const Color(0xFF1B6E3D),
                                value: progress.expectedTotalBytes != null
                                    ? progress.cumulativeBytesLoaded / progress.expectedTotalBytes!
                                    : null,
                              ),
                            ),
                          );
                        },
                        errorBuilder: (ctx, err, stack) => Container(
                          height: 100,
                          color: const Color(0xFFF3F6F3),
                          child: const Center(
                            child: Icon(Icons.broken_image_rounded, color: Colors.grey),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],

              SizedBox(height: hasImage ? 6 : 3),
              const Divider(height: 1, color: Color(0xFFEEEEEE)),
              SizedBox(height: hasImage ? 4 : 2),

              // Interaction bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  // Like
                  InkWell(
                    onTap: _toggleLike,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: hasImage ? 4 : 2),
                      child: Row(
                        children: [
                          Icon(
                            _isLiked ? Icons.thumb_up_rounded : Icons.thumb_up_outlined,
                            color: _isLiked ? const Color(0xFF1B6E3D) : Colors.grey,
                            size: 17,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '$_likeCount',
                            style: TextStyle(
                              color: _isLiked ? const Color(0xFF1B6E3D) : Colors.grey,
                              fontWeight: FontWeight.bold,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Comment
                  InkWell(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => CommunityPostDetailsScreen(post: widget.post)),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: hasImage ? 4 : 2),
                      child: Row(
                        children: [
                          const Icon(Icons.mode_comment_outlined, color: Colors.grey, size: 17),
                          const SizedBox(width: 5),
                          Text(
                            '${widget.post.repliesCount}',
                            style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 11.5),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Bookmark
                  IconButton(
                    icon: Icon(_isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded),
                    color: _isBookmarked ? const Color(0xFF1B6E3D) : Colors.grey,
                    onPressed: _toggleBookmark,
                    iconSize: 17,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
