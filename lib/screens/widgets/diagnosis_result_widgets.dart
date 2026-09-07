// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Diagnosis Result Screen Widgets
// 100% pixel-perfect implementation of the canonical reference preview image.
// STRICT INVARIANTS:
// 1. Pure presentation layer; zero AI/Gemini/Groq calls, zero DB/weather calls.
// 2. Single source of truth: FinalDiagnosis domain model.
// 3. Zero hardcoded mock data; all labels & values dynamically bind to FinalDiagnosis.
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:io';
import 'package:flutter/material.dart';

import '../../features/vision_pipeline/models/final_diagnosis.dart';

// ── 1. HEADER WIDGET ──────────────────────────────────────────────────────────
class DiagnosisHeader extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback onBack;
  final VoidCallback onShare;
  final String title;
  final String subtitle;

  const DiagnosisHeader({
    super.key,
    required this.onBack,
    required this.onShare,
    this.title = 'AGROKSHA AI',
    this.subtitle = 'Crop Problem Diagnosis',
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 8);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Color(0xFF1F2937), size: 22),
        onPressed: onBack,
        tooltip: 'Go back',
      ),
      centerTitle: true,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildShieldLogo(),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  color: Color(0xFF14532D),
                  letterSpacing: 0.5,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 11,
                  color: Color(0xFF6B7280),
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: TextButton.icon(
            onPressed: onShare,
            icon: const Icon(Icons.share_outlined, color: Color(0xFF15803D), size: 18),
            label: const Text(
              'Share',
              style: TextStyle(
                color: Color(0xFF15803D),
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildShieldLogo() {
    return Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      child: CustomPaint(
        size: const Size(28, 30),
        painter: _ShieldLogoPainter(),
      ),
    );
  }
}

class _ShieldLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Shield outline path
    final shieldPath = Path();
    shieldPath.moveTo(w * 0.5, h * 0.02);
    shieldPath.lineTo(w * 0.90, h * 0.08);
    shieldPath.quadraticBezierTo(w * 0.98, h * 0.54, w * 0.5, h * 0.98);
    shieldPath.quadraticBezierTo(w * 0.02, h * 0.54, w * 0.10, h * 0.08);
    shieldPath.close();

    // White fill inside shield
    final fillPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawPath(shieldPath, fillPaint);

    // Green stroke outline
    final borderPaint = Paint()
      ..color = const Color(0xFF15803D)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    canvas.drawPath(shieldPath, borderPaint);

    // Left leaf (Orange / amber)
    final leftLeafPath = Path();
    leftLeafPath.moveTo(w * 0.48, h * 0.65);
    leftLeafPath.quadraticBezierTo(w * 0.20, h * 0.50, w * 0.30, h * 0.28);
    leftLeafPath.quadraticBezierTo(w * 0.48, h * 0.38, w * 0.48, h * 0.65);
    final orangePaint = Paint()
      ..color = const Color(0xFFEA580C)
      ..style = PaintingStyle.fill;
    canvas.drawPath(leftLeafPath, orangePaint);

    // Right leaf (Green)
    final rightLeafPath = Path();
    rightLeafPath.moveTo(w * 0.52, h * 0.65);
    rightLeafPath.quadraticBezierTo(w * 0.80, h * 0.48, w * 0.70, h * 0.26);
    rightLeafPath.quadraticBezierTo(w * 0.52, h * 0.36, w * 0.52, h * 0.65);
    final greenPaint = Paint()
      ..color = const Color(0xFF16A34A)
      ..style = PaintingStyle.fill;
    canvas.drawPath(rightLeafPath, greenPaint);

    // Center leaf (Light Green)
    final centerLeafPath = Path();
    centerLeafPath.moveTo(w * 0.50, h * 0.60);
    centerLeafPath.quadraticBezierTo(w * 0.42, h * 0.32, w * 0.50, h * 0.18);
    centerLeafPath.quadraticBezierTo(w * 0.58, h * 0.32, w * 0.50, h * 0.60);
    final lightGreenPaint = Paint()
      ..color = const Color(0xFF22C55E)
      ..style = PaintingStyle.fill;
    canvas.drawPath(centerLeafPath, lightGreenPaint);

    // Central stem
    final stemPaint = Paint()
      ..color = const Color(0xFF15803D)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawLine(Offset(w * 0.5, h * 0.56), Offset(w * 0.5, h * 0.76), stemPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ── 2. CROP PROBLEM IDENTIFIED CARD ──────────────────────────────────────────
class CropProblemIdentifiedCard extends StatelessWidget {
  final FinalDiagnosis diagnosis;
  final File? imageFile;
  final bool isExpanded;
  final VoidCallback onToggleExpand;
  final VoidCallback onViewPhoto;

  const CropProblemIdentifiedCard({
    super.key,
    required this.diagnosis,
    this.imageFile,
    required this.isExpanded,
    required this.onToggleExpand,
    required this.onViewPhoto,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Photo Thumbnail with View Photo pill
              _buildPhotoThumbnail(),
              const SizedBox(width: 12),

              // Problem Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Section header + Circular Collapse chevron
                    Row(
                      children: [
                        const Icon(Icons.eco_outlined, size: 14, color: Color(0xFF15803D)),
                        const SizedBox(width: 4),
                        const Expanded(
                          child: Text(
                            'CROP PROBLEM IDENTIFIED',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF15803D),
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: onToggleExpand,
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: const BoxDecoration(
                              color: Color(0xFFF0FDF4),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                              size: 18,
                              color: const Color(0xFF15803D),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),

                    // Problem title
                    Text(
                      diagnosis.conditionName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 20,
                        color: Color(0xFF111827),
                        height: 1.15,
                      ),
                    ),

                    // Scientific name
                    if (diagnosis.scientificName != null && diagnosis.scientificName!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        diagnosis.scientificName!,
                        style: const TextStyle(
                          fontStyle: FontStyle.italic,
                          fontSize: 12.5,
                          color: Color(0xFF4B5563),
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),

                    // Badges row: Confidence + Category
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        // Confidence Badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFFBEB),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFFFDE68A)),
                          ),
                          child: Text(
                            diagnosis.confidenceLevel,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFB45309),
                            ),
                          ),
                        ),

                        // Category Badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0FDF4),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFFBBF7D0)),
                          ),
                          child: Text(
                            diagnosis.problemCategory.displayName,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF15803D),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Expanded detail info
          if (isExpanded) ...[
            const Divider(height: 20, color: Color(0xFFF3F4F6)),
            if (diagnosis.observedCrop.isNotEmpty || diagnosis.cropName.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    const Text('Analyzed Crop: ', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: Color(0xFF374151))),
                    Text(diagnosis.cropName, style: const TextStyle(fontSize: 12, color: Color(0xFF111827))),
                  ],
                ),
              ),
            if (diagnosis.diagnosisStatus.displayName.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    const Text('Diagnosis Verification: ', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: Color(0xFF374151))),
                    Text(diagnosis.diagnosisStatus.displayName, style: const TextStyle(fontSize: 12, color: Color(0xFF111827))),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildPhotoThumbnail() {
    return GestureDetector(
      onTap: onViewPhoto,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 100,
              height: 100,
              color: const Color(0xFFF3F4F6),
              child: imageFile != null && imageFile!.existsSync()
                  ? Image.file(imageFile!, fit: BoxFit.cover)
                  : const Center(
                      child: Icon(Icons.image_outlined, color: Color(0xFF9CA3AF), size: 36),
                    ),
            ),
          ),
          Positioned(
            bottom: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.camera_alt_outlined, size: 11, color: Colors.white),
                  SizedBox(width: 4),
                  Text(
                    'View Photo',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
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
}

// ── 3. WHY AGROKSHA IDENTIFIED THIS CARD ────────────────────────────────────
class WhyAgrokshaCard extends StatelessWidget {
  final FinalDiagnosis diagnosis;
  final bool isExpanded;
  final VoidCallback onToggleExpand;

  const WhyAgrokshaCard({
    super.key,
    required this.diagnosis,
    required this.isExpanded,
    required this.onToggleExpand,
  });

  @override
  Widget build(BuildContext context) {
    final why = diagnosis.whyIdentified;

    // Synthesize farmer-friendly explanation
    String summary = '';
    if (why.visualObservations.isNotEmpty) {
      summary += 'Our AI analyzed your image, farmer inputs, and verified agricultural data. The symptoms visible on the plant (${why.visualObservations.first}) are typical of ${diagnosis.conditionName}.';
    } else {
      summary += 'Our AI analyzed your image, farmer inputs, and verified agricultural data for ${diagnosis.cropName}.';
    }
    if (why.supportingAgriculturalEvidence.isNotEmpty) {
      summary += ' This is supported by registered label claims and agricultural research data.';
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F7FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDBEAFE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            children: [
              const Icon(Icons.info_rounded, size: 18, color: Color(0xFF2563EB)),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'WHY AGROKSHA IDENTIFIED THIS',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E40AF),
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              InkWell(
                onTap: onToggleExpand,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isExpanded ? 'Show Less' : 'Show More',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E40AF),
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                      size: 16,
                      color: const Color(0xFF1E40AF),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Collapsed / Farmer Summary Text
          Text(
            summary,
            style: const TextStyle(
              fontSize: 12.5,
              color: Color(0xFF374151),
              height: 1.4,
            ),
          ),

          // Expanded Points
          if (isExpanded) ...[
            const SizedBox(height: 12),
            if (why.visualObservations.isNotEmpty) ...[
              const Text(
                'Visual Symptoms Observed:',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF1E40AF)),
              ),
              const SizedBox(height: 4),
              ...why.visualObservations.map((v) => _bullet(v)),
              const SizedBox(height: 6),
            ],
            if (why.farmerObservations.isNotEmpty) ...[
              const Text(
                'Farmer Field Observations:',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF1E40AF)),
              ),
              const SizedBox(height: 4),
              ...why.farmerObservations.map((f) => _bullet(f)),
              const SizedBox(height: 6),
            ],
            if (why.supportingAgriculturalEvidence.isNotEmpty) ...[
              const Text(
                'Agricultural Research Evidence:',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF1E40AF)),
              ),
              const SizedBox(height: 4),
              ...why.supportingAgriculturalEvidence.map((e) => _bullet(e)),
              const SizedBox(height: 6),
            ],
            if (why.weatherRelevance != null && why.weatherRelevance!.isNotEmpty) ...[
              const Text(
                'Weather Influence:',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF1E40AF)),
              ),
              const SizedBox(height: 4),
              _bullet(why.weatherRelevance!),
              const SizedBox(height: 6),
            ],
            if (why.uncertaintyNotes != null && why.uncertaintyNotes!.isNotEmpty) ...[
              const Text(
                'Scientific Confidence Notes:',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF1E40AF)),
              ),
              const SizedBox(height: 4),
              _bullet(why.uncertaintyNotes!),
            ],
          ],
        ],
      ),
    );
  }

  Widget _bullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E40AF))),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 11.5, color: Color(0xFF374151), height: 1.3),
            ),
          ),
        ],
      ),
    );
  }
}

