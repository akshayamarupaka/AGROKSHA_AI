import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:path_provider/path_provider.dart';
import '../models/community_models.dart';
import '../models/models.dart';
import '../services/community_service.dart';
import '../services/translation_service.dart';
import '../data/translations.dart';
import '../utils/app_provider.dart';

class CommunityPostDetailsScreen extends StatefulWidget {
  final CommunityPost post;

  const CommunityPostDetailsScreen({super.key, required this.post});

  @override
  State<CommunityPostDetailsScreen> createState() => _CommunityPostDetailsScreenState();
}

class _CommunityPostDetailsScreenState extends State<CommunityPostDetailsScreen> {
  bool _isLoading = true;
  List<CommunityComment> _comments = [];
  final TextEditingController _commentController = TextEditingController();
  RealtimeChannel? _commentsSubscription;

  // Voice recording & playing
  final _audioRecorder = AudioRecorder();
  final _audioPlayer = AudioPlayer();
  bool _isRecording = false;
  String? _recordedPath;
  String? _playingCommentId;

  // Text-To-Speech
  final FlutterTts _flutterTts = FlutterTts();
  bool _isPlayingTts = false;
  String? _ttsPlayingCommentId;

  // Translation State
  bool _isMainPostTranslated = false;
  String? _translatedMainPostTitle;
  String? _translatedMainPostText;
  AppLanguage? _translatedMainPostLanguage;
  bool _translatingMainPost = false;

  final Map<String, String> _translatedComments = {};
  final Set<String> _translatingCommentIds = {};
  final Set<String> _showingOriginalComments = {};

