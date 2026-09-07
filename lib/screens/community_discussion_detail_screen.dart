import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/community_models.dart';
import '../data/translations.dart';
import '../utils/app_provider.dart';
import '../services/community_service.dart';
import '../services/voice_service.dart';
import '../widgets/voice_player_widget.dart';
import '../theme/app_theme.dart';

class CommunityDiscussionDetailScreen extends StatefulWidget {
  final CommunityPost post;

  const CommunityDiscussionDetailScreen({super.key, required this.post});

  @override
  State<CommunityDiscussionDetailScreen> createState() => _CommunityDiscussionDetailScreenState();
}

class _CommunityDiscussionDetailScreenState extends State<CommunityDiscussionDetailScreen> {
  late CommunityPost _post;
  List<CommunityComment> _comments = [];
  bool _isLoading = true;
  final _replyCtrl = TextEditingController();
  bool _isSending = false;
  bool _isVoiceRecording = false;
  String? _voiceTranscript;

  String? _aiSummary;
  bool _isSummarizing = false;
  String? _translatedText;

  @override
  void initState() {
    super.initState();
    _post = widget.post;
    _loadComments();
  }

  @override
  void dispose() {
    _replyCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadComments() async {
    setState(() => _isLoading = true);
    final comments = await CommunityService().fetchComments(_post.id);
    if (mounted) {
      setState(() {
        _comments = comments;
        _isLoading = false;
      });
    }
  }

  Future<void> _sendReply() async {
    final text = _replyCtrl.text.trim();
    if (text.isEmpty && _voiceTranscript == null) return;

    setState(() => _isSending = true);
    try {
      final provider = context.read<AppProvider>();
      final user = provider.currentUser;
      if (user == null) return;

      final comment = await CommunityService().addComment(
        postId: _post.id,
        user: user,
        text: text.isNotEmpty ? text : _voiceTranscript,
        voiceDuration: 5,
        voiceTranscript: _voiceTranscript,
      );

      if (comment != null && mounted) {
        _replyCtrl.clear();
        _voiceTranscript = null;
        _loadComments();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to post reply: $e')));
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  void _toggleVoiceRecording() {
    final provider = context.read<AppProvider>();
    final voice = VoiceService();

    if (_isVoiceRecording) {
      voice.stopListening();
      setState(() => _isVoiceRecording = false);
    } else {
      setState(() => _isVoiceRecording = true);
      voice.startListening(
        onResult: (text) {
          if (mounted) {
            setState(() {
              _voiceTranscript = text;
              if (_replyCtrl.text.isEmpty) _replyCtrl.text = text;
            });
          }
        },
        language: provider.language,
      );
    }
  }

  Future<void> _markSolution(String commentId) async {
    final success = await CommunityService().markBestSolution(_post.id, commentId);
    if (success && mounted) {
      setState(() {
        _post = CommunityPost(
          id: _post.id,
          userId: _post.userId,
          farmerName: _post.farmerName,
          farmerAvatar: _post.farmerAvatar,
          village: _post.village,
          mandal: _post.mandal,
          district: _post.district,
          state: _post.state,
          crop: _post.crop,
          title: _post.title,
          questionText: _post.questionText,
          photoUrls: _post.photoUrls,
          voiceUrl: _post.voiceUrl,
          voiceDuration: _post.voiceDuration,
          voiceTranscript: _post.voiceTranscript,
          solvedCommentId: commentId,
          isSolved: true,
          helpfulCount: _post.helpfulCount,
          repliesCount: _post.repliesCount,
          createdAt: _post.createdAt,
          updatedAt: DateTime.now(),
        );
      });
      _loadComments();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Marked as Best Solution! ✅'), backgroundColor: Colors.green),
      );
    }
  }

  Future<void> _generateAiSummary() async {
    if (_comments.isEmpty) return;
    setState(() => _isSummarizing = true);
    final summary = await CommunityService().summarizeThread(_post, _comments);
    if (mounted) {
      setState(() {
        _aiSummary = summary ?? 'Could not generate summary at this time.';
        _isSummarizing = false;
      });
    }
  }

  Future<void> _translateComment(CommunityComment comment) async {
    final lang = context.read<AppProvider>().language.displayName;
    final textToTranslate = comment.text ?? comment.voiceTranscript ?? '';
    if (textToTranslate.isEmpty) return;

    final translation = await CommunityService().translateText(textToTranslate, lang);
    if (mounted && translation != null) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('🌐 Translation ($lang)'),
          content: Text(translation, style: const TextStyle(fontSize: 14, height: 1.4)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = context.watch<AppProvider>().currentUser?.id;
    final isAuthor = currentUserId != null && currentUserId == _post.userId;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F4),
      appBar: AppBar(
        title: const Text('Discussion Thread', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF1B5E20),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.psychology_rounded, color: Colors.amberAccent),
            tooltip: 'AI Thread Summary',
            onPressed: _generateAiSummary,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Post header detail card
                  _buildPostDetailCard(),
                  const SizedBox(height: 16),

                  // AI Summary container (if generated)
                  if (_isSummarizing || _aiSummary != null) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.amber.shade300),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.auto_awesome_rounded, color: Colors.amber, size: 20),
                              const SizedBox(width: 8),
                              const Text('AGROKSHA AI Discussion Summary', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.brown)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _isSummarizing
                              ? const Row(children: [SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.amber)), SizedBox(width: 10), Text('Summarizing thread solution...')])
                              : Text(_aiSummary!, style: const TextStyle(fontSize: 13, height: 1.4, color: Colors.black87)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Replies header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Discussion Replies (${_comments.length})',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1B5E20)),
                      ),
                      if (_comments.isEmpty) const Text('Be the first to help!', style: TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Comments list
                  if (_isLoading)
                    const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator(color: Color(0xFF1B5E20))))
                  else if (_comments.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(24),
                      width: double.infinity,
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                      child: const Column(
                        children: [
                          Icon(Icons.chat_rounded, size: 40, color: Colors.grey),
                          SizedBox(height: 8),
                          Text('No replies yet.', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                          Text('Share your knowledge to help your fellow farmer.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _comments.length,
                      itemBuilder: (context, index) {
                        final comment = _comments[index];
                        return _buildCommentCard(comment, isAuthor);
                      },
                    ),
                ],
              ),
            ),
          ),

          // Reply Input Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -2))],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(_isVoiceRecording ? Icons.stop_circle_rounded : Icons.mic_rounded, color: _isVoiceRecording ? Colors.red : const Color(0xFF1B5E20)),
                    onPressed: _toggleVoiceRecording,
                  ),
                  Expanded(
                    child: TextField(
                      controller: _replyCtrl,
                      decoration: InputDecoration(
                        hintText: _isVoiceRecording ? 'Listening...' : 'Write your helpful solution...',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _isSending ? null : _sendReply,
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(color: Color(0xFF1B5E20), shape: BoxShape.circle),
                      child: _isSending
                          ? const Center(child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)))
                          : const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostDetailCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _post.isSolved ? Colors.green.shade400 : Colors.transparent, width: _post.isSolved ? 2 : 0),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(_post.farmerAvatar, style: const TextStyle(fontSize: 28)),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_post.farmerName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  Text('${_post.locationShort} • ${_post.timeAgo}', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                ],
              ),
              const Spacer(),
              if (_post.isSolved)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.green.shade100, borderRadius: BorderRadius.circular(12)),
                  child: const Text('✅ SOLVED', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.green)),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(_post.questionText, style: const TextStyle(fontSize: 15, height: 1.4, color: Colors.black87)),
          if (_post.voiceUrl != null || (_post.voiceTranscript != null && _post.voiceTranscript!.isNotEmpty)) ...[
            const SizedBox(height: 12),
            VoicePlayerWidget(audioUrl: _post.voiceUrl, transcript: _post.voiceTranscript, durationSeconds: _post.voiceDuration),
          ],
          if (_post.photoUrls.isNotEmpty) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(_post.photoUrls.first, height: 200, width: double.infinity, fit: BoxFit.cover),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCommentCard(CommunityComment comment, bool isPostAuthor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: comment.isSolution ? Colors.green.shade50 : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: comment.isSolution ? Colors.green.shade300 : Colors.transparent, width: comment.isSolution ? 1.5 : 0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(comment.farmerAvatar, style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 8),
              Text(comment.farmerName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(width: 6),
              if (comment.isSolution)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: Colors.green.shade600, borderRadius: BorderRadius.circular(8)),
                  child: const Text('BEST SOLUTION ✅', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.g_translate_rounded, size: 18, color: Colors.grey),
                onPressed: () => _translateComment(comment),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (comment.text != null && comment.text!.isNotEmpty)
            Text(comment.text!, style: const TextStyle(fontSize: 14, height: 1.3, color: Colors.black87)),
          if (comment.voiceUrl != null || (comment.voiceTranscript != null && comment.voiceTranscript!.isNotEmpty)) ...[
            const SizedBox(height: 8),
            VoicePlayerWidget(audioUrl: comment.voiceUrl, transcript: comment.voiceTranscript, durationSeconds: comment.voiceDuration),
          ],
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(comment.timeAgo, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
              if (isPostAuthor && !comment.isSolution)
                TextButton.icon(
                  onPressed: () => _markSolution(comment.id),
                  icon: const Icon(Icons.check_circle_outline_rounded, size: 16, color: Colors.green),
                  label: const Text('Mark Solution', style: TextStyle(fontSize: 12, color: Colors.green, fontWeight: FontWeight.bold)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
