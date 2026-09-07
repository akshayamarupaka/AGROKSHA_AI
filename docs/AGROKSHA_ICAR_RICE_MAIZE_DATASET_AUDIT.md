# AGROKSHA AI — ICAR Rice & Maize Dataset Audit Report

> **Generated:** 2026-08-28T17:19:11.514148Z (Automated Dataset Engineering Pipeline)
> **Dataset ID:** `icar_rice_maize`
> **License Status:** `ICAR_DATA_USE_LICENSE_REVIEW_REQUIRED`

---

## 1. Dataset Overview & Inventory

| Metric | Value | Status |
| :--- | :--- | :--- |
| **Dataset Source Path** | `C:\Users\saipr\OneDrive\Desktop\AGROKSHA\datasets\ICAR_Rice_Maize\extracted\dataset` | Verified |
| **Total Images Discovered** | `852` | Matches Inventory (852) |
| **Rice Images** | `452` | Matches Inventory (452) |
| **Maize Images** | `400` | Matches Inventory (400) |
| **Corrupt / Unreadable Images** | `0` | 0 Corrupt |
| **Unsupported Files** | `0` | 0 Unsupported |
| **Unique SHA-256 Hashes** | `835` | Validated |
| **Duplicate Hash Groups** | `17` | 17 Groups (34 Images) |

---

## 2. Canonical Class Distribution

| Crop | Category | Original Folder Label | Canonical Condition ID | Count | Mapping Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **MAIZE** | `disease` | `01_maydis_leaf_blight` | `maize_maydis_leaf_blight` | **50** | `VERIFIED` |
| **MAIZE** | `disease` | `02_turcicum_leaf_blight` | `maize_turcicum_leaf_blight` | **50** | `VERIFIED` |
| **MAIZE** | `disease` | `03_curvularia_leaf_spot` | `maize_curvularia_leaf_spot` | **50** | `VERIFIED` |
| **MAIZE** | `disease` | `04_sorghum_downy_mildew` | `maize_sorghum_downy_mildew` | **50** | `VERIFIED` |
| **MAIZE** | `healthy` | `Healthy` | `maize_healthy` | **50** | `VERIFIED` |
| **MAIZE** | `pest` | `01_aphid` | `maize_aphid` | **50** | `VERIFIED` |
| **MAIZE** | `pest` | `02_fall_armyworm` | `maize_fall_armyworm` | **50** | `VERIFIED` |
| **MAIZE** | `pest` | `03_FAW_symptoms` | `maize_faw_symptoms` | **50** | `VERIFIED` |
| **RICE** | `disease` | `01_Bacterial_leaf_blight` | `rice_bacterial_leaf_blight` | **50** | `VERIFIED` |
| **RICE** | `disease` | `02_Brown_spot` | `rice_brown_spot` | **50** | `VERIFIED` |
| **RICE** | `disease` | `03_False_smut` | `rice_false_smut` | **50** | `VERIFIED` |
| **RICE** | `disease` | `04_leaf_sheath_blight` | `rice_sheath_blight` | **50** | `VERIFIED` |
| **RICE** | `healthy` | `Healthy` | `rice_healthy` | **50** | `VERIFIED` |
| **RICE** | `pest` | `05_Leaf_folder` | `rice_leaf_folder` | **50** | `VERIFIED` |
| **RICE** | `pest` | `06_Rice_skipper` | `rice_rice_skipper` | **50** | `VERIFIED` |
| **RICE** | `pest` | `07_White_stem_borer` | `rice_white_stem_borer` | **52** | `VERIFIED` |
| **RICE** | `pest` | `08_Yellow_stem_borer` | `rice_yellow_stem_borer` | **50** | `VERIFIED` |

---

## 3. Duplicate Image Audit

A total of **17 duplicate SHA-256 groups** (34 total files) were detected across the dataset.
All duplicate groups are confirmed to be intra-class duplicates.

