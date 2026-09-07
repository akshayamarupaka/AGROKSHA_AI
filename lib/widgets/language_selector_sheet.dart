import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/translations.dart';
import '../utils/app_provider.dart';

class LanguageSelectorSheet extends StatefulWidget {
  final bool isMandatoryPopup; // If true, the user is prompted to choose/confirm after login
  const LanguageSelectorSheet({super.key, this.isMandatoryPopup = false});

  static Future<void> show(BuildContext context, {bool isMandatoryPopup = false}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LanguageSelectorSheet(isMandatoryPopup: isMandatoryPopup),
    );
  }

  @override
  State<LanguageSelectorSheet> createState() => _LanguageSelectorSheetState();
}

class _LanguageSelectorSheetState extends State<LanguageSelectorSheet> {
  String _searchQuery = '';
  final TextEditingController _searchCtrl = TextEditingController();
  List<AppLanguage> _recentLanguages = [];

  // Primary: Telugu, Hindi
  final List<AppLanguage> _primaryLangs = [
    AppLanguage.telugu,
    AppLanguage.hindi,
  ];

  // Secondary: Tamil, Kannada
  final List<AppLanguage> _secondaryLangs = [
    AppLanguage.tamil,
    AppLanguage.kannada,
    AppLanguage.malayalam,
  ];

