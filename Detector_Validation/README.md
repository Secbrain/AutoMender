<div align="center">

<img src="../assets/automender-mark.svg" alt="AutoMender logo" width="76" />

# Detector Validation

### Per-Attempt Contract Sources, Detector Decisions, and Manual Review

[![Attempts](https://img.shields.io/badge/Repair%20Attempts-70-3776AB)](contracts/)
[![Categories](https://img.shields.io/badge/Bug%20Categories-7-8A2BE2)](../Bug_examples/README.md)
[![Workbook](https://img.shields.io/badge/Review%20Workbook-XLSX-217346?logo=microsoftexcel&logoColor=white)](sample_review_70.xlsx)

</div>

This directory provides 70 reconstructed, reference-assisted repair/control attempts across the seven bug categories used in AutoMender's evaluation. Each attempt links an original contract, a candidate repair, and source metadata to a row in the [review workbook](sample_review_70.xlsx).

The package supports case-level inspection of detector acceptance and manual review, including the disagreements discussed in Table XIV.

## 🧭 Quick Links

[📦 Package Contents](#package-contents) · [📋 Workbook Guide](#workbook-guide) · [📊 Recorded Summary](#recorded-summary) · [🔎 Disagreement Cases](#disagreement-cases) · [⚖️ Detector Semantics](#detector-semantics) · [🏠 Project Home](../README.md)

<a id="package-contents"></a>

## 📦 Package Contents

```text
Detector_Validation/
├── README.md
├── sample_review_70.xlsx
└── contracts/
    ├── reentrancy/                 # SC70-0001–SC70-0010
    ├── arithmetic/                 # SC70-0011–SC70-0020
    ├── unchecked_calls/            # SC70-0021–SC70-0030
    ├── optimized_operations/       # SC70-0031–SC70-0040
    ├── access_control/            # SC70-0041–SC70-0050
    ├── transaction_dependence/     # SC70-0051–SC70-0060
    └── block_dependence/           # SC70-0061–SC70-0070
```

Each `SC70-xxxx/` directory contains:

| File | Description |
|---|---|
| `original.sol` | Original input contract for the repair attempt |
| `candidate.sol` | Candidate submitted for detector assessment and manual review; not necessarily a successful repair |
| `metadata.json` | Attempt/source identifiers, relative paths, SHA-256 fingerprints, and recorded compiler versions |

The collection contains **70 distinct candidate files derived from 57 byte-distinct original contracts**. Multiple candidates may share the same original contract: the transaction-dependence category uses three originals, and optimized operations uses four. Accordingly, the unit of analysis is a **repair attempt**, not an independent original contract. Shared-source attempts should remain grouped when assessing uncertainty or constructing further data splits.

<a id="workbook-guide"></a>

## 📋 Workbook Guide

Open [`sample_review_70.xlsx`](sample_review_70.xlsx) and use `Sample_ID` to locate the corresponding contract directory. The workbook has two header rows, followed by 70 attempt records.

| Columns | Fields | Interpretation |
|---|---|---|
| A–C | `Sample_ID`, `Category`, `Original_Contract_ID` | Attempt identifier, evaluation category, and original source identifier |
| D | `Registered_Target_Bug_IDs` | Registered review scope; semicolon-separated IDs may include multiple bug types |
| E–F | `Source_Observation`, `Source_Line_Numbers` | Source-review notes and line references; inspect the actual source when checking an observation |
| G | `Candidate_SHA256` | Byte-level fingerprint of `candidate.sol` |
| H–M | `Detector_Original for Category` | Recorded findings on the original contract, in the six-tool order below |
| N–S | `Detector_Candidate` | Recorded findings on the repair candidate, in the same tool order |
| T | `Accepted Ind.` | Aggregate **detector** decision: `Accepted` or `Rejected`; not an independent-validation verdict |
| U | `Manual_Issue_Found_Original` | Whether manual review records an issue in the original contract |
| V | `Manual_Issue_Found_Candidate` | Whether manual review records an issue in the candidate |
| W | `Agreement Label in Workbook` | `Agreement`, false acceptance (`FA`), or false rejection (`FR`) |

The tool order in both detector groups is **SmartFast, VulHunter, SymX, Slither, Securify 2.0, and ILF**.

### 🏷️ Cell Conventions

| Value | Detector columns H–S | Manual-review columns U–V |
|---|---|---|
| `Yes` | The tool is recorded as reporting an in-scope finding | The reviewer records an in-scope issue |
| `No` | The tool is recorded as not reporting an in-scope finding | The reviewer records no in-scope issue |
| `-` | The bug type is outside the tool's declared support | Not used for the current manual-review records |

Annotations such as `Yes(for RE)` or `-(for ST)` restrict a cell to the named bug type.

A registered target is not itself proof that the original or candidate contains that bug. Likewise, manual `No` means no issue was recorded within the review scope—not that the entire contract is proven safe. Manual judgments can also cover repair-sensitive business behavior, such as payout amounts or beneficiaries, that is not represented by a detector's bug ID.

<a id="recorded-summary"></a>

## 📊 Recorded Summary

The following counts are derived from columns T and V of the packaged workbook. **Manual Pass** means `Manual_Issue_Found_Candidate = No`.

| Bug category | Attempts | Det. Accepted | Manual Pass | FA | FR | Agreement |
|---|---:|---:|---:|---:|---:|---:|
| Reentrancy | 10 | 8 | 8 | 1 | 1 | 80.0% |
| Arithmetic | 10 | 8 | 8 | 0 | 0 | 100.0% |
| Unchecked calls | 10 | 8 | 8 | 0 | 0 | 100.0% |
| Optimized operations | 10 | 8 | 9 | 0 | 1 | 90.0% |
| Access control | 10 | 8 | 7 | 1 | 0 | 90.0% |
| Transaction dependence | 10 | 8 | 8 | 0 | 0 | 100.0% |
| Block dependence | 10 | 8 | 7 | 1 | 0 | 90.0% |
| **Overall** | **70** | **56** | **55** | **3** | **2** | **92.9%** |

Agreement is calculated per repair attempt:

```text
Detector accepted + manual issue found     → FA
Detector rejected + no manual issue found  → FR
Otherwise                                 → Agreement

Agreement (%) = 100 × (Attempts − FA − FR) / Attempts
              = 100 × 65 / 70 = 92.9% (rounded)
```

<a id="disagreement-cases"></a>

## 🔎 Disagreement Cases

The current workbook records the following five disagreements. Links open the corresponding candidate source; the original and metadata are in the same directory.

| Attempt | Bug category | Detector decision | Manual issue found | Recorded label |
|---|---|---|---|---|
| [SC70-0008](contracts/reentrancy/SC70-0008/candidate.sol) | Reentrancy | Rejected | No | FR |
| [SC70-0009](contracts/reentrancy/SC70-0009/candidate.sol) | Reentrancy | Accepted | Yes | FA |
| [SC70-0038](contracts/optimized_operations/SC70-0038/candidate.sol) | Optimized operations | Rejected | No | FR |
| [SC70-0046](contracts/access_control/SC70-0046/candidate.sol) | Access control | Accepted | Yes | FA |
| [SC70-0062](contracts/block_dependence/SC70-0062/candidate.sol) | Block dependence | Accepted | Yes | FA |

These labels describe agreement with the recorded manual assessment.

<a id="detector-semantics"></a>

## ⚖️ Detector Semantics

The [detection-weight documentation](../Detection_weights/README.md) defines the bug-specific support matrix and signed-evidence design:

```text
Supported, reported finding                 → +P
Supported, successful, no finding reported   → −N
Unsupported, unavailable, timeout, or error  → no vote
```

Do not replace execution failures or missing reports with `No`, or encode them as unsupported (`-`). For a new run, retain the actual execution status separately. A supported tool's `No` is negative evidence, not proof of absence.

## 🔬 Evidence and Reuse

This directory includes contract sources, metadata, and the review workbook.

To recount the packaged files from the repository root:

```bash
find Detector_Validation/contracts -type f -name 'original.sol' | wc -l
find Detector_Validation/contracts -type f -name 'candidate.sol' | wc -l
find Detector_Validation/contracts -type f -name 'metadata.json' | wc -l
```

Each command should report `70`. 

---

<div align="center">

[AutoMender Home](../README.md) · [Dataset 1](../Dataset1/README.md) · [Detection Weights](../Detection_weights/README.md) · [Engineering Guide](../Code/README.md)

</div>
