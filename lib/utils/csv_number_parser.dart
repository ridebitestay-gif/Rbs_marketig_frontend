import 'dart:convert';
import 'dart:typed_data';

/// Result of inspecting and normalizing an uploaded CSV or raw number list.
class CsvPreparationResult {
  const CsvPreparationResult({
    required this.bytes,
    required this.detectedNumbersOnly,
    required this.extractedCount,
    required this.normalizedFileName,
  });

  final Uint8List bytes;
  final bool detectedNumbersOnly;
  final int extractedCount;
  final String normalizedFileName;
}

/// Normalizes numbers-only CSVs (comma-separated, newline-separated, or headerless)
/// into the exact header schema expected by `POST /contacts/import`:
/// `hospital_name / organization_name, contact_person, mobile_number, city, contact_type, source, consent_status`.
class CsvNumberParser {
  CsvNumberParser._();

  static const _knownHeaders = {
    'mobile_number',
    'phone',
    'hospital_name',
    'organization_name',
    'contact_person',
    'city',
    'contact_type',
    'source',
    'consent_status',
  };

  static CsvPreparationResult prepareCsvBytes(
    Uint8List rawBytes, {
    required String fileName,
    bool markConsentApproved = false,
  }) {
    var text = utf8.decode(rawBytes, allowMalformed: true);
    if (text.startsWith('\uFEFF')) {
      text = text.substring(1);
    }

    final lines = text
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    if (lines.isEmpty) {
      return CsvPreparationResult(
        bytes: rawBytes,
        detectedNumbersOnly: false,
        extractedCount: 0,
        normalizedFileName: fileName,
      );
    }

    final firstCols = _splitCsvLine(
      lines.first,
    ).map((c) => c.trim().toLowerCase()).toList();
    final hasKnownHeader = firstCols.any(_knownHeaders.contains);

    if (hasKnownHeader) {
      final hasConsentCol = firstCols.contains('consent_status');
      if (markConsentApproved && !hasConsentCol) {
        final buffer = StringBuffer('${lines.first},consent_status\n');
        for (var i = 1; i < lines.length; i++) {
          buffer.writeln('${lines[i]},approved');
        }
        return CsvPreparationResult(
          bytes: Uint8List.fromList(utf8.encode(buffer.toString())),
          detectedNumbersOnly: false,
          extractedCount: lines.length - 1,
          normalizedFileName: fileName,
        );
      }
      return CsvPreparationResult(
        bytes: Uint8List.fromList(utf8.encode(lines.join('\n'))),
        detectedNumbersOnly: false,
        extractedCount: (lines.length - 1).clamp(0, 1000000),
        normalizedFileName: fileName,
      );
    }

    // Numbers-only CSV / comma-separated / newline-separated input
    final numbers = extractPhoneNumbers(text);
    final consent = markConsentApproved ? 'approved' : 'pending';
    final buffer = StringBuffer(
      'organization_name,contact_person,mobile_number,city,contact_type,source,consent_status\n',
    );
    for (var i = 0; i < numbers.length; i++) {
      buffer.writeln(
        'Partner ${i + 1},,${numbers[i]},,Calling Contact,CSV Numbers Upload,$consent',
      );
    }
    final baseName = fileName.toLowerCase().endsWith('.csv')
        ? fileName
        : '${fileName.split('.').first}.csv';

    return CsvPreparationResult(
      bytes: Uint8List.fromList(utf8.encode(buffer.toString())),
      detectedNumbersOnly: true,
      extractedCount: numbers.length,
      normalizedFileName: baseName,
    );
  }

  /// Extracts normalized phone tokens from comma, semicolon, tab, or newline-separated input.
  static List<String> extractPhoneNumbers(String input) {
    final rawTokens = input.split(RegExp(r'[,;\r\n\t]+'));
    final seen = <String>{};
    final result = <String>[];

    for (final raw in rawTokens) {
      var token = raw
          .trim()
          .replaceAll(RegExp(r'^["\x27]|["\x27]$'), '')
          .trim();
      if (token.isEmpty) continue;
      final lower = token.toLowerCase();
      if (lower == 'mobile' ||
          lower == 'mobile_number' ||
          lower == 'phone' ||
          lower == 'number' ||
          lower == 'numbers' ||
          lower == 'contact') {
        continue;
      }

      // Remove spaces, hyphens, parentheses
      token = token.replaceAll(RegExp(r'[\s\-()]'), '');
      if (token.isEmpty) continue;

      // Normalize Indian numbers consistently for backend validation
      if (RegExp(r'^[6-9]\d{9}$').hasMatch(token)) {
        token = '+91$token';
      } else if (RegExp(r'^91[6-9]\d{9}$').hasMatch(token)) {
        token = '+$token';
      } else if (RegExp(r'^0[6-9]\d{9}$').hasMatch(token)) {
        token = '+91${token.substring(1)}';
      }

      if (seen.add(token)) {
        result.add(token);
      }
    }
    return result;
  }

  static List<String> _splitCsvLine(String line) {
    final result = <String>[];
    final current = StringBuffer();
    var inQuotes = false;
    for (var i = 0; i < line.length; i++) {
      final ch = line[i];
      if (ch == '"') {
        inQuotes = !inQuotes;
      } else if (ch == ',' && !inQuotes) {
        result.add(current.toString());
        current.clear();
      } else {
        current.write(ch);
      }
    }
    result.add(current.toString());
    return result;
  }
}