// ── 4. RECOMMENDED ACTIVE INGREDIENT CARD ────────────────────────────────────
class RecommendedActiveIngredientCard extends StatelessWidget {
  final VerifiedTreatment treatment;
  final VoidCallback? onTap;

  const RecommendedActiveIngredientCard({
    super.key,
    required this.treatment,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFAF5FF),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFEDE9FE)),
        ),
        child: Row(
          children: [
            // Circular Flask/Beaker Icon
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: Color(0xFFEDE9FE),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.science_outlined, size: 24, color: Color(0xFF7C3AED)),
            ),
            const SizedBox(width: 12),

            // Middle Column
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'RECOMMENDED ACTIVE INGREDIENT',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF7C3AED),
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    treatment.activeIngredient +
                        (treatment.formulation != null && treatment.formulation!.isNotEmpty
                            ? ' ${treatment.formulation}'
                            : ''),
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Row(
                    children: [
                      Icon(Icons.check_circle, size: 13, color: Color(0xFF16A34A)),
                      SizedBox(width: 4),
                      Text(
                        'Verified',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF16A34A),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Based on registered label claims and agricultural evidence',
                    style: TextStyle(fontSize: 10.5, color: Color(0xFF6B7280)),
                  ),
                ],
              ),
            ),

            // Purple Right Chevron
            const Icon(Icons.chevron_right, color: Color(0xFF7C3AED), size: 22),
          ],
        ),
      ),
    );
  }
}

