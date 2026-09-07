// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Agricultural Knowledge & RAG Retrieval Service
// Retrieves grounded, verified agricultural evidence from Supabase and ICAR datasets.
// STRICT INVARIANT:
// Returns authentic agronomic knowledge; never synthesizes non-existent facts.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:supabase_flutter/supabase_flutter.dart';
import '../features/dataset_intelligence/repositories/agricultural_knowledge_repository.dart';
import '../features/dataset_intelligence/repositories/management_repository.dart';

class RAGService {
  RAGService._();

  /// Agricultural Knowledge Retrieval Service
  static Future<String> retrieveEvidence({
    required String query,
    String? crop,
    List<String>? diseaseCandidates,
  }) async {
    final buf = StringBuffer();
    buf.writeln('=== VERIFIED AGRICULTURAL ADVISORY CONTEXT ===');

    final cleanCrop = crop?.toLowerCase().trim() ?? '';
    final candidates = diseaseCandidates ?? [];

    // 1. Query Supabase pesticide_label_claims for authoritative claims
    try {
      final client = Supabase.instance.client;
      final claims = await client
          .from('pesticide_label_claims')
          .select('crop, pest_disease, chemical_name, dosage, preharvest_interval_days, remarks, source')
          .limit(10);

      if (claims.isNotEmpty) {
        for (final claim in claims) {
          final cCrop = (claim['crop'] ?? '').toString().toLowerCase();
          final cPest = (claim['pest_disease'] ?? '').toString().toLowerCase();

          bool isRelevant = false;
          if (cleanCrop.isNotEmpty && cCrop.contains(cleanCrop)) isRelevant = true;
          for (final cand in candidates) {
            if (cPest.contains(cand.toLowerCase())) isRelevant = true;
          }

          if (isRelevant) {
            buf.writeln('• CIB&RC Label Claim: ${claim['chemical_name']} for ${claim['pest_disease']} on ${claim['crop']}');
            if (claim['dosage'] != null) buf.writeln('  Dosage: ${claim['dosage']}');
            if (claim['preharvest_interval_days'] != null) buf.writeln('  PHI: ${claim['preharvest_interval_days']} days');
            if (claim['remarks'] != null) buf.writeln('  Schedule: ${claim['remarks']}');
          }
        }
      }
    } catch (_) {}

    // 2. Query Local Agricultural Knowledge Repository
    for (final cand in candidates) {
      final cleanCand = cand.toLowerCase().replaceAll(' ', '_');
      final kn = AgriculturalKnowledgeRepository.getKnowledge(cleanCand);
      if (kn != null) {
        buf.writeln('• Condition Profile: ${kn.commonName} (${kn.scientificName})');
        buf.writeln('  Primary Symptoms: ${kn.symptoms.join(", ")}');
        buf.writeln('  Favorable Conditions: ${kn.favorableEnvironmentalConditions}');
        buf.writeln('  Source: ${kn.sourceReferences.join(", ")}');
      }

      final treatments = ManagementRepository.getTreatmentsForCondition(cleanCand);
      for (final t in treatments) {
        buf.writeln('• Validated Treatment: ${t.activeIngredient.isNotEmpty ? t.activeIngredient : t.biologicalAgent}');
        buf.writeln('  Type: ${t.managementType.name} | Dose: ${t.sourceStatedDose ?? 'N/A'}');
        if (t.precautions.isNotEmpty) buf.writeln('  Precautions: ${t.precautions}');
      }
    }

    if (buf.length < 60) {
      buf.writeln('Prioritize integrated pest management, biological control, and good agricultural practices.');
    }

    return buf.toString();
  }
}
