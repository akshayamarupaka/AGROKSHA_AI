// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Field-Crop Disease & Pest Diagnosis Screen
// Authoritative 9-point Final Diagnosis Report strictly consuming FinalDiagnosis.
// Zero business logic or DB calls in UI widgets.
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../features/vision_pipeline/models/evidence_types.dart';
import '../features/vision_pipeline/models/pipeline_assessment.dart';
import '../features/vision_pipeline/services/crop_vision_pipeline_coordinator.dart';
import '../services/voice_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_provider.dart';
import 'chat_assistant_screen.dart';
import 'widgets/diagnosis_result_widgets.dart';

class DiseaseDiagnosisScreen extends StatefulWidget {
  final bool isActive;
  const DiseaseDiagnosisScreen({super.key, this.isActive = false});

  @override
  State<DiseaseDiagnosisScreen> createState() => _DiseaseDiagnosisScreenState();
}

class _DiseaseDiagnosisScreenState extends State<DiseaseDiagnosisScreen> {
  final ImagePicker _picker = ImagePicker();
  final CropVisionPipelineCoordinator _coordinator = CropVisionPipelineCoordinator();

  File? _selectedImage;
  String _selectedCrop = 'rice';
  bool _isAnalyzing = false;
  String _analyzingStage = '';
  PipelineExecutionResult? _result;

  // Questionnaire state
  bool _isInQuestionnaireMode = false;
  int _currentQuestionIndex = 0;
  final Map<String, String> _answeredQuestions = {};
  String? _selectedOptionInCurrentQuestion;

  // Result UI Presentation State (Local UI state only; FinalDiagnosis remains immutable)
  bool _isProblemExpanded = false;
  bool _isWhyExpanded = false;
  bool _showAllProducts = false;
  bool _isManagementExpanded = false;
  bool _isPrecautionsExpanded = false;
  bool _isPlayingSpeech = false;