| Group | SHA-256 Prefix | Count | File Paths |
| :--- | :--- | :--- | :--- |
| 1 | `fec4992a7210...` | 2 | `Maize/Insect-pests/01_aphid/Maize_Aphid 217.jpg`<br>`Maize/Insect-pests/01_aphid/Maize_Aphid 224.jpg` |
| 2 | `a4290cac8929...` | 2 | `Rice/Disease/01_Bacterial_leaf_blight/7c1c5c16-ac7e-400b-9663-6f1e761ab387.Jpg`<br>`Rice/Disease/01_Bacterial_leaf_blight/7d2f4003-613b-4882-aaa7-177d58ef8626.Jpg` |
| 3 | `c39707cadc90...` | 2 | `Rice/Disease/01_Bacterial_leaf_blight/7d182f7e-ad60-44be-bf50-78aa28a1c9a7.Jpg`<br>`Rice/Disease/01_Bacterial_leaf_blight/8cdd598d-998a-4c73-9f7d-3afdcd6ccf9f.Jpg` |
| 4 | `4174fe6b5c74...` | 2 | `Rice/Disease/01_Bacterial_leaf_blight/7f2d5ff6-1262-4304-be56-84de191babf0.Jpg`<br>`Rice/Disease/01_Bacterial_leaf_blight/7fc7de25-909d-45d0-b544-9db54d294013.Jpg` |
| 5 | `a55cea0969ed...` | 2 | `Rice/Disease/01_Bacterial_leaf_blight/8a7cd835-8311-4f96-be3b-74669b49a6bc.Jpg`<br>`Rice/Disease/01_Bacterial_leaf_blight/8c6ae996-2353-4cfa-8b93-7b252a01b0bc.Jpg` |
| 6 | `d6da1cc4d848...` | 2 | `Rice/Healthy/0d4e4fed-e804-4ab2-843f-7e2652d947c4.Jpg`<br>`Rice/Healthy/2a2ad0c4-6580-4539-b7de-6f698866db48.Jpg` |
| 7 | `2840384899d1...` | 2 | `Rice/Healthy/0e60d693-ab49-4891-89c6-0e611fe54815.Jpg`<br>`Rice/Healthy/2ca77713-9b84-4deb-b721-1a2f80a30a6f.Jpg` |
| 8 | `bf0064b2853d...` | 2 | `Rice/Insect-pests/05_Leaf_folder/09_Leaf_folder_insect_004.jpg`<br>`Rice/Insect-pests/05_Leaf_folder/09_Leaf_folder_insect_097.jpg` |
| 9 | `04f7306e8804...` | 2 | `Rice/Insect-pests/06_Rice_skipper/7aaf2921-b68d-44fa-832d-067c2dd51e52.Jpg`<br>`Rice/Insect-pests/06_Rice_skipper/8b598f45-1f7d-4998-894f-ae1302411840.Jpg` |
| 10 | `d09ccaf8dc72...` | 2 | `Rice/Insect-pests/06_Rice_skipper/7af32538-dd19-4571-8a6f-75955f4df131.Jpg`<br>`Rice/Insect-pests/06_Rice_skipper/7cd8fe51-e7de-471a-8742-ead97b8bad00.Jpg` |
| 11 | `822576e3dff6...` | 2 | `Rice/Insect-pests/06_Rice_skipper/7cc95bf0-c89c-4c9c-89f6-2c2025076305.Jpg`<br>`Rice/Insect-pests/06_Rice_skipper/8b56807f-9a81-408a-b61e-901e020b44ce.Jpg` |
| 12 | `7bff659cf2e1...` | 2 | `Rice/Insect-pests/06_Rice_skipper/7e28c7bb-e1d2-4a37-a263-c0687ba8ba57.Jpg`<br>`Rice/Insect-pests/06_Rice_skipper/7fccb0de-0147-439a-be91-3d782b9cbd12.Jpg` |
| 13 | `471c14a5f96b...` | 2 | `Rice/Insect-pests/07_White_stem_borer/7e440dd4-76f4-4525-8ab9-4899ef00b4f5.Jpg`<br>`Rice/Insect-pests/07_White_stem_borer/9b748b3f-cc3f-4cd3-8785-4dea9f455b24.Jpg` |
| 14 | `db64b96a4036...` | 2 | `Rice/Insect-pests/08_Yellow_stem_borer/09bcb260-9ceb-4c30-bc6b-d2cefa4fcd1b.Jpg`<br>`Rice/Insect-pests/08_Yellow_stem_borer/7e2619e9-620e-46b7-9f27-7e8ce9e19066.Jpg` |
| 15 | `09c65b7db632...` | 2 | `Rice/Insect-pests/08_Yellow_stem_borer/15_Yellow_stem_borer_022.jpg`<br>`Rice/Insect-pests/08_Yellow_stem_borer/15_Yellow_stem_borer_171.jpg` |
| 16 | `87d48ee70a19...` | 2 | `Rice/Insect-pests/08_Yellow_stem_borer/8a7a57dc-abee-4146-b716-3b325627a731.Jpg`<br>`Rice/Insect-pests/08_Yellow_stem_borer/8bc73264-5347-42d0-bcdd-799521319f0f.Jpg` |
| 17 | `22db9a3edf71...` | 2 | `Rice/Insect-pests/08_Yellow_stem_borer/8ecf7a2d-d319-4111-bfa2-a4b622074af6.Jpg`<br>`Rice/Insect-pests/08_Yellow_stem_borer/9e9eab8e-f20f-4032-b14d-31d8bace0c2a.Jpg` |