  @override
  void initState() {
    super.initState();
    _loadRecents();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadRecents() async {
    final provider = context.read<AppProvider>();
    final recentsJson = provider.storage.getString('recent_languages');
    if (recentsJson != null) {
      try {
        final List<dynamic> decoded = jsonDecode(recentsJson);
        setState(() {
          _recentLanguages = decoded
              .map((code) => AppLanguageExt.fromCode(code.toString()))
              .toList();
        });
      } catch (_) {}
    }
  }

  Future<void> _saveToRecents(AppLanguage lang) async {
    final provider = context.read<AppProvider>();
    final current = List<AppLanguage>.from(_recentLanguages);
    current.remove(lang);
    current.insert(0, lang);
    final codes = current.take(3).map((l) => l.code).toList();
    await provider.storage.setString('recent_languages', jsonEncode(codes));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final currentLang = provider.language;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Filtered languages for search
    final allLangs = AppLanguage.values.toList();
    final filteredLangs = allLangs.where((lang) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return lang.displayName.toLowerCase().contains(q) ||
          lang.code.contains(q) ||
          lang.name.toLowerCase().contains(q);
    }).toList();

    return Container(
      height: MediaQuery.of(context).size.height * 0.82,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E261E) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Drag handle & title
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(color: Colors.grey.withOpacity(0.3), borderRadius: BorderRadius.circular(2)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.isMandatoryPopup ? 'Choose App Language' : 'Change Language',
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: Color(0xFF1A2E1A)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.isMandatoryPopup
                            ? 'Please select your preferred language'
                            : 'Select language for screens, voices, and AI answers',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                if (!widget.isMandatoryPopup)
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.grey),
                    onPressed: () => Navigator.pop(context),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Search Box
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'Search language...',
                prefixIcon: const Icon(Icons.search_rounded, color: Colors.grey),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(icon: const Icon(Icons.clear, color: Colors.grey), onPressed: () { _searchCtrl.clear(); setState(() => _searchQuery = ''); })
                    : null,
                filled: true,
                fillColor: isDark ? Colors.white.withOpacity(0.05) : const Color(0xFFF3F6F3),
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
            ),
          ),
          const SizedBox(height: 16),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                if (_searchQuery.isEmpty) ...[
                  // Default/Current Language Highlight
                  _buildSectionTitle('Selected Language'),
                  _buildLanguageTile(currentLang, isSelected: true, currentLang: currentLang, provider: provider),
                  const SizedBox(height: 12),

                  // Primary Languages: Telugu, Hindi
                  _buildSectionTitle('Primary Languages / ప్రధాన భాషలు'),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 1.15,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    children: _primaryLangs.map((lang) {
                      return _buildLanguageCard(lang, currentLang: currentLang, provider: provider);
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // Secondary Languages: Tamil, Kannada, Malayalam
                  _buildSectionTitle('Secondary Languages / ఇతర భాషలు'),
                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 1.15,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    children: _secondaryLangs.map((lang) {
                      return _buildLanguageCard(lang, currentLang: currentLang, provider: provider);
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // Recent languages
                  if (_recentLanguages.isNotEmpty) ...[
                    _buildSectionTitle('Recently Used'),
                    ..._recentLanguages.map((lang) => _buildLanguageTile(lang, isSelected: lang == currentLang, currentLang: currentLang, provider: provider)),
                    const SizedBox(height: 20),
                  ],

                  _buildSectionTitle('All Available Languages'),
                ],

                // List of filtered languages
                ...filteredLangs.map((lang) {
                  // Skip displaying in general list if it is already in selected/primary/secondary when not searching
                  if (_searchQuery.isEmpty &&
                      (lang == currentLang ||
                          _primaryLangs.contains(lang) ||
                          _secondaryLangs.contains(lang))) {
                    return const SizedBox.shrink();
                  }
                  return _buildLanguageTile(
                    lang,
                    isSelected: lang == currentLang,
                    currentLang: currentLang,
                    provider: provider,
                  );
                }),
                const SizedBox(height: 40),
              ],
            ),
          ),

          // Confirm button
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B6E3D),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: const Text('Confirm Language / స్థిరపరచండి', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey, letterSpacing: 0.5),
      ),
    );
  }

  Widget _buildLanguageCard(AppLanguage lang, {required AppLanguage currentLang, required AppProvider provider}) {
    final isSelected = lang == currentLang;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          provider.setLanguage(lang);
          _saveToRecents(lang);
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFFE8F5EE)
                : (isDark ? Colors.white.withOpacity(0.05) : const Color(0xFFF3F6F3)),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? const Color(0xFF1B6E3D) : Colors.transparent,
              width: 2,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(lang.flag, style: const TextStyle(fontSize: 18)),
                  const Spacer(),
                  if (isSelected)
                    const Icon(Icons.check_circle_rounded, color: Color(0xFF1B6E3D), size: 16),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                lang.displayName.split('(').first.trim(),
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.bold,
                  fontSize: 14,
                  color: isSelected ? const Color(0xFF1B6E3D) : (isDark ? Colors.white : Colors.black87),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                lang.displayName.contains('(')
                    ? lang.displayName.split('(').last.replaceAll(')', '').trim()
                    : '',
                style: TextStyle(
                  fontSize: 10,
                  color: isSelected ? const Color(0xFF1B6E3D).withOpacity(0.7) : Colors.grey,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageTile(AppLanguage lang, {required bool isSelected, required AppLanguage currentLang, required AppProvider provider}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isSelected
            ? const Color(0xFFE8F5EE)
            : (isDark ? Colors.white.withOpacity(0.03) : const Color(0xFFF9FBF9)),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? const Color(0xFF1B6E3D) : Colors.grey.withOpacity(0.15),
          width: 1,
        ),
      ),
      child: ListTile(
        onTap: () {
          provider.setLanguage(lang);
          _saveToRecents(lang);
        },
        leading: Text(lang.flag, style: const TextStyle(fontSize: 22)),
        title: Text(
          lang.displayName.split('(').first.trim(),
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? const Color(0xFF1B6E3D) : (isDark ? Colors.white : Colors.black87),
          ),
        ),
        subtitle: lang.displayName.contains('(')
            ? Text(
                lang.displayName.split('(').last.replaceAll(')', '').trim(),
                style: TextStyle(fontSize: 11, color: isSelected ? const Color(0xFF1B6E3D).withOpacity(0.7) : Colors.grey),
              )
            : null,
        trailing: isSelected
            ? const Icon(Icons.check_circle_rounded, color: Color(0xFF1B6E3D))
            : const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
      ),
    );
  }
}
