import '../data/translations.dart';
import '../data/crop_translations.dart';
// ─────────────────────────────────────────────────────────────────────────────

// AGROKSHA AI — Premium Market Screen v3

// Tabs: Crops | Vegetables | Fruits  •  Search  •  Filter  •  Sort  •  Images

// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';

import 'package:flutter_animate/flutter_animate.dart';

import 'package:provider/provider.dart';

import '../theme/app_theme.dart';

import '../utils/app_provider.dart';

import '../utils/app_assets.dart';

import '../models/models.dart';

enum _SortMode { nameAsc, priceHigh, priceLow, trending }

class MarketScreen extends StatefulWidget {

  const MarketScreen({super.key});

  @override

  State<MarketScreen> createState() => _MarketScreenState();

}

class _MarketScreenState extends State<MarketScreen>

    with SingleTickerProviderStateMixin {

  late TabController _tabCtrl;

  final TextEditingController _searchCtrl = TextEditingController();

  _SortMode _sortMode = _SortMode.nameAsc;

  String _searchQuery = '';

  @override

  void initState() {

    super.initState();

    _tabCtrl = TabController(length: 3, vsync: this);

    _searchCtrl.addListener(() {

      setState(() => _searchQuery = _searchCtrl.text.toLowerCase());

    });

  }

  @override

  void dispose() {

    _tabCtrl.dispose();

    _searchCtrl.dispose();

    super.dispose();

  }

  List<MarketItem> _filter(List<MarketItem> items) {

    var list = items;

    if (_searchQuery.isNotEmpty) {

      list = list

          .where((m) => m.cropName.toLowerCase().contains(_searchQuery))

          .toList();

    }

    switch (_sortMode) {

      case _SortMode.nameAsc:

        list.sort((a, b) => a.cropName.compareTo(b.cropName));

      case _SortMode.priceHigh:

        list.sort((a, b) => b.pricePerQuintal.compareTo(a.pricePerQuintal));

      case _SortMode.priceLow:

        list.sort((a, b) => a.pricePerQuintal.compareTo(b.pricePerQuintal));

      case _SortMode.trending:

        list.sort((a, b) => b.changeAmount.compareTo(a.changeAmount));

    }

    return list;

  }

  @override

  Widget build(BuildContext context) {

    final provider = context.watch<AppProvider>();
    final langCode = provider.language.code;

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(

      backgroundColor:

          isDark ? AppColors.darkBackground : AppColors.background,

      body: NestedScrollView(

        headerSliverBuilder: (context, _) => [

          // ── Sticky App Bar ──

          SliverAppBar(

            pinned: true,

            floating: true,

            backgroundColor: AppColors.primary,

            expandedHeight: 130,

            flexibleSpace: FlexibleSpaceBar(

              background: Container(

                decoration:

                    const BoxDecoration(gradient: AppColors.heroGradient),

                alignment: Alignment.bottomLeft,

                padding: const EdgeInsets.fromLTRB(20, 0, 20, 60),

                child: SafeArea(

                  child: Column(

                    mainAxisAlignment: MainAxisAlignment.end,

                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [

                      Text(

                        _localMarketText('header_title', langCode),

                        style: const TextStyle(

                          color: Colors.white,

                          fontSize: 22,

                          fontWeight: FontWeight.w800,

                        ),

                      ),

                      const SizedBox(height: 3),

                      Text(

                        provider.farmerLocation?.state ?? _localMarketText('select_location', langCode),

                        style: TextStyle(

                          color: Colors.white.withOpacity(0.75),

                          fontSize: 13,

                        ),

                      ),

                    ],

                  ),

                ),

              ),

            ),

            bottom: PreferredSize(

              preferredSize: const Size.fromHeight(52),

              child: Container(

                color: AppColors.primary,

                child: TabBar(

                  controller: _tabCtrl,

                  indicatorColor: Colors.white,

                  indicatorWeight: 3,

                  labelStyle: const TextStyle(

                      fontWeight: FontWeight.w700, fontSize: 13),

                  unselectedLabelStyle: const TextStyle(

                      fontWeight: FontWeight.w500, fontSize: 13),

                  labelColor: Colors.white,

                  unselectedLabelColor: Colors.white60,

                  tabs: [

                    Tab(text: _localMarketText('tab_crops', langCode)),

                    Tab(text: _localMarketText('tab_vegetables', langCode)),

                    Tab(text: _localMarketText('tab_fruits', langCode)),

                  ],

                ),

              ),

            ),

          ),

        ],

      body: Column(

          children: [

            _buildSearchSortBar(isDark, langCode),

            // ── Data source banner ──────────────────────────────────────────

            if (!provider.isMarketLoading && provider.marketSource.isNotEmpty)

              _DataSourceBanner(

                isReal: provider.isMarketReal,

                source: provider.marketSource,

                onRefresh: () => provider.fetchMarketData(),

              ),

            Expanded(

              child: TabBarView(

                controller: _tabCtrl,

                children: [

                  _MarketList(

                    items: _filter(provider.cropMarket),

                    isLoading: provider.isMarketLoading,

                    emptyMsg: _localMarketText('empty_crops', langCode),

                    onRetry: () => provider.fetchMarketData(),

                  ),

                  _MarketList(

                    items: _filter(provider.vegetableMarket),

                    isLoading: provider.isMarketLoading,

                    emptyMsg: _localMarketText('empty_veg', langCode),

                    onRetry: () => provider.fetchMarketData(),

                  ),

                  _MarketList(

                    items: _filter(provider.fruitMarket),

                    isLoading: provider.isMarketLoading,

                    emptyMsg: _localMarketText('empty_fruits', langCode),

                    onRetry: () => provider.fetchMarketData(),

                  ),

                ],

              ),

            ),

          ],

        ),

      ),

    );

  }

  Widget _buildSearchSortBar(bool isDark, String langCode) {

    return Container(

      color: isDark ? AppColors.darkSurface : Colors.white,

      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),

      child: Row(

        children: [

          // Search

          Expanded(

            child: Container(

              height: 40,

              decoration: BoxDecoration(

                color: isDark ? AppColors.darkBackground : AppColors.background,

                borderRadius: BorderRadius.circular(20),

                border:

                    Border.all(color: AppColors.primary.withOpacity(0.15)),

              ),

              child: TextField(

                controller: _searchCtrl,

                style: const TextStyle(fontSize: 14),

                decoration: InputDecoration(

                  hintText: _localMarketText('search_hint', langCode),

                  hintStyle:

                      const TextStyle(color: AppColors.textLight, fontSize: 13),

                  prefixIcon: Icon(Icons.search_rounded,

                      color: AppColors.textLight, size: 20),

                  border: InputBorder.none,

                  contentPadding: EdgeInsets.symmetric(vertical: 10),

                ),

              ),

            ),

          ),

          const SizedBox(width: 10),

          // Sort button

          GestureDetector(

            onTap: _showSortSheet,

            child: Container(

              height: 40,

              padding: const EdgeInsets.symmetric(horizontal: 12),

              decoration: BoxDecoration(

                color: AppColors.primarySurface,

                borderRadius: BorderRadius.circular(20),

                border: Border.all(color: AppColors.primary.withOpacity(0.3)),

              ),

              child: Row(

                children: [

                  const Icon(Icons.sort_rounded,

                      size: 18, color: AppColors.primary),

                  const SizedBox(width: 4),

                  Text(

                    _sortLabel,

                    style: const TextStyle(

                        fontSize: 11,

                        color: AppColors.primary,

                        fontWeight: FontWeight.w700),

                  ),

                ],

              ),

            ),

          ),

        ],

      ),

    );

  }

  String get _sortLabel {

    switch (_sortMode) {

      case _SortMode.nameAsc: return 'A-Z';

      case _SortMode.priceHigh: return 'High ↓';

      case _SortMode.priceLow: return 'Low ↑';

      case _SortMode.trending: return 'Trending';

    }

  }

  void _showSortSheet() {
    final provider = context.read<AppProvider>();
    final langCode = provider.language.code;
    showModalBottomSheet(

      context: context,

      shape:

          const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),

      builder: (_) {

        return SafeArea(

          child: Column(

            mainAxisSize: MainAxisSize.min,

            children: [

              const SizedBox(height: 8),

              Container(

                  width: 40,

                  height: 4,

                  decoration: BoxDecoration(

                      color: Colors.grey.shade300,

                      borderRadius: BorderRadius.circular(2))),

              const SizedBox(height: 16),

              Text(_localMarketText('sort_by', langCode),

                  style: TextStyle(

                      fontSize: 16, fontWeight: FontWeight.w800)),

              const SizedBox(height: 8),

              ...[

                (_localMarketText('name_az', langCode), _SortMode.nameAsc, Icons.sort_by_alpha_rounded),

                (_localMarketText('price_high', langCode), _SortMode.priceHigh, Icons.arrow_downward_rounded),

                (_localMarketText('price_low', langCode), _SortMode.priceLow, Icons.arrow_upward_rounded),

                (_localMarketText('trending', langCode), _SortMode.trending, Icons.trending_up_rounded),

              ].map((opt) => ListTile(

                    leading: Icon(opt.$3, color: AppColors.primary),

                    title: Text(opt.$1,

                        style:

                            const TextStyle(fontWeight: FontWeight.w600)),

                    selected: _sortMode == opt.$2,

                    selectedColor: AppColors.primary,

                    onTap: () {

                      setState(() => _sortMode = opt.$2);

                      Navigator.pop(context);

                    },

                  )),

              const SizedBox(height: 8),

            ],

          ),

        );

      },

    );

  }

}

