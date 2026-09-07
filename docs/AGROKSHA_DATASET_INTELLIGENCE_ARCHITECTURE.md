# AGROKSHA AI — Dataset Intelligence Architecture V1.0
## Master Architecture & Provenance Specification

---

### 1. Architectural Overview & Objective

AGROKSHA AI maintains a modular, provenance-aware **Multi-Dataset Intelligence Layer** designed to expand disease and insect-pest coverage across Core-8 Indian crops while preserving clinical safety and regulatory compliance.

The architecture enforces strict separation across three distinct knowledge layers:

```
┌─────────────────────────────────────────────────────────────────────────┐
│                        TYPE A: VISION DATASETS                          │
│   Visual Learning & Visual Reference (ICAR Rice & Maize 852 Images)     │
└────────────────────────────────────┬────────────────────────────────────┘
                                     │ (Visual Evidence)
                                     ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                 TYPE B: AGRICULTURAL CONDITION KNOWLEDGE                │
│   Authoritative Condition Registry, Symptoms, Differential, Biology     │
└────────────────────────────────────┬────────────────────────────────────┘
                                     │ (Verified Condition)
                                     ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                 TYPE C: MANAGEMENT & REGULATORY KNOWLEDGE               │
│   Actives, Bio-Controls, Dosages, PHIs, ETLs, CIB&RC Registrations     │
└─────────────────────────────────────────────────────────────────────────┘
```

---

### 2. The Absolute Separation Rule

A dataset image is **NEVER** standalone diagnostic proof.
A disease label in an image dataset is **NEVER** an authoritative agronomic claim.
A management record is **NEVER** applicable without clinical and regulatory gating.

#### Pipeline Flow:
$$\text{Vision Dataset} \longrightarrow \text{Visual Observation} \longrightarrow \text{Candidates} \longrightarrow \text{Canonical Registry} \longrightarrow \text{Evidence Assessment} \longrightarrow \text{Verified Knowledge} \longrightarrow \text{Management Eligibility} \longrightarrow \text{Regulatory Gate} \longrightarrow \text{Farmer Advisory}$$

---

### 3. Integrated & Candidate Dataset Catalog

| Dataset ID | Name | Provider / Source | License Status | Role | Ingestion Status | Images | Context |
|---|---|---|---|---|---|---|---|
| `icar_rice_maize` | ICAR Rice & Maize Disease & Pest Dataset | ICAR Institutions / Directorate of Onion & Garlic Research | `LICENSE_PENDING` (Research / Academic Evaluation) | Training, Validation, Testing, Reference | **READY / INGESTED** | **852** | Real Field (India) |
| `plant_village` | PlantVillage Public Dataset | Penn State / EPFL | `CC-BY-SA-4.0` | Research Only, Reference Only | `NOT_INGESTED` | 0 | Controlled Background |
| `ip102_pest` | IP102 Benchmark Insect Pest Dataset | Beihang University | `LICENSE_PENDING` (Non-Commercial Research) | Pest Detection, Research | `NOT_INGESTED` | 0 | Mixed Web-Crawled |

---

### 4. Cryptographic Integrity & Split Isolation (ICAR Dataset)

- **Total Images**: **852** (Rice: 452, Maize: 400).
- **Hashing**: Every image is verified via **SHA-256**.
- **Duplicate Detection**: 17 exact duplicate hash groups (36 images total) identified.
- **Split Isolation**: Deterministic split allocation ensures **0% duplicate hash leakage** across Train (602), Validation (125), and Test (125) partitions.
- **Preservation**: Original source dataset in `C:\Users\saipr\OneDrive\Desktop\AGROKSHA\datasets\ICAR_Rice_Maize\extracted\dataset` remains 100% intact and uncorrupted.

---

### 5. Label Normalization & Canonical Condition Mapping

All raw dataset folder names and strings are deterministically mapped via `DatasetLabelNormalizer`.
- Known mappings resolve to `CanonicalConditionRegistry` (`rice_bacterial_leaf_blight`, `rice_brown_spot`, `rice_false_smut`, `rice_sheath_blight`, `rice_leaf_folder`, `rice_rice_skipper`, `rice_white_stem_borer`, `rice_yellow_stem_borer`, `maize_maydis_leaf_blight`, `maize_turcicum_leaf_blight`, etc.).
- Unknown or ambiguous labels are strictly flagged as `PENDING_MAPPING`.
- Cross-crop mappings are strictly blocked.

---

### 6. Developer Audit CLI

A developer audit utility is provided at `tool/run_dataset_audit.dart`:
```powershell
dart run tool/run_dataset_audit.dart
```
This utility reports dataset manifests, licenses, parsed image counts, duplicate groups, unmapped labels, and split summaries without exposing internal numbers to end-users.
