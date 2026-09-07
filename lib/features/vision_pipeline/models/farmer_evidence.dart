// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Step 4: Farmer Evidence & Question Session Models
// Structured domain models representing farmer observations, evidence provenance,
// and interactive question session state.
// STRICT INVARIANTS:
// 1. STEP 4 IS QUESTIONING & EVIDENCE COLLECTION, NOT FINAL DIAGNOSIS.
// 2. Clear evidence provenance (source = farmer) distinct from vision or weather.
// 3. Unknown / 'not sure' is strictly neutral; never treated as false.
// 4. Never produces treatments, products, dosages, prices, or final diagnosis.
// 5. Preserves candidate uncertainty without declaring a diagnosis.
// ─────────────────────────────────────────────────────────────────────────────

import 'disease_candidate.dart';
import 'pipeline_assessment.dart';

/// Source provenance of diagnostic evidence
enum EvidenceProvenance {
  vision,
  farmer,
  agriculturalKnowledge,
  weather,
}

/// Normalized farmer answer category
enum FarmerAnswerValue {
  yes,
  no,
  unsure,
  notObserved,
  skipped,
}

/// Lifecycle status of the farmer question session
enum QuestionSessionStatus {
  active,
  completed,
  noCandidatesForQuestioning,
  noAdditionalQuestionsRequired,
  knowledgeUnavailable,
  error,
}

/// Structured evidence unit collected from farmer questioning in Step 4
class FarmerEvidence {
  /// Unique identifier of the question answered
  final String questionId;

  /// Normalized observation key (e.g. 'green_caterpillar_presence', 'bacterial_ooze')
  final String observationKey;

  /// Farmer-facing or agronomic description of the observed feature
  final String description;

  /// Boolean truth value: true (confirmed), false (negated), null (unsure / skipped)
  final bool? value;

  /// Normalized answer category
  final FarmerAnswerValue answerValue;

  /// Provenance source (strictly EvidenceProvenance.farmer)
  final EvidenceProvenance source;

  /// Raw option ID selected by the farmer
  final String? selectedOptionId;

  /// Canonical condition IDs this question targets or discriminates
  final List<String> candidateConditionIds;

  /// Candidate diagnostic weight contributions (+/- impact)
  final Map<String, double> candidateWeights;

  /// Timestamp when the answer was recorded
  final DateTime timestamp;

  const FarmerEvidence({
    required this.questionId,
    required this.observationKey,
    required this.description,
    this.value,
    required this.answerValue,
    this.source = EvidenceProvenance.farmer,
    this.selectedOptionId,
    this.candidateConditionIds = const [],
    this.candidateWeights = const {},
    required this.timestamp,
  });

  bool get isPositive => value == true;
  bool get isNegative => value == false;
  bool get isUnsure => value == null || answerValue == FarmerAnswerValue.unsure || answerValue == FarmerAnswerValue.skipped;

  Map<String, dynamic> toJson() => {
    'questionId': questionId,
    'observationKey': observationKey,
    'description': description,
    'value': value,
    'answerValue': answerValue.name,
    'source': source.name,
    'selectedOptionId': selectedOptionId,
    'candidateConditionIds': candidateConditionIds,
    'candidateWeights': candidateWeights,
    'timestamp': timestamp.toIso8601String(),
  };

  @override
  String toString() => 'FarmerEvidence(q: $questionId, key: $observationKey, val: $value, ans: ${answerValue.name}, src: ${source.name})';
}

/// Structured set of farmer evidence produced by Step 4 for handoff to Step 5
class FarmerEvidenceSet {
  final String cropId;
  final QuestionSessionStatus sessionStatus;
  final List<FarmerEvidence> evidenceItems;
  final String? message;

  const FarmerEvidenceSet({
    required this.cropId,
    required this.sessionStatus,
    this.evidenceItems = const [],
    this.message,
  });

  bool get hasAnswers => evidenceItems.any((e) => !e.isUnsure);
  bool get isUnsureOnly => evidenceItems.isNotEmpty && evidenceItems.every((e) => e.isUnsure);
  int get answeredCount => evidenceItems.where((e) => e.answerValue != FarmerAnswerValue.skipped).length;
  int get skippedCount => evidenceItems.where((e) => e.answerValue == FarmerAnswerValue.skipped).length;

  /// Export as questionId -> optionId map for downstream pipeline compatibility
  Map<String, String> toAnswerMap() {
    final map = <String, String>{};
    for (final item in evidenceItems) {
      if (item.selectedOptionId != null) {
        map[item.questionId] = item.selectedOptionId!;
      }
    }
    return map;
  }

