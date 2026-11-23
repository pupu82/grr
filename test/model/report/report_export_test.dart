import 'package:flutter_test/flutter_test.dart';
import 'package:grr/model/report/report_export.dart';

Map<String, dynamic> _json({
  Object? status = 'completed',
  Object? format = 'csv',
  Object? downloadUrl = 'https://api.example.test/api/v1/exports/uuid/download',
  Object? error,
  bool includeCompletedAt = true,
}) {
  return <String, dynamic>{
    'id': 'export-uuid',
    'session_id': 'session-uuid',
    'format': format,
    'status': status,
    'file_name': 'grr-evaluation-ses-2026-0001.csv',
    'download_url': ?downloadUrl,
    'error': ?error,
    'created_at': '2026-11-23T07:30:00+00:00',
    if (includeCompletedAt) 'completed_at': '2026-11-23T07:30:04+00:00',
  };
}

void main() {
  group('ReportExportFormat.tryParse', () {
    test('accepts exact backend values', () {
      expect(ReportExportFormat.tryParse('xlsx'), ReportExportFormat.xlsx);
      expect(ReportExportFormat.tryParse('csv'), ReportExportFormat.csv);
    });

    test('returns null for unknown values', () {
      expect(ReportExportFormat.tryParse('pdf'), isNull);
      expect(ReportExportFormat.tryParse(null), isNull);
      expect(ReportExportFormat.tryParse(7), isNull);
    });
  });

  group('ReportExportStatus.tryParse', () {
    test('accepts exact backend values', () {
      expect(
        ReportExportStatus.tryParse('pending'),
        ReportExportStatus.pending,
      );
      expect(
        ReportExportStatus.tryParse('processing'),
        ReportExportStatus.processing,
      );
      expect(
        ReportExportStatus.tryParse('completed'),
        ReportExportStatus.completed,
      );
      expect(ReportExportStatus.tryParse('failed'), ReportExportStatus.failed);
    });

    test('returns null for unknown values', () {
      expect(ReportExportStatus.tryParse('queued'), isNull);
      expect(ReportExportStatus.tryParse(null), isNull);
    });

    test('exposes only completed and failed as terminal', () {
      expect(ReportExportStatus.pending.isTerminal, isFalse);
      expect(ReportExportStatus.processing.isTerminal, isFalse);
      expect(ReportExportStatus.completed.isTerminal, isTrue);
      expect(ReportExportStatus.failed.isTerminal, isTrue);
    });
  });

  group('ReportExport.fromResponse', () {
    test('parses the completed single-model envelope', () {
      final export = ReportExport.fromResponse(<String, dynamic>{
        'data': _json(),
      });

      expect(export.id, 'export-uuid');
      expect(export.sessionId, 'session-uuid');
      expect(export.format, ReportExportFormat.csv);
      expect(export.status, ReportExportStatus.completed);
      expect(export.fileName, 'grr-evaluation-ses-2026-0001.csv');
      expect(
        export.downloadUrl,
        'https://api.example.test/api/v1/exports/uuid/download',
      );
      expect(export.error, isNull);
      expect(export.createdAt.toUtc(), DateTime.utc(2026, 11, 23, 7, 30));
      expect(export.completedAt?.toUtc(), DateTime.utc(2026, 11, 23, 7, 30, 4));
      expect(export.canOpen, isTrue);
    });

    test('keeps nulls for fields the backend omits', () {
      final export = ReportExport.fromResponse(<String, dynamic>{
        'data': _json(
          status: 'pending',
          downloadUrl: null,
          error: null,
          includeCompletedAt: false,
        ),
      });

      expect(export.status, ReportExportStatus.pending);
      expect(export.downloadUrl, isNull);
      expect(export.error, isNull);
      expect(export.completedAt, isNull);
      expect(export.canOpen, isFalse);
    });

    test('parses a failed export without a download URL', () {
      final export = ReportExport.fromResponse(<String, dynamic>{
        'data': _json(
          status: 'failed',
          downloadUrl: null,
          error: 'queue job failed',
          includeCompletedAt: false,
        ),
      });

      expect(export.status, ReportExportStatus.failed);
      expect(export.error, 'queue job failed');
      expect(export.downloadUrl, isNull);
      expect(export.canOpen, isFalse);
    });

    test('tolerates unknown enum values instead of crashing', () {
      final export = ReportExport.fromResponse(<String, dynamic>{
        'data': _json(status: 'archived', format: 'pdf'),
      });

      expect(export.status, isNull);
      expect(export.format, isNull);
      expect(export.canOpen, isFalse);
    });

    test('does not allow opening a URL when the status is not completed', () {
      final export = ReportExport.fromResponse(<String, dynamic>{
        'data': _json(status: 'processing'),
      });

      expect(export.downloadUrl, isNotNull);
      expect(export.canOpen, isFalse);
    });

    test('rejects a non-object payload', () {
      expect(
        () => ReportExport.fromResponse('not a json map'),
        throwsFormatException,
      );
    });
  });

  group('ReportExport.toJson', () {
    test('round-trips backend field names and values', () {
      final original = ReportExport.fromResponse(<String, dynamic>{
        'data': _json(),
      });

      final json = original.toJson();
      expect(json['id'], 'export-uuid');
      expect(json['session_id'], 'session-uuid');
      expect(json['format'], 'csv');
      expect(json['status'], 'completed');
      expect(json['file_name'], 'grr-evaluation-ses-2026-0001.csv');
      expect(json['download_url'], isA<String>());
      expect(json.containsKey('error'), isFalse);
      expect(ReportExport.fromJson(json).status, ReportExportStatus.completed);
    });
  });
}