---

## 4. Deterministic Dataset Splits (70 / 15 / 15)

> **Split Strategy:** Stratified per-class split with fixed seed `42`.
> **Zero-Leakage Constraint:** Duplicate hash groups are atomically assigned to the same partition.

| Partition | Target % | Actual Count | Actual % |
| :--- | :--- | :--- | :--- |
| **Train** | 70.0% | **596** | 69.95305164319248% |
| **Validation** | 15.0% | **137** | 16.079812206572768% |
| **Test (Isolated)** | 15.0% | **119** | 13.96713615023474% |
| **Total** | 100.0% | **852** | 100.0% |

### Per-Class Split Breakdown

| Class Key | Train | Validation | Test | Total |
| :--- | :--- | :--- | :--- | :--- |
| `maize:maize_aphid` | 35 | 8 | 7 | 50 |
| `maize:maize_curvularia_leaf_spot` | 35 | 8 | 7 | 50 |
| `maize:maize_fall_armyworm` | 35 | 8 | 7 | 50 |
| `maize:maize_faw_symptoms` | 35 | 8 | 7 | 50 |
| `maize:maize_healthy` | 35 | 8 | 7 | 50 |
| `maize:maize_maydis_leaf_blight` | 35 | 8 | 7 | 50 |
| `maize:maize_sorghum_downy_mildew` | 35 | 8 | 7 | 50 |
| `maize:maize_turcicum_leaf_blight` | 35 | 8 | 7 | 50 |
| `rice:rice_bacterial_leaf_blight` | 35 | 8 | 7 | 50 |
| `rice:rice_brown_spot` | 35 | 8 | 7 | 50 |
| `rice:rice_false_smut` | 35 | 8 | 7 | 50 |
| `rice:rice_healthy` | 35 | 8 | 7 | 50 |
| `rice:rice_leaf_folder` | 35 | 8 | 7 | 50 |
| `rice:rice_rice_skipper` | 35 | 8 | 7 | 50 |
| `rice:rice_sheath_blight` | 35 | 8 | 7 | 50 |
| `rice:rice_white_stem_borer` | 36 | 8 | 8 | 52 |
| `rice:rice_yellow_stem_borer` | 35 | 9 | 6 | 50 |

---

## 5. Licensing & Governance Compliance

- **License Status:** `ICAR_DATA_USE_LICENSE_REVIEW_REQUIRED`
- **Commercial Claims:** None. The dataset is strictly held in research/audit staging under ICAR Data Use terms.
- **Dataset Immutability:** Original files in the source dataset remain 100% untouched and unmodified.