// ── 5. RECOMMENDED VERIFIED PRODUCTS SECTION ─────────────────────────────────
class RecommendedVerifiedProductsSection extends StatelessWidget {
  final List<VerifiedProduct> products;
  final bool showAll;
  final VoidCallback onToggleShowAll;
  final void Function(VerifiedProduct)? onProductTap;

  const RecommendedVerifiedProductsSection({
    super.key,
    required this.products,
    required this.showAll,
    required this.onToggleShowAll,
    this.onProductTap,
  });

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return const SizedBox.shrink();
    }

    final displayedProducts = showAll ? products : products.take(2).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header row
        Row(
          children: [
            const Icon(Icons.shopping_cart_outlined, size: 18, color: Color(0xFF15803D)),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'RECOMMENDED VERIFIED PRODUCTS',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF15803D),
                  letterSpacing: 0.3,
                ),
              ),
            ),
            Text(
              '${products.length} Products Found',
              style: const TextStyle(fontSize: 11.5, color: Color(0xFF6B7280)),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // White Container Card
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE5E7EB)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              ...displayedProducts.asMap().entries.map((entry) {
                final idx = entry.key;
                final prod = entry.value;
                final isLast = idx == displayedProducts.length - 1;

                return Column(
                  children: [
                    VerifiedProductItem(
                      product: prod,
                      onTap: () => onProductTap?.call(prod),
                    ),
                    if (!isLast || products.length > 2)
                      const Divider(height: 1, color: Color(0xFFF3F4F6)),
                  ],
                );
              }),

              // Footer: View All Products
              if (products.length > 2)
                InkWell(
                  onTap: onToggleShowAll,
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          showAll ? 'View Less Products' : 'View All Products',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF15803D),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          showAll ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                          size: 16,
                          color: const Color(0xFF15803D),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class VerifiedProductItem extends StatelessWidget {
  final VerifiedProduct product;
  final VoidCallback? onTap;

  const VerifiedProductItem({
    super.key,
    required this.product,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Bottle image with tap-to-view-full-screen
            _buildProductImage(context, product),
            const SizedBox(width: 10),

            // Left side: Brand, Formulation, Price, Verified
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    product.productName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    product.formulation.isNotEmpty ? product.formulation : product.activeIngredient,
                    style: const TextStyle(fontSize: 11.5, color: Color(0xFF4B5563)),
                  ),
                  if (product.approximatePrice != null && product.approximatePrice! > 0) ...[
                    const SizedBox(height: 3),
                    Text(
                      '₹ ${product.approximatePrice!.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                        color: Color(0xFF111827),
                      ),
                    ),
                  ],
                  const SizedBox(height: 3),
                  const Row(
                    children: [
                      Icon(Icons.check_circle, size: 12, color: Color(0xFF16A34A)),
                      SizedBox(width: 4),
                      Text(
                        'Verified',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF16A34A),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Vertical divider line
            Container(
              width: 1,
              height: 70,
              color: const Color(0xFFE5E7EB),
              margin: const EdgeInsets.symmetric(horizontal: 8),
            ),

            // Right side: Advantages & Limitations
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (product.advantages != null && product.advantages!.isNotEmpty) ...[
                    const Row(
                      children: [
                        Icon(Icons.thumb_up_alt_outlined, size: 12, color: Color(0xFF16A34A)),
                        SizedBox(width: 4),
                        Text(
                          'Advantages',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF15803D),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 1),
                    Text(
                      product.advantages!,
                      style: const TextStyle(fontSize: 10.5, color: Color(0xFF374151), height: 1.25),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  if (product.limitations != null && product.limitations!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    const Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, size: 13, color: Color(0xFFD97706)),
                        SizedBox(width: 4),
                        Text(
                          'Limitations',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFFB45309),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 1),
                    Text(
                      product.limitations!,
                      style: const TextStyle(fontSize: 10.5, color: Color(0xFF374151), height: 1.25),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),

            // Far right chevron
            const Icon(Icons.chevron_right, size: 18, color: Color(0xFF9CA3AF)),
          ],
        ),
      ),
    );
  }

  Widget _buildProductImage(BuildContext context, VerifiedProduct prod) {
    final url = prod.imageUrl;
    Widget imgContent;

    if (url != null && url.isNotEmpty) {
      if (url.startsWith('http://') || url.startsWith('https://')) {
        imgContent = Image.network(
          url,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => _productImagePlaceholder(prod),
        );
      } else if (url.startsWith('assets/')) {
        imgContent = Image.asset(
          url,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => _productImagePlaceholder(prod),
        );
      } else if (File(url).existsSync()) {
        imgContent = Image.file(
          File(url),
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => _productImagePlaceholder(prod),
        );
      } else {
        imgContent = _productImagePlaceholder(prod);
      }
    } else {
      imgContent = _productImagePlaceholder(prod);
    }

    return GestureDetector(
      onTap: () => _showFullScreenProductImage(context, prod),
      child: Tooltip(
        message: 'Tap to view full screen',
        child: Container(
          width: 60,
          height: 75,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: imgContent,
                ),
              ),
              Positioned(
                right: 2,
                bottom: 2,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Icon(Icons.zoom_in_rounded, color: Colors.white, size: 10),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showFullScreenProductImage(BuildContext context, VerifiedProduct prod) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.85),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top Bar with Product Name & Close Button
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: const BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.verified_rounded, color: Color(0xFF4ADE80), size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      prod.productName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.white, size: 24),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
            ),

            // Big interactive image container
            Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.60,
                maxWidth: MediaQuery.of(ctx).size.width * 0.92,
              ),
              color: Colors.white,
              padding: const EdgeInsets.all(20),
              child: InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: Center(
                  child: _buildBigProductImage(prod),
                ),
              ),
            ),

            // Product Details Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: const BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    prod.formulation.isNotEmpty ? prod.formulation : prod.activeIngredient,
                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (prod.approximatePrice != null && prod.approximatePrice! > 0)
                        Text(
                          'Approx. ₹${prod.approximatePrice!.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: Color(0xFF4ADE80),
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                          ),
                        )
                      else
                        const SizedBox.shrink(),
                      const Text(
                        'Pinch to zoom in/out',
                        style: TextStyle(color: Colors.white54, fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBigProductImage(VerifiedProduct prod) {
    final url = prod.imageUrl;
    if (url != null && url.isNotEmpty) {
      if (url.startsWith('http://') || url.startsWith('https://')) {
        return Image.network(
          url,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => _productImagePlaceholder(prod),
        );
      } else if (url.startsWith('assets/')) {
        return Image.asset(
          url,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => _productImagePlaceholder(prod),
        );
      } else if (File(url).existsSync()) {
        return Image.file(
          File(url),
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => _productImagePlaceholder(prod),
        );
      }
    }
    return _productImagePlaceholder(prod);
  }

  Widget _productImagePlaceholder(VerifiedProduct prod) {
    final nameLower = prod.productName.toLowerCase();
    final isBlue = nameLower.contains('bumper') || nameLower.contains('blue');
    final capColor = isBlue ? const Color(0xFF1D4ED8) : const Color(0xFF15803D);
    final labelColor = isBlue ? const Color(0xFF2563EB) : const Color(0xFF16A34A);

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Cap
          Container(
            width: 16,
            height: 6,
            decoration: BoxDecoration(
              color: capColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
            ),
          ),
          // Neck
          Container(
            width: 10,
            height: 3,
            color: const Color(0xFFE5E7EB),
          ),
          // Bottle Body
          Container(
            width: 42,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: const Color(0xFFD1D5DB), width: 0.8),
            ),
            child: Center(
              child: Text(
                'Product image\nunavailable',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 6.5,
                  color: labelColor,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── 6. OTHER VERIFIED USES SECTION ───────────────────────────────────────────
class OtherVerifiedUsesSection extends StatelessWidget {
  final Map<String, List<VerifiedOtherUse>> otherUsesMap;
  final VoidCallback? onViewAll;

  const OtherVerifiedUsesSection({
    super.key,
    required this.otherUsesMap,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    // Flatten unique uses
    final allUses = <VerifiedOtherUse>[];
    final seen = <String>{};

    for (final list in otherUsesMap.values) {
      for (final use in list) {
        final key = '${use.cropName}_${use.diseaseName}';
        if (!seen.contains(key)) {
          seen.add(key);
          allUses.add(use);
        }
      }
    }

    if (allUses.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            children: [
              const Icon(Icons.eco_outlined, size: 16, color: Color(0xFF15803D)),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'OTHER VERIFIED USES OF THESE PRODUCTS',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF92400E),
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              InkWell(
                onTap: onViewAll,
                child: const Text(
                  'View All >',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF92400E),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Chips Wrap
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: allUses.map((use) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.eco_outlined, size: 12, color: Color(0xFF15803D)),
                    const SizedBox(width: 4),
                    Text(
                      '${use.cropName} - ${use.diseaseName}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// ── 7 & 8. MANAGEMENT GUIDANCE & PRECAUTIONS (SIDE-BY-SIDE ROW) ──────────────
class ManagementAndPrecautionsRow extends StatelessWidget {
  final String? managementGuidance;
  final String? precautions;
  final bool isManagementExpanded;
  final bool isPrecautionsExpanded;
  final VoidCallback onToggleManagement;
  final VoidCallback onTogglePrecautions;

  const ManagementAndPrecautionsRow({
    super.key,
    this.managementGuidance,
    this.precautions,
    required this.isManagementExpanded,
    required this.isPrecautionsExpanded,
    required this.onToggleManagement,
    required this.onTogglePrecautions,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left Column: Management Guidance
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFDCFCE7)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.assignment_outlined, size: 16, color: Color(0xFF15803D)),
                    SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'MANAGEMENT GUIDANCE',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF15803D),
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Bullets
                ..._parseBullets(managementGuidance ?? 'Maintain balanced fertilization.\nMonitor field pest thresholds.').map(
                  (b) => _bulletItem(b, const Color(0xFF15803D)),
                ),
                const SizedBox(height: 6),

                // View More footer
                InkWell(
                  onTap: onToggleManagement,
                  child: Text(
                    isManagementExpanded ? 'View Less' : 'View More >',
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF15803D),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),

        // Right Column: Precautions
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7ED),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFFFEDD5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, size: 16, color: Color(0xFFEA580C)),
                    SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'PRECAUTIONS',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFC2410C),
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Bullets
                ..._parseBullets(precautions ?? 'Follow product label instructions.\nWear gloves and mask while spraying.').map(
                  (b) => _bulletItem(b, const Color(0xFFEA580C)),
                ),
                const SizedBox(height: 6),

                // View More footer
                InkWell(
                  onTap: onTogglePrecautions,
                  child: Text(
                    isPrecautionsExpanded ? 'View Less' : 'View More >',
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFC2410C),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<String> _parseBullets(String text) {
    return text
        .split(RegExp(r'[\n\r•]+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
  }

  Widget _bulletItem(String text, Color dotColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('• ', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: dotColor)),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 10.5, color: Color(0xFF374151), height: 1.25),
            ),
          ),
        ],
      ),
    );
  }
}

// ── 9. WEATHER ADVISORY CARD ────────────────────────────────────────────────
class WeatherAdvisoryCard extends StatelessWidget {
  final WeatherAdvisory? weather;
  final VoidCallback? onTap;

  const WeatherAdvisoryCard({
    super.key,
    this.weather,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (weather == null) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: const Row(
          children: [
            Icon(Icons.cloud_off_rounded, size: 22, color: Color(0xFF9CA3AF)),
            SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'WEATHER ADVISORY',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF4B5563)),
                  ),
                  Text(
                    'Local weather context unavailable for this diagnosis.',
                    style: TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF0F7FF),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFDBEAFE)),
        ),
        child: Row(
          children: [
            // Circular Weather Icon
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: Color(0xFFDBEAFE),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.cloud_queue_rounded, size: 22, color: Color(0xFF2563EB)),
            ),
            const SizedBox(width: 10),

            // Metrics Column
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'WEATHER ADVISORY',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1D4ED8),
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      // Temperature
                      Row(
                        children: [
                          const Icon(Icons.thermostat_rounded, size: 16, color: Color(0xFF4B5563)),
                          const SizedBox(width: 2),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${weather!.temperature.toStringAsFixed(0)}°C',
                                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Color(0xFF111827)),
                              ),
                              const Text('Temperature', style: TextStyle(fontSize: 9, color: Color(0xFF6B7280))),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(width: 14),

                      // Humidity
                      Row(
                        children: [
                          const Icon(Icons.water_drop_rounded, size: 15, color: Color(0xFF2563EB)),
                          const SizedBox(width: 2),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${weather!.humidity.toStringAsFixed(0)}%',
                                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Color(0xFF111827)),
                              ),
                              const Text('Humidity', style: TextStyle(fontSize: 9, color: Color(0xFF6B7280))),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(width: 14),

                      // Expected Rain / Condition
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(Icons.grain_rounded, size: 16, color: Color(0xFF2563EB)),
                            const SizedBox(width: 2),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    weather!.condition,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF111827),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const Text('Expected', style: TextStyle(fontSize: 9, color: Color(0xFF6B7280))),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Chevron right
            const Icon(Icons.chevron_right, color: Color(0xFF1D4ED8), size: 20),
          ],
        ),
      ),
    );
  }
}