  Map<String, dynamic> toJson() => {
    'cropId': cropId,
    'sessionStatus': sessionStatus.name,
    'evidenceItems': evidenceItems.map((e) => e.toJson()).toList(),
    'hasAnswers': hasAnswers,
    'isUnsureOnly': isUnsureOnly,
    'message': message,
  };
}

/// Interactive session managing the state and progress of farmer questioning in Step 4
class FarmerQuestionSession {
  final DiseaseCandidateSet candidateSet;
  final List<FarmerQuestion> questions;
  final Map<String, String> answers;
  final List<FarmerEvidence> collectedEvidence;
  int currentQuestionIndex;
  QuestionSessionStatus status;
  final String? message;

  FarmerQuestionSession({
    required this.candidateSet,
    required this.questions,
    Map<String, String>? answers,
    List<FarmerEvidence>? collectedEvidence,
    this.currentQuestionIndex = 0,
    required this.status,
    this.message,
  })  : answers = answers ?? {},
        collectedEvidence = collectedEvidence ?? [];

  FarmerQuestion? get currentQuestion {
    if (currentQuestionIndex >= 0 && currentQuestionIndex < questions.length) {
      return questions[currentQuestionIndex];
    }
    return null;
  }

  int get totalQuestions => questions.length;
  bool get isCompleted =>
      status == QuestionSessionStatus.completed ||
      status == QuestionSessionStatus.noAdditionalQuestionsRequired ||
      status == QuestionSessionStatus.noCandidatesForQuestioning ||
      status == QuestionSessionStatus.knowledgeUnavailable ||
      status == QuestionSessionStatus.error;

  bool get hasPendingQuestions => status == QuestionSessionStatus.active && currentQuestionIndex < questions.length;

  /// Answer the current question with a chosen option ID
  FarmerEvidence? answerCurrentQuestion(String optionId) {
    final q = currentQuestion;
    if (q == null) return null;

    final option = q.options.cast<QuestionOption?>().firstWhere(
      (o) => o?.id == optionId,
      orElse: () => null,
    );

    FarmerAnswerValue ansValue;
    bool? val;

    final optIdLower = optionId.toLowerCase().trim();
    if (optIdLower == 'yes') {
      ansValue = FarmerAnswerValue.yes;
      val = true;
    } else if (optIdLower == 'no') {
      ansValue = FarmerAnswerValue.no;
      val = false;
    } else if (option?.isNeutralUnsure == true || optIdLower == 'not_sure' || optIdLower == 'unsure') {
      ansValue = FarmerAnswerValue.unsure;
      val = null; // Strictly neutral; never false
    } else {
      // Differential symptom option chosen by farmer
      ansValue = FarmerAnswerValue.yes;
      val = true;
    }

    final evidence = FarmerEvidence(
      questionId: q.id,
      observationKey: option?.id ?? q.evidenceBeingTested,
      description: option?.textEn ?? q.discriminatingFeature,
      value: val,
      answerValue: ansValue,
      source: EvidenceProvenance.farmer,
      selectedOptionId: optionId,
      candidateConditionIds: q.candidateConditionIds,
      candidateWeights: option?.candidateWeights ?? const {},
      timestamp: DateTime.now(),
    );

    answers[q.id] = optionId;
    collectedEvidence.add(evidence);

    currentQuestionIndex++;
    if (currentQuestionIndex >= questions.length) {
      status = QuestionSessionStatus.completed;
    }

    return evidence;
  }

  /// Skip the current question
  FarmerEvidence? skipCurrentQuestion() {
    final q = currentQuestion;
    if (q == null) return null;

    final evidence = FarmerEvidence(
      questionId: q.id,
      observationKey: q.evidenceBeingTested.isNotEmpty ? q.evidenceBeingTested : q.id,
      description: 'Skipped: ${q.questionEn}',
      value: null, // Unknown; never false
      answerValue: FarmerAnswerValue.skipped,
      source: EvidenceProvenance.farmer,
      selectedOptionId: 'skipped',
      candidateConditionIds: q.candidateConditionIds,
      candidateWeights: const {},
      timestamp: DateTime.now(),
    );

    answers[q.id] = 'skipped';
    collectedEvidence.add(evidence);

    currentQuestionIndex++;
    if (currentQuestionIndex >= questions.length) {
      status = QuestionSessionStatus.completed;
    }

    return evidence;
  }

  /// Exports collected evidence as a FarmerEvidenceSet for Step 5
  FarmerEvidenceSet toEvidenceSet() {
    return FarmerEvidenceSet(
      cropId: candidateSet.cropId ?? '',
      sessionStatus: status,
      evidenceItems: List.unmodifiable(collectedEvidence),
      message: message,
    );
  }
}
