import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/community_models.dart';
import '../utils/app_provider.dart';
import '../services/community_service.dart';
import '../widgets/community_post_card.dart';
import 'create_community_post_screen.dart';
import 'community_crop_health_map.dart';
import 'community_bookmarks_screen.dart';

class RythuSangamScreen extends StatefulWidget {
  const RythuSangamScreen({super.key});

  @override
  State<RythuSangamScreen> createState() => _RythuSangamScreenState();
}

class _RythuSangamScreenState extends State<RythuSangamScreen> with TickerProviderStateMixin {
  bool _isLoading = true;
  bool _isLoadingMore = false;
  List<CommunityPost> _posts = [];
  List<String> _trendingChips = [];
  List<GovernmentAnnouncement> _announcements = [];
  CommunityAiSummary? _aiSummary;
  Map<String, dynamic>? _diseaseAlert;

  // Realtime subscription
  RealtimeChannel? _feedChannel;

  // Pagination
  int _offset = 0;
  final int _limit = 10;
  bool _hasMore = true;
  final ScrollController _scrollController = ScrollController();

  // Filters
  String _selectedTab = 'nearby'; // 'nearby', 'district', 'crop', 'help', 'weather', 'market', 'government', 'tips', 'success', 'india'
  String _searchQuery = '';
  final TextEditingController _searchCtrl = TextEditingController();

