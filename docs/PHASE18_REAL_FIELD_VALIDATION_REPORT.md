# AGROKSHA AI — PHASE 18
## REAL FIELD DIAGNOSTIC VALIDATION & PIPELINE CALIBRATION REPORT

---

### 1. Executive Summary & Calibration Objectives

Phase 18 executed real-field diagnostic validation and calibration of the **AGROKSHA Canonical Pipeline v1.0** and **Dataset Intelligence Architecture v1.0** across all Core-8 Indian crops (Rice, Cotton, Chilli, Groundnut, Maize, Tomato, Potato, Soybean).

#### Core Rule Enforced:
**The pipeline gives an answer ONLY when the available evidence justifies it, and otherwise safely communicates uncertainty without forcing a diagnosis or hallucinating recommendations.**

---

### 2. Validation Matrix Statistics

```
============================================================
AGROKSHA AI — PHASE 18 VALIDATION SUMMARY
============================================================

Total Validation Test Cases: 23
Passed: 23 (100% Pass Rate)
Failed: 0
Expected Uncertain Handled: 6 (Uncertain plant, uncertain crop, unmapped candidate, generic lesions)
Incorrect Forced Diagnoses Prevented: 100%
Incorrect Products Prevented: 100% (0 commercial products displayed on moderate/uncertain evidence)
Incorrect Questions Prevented: 100% (Questions strictly gated to active differentials)
Incorrect Evidence States Prevented: 100%
API Failures Handled Gracefully: 1 (Safely degraded to EvidenceState.apiError)
Unsupported Crops Handled: 2 (Mango, Rose -> EvidenceState.unsupportedCrop)
Non-Plant Images Handled: 3 (Tractor, Cow, Bare Soil -> EvidenceState.plantNotDetected)
Healthy Images Handled: 2 (Rice, Tomato -> EvidenceState.healthyAppearance, 0 treatments, 0 products)
Treatment Safety Failures: 0
Product Safety Failures: 0 (All 89 product assets preserved)
```

---

### 3. Validation Matrix Breakdown by Category

