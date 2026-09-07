import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/community_models.dart';
import '../services/community_service.dart';
import '../utils/app_provider.dart';
import '../widgets/community_post_card.dart';

class CommunityBookmarksScreen extends StatefulWidget {
  const CommunityBookmarksScreen({super.key});

  @override
  State<CommunityBookmarksScreen> createState() => _CommunityBookmarksScreenState();
}

class _CommunityBookmarksScreenState extends State<CommunityBookmarksScreen> {
  bool _isLoading = true;
  List<CommunityPost> _bookmarks = [];

  @override
  void initState() {
    super.initState();
    _loadBookmarks();
  }

  Future<void> _loadBookmarks() async {
    setState(() => _isLoading = true);
    final provider = context.read<AppProvider>();
    final userId = provider.currentUser?.id;
    if (userId == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final posts = await CommunityService().fetchBookmarks(userId);
      setState(() {
        _bookmarks = posts;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading bookmarks: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Discussions', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1B6E3D),
        foregroundColor: Colors.white,
      ),
      backgroundColor: const Color(0xFFF3F6F3),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF1B6E3D)))
          : _bookmarks.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: _bookmarks.length,
                  itemBuilder: (context, index) {
                    final post = _bookmarks[index];
                    return CommunityPostCard(
                      post: post,
                      onToggleBookmark: _loadBookmarks, // Refresh when unbookmarked
                      onDelete: _loadBookmarks,
                    );
                  },
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Color(0xFFE8F5EE),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.bookmark_outline_rounded, size: 48, color: Color(0xFF1B6E3D)),
            ),
            const SizedBox(height: 24),
            const Text(
              'No Saved Discussions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1A)),
            ),
            const SizedBox(height: 8),
            const Text(
              'Bookmark discussions that you find helpful or want to read later. They will appear here even when you are offline.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 13, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