  String _loc(String key, String langCode) {
    switch (key) {
      case 'rythu_sangam':
        switch (langCode) {
          case 'te': return 'రైతు సంఘం';
          case 'hi': return 'किसान समुदाय';
          case 'kn': return 'ರೈತ ಸಂಘ';
          case 'ta': return 'விவசாயிகள் சங்கம்';
          case 'mr': return 'शेतकरी संघ';
          default: return 'Rythu Sangam';
        }
      case 'crop_health_map':
        switch (langCode) {
          case 'te': return 'పంట ఆరోగ్య మ్యాప్';
          case 'hi': return 'फसल स्वास्थ्य नक्शा';
          default: return 'Crop Health Map';
        }
      case 'bookmarks':
        switch (langCode) {
          case 'te': return 'బుక్‌మార్క్‌లు';
          case 'hi': return 'बुकमार्क';
          default: return 'Bookmarks';
        }
      case 'search_hint':
        switch (langCode) {
          case 'te': return 'పంట, వ్యాధి, స్థానం, సలహాలు శోధించండి...';
          case 'hi': return 'फसल, रोग, स्थान, विशेषज्ञ सलाह खोजें...';
          case 'kn': return 'ಬೆಳೆ, ರೋಗ, ಸ್ಥಳ, ಸಲಹೆ ಹುಡುಕಿ...';
          case 'ta': return 'பயிர், நோய், இடம், ஆலோசனைகளைத் தேடுங்கள்...';
          case 'mr': return 'पीक, रोग, ठिकाण, तज्ञांचा सल्ला शोधा...';
          default: return 'Search crop, disease, location, expert advice...';
        }
      case 'tab_nearby':
        switch (langCode) {
          case 'te': return 'సమీపంలో';
          case 'hi': return 'आसपास';
          case 'kn': return 'ಹತ್ತಿರದ';
          case 'ta': return 'அருகில்';
          case 'mr': return 'जवळ';
          default: return 'Nearby';
        }
      case 'tab_remedies':
        switch (langCode) {
          case 'te': return 'నివారణలు & వ్యాధులు';
          case 'hi': return 'उपचार और रोग';
          case 'kn': return 'ಪರಿಹಾರ ಮತ್ತು ರೋಗಗಳು';
          case 'ta': return 'தீர்வுகள் & நோய்கள்';
          case 'mr': return 'उपाय व रोग';
          default: return 'Remedies & Diseases';
        }
      case 'tab_weather':
        switch (langCode) {
          case 'te': return 'వాతావరణం';
          case 'hi': return 'मौसम';
          case 'kn': return 'ಹವಾಮಾನ';
          case 'ta': return 'வானிலை';
          case 'mr': return 'हवामान';
          default: return 'Weather';
        }
      case 'tab_market':
        switch (langCode) {
          case 'te': return 'మార్కెట్ ధరలు';
          case 'hi': return 'मंडी भाव';
          case 'kn': return 'ಮಾರುಕಟ್ಟೆ ಬೆಲೆ';
          case 'ta': return 'சந்தை விலைகள்';
          case 'mr': return 'बाजार भाव';
          default: return 'Market Prices';
        }
      case 'tab_government':
        switch (langCode) {
          case 'te': return 'ప్రభుత్వ పథకాలు';
          case 'hi': return 'सरकारी योजनाएं';
          case 'kn': return 'ಸರ್ಕಾರಿ ಯೋಜನೆಗಳು';
          case 'ta': return 'அரசு திட்டங்கள்';
          case 'mr': return 'शासकीय योजना';
          default: return 'Government';
        }
      case 'tab_india':
        switch (langCode) {
          case 'te': return 'అఖిల భారతం';
          case 'hi': return 'अखिल भारत';
          case 'kn': return 'ಅಖಿಲ ಭಾರತ';
          case 'ta': return 'அகில இந்தியா';
          case 'mr': return 'संपूर्ण भारत';
          default: return 'All India';
        }
      case 'help_needed_nearby':
        switch (langCode) {
          case 'te': return 'సమీపంలో సహాయం కావాలి';
          case 'hi': return 'आसपास सहायता चाहिए';
          case 'kn': return 'ಹತ್ತಿರದಲ್ಲಿ ಸಹಾಯ ಬೇಕಾಗಿದೆ';
          case 'ta': return 'அருகில் உதவி தேவை';
          case 'mr': return 'जवळपास मदत हवी आहे';
          default: return 'Help Needed Nearby';
        }
      case 'recent_discussions':
        switch (langCode) {
          case 'te': return 'ఇటీవలి చర్చలు';
          case 'hi': return 'हाल की चर्चाएं';
          case 'kn': return 'ಇತ್ತೀಚಿನ ಚರ್ಚೆಗಳು';
          case 'ta': return 'சமீபத்திய விவாதங்கள்';
          case 'mr': return 'नुकतीच झालेली चर्चा';
          default: return 'Recent Discussions';
        }
      case 'posts':
        switch (langCode) {
          case 'te': return 'పోస్టులు';
          case 'hi': return 'पोस्ट';
          case 'kn': return 'ಪೋಸ್ಟ್‌ಗಳು';
          case 'ta': return 'பதிவுகள்';
          case 'mr': return 'पोस्ट';
          default: return 'posts';
        }
      case 'ask_community':
        switch (langCode) {
          case 'te': return 'సందేహం అడగండి';
          case 'hi': return 'समुदाय से पूछें';
          case 'kn': return 'ಸಮುದಾಯವನ್ನು ಕೇಳಿ';
          case 'ta': return 'சமூகத்திடம் கேளுங்கள்';
          case 'mr': return 'समुदायाला विचारा';
          default: return 'Ask Community';
        }
      case 'district_disease_alert':
        switch (langCode) {
          case 'te': return 'జిల్లా వ్యాధి హెచ్చరిక';
          case 'hi': return 'जिला रोग चेतावनी';
          default: return 'District Disease Alert';
        }
      case 'cases_increasing':
        switch (langCode) {
          case 'te': return 'కేసులు పెరుగుతున్నాయి';
          case 'hi': return 'मामले बढ़ रहे हैं';
          default: return 'cases are increasing in';
        }
      case 'recent_reports':
        switch (langCode) {
          case 'te': return 'ఇటీవలి నివేదికలు';
          case 'hi': return 'हालिया रिपोर्ट';
          default: return 'recent reports';
        }
      case 'govt_notices':
        switch (langCode) {
          case 'te': return 'ప్రభుత్వ & అధికారిక ప్రకటనలు';
          case 'hi': return 'सरकारी और आधिकारिक सूचनाएं';
          default: return 'Government & Official Notices';
        }
      case 'ai_highlights_title':
        switch (langCode) {
          case 'te': return 'ఈనాటి సంఘ ముఖ్యాంశాలు';
          case 'hi': return 'आज के समुदाय की मुख्य बातें';
          default: return "Today's Community Highlights";
        }
      case 'trending_keywords':
        switch (langCode) {
          case 'te': return '🔥 ప్రాచుర్యంలో ఉన్న అంశాలు';
          case 'hi': return '🔥 ट्रेंडिंग विषय';
          default: return '🔥 Trending Keywords';
        }
      case 'no_matching_discussions':
        switch (langCode) {
          case 'te': return 'చర్చలు ఏవీ సరిపోలలేదు';
          case 'hi': return 'कोई मेल खाने वाली चर्चा नहीं मिली';
          default: return 'No Matching Discussions';
        }
      case 'no_posts_yet':
        switch (langCode) {
          case 'te': return 'ఇంకా పోస్ట్‌లు ఏవీ లేవు';
          case 'hi': return 'अभी कोई सामुदायिक पोस्ट नहीं है';
          default: return 'No Community Posts Yet';
        }
      case 'start_first_discussion':
        switch (langCode) {
          case 'te': return 'మొదటి చర్చను ప్రారంభించండి! తోటి రైతులతో పంట సమాచారం, వ్యాధి ప్రశ్నలు లేదా సాగు సలహాలను పంచుకోండి.';
          case 'hi': return 'पहली चर्चा शुरू करें! अन्य किसानों के साथ फसल की जानकारी, रोग संबंधी प्रश्न या खेती की सलाह साझा करें।';
          default: return 'Start the first discussion! Share crop updates, disease queries, or farming advice with other farmers.';
        }
      case 'could_not_find':
        switch (langCode) {
          case 'te': return 'సంబంధిత చర్చలు ఏవీ లభించలేదు. మరొక పదం ప్రయత్నించండి.';
          case 'hi': return 'के लिए कोई चर्चा नहीं मिली। दूसरा शब्द आज़माएं।';
          default: return 'We couldn\'t find any discussions. Try another keyword.';
        }
      default:
        return key;
    }
  }