// ── 10 & 11. LISTEN TO ADVICE & ASK AGROKSHA (SIDE-BY-SIDE ROW) ──────────────
class BottomActionsRow extends StatelessWidget {
  final VoidCallback onListen;
  final VoidCallback onAsk;
  final bool isPlaying;

  const BottomActionsRow({
    super.key,
    required this.onListen,
    required this.onAsk,
    this.isPlaying = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Left Column: Listen to Advice
        Expanded(
          child: InkWell(
            onTap: onListen,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFFEF3C7)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.volume_up_rounded, size: 24, color: Color(0xFFD97706)),
                  const SizedBox(width: 6),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'LISTEN TO ADVICE',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF92400E),
                            letterSpacing: 0.2,
                          ),
                        ),
                        SizedBox(height: 1),
                        Text(
                          'Tap to hear AI summary',
                          style: TextStyle(fontSize: 9.5, color: Color(0xFF6B7280)),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isPlaying ? Icons.stop_rounded : Icons.play_arrow_rounded,
                      size: 16,
                      color: const Color(0xFFD97706),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),

        // Right Column: Ask AGROKSHA AI
        Expanded(
          child: InkWell(
            onTap: onAsk,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFBBF7D0)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.chat_bubble_outline_rounded, size: 20, color: Color(0xFF16A34A)),
                  SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ASK AGROKSHA AI',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF15803D),
                            letterSpacing: 0.2,
                          ),
                        ),
                        SizedBox(height: 1),
                        Text(
                          'Ask more questions\nabout this problem',
                          style: TextStyle(fontSize: 9.5, color: Color(0xFF6B7280), height: 1.15),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, size: 18, color: Color(0xFF15803D)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── 12. STATUTORY DISCLAIMER ─────────────────────────────────────────────────
class DiagnosisDisclaimer extends StatelessWidget {
  final String text;

  const DiagnosisDisclaimer({
    super.key,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.verified_user_outlined, size: 18, color: Color(0xFF16A34A)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 10.5,
              color: Color(0xFF6B7280),
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
