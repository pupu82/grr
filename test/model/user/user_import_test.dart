import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:aaa/model/user/user_import.dart';

Map<String, dynamic> _previewJson() {
  return <String, dynamic>{
    'id': 'batch-uuid-1',
    'filename': 'users.csv',
    'counts': <String, dynamic>{'create': 1, 'update': 2, 'skip': 1},
    'expires_at': '2026-11-23T11:30:00+00:00',
    'rows': <Map<String, dynamic>>[
      <String, dynamic>{
        'row': 2,
        'employee_code': 'EMP-1000',
        'name': 'Siti Inspector',
        'team_name': 'QC A',
        'line_code': 'STT-1',
        'line_id': 7,
        'reset_password': false,
        'action': 'create',
        'issues': <String>[],
        'team_id': 3,
        'user_id': null,
      },
      <String, dynamic>{
        'row': 3,
        'employee_code': 'EMP-1001',
        'name': 'Rina',
        'team_name': null,
        'line_code': null,
        'line_id': null,
        'reset_password': true,
        'action': 'skip',
        'issues': <String>['team_not_found', 'future_issue'],
        'team_id': null,
        'user_id': 'user-uuid-1',
      },
    ],
  };
}

Map<String, dynamic> _confirmationJson() {
  return <String, dynamic>{
    'import_batch_id': 'batch-uuid-1',
    'counts': <String, dynamic>{
      'created': 1,
      'updated': 1,
      'reset': 1,
      'skipped': 1,
    },
    'results': <Map<String, dynamic>>[
      <String, dynamic>{
        'row': 2,
        'employee_code': 'EMP-1000',
        'action': 'created',
        'issues': <String>[],
        'user': <String, dynamic>{
          'id': 'user-uuid-2',
          'employee_code': 'EMP-1000',
          'name': 'Siti Inspector',
        },
        'temporary_password': 'TempPass123!',
      },
      <String, dynamic>{
        'row': 3,
        'employee_code': 'EMP-1001',
        'action': 'skipped',
        'issues': <String>['duplicate_in_file'],
        'user': null,
        'temporary_password': null,
      },
    ],
  };
}

