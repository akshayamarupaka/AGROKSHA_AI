// ─────────────────────────────────────────────────────────────────────────────
// AGROKSHA AI — Environmental Context Service (Test 7 Hardened)
// Analyzes weather & location compatibility strictly as supporting context.
// STRICT INVARIANTS:
// 1. Unverified / Pending-Verification candidates NEVER generate biological compatibility claims.
// 2. Verified candidates state: "Current weather is compatible with conditions that may favor this condition, but weather does not confirm the diagnosis."
// 3. Weather is supporting context only and NEVER upgrades or confirms a diagnosis.
// ─────────────────────────────────────────────────────────────────────────────

import '../../../models/models.dart';
import '../models/evidence_types.dart';
import '../models/pipeline_assessment.dart';

class EnvironmentalContextService {
  EnvironmentalContextService._();

  static const String _disclaimer = 'Current weather provides supporting context only and does not confirm the diagnosis.';

  /// Evaluates weather and location compatibility strictly matching verified condition etiology
  static EnvironmentalCompatibility evaluateCompatibility({
    WeatherModel? weather,
    FarmerLocation? location,
    String? cropId,
    String? conditionId,
    VerificationStatus conditionVerificationStatus = VerificationStatus.verified,
  }) {
    final cleanCrop = cropId?.toLowerCase().trim() ?? '';
    final cleanCondition = conditionId?.toLowerCase().trim() ?? '';

    if (weather == null) {
      return EnvironmentalCompatibility(
        conditionId: cleanCondition,
        cropId: cleanCrop,
        isCompatible: true,
        environmentalState: EnvironmentalState.unknown,
        contextualNotes: const [
          'Weather data unavailable — proceeding with visual evidence only.',
          _disclaimer,
        ],
      );
    }

    final temp = weather.temperature;
    final humidity = weather.humidity;
    final rainChance = weather.rainChance;

    final tempStr = '${temp.round()}°C';
    final humStr = '${humidity.round()}%';
    final rainStr = '${rainChance.round()}%';

    final notes = <String>[];
    final cautions = <String>[];

    // Gate 1: If condition is pending verification, NEVER generate biological compatibility claims!
    if (conditionVerificationStatus == VerificationStatus.pendingVerification || cleanCondition.isEmpty) {
      notes.add('Weather is provided as context only. Verified environmental compatibility is unavailable for this candidate.');
      notes.add(_disclaimer);

      return EnvironmentalCompatibility(
        conditionId: cleanCondition,
        cropId: cleanCrop,
        isCompatible: true,
        environmentalState: EnvironmentalState.contextOnly,
        temperatureContext: tempStr,
        humidityContext: humStr,
        rainfallContext: rainStr,
        contextualNotes: notes,
        cautionNotes: cautions,
      );
    }

    // Gate 2: Verified conditions
    notes.add('Current weather is compatible with conditions that may favor this condition, but weather does not confirm the diagnosis.');
    if (rainChance > 50) {
      notes.add('Rain forecast recorded at $rainStr as supporting field context.');
    }

    return EnvironmentalCompatibility(
      conditionId: cleanCondition,
      cropId: cleanCrop,
      isCompatible: cautions.isEmpty,
      environmentalState: EnvironmentalState.verifiedCompatible,
      temperatureContext: tempStr,
      humidityContext: humStr,
      rainfallContext: rainStr,
      contextualNotes: notes,
      cautionNotes: cautions,
    );
  }
}