  String _loc(String key, String langCode) {
    switch (key) {
      case 'discussion_thread':
        switch (langCode) {
          case 'te': return 'చర్చా వేదిక';
          case 'hi': return 'चर्चा सूत्र';
          case 'kn': return 'ಚರ್ಚಾ ವೇದಿಕೆ';
          case 'ta': return 'விவாத தளம்';
          case 'mr': return 'चर्चा मंच';
          default: return 'Discussion Thread';
        }
      case 'comments_and_advice':
        switch (langCode) {
          case 'te': return 'వ్యాఖ్యలు & సలహాలు';
          case 'hi': return 'टिप्पणियाँ और सलाह';
          case 'kn': return 'ಕಾಮೆಂಟ್‌ಗಳು ಮತ್ತು ಸಲಹೆ';
          case 'ta': return 'கருத்துகள் & ஆலோசனைகள்';
          case 'mr': return 'टिप्पण्या व सल्ला';
          default: return 'Comments & Advice';
        }
      case 'expert_answer':
        switch (langCode) {
          case 'te': return '🎓 నిపుణుల సమాధానం';
          case 'hi': return '🎓 विशेषज्ञ उत्तर';
          case 'kn': return '🎓 ತಜ್ಞರ ಉತ್ತರ';
          case 'ta': return '🎓 நிபுணர் பதில்';
          case 'mr': return '🎓 तज्ञांचे उत्तर';
          default: return '🎓 Expert Answer';
        }
      case 'play_voice_note':
        switch (langCode) {
          case 'te': return 'వాయిస్ నోట్ వినండి';
          case 'hi': return 'वॉइस नोट सुनें';
          case 'kn': return 'ಧ್ವನಿ ಟಿಪ್ಪಣಿ ಕೇಳಿ';
          case 'ta': return 'குரல் குறிப்பைக் கேளுங்கள்';
          case 'mr': return 'व्हॉइस नोट ऐका';
          default: return 'Play Voice Note';
        }
      case 'voice_ready':
        switch (langCode) {
          case 'te': return 'వాయిస్ సిద్ధంగా ఉంది';
          case 'hi': return 'वॉइस तैयार है';
          default: return 'Voice note ready';
        }
      case 'share_advice_hint':
        switch (langCode) {
          case 'te': return 'మీ సలహా లేదా సమాధానం రాయండి...';
          case 'hi': return 'अपनी सलाह या उत्तर साझा करें...';
          case 'kn': return 'ನಿಮ್ಮ ಸಲಹೆ ಅಥವಾ ಉತ್ತರ ಬರೆಯಿರಿ...';
          case 'ta': return 'உங்கள் ஆலோசனையைப் பகிரவும்...';
          case 'mr': return 'तुमचा सल्ला किंवा उत्तर लिहा...';
          default: return 'Share your advice or reply...';
        }
      case 'no_advice_yet':
        switch (langCode) {
          case 'te': return 'ఇంకా సలహాలు లేవు. మొదటగా సహాయం చేయండి!';
          case 'hi': return 'अभी तक कोई सलाह नहीं। पहले सहायता करें!';
          case 'kn': return 'ಇನ್ನೂ ಯಾವುದೇ ಸಲಹೆಗಳಿಲ್ಲ. ಮೊದಲು ಸಹಾಯ ಮಾಡಿ!';
          default: return 'No advice yet. Be the first to help!';
        }
      case 'delete_comment':
        switch (langCode) {
          case 'te': return 'వ్యాఖ్యను తొలగించాలా?';
          case 'hi': return 'टिप्पणी हटाएं?';
          default: return 'Delete Comment?';
        }
      case 'delete_confirm':
        switch (langCode) {
          case 'te': return 'మీరు ఖచ్చితంగా ఈ వ్యాఖ్యను తొలగించాలనుకుంటున్నారా?';
          case 'hi': return 'क्या आप वाकई इस टिप्पणी को हटाना चाहते हैं?';
          default: return 'Are you sure you want to permanently delete this comment?';
        }
      case 'cancel':
        switch (langCode) {
          case 'te': return 'రద్దు చేయి';
          case 'hi': return 'रद्द करें';
          default: return 'Cancel';
        }
      case 'delete':
        switch (langCode) {
          case 'te': return 'తొలగించు';
          case 'hi': return 'हटाएं';
          default: return 'Delete';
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

  Future<void> _translateMainPost(AppLanguage targetLang) async {
    if (_translatedMainPostText != null && _translatedMainPostLanguage == targetLang) {
      setState(() => _isMainPostTranslated = !_isMainPostTranslated);
      return;
    }
    setState(() => _translatingMainPost = true);
    try {
      final futures = await Future.wait([
        if (widget.post.title != null && widget.post.title!.trim().isNotEmpty)
          TranslationService.translate(text: widget.post.title!, targetLanguage: targetLang)
        else
          Future.value(null),
        TranslationService.translate(text: widget.post.questionText, targetLanguage: targetLang),
      ]);
      if (mounted) {
        setState(() {
          _translatedMainPostTitle = futures[0];
          _translatedMainPostText = futures[1] ?? widget.post.questionText;
          _translatedMainPostLanguage = targetLang;
          _isMainPostTranslated = true;
          _translatingMainPost = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _translatingMainPost = false);
    }
  }

  Future<void> _translateComment(String commentId, String text, AppLanguage targetLang) async {
    if (_translatedComments.containsKey(commentId)) {
      setState(() {
        if (_showingOriginalComments.contains(commentId)) {
          _showingOriginalComments.remove(commentId);
        } else {
          _showingOriginalComments.add(commentId);
        }
      });
      return;
    }
    setState(() => _translatingCommentIds.add(commentId));
    try {
      final trans = await TranslationService.translate(text: text, targetLanguage: targetLang);
      if (mounted) {
        setState(() {
          if (trans != null && trans.isNotEmpty) {
            _translatedComments[commentId] = trans;
          }
          _translatingCommentIds.remove(commentId);
        });
      }
    } catch (e) {
      if (mounted) setState(() => _translatingCommentIds.remove(commentId));
    }
  }

  @override
  void initState() {
    super.initState();
    _loadComments();
    _subscribeToComments();
  }

  @override
  void dispose() {
    _commentsSubscription?.unsubscribe();
    _audioRecorder.dispose();
    _audioPlayer.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  Future<void> _loadComments() async {
    setState(() => _isLoading = true);
    try {
      final list = await CommunityService().fetchComments(widget.post.id);
      setState(() {
        _comments = list;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading comments: $e');
      setState(() => _isLoading = false);
    }
  }

  void _subscribeToComments() {
    _commentsSubscription = CommunityService().subscribeToComments(
      postId: widget.post.id,
      onCommentInsert: (newComment) {
        // Fetch fresh list to ensure expert sorting is applied
        _loadComments();
      },
      onCommentDelete: (deletedId) {
        setState(() {
          _comments.removeWhere((c) => c.id == deletedId);
        });
      },
    );
  }

  Future<void> _addComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty && _recordedPath == null) return;

    final provider = context.read<AppProvider>();
    final user = provider.currentUser;
    if (user == null) return;

    _commentController.clear();
    FocusScope.of(context).unfocus();

    String? voiceUrl;
    if (_recordedPath != null) {
      final file = File(_recordedPath!);
      final bytes = await file.readAsBytes();
      final filename = 'voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
      voiceUrl = await CommunityService().uploadCommunityMedia(bytes, filename);
    }

    try {
      final comment = await CommunityService().addComment(
        postId: widget.post.id,
        user: user,
        text: text.isNotEmpty ? text : null,
        voiceUrl: voiceUrl,
        voiceDuration: _recordedPath != null ? 3 : 0, // Mock voice duration
      );

      if (comment != null) {
        setState(() {
          _recordedPath = null;
        });
        _loadComments();
      }
    } catch (e) {
      debugPrint('Error posting comment: $e');
    }
  }

  Future<void> _startRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        final tempDir = await getTemporaryDirectory();
        final path = '${tempDir.path}/comment_voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
        
        await _audioRecorder.start(const RecordConfig(), path: path);
        setState(() {
          _isRecording = true;
          _recordedPath = null;
        });
      }
    } catch (e) {
      debugPrint('Error starting record: $e');
    }
  }

  Future<void> _stopRecording() async {
    try {
      final path = await _audioRecorder.stop();
      setState(() {
        _isRecording = false;
        _recordedPath = path;
      });
    } catch (e) {
      debugPrint('Error stopping record: $e');
    }
  }

  Future<void> _playVoice(String commentId, String url) async {
    if (_playingCommentId == commentId) {
      await _audioPlayer.stop();
      setState(() => _playingCommentId = null);
    } else {
      setState(() => _playingCommentId = commentId);
      await _audioPlayer.play(UrlSource(url));
      _audioPlayer.onPlayerComplete.listen((event) {
        setState(() => _playingCommentId = null);
      });
    }
  }

  Future<void> _speakComment(String commentId, String text) async {
    if (_ttsPlayingCommentId == commentId) {
      await _flutterTts.stop();
      setState(() => _ttsPlayingCommentId = null);
    } else {
      setState(() => _ttsPlayingCommentId = commentId);
      final lang = context.read<AppProvider>().langCode;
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
        await _flutterTts.speak(text);
        _flutterTts.setCompletionHandler(() {
          if (mounted) setState(() => _ttsPlayingCommentId = null);
        });
      } catch (_) {
        if (mounted) setState(() => _ttsPlayingCommentId = null);
      }
    }
  }

  Future<void> _speakMainPost() async {
    if (_isPlayingTts) {
      await _flutterTts.stop();
      if (mounted) setState(() => _isPlayingTts = false);
    } else {
      if (mounted) setState(() => _isPlayingTts = true);
      final lang = context.read<AppProvider>().langCode;
      final textToSpeak = (_isMainPostTranslated && _translatedMainPostText != null)
          ? (_translatedMainPostTitle != null ? '$_translatedMainPostTitle. $_translatedMainPostText' : _translatedMainPostText!)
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

  void _showDeleteConfirmation(String commentId, String langCode) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_loc('delete_comment', langCode)),
        content: Text(_loc('delete_confirm', langCode)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(_loc('cancel', langCode))),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final res = await CommunityService().deleteComment(commentId, widget.post.id);
              if (res) {
                setState(() {
                  _comments.removeWhere((c) => c.id == commentId);
                });
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text(_loc('delete', langCode), style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final currentUserId = provider.currentUser?.id;
    final langCode = provider.langCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(_loc('discussion_thread', langCode), style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1B6E3D),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadComments,
              color: const Color(0xFF1B6E3D),
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 12),
                children: [
                  _buildMainPost(provider, langCode),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text(_loc('comments_and_advice', langCode), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1A2E1A))),
                  ),
                  _isLoading
                      ? _buildShimmerComments()
                      : _comments.isEmpty
                          ? _buildEmptyComments(langCode)
                          : ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _comments.length,
                              itemBuilder: (context, index) {
                                final comment = _comments[index];
                                final isCommentOwner = currentUserId == comment.userId;
                                final isExpert = comment.role == 'expert' || comment.role == 'admin';
                                final isTranslating = _translatingCommentIds.contains(comment.id);
                                final isTranslated = _translatedComments.containsKey(comment.id) && !_showingOriginalComments.contains(comment.id);
                                final displayText = isTranslated ? _translatedComments[comment.id]! : (comment.text ?? '');

                                return Container(
                                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: isExpert ? const Color(0xFFE3F2FD) : Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: isExpert ? Border.all(color: Colors.blue.withOpacity(0.3), width: 1.5) : Border.all(color: Colors.grey.withOpacity(0.2)),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 14,
                                            backgroundColor: const Color(0xFFE8F5EE),
                                            child: Text(comment.farmerAvatar, style: const TextStyle(fontSize: 14)),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Text(comment.farmerName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                                    if (isExpert)
                                                      Container(
                                                        margin: const EdgeInsets.only(left: 6),
                                                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                                        decoration: BoxDecoration(
                                                          color: Colors.blue,
                                                          borderRadius: BorderRadius.circular(4),
                                                        ),
                                                        child: Text(_loc('expert_answer', langCode), style: const TextStyle(color: Colors.white, fontSize: 7, fontWeight: FontWeight.bold)),
                                                      ),
                                                  ],
                                                ),
                                                Text('${comment.village ?? "Local"} • ${comment.timeAgo}', style: const TextStyle(color: Colors.grey, fontSize: 10)),
                                              ],
                                            ),
                                          ),
                                          // Translate comment button
                                          if (comment.text != null && comment.text!.isNotEmpty) ...[
                                            if (isTranslating)
                                              const SizedBox(
                                                width: 12,
                                                height: 12,
                                                child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF1B6E3D)),
                                              )
                                            else
                                              IconButton(
                                                icon: Icon(Icons.translate_rounded, color: isTranslated ? const Color(0xFF1B6E3D) : Colors.grey, size: 16),
                                                tooltip: isTranslated ? _loc('show_original', langCode) : _loc('translate', langCode),
                                                onPressed: () => _translateComment(comment.id, comment.text!, provider.language),
                                                padding: EdgeInsets.zero,
                                                constraints: const BoxConstraints(),
                                              ),
                                            const SizedBox(width: 8),
                                            IconButton(
                                              icon: Icon(_ttsPlayingCommentId == comment.id ? Icons.stop_circle_outlined : Icons.volume_up_outlined, color: const Color(0xFF1B6E3D), size: 16),
                                              tooltip: _loc('listen', langCode),
                                              onPressed: () => _speakComment(comment.id, displayText),
                                              padding: EdgeInsets.zero,
                                              constraints: const BoxConstraints(),
                                            ),
                                          ],
                                          if (isCommentOwner) ...[
                                            const SizedBox(width: 8),
                                            IconButton(
                                              icon: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 16),
                                              onPressed: () => _showDeleteConfirmation(comment.id, langCode),
                                              padding: EdgeInsets.zero,
                                              constraints: const BoxConstraints(),
                                            ),
                                          ],
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      if (isTranslated) ...[
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF0FDF4),
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(color: const Color(0xFFBBF7D0)),
                                          ),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  const Icon(Icons.g_translate_rounded, size: 11, color: Color(0xFF15803D)),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    '🌐 ${provider.language.displayName.split('(').first.trim()}:',
                                                    style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF15803D)),
                                                  ),
                                                  const Spacer(),
                                                  InkWell(
                                                    onTap: () => setState(() => _showingOriginalComments.add(comment.id)),
                                                    child: Text(_loc('show_original', langCode), style: const TextStyle(fontSize: 9, color: Colors.grey)),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              Text(displayText, style: const TextStyle(fontSize: 12.5, color: Color(0xFF14532D), fontWeight: FontWeight.w600)),
                                            ],
                                          ),
                                        ),
                                      ] else if (comment.text != null && comment.text!.isNotEmpty) ...[
                                        Text(comment.text!, style: const TextStyle(fontSize: 13, color: Colors.black87)),
                                      ],
                                      if (comment.voiceUrl != null && comment.voiceUrl!.isNotEmpty)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 8),
                                          child: Row(
                                            children: [
                                              IconButton(
                                                icon: Icon(_playingCommentId == comment.id ? Icons.stop_circle_rounded : Icons.play_circle_fill_rounded, color: const Color(0xFF1B6E3D)),
                                                onPressed: () => _playVoice(comment.id, comment.voiceUrl!),
                                              ),
                                              Text(_loc('play_voice_note', langCode), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF1B6E3D))),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                );
                              },
                            ),
                ],
              ),
            ),
          ),
          _buildCommentInput(langCode),
        ],
      ),
    );
  }

  Widget _buildMainPost(AppProvider provider, String langCode) {
    final hasImage = widget.post.photoUrls.isNotEmpty;
    final titleText = _isMainPostTranslated && _translatedMainPostTitle != null
        ? _translatedMainPostTitle!
        : (widget.post.title ?? '');
    final bodyText = _isMainPostTranslated && _translatedMainPostText != null
        ? _translatedMainPostText!
        : widget.post.questionText;

    return Container(
      padding: const EdgeInsets.all(16),
      color: const Color(0xFFE8F5EE).withOpacity(0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: const Color(0xFFE8F5EE),
                child: Text(widget.post.farmerAvatar, style: const TextStyle(fontSize: 18)),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.post.farmerName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  Text('${widget.post.locationShort} • ${widget.post.timeAgo}', style: const TextStyle(color: Colors.grey, fontSize: 10)),
                ],
              ),
              const Spacer(),
              // Translate main post
              if (_translatingMainPost)
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF1B6E3D)),
                )
              else
                InkWell(
                  onTap: () => _translateMainPost(provider.language),
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    child: Row(
                      children: [
                        const Icon(Icons.translate_rounded, size: 14, color: Color(0xFF1B6E3D)),
                        const SizedBox(width: 4),
                        Text(
                          _isMainPostTranslated
                              ? _loc('show_original', langCode)
                              : (_translatedMainPostText != null
                                  ? _loc('show_translation', langCode)
                                  : _loc('translate', langCode)),
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1B6E3D)),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              // TTS for main post
              IconButton(
                icon: Icon(_isPlayingTts ? Icons.stop_circle_outlined : Icons.volume_up_outlined, color: const Color(0xFF1B6E3D), size: 18),
                onPressed: _speakMainPost,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (titleText.isNotEmpty) ...[
            Text(titleText, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF1B6E3D))),
            const SizedBox(height: 6),
          ],
          if (_isMainPostTranslated) ...[
            Container(
              padding: const EdgeInsets.all(10),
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
                      const Icon(Icons.g_translate_rounded, size: 12, color: Color(0xFF15803D)),
                      const SizedBox(width: 4),
                      Text(
                        '🌐 ${provider.language.displayName.split('(').first.trim()}:',
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF15803D)),
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: () => setState(() => _isMainPostTranslated = false),
                        child: Text(_loc('show_original', langCode), style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(bodyText, style: const TextStyle(fontSize: 13.5, height: 1.35, color: Color(0xFF14532D), fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ] else ...[
            Text(bodyText, style: const TextStyle(fontSize: 14, height: 1.4, color: Colors.black87)),
          ],

          // Post image if present (Auto-sizes dynamically based on image; ZERO space if no image)
          if (hasImage) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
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
        ],
      ),
    );
  }

  Widget _buildCommentInput(String langCode) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -3))],
      ),
      child: SafeArea(
        child: Row(
          children: [
            IconButton(
              icon: Icon(_isRecording ? Icons.stop_circle_rounded : Icons.mic_rounded, color: _isRecording ? Colors.red : const Color(0xFF1B6E3D)),
              onPressed: _isRecording ? _stopRecording : _startRecording,
            ),
            Expanded(
              child: _recordedPath != null
                  ? Row(
                      children: [
                        const Icon(Icons.audiotrack_rounded, color: Color(0xFF1B6E3D)),
                        const SizedBox(width: 8),
                        Text(_loc('voice_ready', langCode), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF1B6E3D))),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.cancel_rounded, color: Colors.red),
                          onPressed: () => setState(() => _recordedPath = null),
                        )
                      ],
                    )
                  : TextField(
                      controller: _commentController,
                      decoration: InputDecoration(
                        hintText: _loc('share_advice_hint', langCode),
                        hintStyle: const TextStyle(fontSize: 13),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        filled: true,
                        fillColor: const Color(0xFFF3F6F3),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                      ),
                    ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _addComment,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(color: Color(0xFF1B6E3D), shape: BoxShape.circle),
                child: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerComments() {
    return Column(
      children: List.generate(3, (idx) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          padding: const EdgeInsets.all(12),
          height: 80,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.withOpacity(0.1)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(width: 28, height: 28, decoration: BoxDecoration(color: Colors.grey.withOpacity(0.2), shape: BoxShape.circle)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(width: 100, height: 10, color: Colors.grey.withOpacity(0.2)),
                    const SizedBox(height: 8),
                    Container(width: double.infinity, height: 8, color: Colors.grey.withOpacity(0.2)),
                    const SizedBox(height: 4),
                    Container(width: 150, height: 8, color: Colors.grey.withOpacity(0.2)),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildEmptyComments(String langCode) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(_loc('no_advice_yet', langCode), style: const TextStyle(color: Colors.grey, fontSize: 13)),
      ),
    );
  }
}