void main() {
  group('UserImport enums', () {
    test('template formats use exact backend values', () {
      expect(
        ImportTemplateFormat.values.map((format) => format.apiValue),
        <String>['xlsx', 'csv'],
      );
      expect(ImportTemplateFormat.tryParse(' CSV '), ImportTemplateFormat.csv);
      expect(ImportTemplateFormat.tryParse('pdf'), isNull);
      expect(ImportTemplateFormat.tryParse(null), isNull);
    });

    test('preview actions use exact backend values', () {
      expect(
        UserImportPreviewAction.values.map((action) => action.apiValue),
        <String>['create', 'update', 'skip'],
      );
      expect(
        UserImportPreviewAction.tryParse(' UPDATE '),
        UserImportPreviewAction.update,
      );
      expect(UserImportPreviewAction.tryParse('unknown'), isNull);
      expect(UserImportPreviewAction.tryParse(7), isNull);
    });

    test('confirm actions use exact backend values', () {
      expect(
        UserImportConfirmAction.values.map((action) => action.apiValue),
        <String>['created', 'updated', 'reset', 'skipped'],
      );
      expect(
        UserImportConfirmAction.tryParse('reset'),
        UserImportConfirmAction.reset,
      );
      expect(UserImportConfirmAction.tryParse('created_x'), isNull);
    });

    test('issue codes use exact backend values', () {
      expect(
        UserImportIssueCode.values.map((issue) => issue.apiValue),
        <String>[
          'employee_code_required',
          'employee_code_too_long',
          'name_required',
          'name_too_long',
          'reset_password_invalid',
          'team_not_found',
          'team_name_ambiguous',
          'line_not_found',
          'duplicate_in_file',
          'employee_code_deleted',
        ],
      );
      expect(
        UserImportIssueCode.tryParse('team_name_ambiguous'),
        UserImportIssueCode.teamNameAmbiguous,
      );
      expect(
        UserImportIssueCode.tryParse('line_not_found'),
        UserImportIssueCode.lineNotFound,
      );
      expect(UserImportIssueCode.tryParse('unexpected'), isNull);
      expect(UserImportIssueCode.tryParse(null), isNull);
    });
  });

  group('UserImportTemplateDownload', () {
    test('keeps the requested format and byte payload', () {
      final bytes = Uint8List.fromList(<int>[1, 2, 3]);
      final download = UserImportTemplateDownload(
        fileName: 'template.xlsx',
        format: ImportTemplateFormat.xlsx,
        bytes: bytes,
      );

      expect(download.bytes, same(bytes));
      expect(download.format, ImportTemplateFormat.xlsx);
      expect(download.toString(), contains('template.xlsx'));
      expect(download.toString(), isNot(contains('1, 2, 3')));
    });
  });

  group('UserImportPreview.fromJson', () {
    test('parses counts, rows and the expiry timestamp', () {
      final preview = UserImportPreview.fromJson(_previewJson());

      expect(preview.id, 'batch-uuid-1');
      expect(preview.filename, 'users.csv');
      expect(preview.expiresAt, DateTime.parse('2026-11-23T11:30:00+00:00'));
      expect(preview.counts.create, 1);
      expect(preview.counts.update, 2);
      expect(preview.counts.skip, 1);
      expect(preview.rows, hasLength(2));

      final first = preview.rows.first;
      expect(first.row, 2);
      expect(first.employeeCode, 'EMP-1000');
      expect(first.name, 'Siti Inspector');
      expect(first.teamName, 'QC A');
      expect(first.teamId, 3);
      expect(first.lineCode, 'STT-1');
      expect(first.lineId, 7);
      expect(first.userId, isNull);
      expect(first.resetPassword, isFalse);
      expect(first.action, UserImportPreviewAction.create);
      expect(first.issues, isEmpty);

      final second = preview.rows.last;
      expect(second.teamName, isNull);
      expect(second.teamId, isNull);
      expect(second.lineCode, isNull);
      expect(second.lineId, isNull);
      expect(second.userId, 'user-uuid-1');
      expect(second.resetPassword, isTrue);
      expect(second.action, UserImportPreviewAction.skip);
      expect(second.issues, <UserImportIssueCode>[
        UserImportIssueCode.teamNotFound,
      ]);
    });

    test('keeps unknown actions null and ignores unknown issue codes', () {
      final preview = UserImportPreview.fromJson(<String, dynamic>{
        'id': 'batch-2',
        'filename': 'people.xlsx',
        'rows': <Map<String, dynamic>>[
          <String, dynamic>{
            'row': 9,
            'employee_code': 'EMP-9',
            'action': 'archive',
            'issues': <String>['employee_code_deleted', 'not_in_contract'],
          },
        ],
      });

      expect(preview.expiresAt, isNull);
      expect(
        preview.counts,
        const UserImportPreviewCounts(create: 0, update: 0, skip: 0),
      );
      expect(preview.rows.single.action, isNull);
      expect(preview.rows.single.name, '');
      expect(preview.rows.single.issues, <UserImportIssueCode>[
        UserImportIssueCode.employeeCodeDeleted,
      ]);
    });

    test('rejects a row without a row number', () {
      expect(
        () => UserImportPreview.fromJson(<String, dynamic>{
          'id': 'batch-3',
          'filename': 'users.csv',
          'rows': <Map<String, dynamic>>[
            <String, dynamic>{'employee_code': 'EMP-1'},
          ],
        }),
        throwsFormatException,
      );
    });

    test('serializes back to backend field names', () {
      final json = UserImportPreview.fromJson(_previewJson()).toJson();

      expect(json['filename'], 'users.csv');
      expect(json['counts'], <String, dynamic>{
        'create': 1,
        'update': 2,
        'skip': 1,
      });
      final row = (json['rows'] as List).first as Map<String, dynamic>;
      expect(row['employee_code'], 'EMP-1000');
      expect(row['line_code'], 'STT-1');
      expect(row['line_id'], 7);
      expect(row['action'], 'create');
      expect(row['issues'], isEmpty);
    });
  });

  group('UserImportConfirmation.fromJson', () {
    test('parses typed users and a one-time password', () {
      final confirmation = UserImportConfirmation.fromJson(_confirmationJson());

      expect(confirmation.importBatchId, 'batch-uuid-1');
      expect(confirmation.counts.created, 1);
      expect(confirmation.counts.updated, 1);
      expect(confirmation.counts.reset, 1);
      expect(confirmation.counts.skipped, 1);

      final created = confirmation.results.first;
      expect(created.row, 2);
      expect(created.employeeCode, 'EMP-1000');
      expect(created.action, UserImportConfirmAction.created);
      expect(created.issues, isEmpty);
      expect(created.user, isA<UserImportResultUser>());
      expect(created.user!.uuid, 'user-uuid-2');
      expect(created.user!.name, 'Siti Inspector');
      expect(created.temporaryPassword, 'TempPass123!');

      final skipped = confirmation.results.last;
      expect(skipped.action, UserImportConfirmAction.skipped);
      expect(skipped.user, isNull);
      expect(skipped.temporaryPassword, isNull);
      expect(skipped.issues, <UserImportIssueCode>[
        UserImportIssueCode.duplicateInFile,
      ]);
    });

    test(
      'keeps unknown actions null and falls back for a missing user name',
      () {
        final confirmation = UserImportConfirmation.fromJson(<String, dynamic>{
          'import_batch_id': 'batch-4',
          'results': <Map<String, dynamic>>[
            <String, dynamic>{
              'row': 1,
              'employee_code': 'EMP-1',
              'action': 'merged',
              'user': <String, dynamic>{
                'id': 'uuid-1',
                'employee_code': 'EMP-1',
              },
            },
          ],
        });

        expect(
          confirmation.counts,
          const UserImportConfirmCounts(
            created: 0,
            updated: 0,
            reset: 0,
            skipped: 0,
          ),
        );
        expect(confirmation.results.single.action, isNull);
        expect(confirmation.results.single.user!.name, 'EMP-1');
        expect(confirmation.results.single.temporaryPassword, isNull);
      },
    );

    test('redacts temporary passwords from diagnostic output', () {
      final confirmation = UserImportConfirmation.fromJson(_confirmationJson());

      expect(
        confirmation.results.first.toString(),
        isNot(contains('TempPass123!')),
      );
      expect(confirmation.toString(), isNot(contains('TempPass123!')));
    });

    test('serializes back to backend field names', () {
      final json = UserImportConfirmation.fromJson(_confirmationJson())
          .toJson();

      expect(json['import_batch_id'], 'batch-uuid-1');
      final result = (json['results'] as List).first as Map<String, dynamic>;
      expect(result['temporary_password'], 'TempPass123!');
      expect((result['user'] as Map)['id'], 'user-uuid-2');
    });
  });
}