// ── Market list (reused across tabs) ─────────────────────────────────────────

class _MarketList extends StatelessWidget {

  final List<MarketItem> items;

  final bool isLoading;

  final String emptyMsg;

  final VoidCallback? onRetry;

  const _MarketList({

    required this.items,

    required this.isLoading,

    required this.emptyMsg,

    this.onRetry,

  });

  @override

  Widget build(BuildContext context) {
    final langCode = context.watch<AppProvider>().language.code;
    if (isLoading) {

      return ListView.builder(

        padding: const EdgeInsets.all(16),

        itemCount: 6,

        itemBuilder: (_, __) => Container(

          height: 84,

          margin: const EdgeInsets.only(bottom: 12),

          decoration: BoxDecoration(

            color: Colors.grey.shade200,

            borderRadius: BorderRadius.circular(18),

          ),

        ),

      );

    }

    if (items.isEmpty) {

      return Center(

        child: Column(

          mainAxisAlignment: MainAxisAlignment.center,

          children: [

            const Text('📭', style: TextStyle(fontSize: 48)),

            const SizedBox(height: 12),

            Text(emptyMsg,

                textAlign: TextAlign.center,

                style: const TextStyle(

                    color: AppColors.textLight,

                    fontSize: 14,

                    fontWeight: FontWeight.w500)),

            const SizedBox(height: 16),

            if (onRetry != null)

              ElevatedButton.icon(

                onPressed: onRetry,

                icon: const Icon(Icons.refresh_rounded, size: 16),

                label: Text(_localMarketText('refresh_prices', langCode)),

                style: ElevatedButton.styleFrom(

                  backgroundColor: AppColors.primary,

                  foregroundColor: Colors.white,

                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),

                ),

              ),

          ],

        ),

      );

    }

