Project Overview

The ICM Anomaly Detector is a Ruby-based tool designed to identify potential issues in hydraulic models created using Innovyze InfoWorks ICM. The system analyses hydraulic model data, applies predefined anomaly detection rules and produces structured audit reports. It also imports existing ICM validation messages to provide additional evidence and help connect validation warnings to the detector's own findings.

The overall aim is to improve the identification, organisation and traceability of potential hydraulic modelling issues.

=== Sprint 1 - Validation CSV Importer ===
Objective: build a ruby function that imports previously exported ICM validation messages from CSV files wwithout requiring ICM to be open.

Work completed:

Implemented CSV importing using Ruby's built-in CSV library.

Created VALIDATION_COLUMNS to map ICM CSV headings to structured Ruby hash keys.

Implemented import_validation_csv to read validation messages.

Added support for extracting message types, codes, object information, fields, scenarios and priorities.

Preserved duplicate validation messages rather than removing identical entries.

Added source filename and original CSV line number to imported records.

Implemented handling of incomplete CSV exports. 

Testing:

Tested the complete sample export containing five validation messages.

Checked that duplicate warnings were retained.

Tested the shorter sample export to verify incomplete imports are identified.

=== Sprint 2 - ICM Audit and Anomaly Detection ===
Objective: build the core and functionality to analyse hydraulic model data and identify potential anomalies.

Work Completed

Developed an ICM adapter to extract model information.

Converted ICM network objects into Ruby hashes.

Extracted node, conduit and link information.

Implemented reusable anomaly detection rules.

Added checks for missing ground levels, chamber floor levels, connectivity, conduit lengths and gradients.

Implemented audit result handling.

Added result summaries showing passes, findings and unevaluated checks.

Created fake ICM data to test the audit functionality without requiring a live ICM model.

Testing:

Tested audit functionality using fake hydraulic network data.

Verified that expected findings were detected.

Checked that missing or unusable data could be handled without incorrectly reporting a successful check.

Ran the existing audit and Sprint 2 test scripts.

=== Sprint 3 - ICM Validation Messages as Structured Evidence === 
Objective: Import existing ICM validation messages, classify known message families and link them to the anomaly detector's results.

Work Completed:

CSV Importing

Reviewed the ICM validation CSV headings.

Confirmed that VALIDATION_COLUMNS matches the sample export headings.

Imported validation messages into structured Ruby hashes.

Added checks for missing required CSV columns.

Added object ID validation to prevent messages without identifiable model objects from being imported.

Preserved the original CSV data and source line number.

Message Classification

Created MESSAGE_CATALOGUE to identify known validation message families.

Current catalogue entries:

Family

Validation code

Related detector rule

ground_level_missing

E1001

ground_level_present

floor_above_ground

W2001

floor_below_ground

gradient_adverse

W2002

gradient_downhill

Implemented:

classify_message to match validation messages using both their codes and text patterns.

classify_all to assign message families and mapping statuses.

Unknown messages remain in the imported dataset rather than being discarded.

validation_totals to calculate message counts grouped by scenario and type.

Evidence Linking

Implemented link_to_findings.

Added matching using the hydraulic object ID and related detector rule.

Designed the function to connect existing ICM validation messages to the detector's own results.

Sample Import Results

Input file: sample_validation_export.csv

Metric

Result

Messages imported

5

Errors

1

Warnings

3

Information messages

1

Mapped messages

3

Unknown messages

2

Unknown messages currently include:

W2002 – Upstream invert differs from node.

I9000 – Outfall has no level data.

These have not been added to the catalogue because their classification and relationship to detector rules still need to be confirmed.

Input Validation Testing

Added an object ID check to import_validation_csv.

The importer now rejects records with missing or whitespace-only object IDs and raises an error identifying the CSV line.

Tests performed:

Test

Expected result

Actual result

Valid CSV export

Import all five messages

Passed

Missing object ID

Raise descriptive error

Passed

Reconcile imported error and warning totals against the ICM validation window for the same scenario.

Review unknown validation messages with the modelling lead.

Confirm whether additional message families should be added to MESSAGE_CATALOGUE.

Trace an exported validation message through classification to its corresponding detector result.

Expand automated tests for classification and evidence linking.

=== FUTURE IMPROVEMENTS ===

Expand the validation message catalogue as additional message families are confirmed.

Improve error handling for malformed and incomplete CSV records.

Improve traceability between ICM validation messages and anomaly detection results.

Expand automated test coverage.

Improve audit report formatting and usability.

Explore additional anomaly detection rules for hydraulic model validation.

=== Development Principles ===

The project aims to follow these principles:

Modularity: Keep importing, classification, auditing and reporting responsibilities separate.

Reusability: Write methods that can be reused across different scripts and model networks.

Reliability: Validate input data and handle missing or unusable values safely.

Testability: Use automated tests and fake ICM data where possible.

Traceability: Preserve the source of validation messages and link findings to specific hydraulic model objects.

Maintainability: Keep code readable and make future changes straightforward.