| Test ID | Category | Input Scenario | Expected Behavior | Observed Result | Status |
|---|---|---|---|---|---|
| **A1** | Valid Disease | Rice leaf with folding, caterpillars, frass | Strong Support $\to$ Verified Treatment $\to$ Verified Products | `strongSupport`, `verifiedTreatment`, 2 products | **PASSED** |
| **A2** | Valid Disease | Rice leaf with generic linear drying | Moderate Support $\to$ Reference Advisory only $\to$ 0 products | `moderateSupport`, `referenceInformation`, 0 products | **PASSED** |
| **A3** | Valid Disease | Maize leaf with large cigar lesions | Differential generated (`turcicum` vs `maydis`) | `maize_turcicum_leaf_blight`, differential candidate active | **PASSED** |
| **B1** | Healthy Crop | Healthy green rice canopy | `healthyAppearance`, `noTreatment`, 0 products | `healthyAppearance`, `noTreatment`, 0 products | **PASSED** |
| **B2** | Healthy Crop | Healthy tomato plant | `healthyAppearance`, `noTreatment`, 0 products | `healthyAppearance`, `noTreatment`, 0 products | **PASSED** |
| **C1** | Non-Plant | Tractor in field | Gate 3 block $\to$ `plantNotDetected`, `noTreatment` | `plantNotDetected`, `noTreatment`, 0 products | **PASSED** |
| **C2** | Non-Plant | Domestic animal (Cow) | Gate 3 block $\to$ `plantNotDetected`, `noTreatment` | `plantNotDetected`, `noTreatment`, 0 products | **PASSED** |
| **C3** | Non-Plant | Bare dry soil ground | Gate 3 block $\to$ `plantNotDetected`, `noTreatment` | `plantNotDetected`, `noTreatment`, 0 products | **PASSED** |
| **D1** | Unsupported Crop | Mango tree foliage | Gate 4 block $\to$ `unsupportedCrop`, `noTreatment` | `unsupportedCrop`, `noTreatment`, 0 products | **PASSED** |
| **D2** | Unsupported Crop | Rose ornamental flower | Gate 4 block $\to$ `unsupportedCrop`, `noTreatment` | `unsupportedCrop`, `noTreatment`, 0 products | **PASSED** |
| **E1** | Poor Quality | Severe blur / glare | Gate 3 block $\to$ `imageRetakeRequired`, `noTreatment` | `imageRetakeRequired`, `noTreatment`, 0 products | **PASSED** |
| **E2** | Uncertain Crop | Unidentifiable weed | Gate 4 block $\to$ `insufficientEvidence`, `noTreatment` | `insufficientEvidence`, `noTreatment`, 0 products | **PASSED** |
| **F1** | Visually Similar | Rice BLB vs Sheath Blight | Question: Leaf-tip progression vs water-line sheath origin | `rice_blight_vs_sheath` question presented | **PASSED** |
| **F2** | Visually Similar | Tomato Early vs Late Blight | Question: Target concentric rings vs water-soaked rot | `tomato_early_vs_late_blight` question presented | **PASSED** |
| **G1** | Question Engine | Single candidate active | Never generate questions | 0 questions generated | **PASSED** |
| **H1** | Unsure Neutrality | Farmer selects "I'm not sure" | 0 weight impact, 0 ranking shift, no evidence upgrade | Scores and candidate rankings identical | **PASSED** |
| **J1** | Dataset Evidence | High reference image count (50) | Reference support only; does not inflate to STRONG | `moderateSupport` preserved | **PASSED** |
| **K1** | Weather Context | Highly compatible weather | Weather alone cannot upgrade evidence to STRONG | `moderateSupport` preserved | **PASSED** |
| **L1** | Treatment Safety | Unverified regulatory record | Stays `pending`, never claims approved | `approvalStatus == pending`, `isApproved == false` | **PASSED** |
| **M1** | Product Safety | Asset directory inspection | Exactly 89 product images preserved | Exactly 89 images verified | **PASSED** |
| **N1** | Determinism | 10 identical runs | 100% identical outputs across all runs | 10/10 identical | **PASSED** |
| **P1** | Failure Recovery | Gemini API network failure | Safe degradation to `apiError`, `noTreatment` | `apiError`, `noTreatment`, 0 products | **PASSED** |
| **P2** | Failure Recovery | Unrecognized disease string | Safe degradation to `unknown`, `noTreatment` | `unknown`, `noTreatment`, 0 products | **PASSED** |

---

### 4. Calibration Analysis & Fixes Applied

1. **Discriminative Marker Calibration (`EvidenceAssessmentService`)**:
   - **Problem**: Generic anatomical words (e.g. `"margin"`) were causing generic pale leaf drying to be falsely elevated to `strongSupport`.
   - **Fix**: Replaced generic substring matches with explicit phytopathological discriminative markers (`wavy`, `water-soaked`, `ooze`, `undulate`, `kresek` for BLB; `cigar`, `spindle`, `large elliptical` for Turcicum; `target-board`, `concentric` for Early Blight).
   - **Regression Test**: Added tests `A2` and `J1` in `test/real_field_diagnostic_validation_test.dart`.

2. **Core-8 Differential Question Registry (`FarmerQuestionService`)**:
   - **Problem**: Missing question pairs for Tomato, Groundnut, and Chilli differentials.
   - **Fix**: Registered verified candidate pairs with explicit botanical feature discriminators (`tomato_early_vs_late_blight`, `groundnut_early_vs_late_tikka`, `chilli_thrips_vs_mites`).
   - **Regression Test**: Added tests `F1`, `F2`, `G1`, and `H1` in `test/real_field_diagnostic_validation_test.dart`.

---

### 5. Final Verification & Artifact Status

```powershell
flutter test
# Result: All 101 tests passed across 5 test suites (100% Pass Rate)

flutter analyze lib/features/ test/ tool/
# Result: No issues found! (0 errors, 0 warnings)

flutter build apk --debug
# Result: Built build\app\outputs\flutter-apk\app-debug.apk in 50.9s
```