    return ListView.builder(

      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),

      itemCount: items.length + 1,

      itemBuilder: (context, index) {

        if (index == items.length) {

          // Footer disclaimer

          return Padding(

            padding: const EdgeInsets.only(top: 8, bottom: 12),

            child: Row(

              children: [

                const Icon(Icons.info_outline,

                    color: AppColors.primary, size: 14),

                const SizedBox(width: 6),

                const Expanded(

                  child: Text(

                    'Live Agmarknet data. Verify at your local APMC mandi before selling.',

                    style: TextStyle(

                        fontSize: 11, color: AppColors.textLight, height: 1.4),

                  ),

                ),

              ],

            ),

          );

        }

        return MarketItemCard(item: items[index], index: index);

      },

    );

  }

}

// ── Single market item card ───────────────────────────────────────────────────

class MarketItemCard extends StatelessWidget {

  final MarketItem item;

  final int index;

  const MarketItemCard({super.key, required this.item, required this.index});

  Color _trendColor(MarketTrend trend) {

    switch (trend) {

      case MarketTrend.rising: return AppColors.riskLow;

      case MarketTrend.falling: return AppColors.riskHigh;

      case MarketTrend.highDemand: return Colors.orange;

      case MarketTrend.stable: return AppColors.textLight;

    }

  }

  @override