  List<Map<String, String>> get _tabs {
    final provider = context.read<AppProvider>();
    final user = provider.currentUser;
    final lang = provider.langCode;
    return [
      {'id': 'nearby', 'name': '📍 ${_loc('tab_nearby', lang)}'},
      if (user?.village != null && user!.village!.trim().isNotEmpty)
        {'id': 'village', 'name': '🏡 ${user.village}'},
      if (user?.mandal != null && user!.mandal!.trim().isNotEmpty)
        {'id': 'mandal', 'name': '🚜 ${user.mandal}'},
      if (user?.district != null && user!.district!.trim().isNotEmpty)
        {'id': 'district', 'name': '🚜 ${user.district}'},
      if (user?.primaryCrop != null && user!.primaryCrop!.trim().isNotEmpty && user.primaryCrop != 'General')
        {'id': 'crop_${user.primaryCrop!.toLowerCase()}', 'name': '🌾 ${user.primaryCrop}'},
      if (user?.secondaryCrop != null && user!.secondaryCrop!.trim().isNotEmpty && user.secondaryCrop != 'General')
        {'id': 'crop_${user.secondaryCrop!.toLowerCase()}', 'name': '🌾 ${user.secondaryCrop}'},
      {'id': 'remedies', 'name': '🛡️ ${_loc('tab_remedies', lang)}'},
      {'id': 'weather', 'name': '☁️ ${_loc('tab_weather', lang)}'},
      {'id': 'market', 'name': '💰 ${_loc('tab_market', lang)}'},
      {'id': 'government', 'name': '🏛️ ${_loc('tab_government', lang)}'},
      {'id': 'india', 'name': '🇮🇳 ${_loc('tab_india', lang)}'},
    ];
  }

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    _subscribeToRealtimeFeed();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _feedChannel?.unsubscribe();
    _scrollController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);
    _offset = 0;
    _hasMore = true;

    final provider = context.read<AppProvider>();
    final user = provider.currentUser;

    try {
      final futures = await Future.wait([
        CommunityService().fetchPosts(tabType: _selectedTab, user: user, limit: _limit, offset: _offset),
        CommunityService().fetchTrendingChips(),
        CommunityService().fetchGovernmentAnnouncements(),
        CommunityService().fetchCommunitySummary(),
        CommunityService().fetchDiseaseAlert(user?.district),
      ]);

      setState(() {
        _posts = futures[0] as List<CommunityPost>;
        _trendingChips = futures[1] as List<String>;
        _announcements = futures[2] as List<GovernmentAnnouncement>;
        _aiSummary = futures[3] as CommunityAiSummary?;
        _diseaseAlert = futures[4] as Map<String, dynamic>?;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading initial Rythu Sangam data: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadMorePosts() async {
    if (_isLoadingMore || !_hasMore) return;
    setState(() => _isLoadingMore = true);

    _offset += _limit;
    final provider = context.read<AppProvider>();
    final user = provider.currentUser;

    try {
      final morePosts = await CommunityService().fetchPosts(
        tabType: _selectedTab,
        user: user,
        searchQuery: _searchQuery.isNotEmpty ? _searchQuery : null,
        limit: _limit,
        offset: _offset,
      );

      setState(() {
        if (morePosts.isEmpty) {
          _hasMore = false;
        } else {
          _posts.addAll(morePosts);
        }
        _isLoadingMore = false;
      });
    } catch (e) {
      debugPrint('Error loading more posts: $e');
      setState(() => _isLoadingMore = false);
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      _loadMorePosts();
    }
  }

  void _subscribeToRealtimeFeed() {
    _feedChannel = CommunityService().subscribeToFeed(
      onPostInsert: (newPost) {
        if (mounted) {
          setState(() {
            _posts.insert(0, newPost);
          });
        }
      },
      onPostUpdate: (updatedPost) {
        if (mounted) {
          setState(() {
            final idx = _posts.indexWhere((p) => p.id == updatedPost.id);
            if (idx != -1) {
              _posts[idx] = updatedPost;
            }
          });
        }
      },
      onPostDelete: (deletedId) {
        if (mounted) {
          setState(() {
            _posts.removeWhere((p) => p.id == deletedId);
          });
        }
      },
    );
  }

  void _onTabSelected(String tabId) {
    setState(() {
      _selectedTab = tabId;
      _isLoading = true;
    });
    _loadInitialData();
  }

  void _performSearch(String query) {
    setState(() {
      _searchQuery = query;
      _isLoading = true;
    });
    _loadInitialData();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    final langCode = provider.langCode;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F6F3),
      appBar: AppBar(
        title: Text(_loc('rythu_sangam', langCode), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF1B6E3D),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.map_outlined, color: Colors.white),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CommunityCropHealthMap())),
            tooltip: _loc('crop_health_map', langCode),
          ),
          IconButton(
            icon: const Icon(Icons.bookmark_outline_rounded, color: Colors.white),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CommunityBookmarksScreen())),
            tooltip: _loc('bookmarks', langCode),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadInitialData,
        color: const Color(0xFF1B6E3D),
        child: Column(
          children: [
            _buildSearchAndFilters(langCode),
            Expanded(
              child: _isLoading
                  ? _buildShimmerFeed()
                  : CustomScrollView(
                      controller: _scrollController,
                      slivers: [
                        if (_diseaseAlert != null)
                          SliverToBoxAdapter(child: _buildDiseaseAlertBanner(langCode)),
                        if (_announcements.isNotEmpty)
                          SliverToBoxAdapter(child: _buildGovernmentUpdates(langCode)),
                        if (_aiSummary != null && _searchQuery.isEmpty)
                          SliverToBoxAdapter(child: _buildAiHighlightsCard(langCode)),
                        if (_trendingChips.isNotEmpty)
                          SliverToBoxAdapter(child: _buildTrendingSection(langCode)),
                        
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                            child: Row(
                              children: [
                                Text(
                                  _selectedTab == 'nearby' ? _loc('help_needed_nearby', langCode) : _loc('recent_discussions', langCode),
                                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF1A2E1A)),
                                ),
                                const Spacer(),
                                if (_posts.isNotEmpty)
                                  Text(
                                    '${_posts.length} ${_loc('posts', langCode)}',
                                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                                  ),
                              ],
                            ),
                          ),
                        ),

                        _posts.isEmpty
                            ? SliverFillRemaining(
                                hasScrollBody: false,
                                child: _buildEmptyState(langCode),
                              )
                            : SliverList(
                                delegate: SliverChildBuilderDelegate(
                                  (context, index) {
                                    final post = _posts[index];
                                    return CommunityPostCard(
                                      post: post,
                                      onDelete: () => setState(() => _posts.removeAt(index)),
                                    );
                                  },
                                  childCount: _posts.length,
                                ),
                              ),
                        if (_isLoadingMore)
                          const SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 24),
                              child: Center(child: CircularProgressIndicator(color: Color(0xFF1B6E3D))),
                            ),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CreateCommunityPostScreen()),
        ),
        backgroundColor: const Color(0xFF1B6E3D),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_comment_rounded),
        label: Text(_loc('ask_community', langCode), style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildSearchAndFilters(String langCode) {
    return Container(
      color: const Color(0xFF1B6E3D),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _searchCtrl,
              onSubmitted: _performSearch,
              decoration: InputDecoration(
                hintText: _loc('search_hint', langCode),
                prefixIcon: const Icon(Icons.search_rounded, color: Colors.grey),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.grey),
                        onPressed: () {
                          _searchCtrl.clear();
                          _performSearch('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ),
          Container(
            height: 48,
            color: Colors.white,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: _tabs.length,
              itemBuilder: (ctx, index) {
                final tab = _tabs[index];
                final isSelected = tab['id'] == _selectedTab;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(tab['name']!),
                    selected: isSelected,
                    onSelected: (_) => _onTabSelected(tab['id']!),
                    selectedColor: const Color(0xFFE8F5EE),
                    backgroundColor: const Color(0xFFF3F6F3),
                    labelStyle: TextStyle(
                      color: isSelected ? const Color(0xFF1B6E3D) : Colors.black87,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 12,
                    ),
                    checkmarkColor: const Color(0xFF1B6E3D),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide.none),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiseaseAlertBanner(String langCode) {
    final alert = _diseaseAlert!;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.shade300, width: 1),
      ),
      child: Row(
        children: [
          const Text('⚠️', style: TextStyle(fontSize: 22)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_loc('district_disease_alert', langCode), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.deepOrange)),
                const SizedBox(height: 2),
                Text(
                  '${alert['disease']} ${_loc('cases_increasing', langCode)} ${alert['district']}. ${alert['count']} ${_loc('recent_reports', langCode)}.',
                  style: const TextStyle(fontSize: 11, color: Colors.black87),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGovernmentUpdates(String langCode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Text(_loc('govt_notices', langCode), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey)),
        ),
        SizedBox(
          height: 110,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: _announcements.length,
            itemBuilder: (ctx, idx) {
              final ann = _announcements[idx];
              Color tagColor = Colors.blue;
              if (ann.category == 'Alert') tagColor = Colors.red;
              if (ann.category == 'Weather') tagColor = Colors.orange;

              return Container(
                width: 280,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.withOpacity(0.15)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(color: tagColor.withOpacity(0.12), borderRadius: BorderRadius.circular(4)),
                          child: Text(ann.category, style: TextStyle(color: tagColor, fontSize: 8, fontWeight: FontWeight.bold)),
                        ),
                        const Spacer(),
                        Text(_loc('admin_notice', langCode), style: const TextStyle(color: Colors.grey, fontSize: 8, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(ann.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF1B6E3D)), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text(ann.body, style: const TextStyle(fontSize: 10, color: Colors.black87), maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAiHighlightsCard(String langCode) {
    final summary = _aiSummary!;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 1,
      color: const Color(0xFFE8F5EE),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.insights_rounded, color: Color(0xFF1B6E3D), size: 18),
                const SizedBox(width: 8),
                Text(
                  _loc('ai_highlights_title', langCode),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1B6E3D)),
                ),
                const Spacer(),
                Text(
                  summary.createdAt.toString().split(' ').first,
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              summary.summary,
              style: const TextStyle(fontSize: 12, height: 1.4, color: Colors.black87),
            ),
            if (summary.highlights.isNotEmpty) ...[
              const SizedBox(height: 8),
              ...summary.highlights.map((h) => Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• ', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1B6E3D))),
                        Expanded(child: Text(h, style: const TextStyle(fontSize: 11, color: Colors.black54))),
                      ],
                    ),
                  )),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTrendingSection(String langCode) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_loc('trending_keywords', langCode), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF1B6E3D))),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: _trendingChips.map((keyword) {
              return ActionChip(
                label: Text('#$keyword'),
                onPressed: () => _performSearch(keyword),
                backgroundColor: const Color(0xFFF3F6F3),
                labelStyle: const TextStyle(fontSize: 11, color: Colors.black87),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide.none),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String langCode) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(color: Color(0xFFE8F5EE), shape: BoxShape.circle),
              child: const Icon(Icons.chat_bubble_outline_rounded, size: 48, color: Color(0xFF1B6E3D)),
            ),
            const SizedBox(height: 24),
            Text(
              _searchQuery.isNotEmpty ? _loc('no_matching_discussions', langCode) : _loc('no_posts_yet', langCode),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1A)),
            ),
            const SizedBox(height: 8),
            Text(
              _searchQuery.isNotEmpty
                  ? '${_loc('could_not_find', langCode)} "$_searchQuery"'
                  : _loc('start_first_discussion', langCode),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, fontSize: 13, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerFeed() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: 4,
      itemBuilder: (ctx, idx) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: const EdgeInsets.all(16),
          height: 180,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.withOpacity(0.1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(width: 36, height: 36, decoration: BoxDecoration(color: Colors.grey.withOpacity(0.2), shape: BoxShape.circle)),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(width: 80, height: 8, color: Colors.grey.withOpacity(0.2)),
                      const SizedBox(height: 4),
                      Container(width: 120, height: 8, color: Colors.grey.withOpacity(0.2)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(width: double.infinity, height: 10, color: Colors.grey.withOpacity(0.2)),
              const SizedBox(height: 6),
              Container(width: 250, height: 10, color: Colors.grey.withOpacity(0.2)),
              const Spacer(),
              Row(
                children: [
                  Container(width: 50, height: 20, decoration: BoxDecoration(color: Colors.grey.withOpacity(0.2), borderRadius: BorderRadius.circular(8))),
                  const SizedBox(width: 16),
                  Container(width: 50, height: 20, decoration: BoxDecoration(color: Colors.grey.withOpacity(0.2), borderRadius: BorderRadius.circular(8))),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