  final List<Map<String, String>> _core8Crops = [
    {'id': 'rice', 'name': 'Rice / Paddy', 'icon': '🌾', 'te': 'వరి', 'hi': 'धान'},
    {'id': 'cotton', 'name': 'Cotton', 'icon': '🌱', 'te': 'పత్తి', 'hi': 'कपास'},
    {'id': 'chilli', 'name': 'Chilli', 'icon': '🌶️', 'te': 'మిరప', 'hi': 'मिर्च'},
    {'id': 'groundnut', 'name': 'Groundnut', 'icon': '🥜', 'te': 'వేరుశనగ', 'hi': 'मूंगफली'},
    {'id': 'maize', 'name': 'Maize', 'icon': '🌽', 'te': 'మొక్కజొన్న', 'hi': 'मक्का'},
    {'id': 'tomato', 'name': 'Tomato', 'icon': '🍅', 'te': 'టమాట', 'hi': 'टमाटर'},
    {'id': 'potato', 'name': 'Potato', 'icon': '🥔', 'te': 'బంగాళాదుంప', 'hi': 'आलू'},
    {'id': 'soybean', 'name': 'Soybean', 'icon': '🌿', 'te': 'సోయాబీన్', 'hi': 'सोयाबीन'},
  ];

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 90,
      );

      if (picked != null) {
        setState(() {
          _selectedImage = File(picked.path);
          _result = null;
          _answeredQuestions.clear();
          _isInQuestionnaireMode = false;
          _currentQuestionIndex = 0;
          _selectedOptionInCurrentQuestion = null;
        });
        _runDiagnosis();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error selecting photo: $e')),
        );
      }
    }
  }

  Future<void> _runDiagnosis() async {
    if (_selectedImage == null) return;

    setState(() {
      _isAnalyzing = true;
      _analyzingStage = 'Checking photo clarity & lighting...';
    });

    final provider = context.read<AppProvider>();
    final weather = provider.weather;
    final location = provider.farmerLocation;

    await Future.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;
    setState(() => _analyzingStage = 'Inspecting botanical & visual symptoms...');

    final result = await _coordinator.runPipeline(
      imageFile: _selectedImage!,
      selectedCrop: _selectedCrop,
      weather: weather,
      location: location,
      answeredQuestions: _answeredQuestions.isNotEmpty ? _answeredQuestions : null,
    );

    if (mounted) {
      setState(() {
        _isAnalyzing = false;
        _result = result;

        if (result.pendingQuestions.isNotEmpty && _answeredQuestions.isEmpty) {
          _isInQuestionnaireMode = true;
          _currentQuestionIndex = 0;
          _selectedOptionInCurrentQuestion = null;
        } else {
          _isInQuestionnaireMode = false;
        }
      });

      final finalDiag = result.finalDiagnosis;
      if (finalDiag != null && finalDiag.isActionable) {
        _speakFinalDiagnosis(finalDiag, provider.langCode);
      }
    }
  }

  void _speakFinalDiagnosis(FinalDiagnosis fd, String langCode) async {
    try {
      if (_isPlayingSpeech) {
        await VoiceService().stop();
        if (mounted) setState(() => _isPlayingSpeech = false);
        return;
      }
      if (mounted) setState(() => _isPlayingSpeech = true);
      String speech = '';
      if (langCode == 'te') {
        speech = '${fd.cropName} లో ${fd.conditionName}. నిర్ధారణ: ${fd.diagnosisStatus.teDisplayName}. ';
        if (fd.verifiedTreatment != null) {
          speech += 'సిఫార్సు చేసిన మందు: ${fd.verifiedTreatment!.activeIngredient}. ';
        }
      } else if (langCode == 'hi') {
        speech = '${fd.cropName} में ${fd.conditionName}। निदान: ${fd.diagnosisStatus.hiDisplayName}। ';
        if (fd.verifiedTreatment != null) {
          speech += 'अनुशंसित घटक: ${fd.verifiedTreatment!.activeIngredient}। ';
        }
      } else {
        speech = '${fd.conditionName} on ${fd.cropName}. Diagnosis: ${fd.diagnosisStatus.displayName}. ';
        if (fd.verifiedTreatment != null) {
          speech += 'Recommended active ingredient: ${fd.verifiedTreatment!.activeIngredient}. ';
        }
      }

      await VoiceService().speak(speech, language: context.read<AppProvider>().language);
      if (mounted) setState(() => _isPlayingSpeech = false);
    } catch (e) {
      if (mounted) {
        setState(() => _isPlayingSpeech = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Audio advisory could not be played.'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  void _shareDiagnosis(FinalDiagnosis fd, String langCode) {
    final buf = StringBuffer();
    buf.writeln('AGROKSHA AI — Crop Diagnosis Report');
    buf.writeln('Crop: ${fd.cropName}');
    buf.writeln('Problem: ${fd.conditionName}');
    if (fd.scientificName != null && fd.scientificName!.isNotEmpty) {
      buf.writeln('Scientific Name: ${fd.scientificName}');
    }
    buf.writeln('Status: ${fd.diagnosisStatus.displayName} (${fd.confidenceLevel})');
    buf.writeln('Category: ${fd.problemCategory.displayName}');
    buf.writeln('');

    if (fd.verifiedTreatment != null) {
      buf.writeln('Recommended Active Ingredient:');
      buf.writeln('• Active: ${fd.verifiedTreatment!.activeIngredient}');
      if (fd.verifiedTreatment!.dosage != null) {
        buf.writeln('• Dosage: ${fd.verifiedTreatment!.dosage}');
      }
      if (fd.verifiedTreatment!.preharvestIntervalDays != null) {
        buf.writeln('• Waiting Period (PHI): ${fd.verifiedTreatment!.preharvestIntervalDays} days');
      }
      buf.writeln('• Source: ${fd.verifiedTreatment!.source}');
      buf.writeln('');
    }

    if (fd.verifiedProducts.isNotEmpty) {
      buf.writeln('Recommended Verified Products:');
      for (final p in fd.verifiedProducts) {
        final priceStr = p.approximatePrice != null ? ' - Approx. ₹${p.approximatePrice!.toStringAsFixed(0)}' : '';
        buf.writeln('• ${p.productName} (${p.formulation})$priceStr');
      }
      buf.writeln('');
    }

    buf.writeln('Statutory Disclaimer: ${fd.safetyDisclaimer}');
    Share.share(buf.toString(), subject: 'AGROKSHA AI Diagnosis: ${fd.conditionName}');
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final langCode = provider.langCode;

    if (_isInQuestionnaireMode && _result != null && _result!.pendingQuestions.isNotEmpty) {
      return _buildQuestionnaireScreen(langCode);
    }

    final finalDiag = _result?.finalDiagnosis;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: finalDiag != null
          ? DiagnosisHeader(
              onBack: () {
                setState(() {
                  _result = null;
                  _selectedImage = null;
                });
              },
              onShare: () => _shareDiagnosis(finalDiag, langCode),
              title: 'AGROKSHA AI',
              subtitle: langCode == 'te'
                  ? 'పంట సమస్య నిర్ధారణ నివేదిక'
                  : (langCode == 'hi' ? 'फसल समस्या निदान रिपोर्ट' : 'Crop Problem Diagnosis'),
            )
          : AppBar(
              backgroundColor: Colors.white,
              elevation: 0.5,
              centerTitle: false,
              leading: _result != null
                  ? IconButton(
                      icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF1F2937)),
                      onPressed: () {
                        setState(() {
                          _result = null;
                          _selectedImage = null;
                        });
                      },
                      tooltip: 'Back',
                    )
                  : (Navigator.canPop(context)
                      ? IconButton(
                          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF1F2937)),
                          onPressed: () => Navigator.pop(context),
                        )
                      : null),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.biotech_rounded, color: AppColors.primary, size: 20),
                      SizedBox(width: 6),
                      Text(
                        'AGROKSHA AI',
                        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF111827)),
                      ),
                    ],
                  ),
                  Text(
                    langCode == 'te' ? 'పంట సమస్య నిర్ధారణ నివేదిక' : (langCode == 'hi' ? 'फसल समस्या निदान रिपोर्ट' : 'Crop Problem Diagnosis'),
                    style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 11, color: Color(0xFF6B7280)),
                  ),
                ],
              ),
            ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_result == null) ...[
              _buildCropSelector(langCode),
              const SizedBox(height: 16),
            ],
            if (_selectedImage == null)
              _buildEmptyCaptureCard(langCode)
            else if (_isAnalyzing)
              _buildAnalyzingCard(langCode)
            else if (_result != null)
              _buildResultView(langCode),
          ],
        ),
      ),
    );
  }

  Widget _buildCropSelector(String langCode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          langCode == 'te' ? 'పంట సందర్భాన్ని ఎంచుకోండి (Core-8)' : (langCode == 'hi' ? 'फसल संदर्भ चुनें (Core-8)' : 'Select Core-8 Crop Context'),
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF4B5563)),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _core8Crops.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, idx) {
              final crop = _core8Crops[idx];
              final isSelected = crop['id'] == _selectedCrop;
              final name = langCode == 'te' ? crop['te']! : (langCode == 'hi' ? crop['hi']! : crop['name']!);

              return ChoiceChip(
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(crop['icon']!, style: const TextStyle(fontSize: 14)),
                    const SizedBox(width: 4),
                    Text(
                      name,
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        fontSize: 12,
                        color: isSelected ? Colors.white : const Color(0xFF374151),
                      ),
                    ),
                  ],
                ),
                selected: isSelected,
                selectedColor: AppColors.primary,
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: isSelected ? AppColors.primary : const Color(0xFFE5E7EB)),
                ),
                onSelected: (selected) {
                  if (selected) {
                    setState(() {
                      _selectedCrop = crop['id']!;
                      if (_selectedImage != null) _runDiagnosis();
                    });
                  }
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyCaptureCard(String langCode) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.add_a_photo_rounded, size: 40, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          Text(
            langCode == 'te' ? 'బాధిత ఆకు లేదా కాండం ఫోటో తీయండి' : (langCode == 'hi' ? 'प्रभावित पत्ती या तने की फोटो लें' : 'Take a Photo of Affected Crop Leaf/Stem'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF1F2937)),
          ),
          const SizedBox(height: 8),
          Text(
            langCode == 'te' ? 'స్పష్టమైన వెలుతురులో మొక్క భాగం స్పష్టంగా కనిపించేలా ఫోటో తీయండి.' : (langCode == 'hi' ? 'अच्छी रोशनी में पौधे के हिस्से की स्पष्ट फोटो लें।' : 'Ensure good daylight and keep the affected leaf, stem, or fruit clearly in focus.'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280), height: 1.4),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_rounded, size: 18),
                  label: Text(langCode == 'te' ? 'కెమెరా' : (langCode == 'hi' ? 'कैमरा' : 'Camera')),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_rounded, size: 18),
                  label: Text(langCode == 'te' ? 'గ్యాలరీ' : (langCode == 'hi' ? 'गैलरी' : 'Gallery')),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF374151),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    side: const BorderSide(color: Color(0xFFD1D5DB)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyzingCard(String langCode) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: [
          if (_selectedImage != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.file(_selectedImage!, height: 180, width: double.infinity, fit: BoxFit.cover),
            ),
          const SizedBox(height: 24),
          const SizedBox(
            width: 36,
            height: 36,
            child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 3),
          ),
          const SizedBox(height: 16),
          Text(
            _analyzingStage,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF374151)),
          ),
          const SizedBox(height: 8),
          Text(
            langCode == 'te' ? 'మొక్క ఉనికి, పంట రకం & దృశ్య లక్షణాలను పరిశీలిస్తోంది...' : (langCode == 'hi' ? 'पौधे की उपस्थिति और फसल के लक्षणों की जांच की जा रही है...' : 'Verifying plant presence, crop type & observable visual markers...'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF)),
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // GUIDED QUESTIONNAIRE SCREEN (Farmer-First UX)
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildQuestionnaireScreen(String langCode) {
    final questions = _result!.pendingQuestions;
    final currentQuestion = questions[_currentQuestionIndex];
    final totalQuestions = questions.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF1F2937)),
          onPressed: () {
            if (_currentQuestionIndex > 0) {
              setState(() {
                _currentQuestionIndex--;
                _selectedOptionInCurrentQuestion = _answeredQuestions[questions[_currentQuestionIndex].id];
              });
            } else {
              setState(() {
                _isInQuestionnaireMode = false;
              });
            }
          },
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.assistant_rounded, color: AppColors.primary, size: 20),
            const SizedBox(width: 8),
            Text(
              langCode == 'te' ? 'స్పష్టత కోసం ప్రశ్నలు' : (langCode == 'hi' ? 'स्पष्टीकरण प्रश्न' : 'Clarification Questions'),
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF111827)),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  'Question ${_currentQuestionIndex + 1} of $totalQuestions',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: AppColors.primary),
                ),
                const Spacer(),
                Text(
                  '${((_currentQuestionIndex + 1) / totalQuestions * 100).toInt()}%',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: Color(0xFF6B7280)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: (_currentQuestionIndex + 1) / totalQuestions,
              backgroundColor: const Color(0xFFE5E7EB),
              color: AppColors.primary,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Text(
                currentQuestion.getLocalized(langCode),
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF111827), height: 1.35),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.separated(
                itemCount: currentQuestion.options.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, optIdx) {
                  final opt = currentQuestion.options[optIdx];
                  final isSelected = _selectedOptionInCurrentQuestion == opt.id;

                  return InkWell(
                    onTap: () {
                      setState(() {
                        _selectedOptionInCurrentQuestion = opt.id;
                        _answeredQuestions[currentQuestion.id] = opt.id;
                      });
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary.withValues(alpha: 0.08) : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected ? AppColors.primary : const Color(0xFFE5E7EB),
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                            color: isSelected ? AppColors.primary : const Color(0xFF9CA3AF),
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              opt.getLocalized(langCode),
                              style: TextStyle(
                                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                                fontSize: 14,
                                color: isSelected ? AppColors.primary : const Color(0xFF374151),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            ElevatedButton(
              onPressed: _selectedOptionInCurrentQuestion == null
                  ? null
                  : () {
                      if (_currentQuestionIndex < totalQuestions - 1) {
                        setState(() {
                          _currentQuestionIndex++;
                          _selectedOptionInCurrentQuestion = _answeredQuestions[questions[_currentQuestionIndex].id];
                        });
                      } else {
                        setState(() {
                          _isInQuestionnaireMode = false;
                        });
                        _runDiagnosis();
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: Text(
                _currentQuestionIndex < totalQuestions - 1
                    ? (langCode == 'te' ? 'తదుపరి ప్రశ్న' : (langCode == 'hi' ? 'अगला प्रश्न' : 'Next Question'))
                    : (langCode == 'te' ? 'నిర్ధారణ చూడండి' : (langCode == 'hi' ? 'निदान देखें' : 'View Diagnosis')),
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // CONDITIONAL RESULT VIEW (Structured 9-Point Report Hierarchy)
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildResultView(String langCode) {
    final result = _result!;
    final finalDiag = result.finalDiagnosis;

    // If finalDiagnosis is present, use its authoritative status for gating
    if (finalDiag != null) {
      final status = finalDiag.diagnosisStatus;
      if (status == FinalDiagnosisStatus.healthyAppearance) {
        return _buildHealthyCard(result, langCode);
      } else if (status == FinalDiagnosisStatus.plantNotDetected) {
        return _buildPlantNotDetectedCard(result, langCode);
      } else if (status == FinalDiagnosisStatus.unsupportedCrop) {
        return _buildUnsupportedCropCard(result, langCode);
      } else if (status == FinalDiagnosisStatus.apiError) {
        return _buildApiErrorCard(result, langCode);
      } else if (status == FinalDiagnosisStatus.imageRetakeRequired || status == FinalDiagnosisStatus.insufficientEvidence) {
        return _buildNeedClearerViewCard(result, langCode);
      }

      // Valid action report: 9-point visual hierarchy
      return _buildAuthoritativeDiagnosisReport(finalDiag, langCode);
    }

    // Fallback if finalDiagnosis is null
    if (result.evidenceState == EvidenceState.healthyAppearance) {
      return _buildHealthyCard(result, langCode);
    } else if (result.evidenceState == EvidenceState.plantNotDetected) {
      return _buildPlantNotDetectedCard(result, langCode);
    } else if (result.evidenceState == EvidenceState.unsupportedCrop) {
      return _buildUnsupportedCropCard(result, langCode);
    } else if (result.evidenceState == EvidenceState.conflict) {
      return _buildConflictCard(result, langCode);
    } else {
      return _buildNeedClearerViewCard(result, langCode);
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // AUTHORITATIVE 12-SECTION DIAGNOSIS REPORT (100% PREVIEW IMAGE FIDELITY)
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildAuthoritativeDiagnosisReport(FinalDiagnosis fd, String langCode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 2. CROP PROBLEM IDENTIFIED CARD
        CropProblemIdentifiedCard(
          diagnosis: fd,
          imageFile: _selectedImage,
          isExpanded: _isProblemExpanded,
          onToggleExpand: () => setState(() => _isProblemExpanded = !_isProblemExpanded),
          onViewPhoto: () => _showPhotoDialog(),
        ),
        const SizedBox(height: 12),

        // 3. WHY AGROKSHA IDENTIFIED THIS CARD
        WhyAgrokshaCard(
          diagnosis: fd,
          isExpanded: _isWhyExpanded,
          onToggleExpand: () => setState(() => _isWhyExpanded = !_isWhyExpanded),
        ),
        const SizedBox(height: 12),

        // 4. RECOMMENDED ACTIVE INGREDIENT CARD (Rendered ONLY when verifiedTreatment != null)
        if (fd.verifiedTreatment != null) ...[
          RecommendedActiveIngredientCard(
            treatment: fd.verifiedTreatment!,
            onTap: () => _showTreatmentDetailsDialog(fd.verifiedTreatment!),
          ),
          const SizedBox(height: 12),
        ],

        // 5. RECOMMENDED VERIFIED PRODUCTS SECTION (Derived ONLY from FinalDiagnosis.verifiedProducts)
        if (fd.verifiedProducts.isNotEmpty) ...[
          RecommendedVerifiedProductsSection(
            products: fd.verifiedProducts,
            showAll: _showAllProducts,
            onToggleShowAll: () => setState(() => _showAllProducts = !_showAllProducts),
            onProductTap: (prod) => _showProductDetailsDialog(prod),
          ),
          const SizedBox(height: 12),
        ],

        // 6. OTHER VERIFIED USES OF THESE PRODUCTS (Rendered ONLY if verified uses exist)
        if (fd.verifiedOtherUses.isNotEmpty) ...[
          OtherVerifiedUsesSection(
            otherUsesMap: fd.verifiedOtherUses,
            onViewAll: () => _showAllOtherUsesDialog(fd.verifiedOtherUses),
          ),
          const SizedBox(height: 12),
        ],

        // 7 & 8. MANAGEMENT GUIDANCE & PRECAUTIONS (Side-by-Side 2-Column Row)
        ManagementAndPrecautionsRow(
          managementGuidance: fd.managementGuidance,
          precautions: fd.precautions,
          isManagementExpanded: _isManagementExpanded,
          isPrecautionsExpanded: _isPrecautionsExpanded,
          onToggleManagement: () => setState(() => _isManagementExpanded = !_isManagementExpanded),
          onTogglePrecautions: () => setState(() => _isPrecautionsExpanded = !_isPrecautionsExpanded),
        ),
        const SizedBox(height: 12),

        // 9. WEATHER ADVISORY CARD (Safe state if null)
        WeatherAdvisoryCard(
          weather: fd.weatherAdvisory,
          onTap: fd.weatherAdvisory != null ? () => _showWeatherDetailsDialog(fd.weatherAdvisory!) : null,
        ),
        const SizedBox(height: 12),

        // 10 & 11. LISTEN TO ADVICE & ASK AGROKSHA AI (Side-by-Side 2-Column Row)
        BottomActionsRow(
          onListen: () => _speakFinalDiagnosis(fd, langCode),
          onAsk: () => _navigateToCopilot(fd),
          isPlaying: _isPlayingSpeech,
        ),
        const SizedBox(height: 14),

        // RETAKE & REUPLOAD BUTTONS
        _buildRetakeReuploadButtons(langCode),
        const SizedBox(height: 16),

        // 12. STATUTORY SAFETY DISCLAIMER
        DiagnosisDisclaimer(text: fd.safetyDisclaimer),
      ],
    );
  }

  Widget _buildRetakeReuploadButtons(String langCode) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          // RETAKE BUTTON (Camera)
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _pickImage(ImageSource.camera),
              icon: const Icon(Icons.camera_alt_rounded, size: 18),
              label: Text(
                langCode == 'te' ? 'మళ్లీ తీయండి (Retake)' : (langCode == 'hi' ? 'फिर से लें (Retake)' : 'Retake'),
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(width: 10),

          // REUPLOAD BUTTON (Gallery)
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _pickImage(ImageSource.gallery),
              icon: const Icon(Icons.upload_file_rounded, size: 18, color: AppColors.primary),
              label: Text(
                langCode == 'te' ? 'మళ్లీ అప్‌లోడ్ (Reupload)' : (langCode == 'hi' ? 'फिर से अपलोड (Reupload)' : 'Reupload'),
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AppColors.primary),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                side: const BorderSide(color: AppColors.primary, width: 1.5),
                backgroundColor: AppColors.primary.withValues(alpha: 0.04),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showPhotoDialog() {
    if (_selectedImage == null || !_selectedImage!.existsSync()) return;
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.file(_selectedImage!, fit: BoxFit.contain),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _pickImage(ImageSource.camera);
                  },
                  icon: const Icon(Icons.camera_alt_rounded, size: 16),
                  label: const Text('Retake'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _pickImage(ImageSource.gallery);
                  },
                  icon: const Icon(Icons.upload_file_rounded, size: 16),
                  label: const Text('Reupload'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () => Navigator.pop(ctx),
                  icon: const Icon(Icons.close, size: 16),
                  label: const Text('Close'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black.withValues(alpha: 0.75),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showTreatmentDetailsDialog(VerifiedTreatment t) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.science_outlined, color: Color(0xFF7C3AED)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    t.activeIngredient,
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            if (t.formulation != null) _modalRow('Formulation', t.formulation!),
            if (t.dosage != null) _modalRow('Recommended Dosage', t.dosage!),
            if (t.preharvestIntervalDays != null) _modalRow('Waiting Period (PHI)', '${t.preharvestIntervalDays} days'),
            if (t.applicationMethod != null) _modalRow('Application Method', t.applicationMethod!),
            _modalRow('Regulatory Source', t.source),
          ],
        ),
      ),
    );
  }

  void _showProductDetailsDialog(VerifiedProduct prod) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              prod.productName,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
            ),
            if (prod.manufacturer != null)
              Text(prod.manufacturer!, style: const TextStyle(color: Color(0xFF6B7280))),
            const Divider(height: 20),
            _modalRow('Active Ingredient', prod.activeIngredient),
            _modalRow('Formulation', prod.formulation),
            if (prod.approximatePrice != null && prod.approximatePrice! > 0)
              _modalRow('Approx. Price', '₹ ${prod.approximatePrice!.toStringAsFixed(0)}'),
            if (prod.advantages != null) _modalRow('Advantages', prod.advantages!),
            if (prod.limitations != null) _modalRow('Limitations', prod.limitations!),
          ],
        ),
      ),
    );
  }

  void _showAllOtherUsesDialog(Map<String, List<VerifiedOtherUse>> uses) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'All Other Verified Registered Uses',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                children: uses.values.expand((l) => l).map((u) {
                  return ListTile(
                    dense: true,
                    leading: const Icon(Icons.eco_outlined, color: Color(0xFF15803D)),
                    title: Text('${u.cropName} - ${u.diseaseName}', style: const TextStyle(fontWeight: FontWeight.w600)),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showWeatherDetailsDialog(WeatherAdvisory weather) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Weather & Spraying Advisory',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
            ),
            const Divider(height: 20),
            _modalRow('Temperature', '${weather.temperature.toStringAsFixed(1)}°C'),
            _modalRow('Humidity', '${weather.humidity.toStringAsFixed(0)}%'),
            _modalRow('Rain Chance', '${weather.rainChance.toStringAsFixed(0)}%'),
            _modalRow('Condition', weather.condition),
            _modalRow('Advisory Note', weather.advisoryNote),
          ],
        ),
      ),
    );
  }

  Widget _modalRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF6B7280))),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF111827))),
          ),
        ],
      ),
    );
  }

  void _navigateToCopilot(FinalDiagnosis fd) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatAssistantScreen(
          initialMessage: 'I have a question about ${fd.conditionName} on my ${fd.cropName} crop...',
        ),
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // NEGATIVE & UNCERTAIN STATE CARDS
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildHealthyCard(PipelineExecutionResult result, String langCode) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFBBF7D0)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10B981).withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFFD1FAE5),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.eco_rounded, size: 40, color: Color(0xFF059669)),
          ),
          const SizedBox(height: 14),
          Text(
            langCode == 'te' ? 'మొక్క ఆరోగ్యంగా కనిపిస్తోంది' : (langCode == 'hi' ? 'पौधा स्वस्थ दिख रहा है' : 'Healthy Plant Detected'),
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Color(0xFF065F46)),
          ),
          const SizedBox(height: 8),
          Text(
            langCode == 'te'
                ? 'ఈ ఫోటోలో ఎటువంటి వ్యాధి లేదా పురుగు నష్టం లక్షణాలు కనిపించలేదు. మీ పంట ఆరోగ్యకరమైన పెరుగుదలను కొనసాగిస్తోంది.'
                : (langCode == 'hi'
                    ? 'इस तस्वीर में रोग या कीट क्षति के कोई स्पष्ट लक्षण नहीं दिखे। आपकी फसल स्वस्थ है।'
                    : 'AGROKSHA did not observe clear signs of disease or pest damage in this photo. The crop exhibits normal healthy foliage.'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Color(0xFF374151), height: 1.4),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFDCFCE7)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  langCode == 'te' ? '🌱 రక్షణ సలహా' : (langCode == 'hi' ? '🌱 सुरक्षा सुझाव' : '🌱 Prevention Tip'),
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: Color(0xFF065F46)),
                ),
                const SizedBox(height: 4),
                Text(
                  langCode == 'te'
                      ? 'రసాయన మందులు వాడవలసిన అవసరం లేదు. కలుపు నియంత్రణ మరియు సమతుల్య నీటి యాజమాన్యం పాటించండి.'
                      : (langCode == 'hi'
                          ? 'रासायनिक कीटनाशकों की आवश्यकता नहीं है। उचित सिंचाई और पोषण बनाए रखें।'
                          : 'No chemical treatment needed. Continue good agricultural practices, balanced nutrition, and timely monitoring.'),
                  style: const TextStyle(fontSize: 11, color: Color(0xFF166534), height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlantNotDetectedCard(PipelineExecutionResult result, String langCode) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFED7AA)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFFFFEDD5),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.yard_outlined, size: 40, color: Color(0xFFEA580C)),
          ),
          const SizedBox(height: 14),
          Text(
            langCode == 'te' ? 'మొక్క లేదా పంట కనిపించలేదు' : (langCode == 'hi' ? 'पौधा या फसल नहीं मिली' : 'Crop Not Detected'),
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Color(0xFF9A3412)),
          ),
          const SizedBox(height: 8),
          Text(
            langCode == 'te'
                ? 'ఈ ఫోటోలో వ్యవసాయ మొక్క స్పష్టంగా గుర్తించబడలేదు. దయచేసి బాధిత ఆకు, కాండం లేదా పంట ఫోటో తీయండి.'
                : (langCode == 'hi'
                    ? 'इस फोटो में कोई कृषि पौधा नहीं पहचाना जा सका। कृपया प्रभावित पत्ती, तने या फल की फोटो लें।'
                    : 'AGROKSHA could not find a recognizable agricultural crop in this photo. Please take a clear photo of the crop leaf, stem, or fruit.'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Color(0xFF374151), height: 1.4),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => _pickImage(ImageSource.camera),
            icon: const Icon(Icons.camera_alt_rounded, size: 18),
            label: Text(langCode == 'te' ? 'పంట ఫోటో తీయండి' : (langCode == 'hi' ? 'फसल की फोटो लें' : 'Take Crop Photo')),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnsupportedCropCard(PipelineExecutionResult result, String langCode) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFFF3F4F6),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.grain_rounded, size: 40, color: Color(0xFF4B5563)),
          ),
          const SizedBox(height: 14),
          Text(
            langCode == 'te' ? 'ఈ పంటకు ప్రస్తుతం మద్దతు లేదు' : (langCode == 'hi' ? 'यह फसल समर्थित नहीं है' : 'Crop Not Supported'),
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Color(0xFF1F2937)),
          ),
          const SizedBox(height: 8),
          Text(
            langCode == 'te'
                ? 'AGROKSHA ప్రస్తుతం 8 ప్రధాన పంటలకు మద్దతు ఇస్తుంది: వరి, పత్తి, మిరప, వేరుశనగ, మొక్కజొన్న, టమాట, బంగాళాదుంప, సోయాబీన్.'
                : (langCode == 'hi'
                    ? 'AGROKSHA वर्तमान में 8 मुख्य फसलों का समर्थन करता है: धान, कपास, मिर्च, मूंगफली, मक्का, टमाटर, आलू, सोयाबीन।'
                    : 'AGROKSHA currently supports 8 Core production crops: Rice, Cotton, Chilli, Groundnut, Maize, Tomato, Potato, and Soybean.'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280), height: 1.4),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton(
                onPressed: () => _pickImage(ImageSource.camera),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                child: Text(langCode == 'te' ? 'మరో ఫోటో' : (langCode == 'hi' ? 'अन्य फोटो' : 'Retake Photo')),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildApiErrorCard(PipelineExecutionResult result, String langCode) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFEE2E2)),
      ),
      child: Column(
        children: [
          const Icon(Icons.wifi_off_rounded, size: 48, color: Color(0xFFDC2626)),
          const SizedBox(height: 14),
          Text(
            langCode == 'te' ? 'విశ్లేషణ సేవ అందుబాటులో లేదు' : (langCode == 'hi' ? 'विश्लेषण सेवा अनुपलब्ध' : 'Analysis Service Unavailable'),
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Color(0xFF991B1B)),
          ),
          const SizedBox(height: 8),
          Text(
            langCode == 'te'
                ? 'ఇంటర్నెట్ కనెక్షన్‌ని తనిఖీ చేసి మళ్లీ ప్రయత్నించండి.'
                : (langCode == 'hi'
                    ? 'कृपया अपने इंटरनेट कनेक्शन की जांच करें और पुनः प्रयास करें।'
                    : 'We could not analyze this photo right now. Please check your network connection and try again.'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Color(0xFF4B5563)),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => _runDiagnosis(),
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: Text(langCode == 'te' ? 'మళ్లీ ప్రయత్నించండి' : (langCode == 'hi' ? 'पुनः प्रयास करें' : 'Try Again')),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConflictCard(PipelineExecutionResult result, String langCode) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Column(
        children: [
          const Icon(Icons.help_outline_rounded, size: 48, color: Color(0xFFD97706)),
          const SizedBox(height: 14),
          Text(
            langCode == 'te' ? 'లక్షణాలు పరస్పర విరుద్ధంగా ఉన్నాయి' : (langCode == 'hi' ? 'लक्षण विरोधाभासी हैं' : 'Evidence Conflict Detected'),
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Color(0xFF92400E)),
          ),
          const SizedBox(height: 8),
          Text(
            langCode == 'te'
                ? 'ఈ ఫోటోలోని లక్షణాలు వేర్వేరు వ్యాధుల మధ్య అతివ్యాప్తి చెందుతున్నాయి. స్పష్టమైన ఫోటో తీయండి లేదా స్థానిక వ్యవసాయ కేంద్రాన్ని సంప్రదించండి.'
                : (langCode == 'hi'
                    ? 'लक्षण एक से अधिक समस्याओं से मिलते-जुलते हैं। कृपया स्पष्ट फोटो लें या नजदीकी कृषि विज्ञान केंद्र से संपर्क करें।'
                    : 'Visible symptoms overlap between multiple possible conditions. Please take a clearer photo or bring a leaf sample to your local Krishi Vigyan Kendra (KVK).'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Color(0xFF4B5563), height: 1.4),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => _pickImage(ImageSource.camera),
            icon: const Icon(Icons.camera_alt_rounded, size: 18),
            label: Text(langCode == 'te' ? 'మరో స్పష్టమైన ఫోటో' : (langCode == 'hi' ? 'स्पष्ट फोटो लें' : 'Retake Clearer Photo')),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNeedClearerViewCard(PipelineExecutionResult result, String langCode) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFFF3F4F6),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.center_focus_strong_rounded, size: 36, color: Color(0xFF6B7280)),
          ),
          const SizedBox(height: 14),
          Text(
            langCode == 'te' ? 'మరింత స్పష్టమైన ఫోటో అవసరం' : (langCode == 'hi' ? 'स्पष्ट फोटो की आवश्यकता है' : 'Clearer View Required'),
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Color(0xFF1F2937)),
          ),
          const SizedBox(height: 8),
          Text(
            langCode == 'te'
                ? 'ఫోటోలో లక్షణాలు స్పష్టంగా కనిపించడం లేదు. దయచేసి వెలుతురులో మొక్క భాగాన్ని ఫోకస్‌లో ఉంచి ఫోటో తీయండి.'
                : (langCode == 'hi'
                    ? 'फोटो में लक्षण स्पष्ट नहीं हैं। कृपया अच्छी रोशनी में प्रभावित हिस्से को फोकस करके फोटो लें।'
                    : 'The visual symptoms in this photo are not clear enough for reliable assessment. Please follow the tips below.'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Color(0xFF4B5563), height: 1.4),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _tipRow(Icons.wb_sunny_outlined, langCode == 'te' ? 'పగటి వెలుతురులో ఫోటో తీయండి' : (langCode == 'hi' ? 'दिन की रोशनी में फोटो लें' : 'Take photo in natural daylight')),
                _tipRow(Icons.crop_free_rounded, langCode == 'te' ? 'బాధిత ఆకుపై మాత్రమే ఫోకస్ చేయండి' : (langCode == 'hi' ? 'प्रभावित हिस्से पर फोकस करें' : 'Keep single affected leaf/stem in focus')),
                _tipRow(Icons.near_me_outlined, langCode == 'te' ? 'దగ్గరగా ఉంచి తీయండి' : (langCode == 'hi' ? 'नजदीक से फोटो लें' : 'Move closer (10-20 cm away)')),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => _pickImage(ImageSource.camera),
            icon: const Icon(Icons.camera_alt_rounded, size: 18),
            label: Text(langCode == 'te' ? 'మరో ఫోటో తీయండి' : (langCode == 'hi' ? 'दोबारा फोटो लें' : 'Retake Photo')),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tipRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12, color: Color(0xFF374151)))),
        ],
      ),
    );
  }
}