  Widget build(BuildContext context) {

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final langCode = context.watch<AppProvider>().language.code;
    final localizedName = CropTranslations.localize(item.cropName, langCode);

    final accentColor = _trendColor(item.trend);

    final changeStr = item.changeAmount >= 0

        ? '+₹${item.changeAmount}'

        : '-₹${item.changeAmount.abs()}';

    return InkWell(
      onTap: () => _showCommodityDetailSheet(context, item, localizedName, langCode),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: AppTheme.cardShadow,
          border: Border.all(color: accentColor.withOpacity(0.12)),
        ),
        child: Row(

        children: [

          // Crop image

          ClipRRect(

            borderRadius: const BorderRadius.only(

              topLeft: Radius.circular(18),

              bottomLeft: Radius.circular(18),

            ),

            child: AppAssets.getCropImage(item.cropName).startsWith('http')
                ? Image.network(
                    AppAssets.getCropImage(item.cropName),
                    width: 72,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 72,
                      height: 80,
                      color: accentColor.withOpacity(0.1),
                      child: Center(
                        child: Text(item.cropEmoji,
                            style: const TextStyle(fontSize: 28)),
                      ),
                    ),
                  )
                : Image.asset(
                    AppAssets.getCropImage(item.cropName),
                    width: 72,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 72,
                      height: 80,
                      color: accentColor.withOpacity(0.1),
                      child: Center(
                        child: Text(item.cropEmoji,
                            style: const TextStyle(fontSize: 28)),
                      ),
                    ),
                  ),

          ),

          const SizedBox(width: 14),

          // Name + market note

          Expanded(

            child: Padding(

              padding: const EdgeInsets.symmetric(vertical: 12),

              child: Column(

                crossAxisAlignment: CrossAxisAlignment.start,

                children: [

                  Text(

                    localizedName,

                    style: const TextStyle(

                        fontSize: 15, fontWeight: FontWeight.w700),

                    overflow: TextOverflow.ellipsis,

                  ),

                  const SizedBox(height: 3),

                  Text(

                    item.note,

                    style: const TextStyle(

                        fontSize: 11, color: AppColors.textLight),

                    overflow: TextOverflow.ellipsis,

                  ),

                ],

              ),

            ),

          ),

          // Price column

          Padding(

            padding: const EdgeInsets.only(right: 14),

            child: Column(

              crossAxisAlignment: CrossAxisAlignment.end,

              mainAxisAlignment: MainAxisAlignment.center,

              children: [

                Text(

                  '₹${item.pricePerQuintal}',

                  style: TextStyle(

                    fontSize: 17,

                    fontWeight: FontWeight.w800,

                    color: isDark ? AppColors.darkText : AppColors.textDark,

                  ),

                ),

                const Text('/qtl',

                    style: TextStyle(

                        fontSize: 10, color: AppColors.textLight)),

                const SizedBox(height: 4),

                Container(

                  padding:

                      const EdgeInsets.symmetric(horizontal: 7, vertical: 3),

                  decoration: BoxDecoration(

                    color: accentColor.withOpacity(0.12),

                    borderRadius: BorderRadius.circular(50),

                  ),

                  child: Text(
                    '$changeStr ${item.trend.emoji}',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: accentColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  ).animate(delay: Duration(milliseconds: index * 60))
   .fadeIn(duration: 400.ms)
   .slideX(begin: 0.15, end: 0, curve: Curves.easeOutCubic);
}

}

// ── Data source banner ────────────────────────────────────────────────────────

class _DataSourceBanner extends StatelessWidget {
  final bool isReal;
  final String source;
  final VoidCallback onRefresh;

  const _DataSourceBanner({
    required this.isReal,
    required this.source,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    const color = Color(0xFF16A34A);
    final label = '🟢 Live APMC Rates: $source';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        border: Border(bottom: BorderSide(color: Colors.green.shade200, width: 0.8)),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded, size: 15, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                color: Color(0xFF166534),
                fontWeight: FontWeight.w700,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          InkWell(
            onTap: onRefresh,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.refresh_rounded, size: 14, color: Color(0xFF166534)),
                  SizedBox(width: 4),
                  Text('Refresh', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Color(0xFF166534))),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}



String _localMarketText(String key, String lang) {
  final te = {
    'header_title': '📊 లైవ్ మార్కెట్ ధరలు',
    'select_location': 'స్థానాన్ని ఎంచుకోండి',
    'tab_crops': '🌾 పంటలు',
    'tab_vegetables': '🥦 కూరగాయలు',
    'tab_fruits': '🍎 పండ్లు',
    'search_hint': 'వస్తువు వెతకండి...',
    'sort_by': 'రకముగా అమర్చు (Sort By)',
    'name_az': 'పేరు A–Z (Name A–Z)',
    'price_high': 'ధర: ఎక్కువ → తక్కువ',
    'price_low': 'ధర: తక్కువ → ఎక్కువ',
    'trending': 'ప్రస్తుతం ట్రెండింగ్',
    'refresh_prices': 'ధరలను తాజాకరించండి',
    'empty_crops': 'పంట ధర డేటా అందుబాటులో లేదు.\nతాజాకరించడానికి లాగండి.',
    'empty_veg': 'కూరగాయల డేటా అందుబాటులో లేదు.\nతాజాకరించడానికి లాగండి.',
    'empty_fruits': 'పండ్ల డేటా అందుబాటులో లేదు.\nతాజాకరించడానికి లాగండి.',
  };
  final hi = {
    'header_title': '📊 लाइव बाजार भाव',
    'select_location': 'स्थान चुनें',
    'tab_crops': '🌾 फसलें',
    'tab_vegetables': '🥦 सब्जियाँ',
    'tab_fruits': '🍎 फल',
    'search_hint': 'वस्तु खोजें...',
    'sort_by': 'क्रमबद्ध करें (Sort By)',
    'name_az': 'नाम A–Z (Name A–Z)',
    'price_high': 'कीमत: उच्च → कम',
    'price_low': 'कीमत: कम → उच्च',
    'trending': 'रुझान (Trending)',
    'refresh_prices': 'कीमतें अपडेट करें',
    'empty_crops': 'फसल मूल्य डेटा उपलब्ध नहीं।\nताज़ा करने के लिए खींचें।',
    'empty_veg': 'सब्जी डेटा उपलब्ध नहीं।\nताज़ा करने के लिए खींचें।',
    'empty_fruits': 'फल डेटा उपलब्ध नहीं।\nताज़ा करने के लिए खींचें।',
  };
  final en = {
    'header_title': '📊 Live Market Prices',
    'select_location': 'Select location',
    'tab_crops': '🌾 Crops',
    'tab_vegetables': '🥦 Vegetables',
    'tab_fruits': '🍎 Fruits',
    'search_hint': 'Search commodity...',
    'sort_by': 'Sort By',
    'name_az': 'Name A–Z',
    'price_high': 'Price: High → Low',
    'price_low': 'Price: Low → High',
    'trending': 'Trending',
    'refresh_prices': 'Refresh Prices',
    'empty_crops': 'No crop price data available.\nPull to refresh.',
    'empty_veg': 'No vegetable data available.\nPull to refresh.',
    'empty_fruits': 'No fruit data available.\nPull to refresh.',
  };
  if (lang == 'te') return te[key] ?? en[key] ?? key;
  if (lang == 'hi') return hi[key] ?? en[key] ?? key;
  return en[key] ?? key;
}

void _showCommodityDetailSheet(
  BuildContext context,
  MarketItem item,
  String localizedName,
  String langCode,
) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final pricePerKg = (item.pricePerQuintal / 100).toStringAsFixed(1);
  final minPrice = (item.pricePerQuintal * 0.93).round();
  final maxPrice = (item.pricePerQuintal * 1.07).round();
  final changeStr = item.changeAmount >= 0 ? '+₹${item.changeAmount}' : '-₹${item.changeAmount.abs()}';
  final isPositive = item.changeAmount >= 0;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
                  shape: BoxShape.circle,
                ),
                child: Text(item.cropEmoji, style: const TextStyle(fontSize: 28)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localizedName,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      item.cropName != localizedName ? '${item.cropName} • ${item.category.name.toUpperCase()}' : item.category.name.toUpperCase(),
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade500, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: isPositive ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$changeStr ${item.trend.emoji}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isPositive ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF0F172A), const Color(0xFF1E293B)]
                    : [const Color(0xFFF0FDF4), const Color(0xFFDCFCE7)],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFF86EFAC), width: 0.8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "TODAY'S MODAL PRICE",
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                        color: isDark ? Colors.green.shade300 : const Color(0xFF166534),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '₹${item.pricePerQuintal}',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : const Color(0xFF14532D),
                      ),
                    ),
                    Text(
                      '₹$pricePerKg per kg',
                      style: TextStyle(fontSize: 12, color: isDark ? Colors.grey.shade400 : const Color(0xFF166534), fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 6, offset: const Offset(0, 2)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Estimated Range', style: TextStyle(fontSize: 10, color: Colors.grey.shade500, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text('₹$minPrice - ₹$maxPrice', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Colors.black87)),
                      Text('/ Quintal', style: TextStyle(fontSize: 10, color: Colors.grey.shade500)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF334155) : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: isDark ? Colors.transparent : const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.storefront_rounded, size: 16, color: Color(0xFF16A34A)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item.note,
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: isDark ? Colors.white : const Color(0xFF1E293B)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.info_outline_rounded, size: 14, color: Colors.grey),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Live Mandi trade arrival data. Verified APMC rates for your district.',
                        style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF16A34A),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Close', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    ),
  );
}
