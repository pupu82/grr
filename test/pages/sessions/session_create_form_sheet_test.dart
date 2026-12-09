import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aaa/api/session_api.dart';
import 'package:aaa/api/user_api.dart';
import 'package:aaa/components/forms/app_text_field.dart';
import 'package:aaa/components/forms/selection_picker.dart';
import 'package:aaa/constants/app_enums.dart';
import 'package:aaa/generated/localization/app_localizations.dart';
import 'package:aaa/model/master_data/part_type.dart';
import 'package:aaa/model/master_data/sample.dart';
import 'package:aaa/model/master_data/team.dart';
import 'package:aaa/model/pagination.dart';
import 'package:aaa/model/session/session_detail.dart';
import 'package:aaa/model/session/session_requests.dart';
import 'package:aaa/model/user/team_summary.dart';
import 'package:aaa/model/user/user.dart';
import 'package:aaa/pages/sessions/session_create_form_sheet.dart';
import 'package:aaa/store/master_data/master_data_store.dart';
import 'package:aaa/store/sessions/session_detail_store.dart';
import 'package:aaa/store/users/users_store.dart';
import 'package:aaa/theme/app_theme.dart';
import 'package:provider/provider.dart';

import '../../helpers/master_data_fakes.dart';
import '../../helpers/session_fakes.dart';

class _FakeUserApi extends UserApi {
  _FakeUserApi(this.pages) : super(Dio());

  final List<PagedList<User>> pages;
  final List<int> requestedPages = <int>[];

  @override
  Future<PagedList<User>> listUsers({
    AccountStatus? status,
    UserRole? role,
    int? teamId,
    String? search,
    int page = 1,
  }) async {
    requestedPages.add(page);
    return pages[page - 1];
  }
}

const User _inspectorA = User(
  uuid: 'uuid-a',
  employeeCode: 'EMP-A',
  name: 'Inspector A',
  role: UserRole.inspector,
  status: AccountStatus.active,
  team: TeamSummary(id: 3, name: 'Line 1'),
);

const User _inspectorB = User(
  uuid: 'uuid-b',
  employeeCode: 'EMP-B',
  name: 'Inspector B',
  role: UserRole.inspector,
  status: AccountStatus.active,
  team: TeamSummary(id: 3, name: 'Line 1'),
);

PagedList<User> _userPage(
  List<User> users, {
  required int page,
  required int lastPage,
}) {
  return PagedList<User>(
    items: users,
    meta: PageMeta(
      currentPage: page,
      lastPage: lastPage,
      perPage: 1,
      total: lastPage,
    ),
  );
}

class _FakeCreateSessionApi extends SessionApi {
  _FakeCreateSessionApi() : super(Dio());

  CreateSessionRequest? request;

  @override
  Future<SessionDetail> createSession(CreateSessionRequest value) async {
    request = value;
    return const SessionDetail(id: 'uuid-created');
  }
}

class _FakeUpdateSessionApi extends SessionApi {
  _FakeUpdateSessionApi() : super(Dio());

  UpdateSessionRequest? request;

  @override
  Future<void> updateSession(
    String sessionId,
    UpdateSessionRequest value,
  ) async {
    request = value;
  }

  @override
  Future<SessionDetail> fetchSession(String sessionId) async {
    return const SessionDetail(id: 'uuid-session', status: SessionStatus.draft);
  }
}

Widget _app({
  required MasterDataStore masterData,
  required UsersStore users,
  required SessionDetailStore sessions,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<MasterDataStore>.value(value: masterData),
      ChangeNotifierProvider<UsersStore>.value(value: users),
      ChangeNotifierProvider<SessionDetailStore>.value(value: sessions),
    ],
    child: MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('id'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => showCreateSessionSheet(context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
}

Widget _editApp({
  required MasterDataStore masterData,
  required UsersStore users,
  required SessionDetailStore sessions,
  required SessionDetail session,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<MasterDataStore>.value(value: masterData),
      ChangeNotifierProvider<UsersStore>.value(value: users),
      ChangeNotifierProvider<SessionDetailStore>.value(value: sessions),
    ],
    child: MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('id'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => showEditSessionSheet(context, session: session),
              child: const Text('edit'),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> _tapSave(WidgetTester tester) async {
  final scrollable = find
      .ancestor(of: find.text('Simpan'), matching: find.byType(Scrollable))
      .first;
  await tester.scrollUntilVisible(
    find.text('Simpan'),
    200,
    scrollable: scrollable,
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Simpan'));
  await tester.pumpAndSettle();
}

/// Scrolls the sheet until [text] can be tapped. The form is taller than the
/// test viewport once part types and samples are rendered.
Future<void> _tapText(WidgetTester tester, String text) async {
  final target = find.text(text);
  final scrollable = find
      .ancestor(of: target, matching: find.byType(Scrollable))
      .first;
  await tester.scrollUntilVisible(target, 200, scrollable: scrollable);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

FakeMasterDataApi _referenceApi({bool withTeams = true}) {
  return FakeMasterDataApi(
    teams: withTeams
        ? const <Team>[Team(id: 3, name: 'Line 1', plantId: 1)]
        : const <Team>[],
    partTypes: const <PartType>[PartType(id: 2, name: 'Upper')],
  );
}

void main() {
  testWidgets('counts active inspectors across every page', (tester) async {
    final userApi = _FakeUserApi(<PagedList<User>>[
      _userPage(const <User>[_inspectorA], page: 1, lastPage: 2),
      _userPage(const <User>[_inspectorB], page: 2, lastPage: 2),
    ]);

    await tester.pumpWidget(
      _app(
        masterData: MasterDataStore(api: _referenceApi()),
        users: UsersStore(api: userApi),
        sessions: SessionDetailStore(api: FakeSessionApi()),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(userApi.requestedPages, <int>[1, 2]);
    expect(find.text('0 inspektur dipilih'), findsOneWidget);

    await tester.tap(find.byType(AppPickerField).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pilih'));
    await tester.pumpAndSettle();

    expect(find.text('2 inspektur dipilih'), findsOneWidget);
  });

  testWidgets('warns when the reference data is incomplete', (tester) async {
    await tester.pumpWidget(
      _app(
        masterData: MasterDataStore(api: _referenceApi(withTeams: false)),
        users: UsersStore(
          api: _FakeUserApi(<PagedList<User>>[
            _userPage(const <User>[], page: 1, lastPage: 1),
          ]),
        ),
        sessions: SessionDetailStore(api: FakeSessionApi()),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Data referensi (tim, part type, inspektur) belum lengkap. '
        'Isi master data terlebih dahulu.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('loads samples and submits a session', (tester) async {
    final sessionApi = _FakeCreateSessionApi();
    final masterData = MasterDataStore(
      api: FakeMasterDataApi(
        teams: const <Team>[Team(id: 3, name: 'Line 1', plantId: 1)],
        partTypes: const <PartType>[PartType(id: 2, name: 'Upper')],
        samples: const <Sample>[Sample(id: 5, code: 'SMP-0001', partTypeId: 2)],
      ),
    );
    await tester.pumpWidget(
      _app(
        masterData: masterData,
        users: UsersStore(
          api: _FakeUserApi(<PagedList<User>>[
            _userPage(const <User>[_inspectorA], page: 1, lastPage: 1),
          ]),
        ),
        sessions: SessionDetailStore(api: sessionApi),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AppPickerField).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pilih'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilterChip, 'Upper'));
    await tester.pumpAndSettle();

    // A fresh admin has never opened the Samples tab, so the sheet must load
    // samples itself instead of relying on the master-data screen.
    expect(find.text('1 sampel tersedia'), findsOneWidget);
    await tester.tap(find.text('SMP-0001'));
    await tester.pumpAndSettle();

    await _tapSave(tester);

    final request = sessionApi.request;
    expect(request, isNotNull);
    expect(request!.teamId, 3);
    expect(request.partTypeId, 2);
    expect(request.sampleIds, <int>[5]);
    expect(request.participantIds, <String>['uuid-a']);
  });

  testWidgets('offers samples hidden by a Master Data filter', (tester) async {
    final masterData = MasterDataStore(
      api: FakeMasterDataApi(
        teams: const <Team>[Team(id: 3, name: 'Line 1', plantId: 1)],
        partTypes: const <PartType>[
          PartType(id: 2, name: 'Upper'),
          PartType(id: 9, name: 'Sole'),
        ],
        samples: const <Sample>[
          Sample(id: 5, code: 'SMP-0001', partTypeId: 2),
          Sample(id: 6, code: 'SMP-0002', partTypeId: 2),
          Sample(id: 7, code: 'SMP-0003', partTypeId: 9),
        ],
      ),
    );
    // The admin filtered the Master Data sample list to another part type
    // before opening the sheet, hiding both samples this session needs.
    await masterData.toggleSamplePartTypeFilter(9);
    expect(masterData.samples, hasLength(1));

    await tester.pumpWidget(
      _app(
        masterData: masterData,
        users: UsersStore(
          api: _FakeUserApi(<PagedList<User>>[
            _userPage(const <User>[_inspectorA], page: 1, lastPage: 1),
          ]),
        ),
        sessions: SessionDetailStore(api: _FakeCreateSessionApi()),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AppPickerField).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pilih'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilterChip, 'Upper'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'Sole'));
    await tester.pumpAndSettle();

    // The sheet loads every sample, even when a Master Data filter hides the
    // part types this session needs.
    expect(find.text('3 sampel tersedia'), findsOneWidget);
    expect(find.text('SMP-0001'), findsOneWidget);
    expect(find.text('SMP-0003'), findsOneWidget);
  });

  testWidgets('prefills a draft and edits only the mutable fields', (
    tester,
  ) async {
    final sessionApi = _FakeUpdateSessionApi();
    final draft = SessionDetail(
      id: 'uuid-session',
      teamId: 3,
      team: const Team(id: 3, name: 'Line 1', plantId: 1),
      partTypeId: 2,
      partType: const PartType(id: 2, name: 'Upper'),
      sessionDate: DateTime(2026, 11, 12),
      status: SessionStatus.draft,
      responseTimeLimitMs: 90000,
      sessionSamples: const <SessionSample>[
        SessionSample(id: 41, sampleId: 5, code: 'SMP-0001', position: 1),
      ],
      participants: const <SessionParticipant>[
        SessionParticipant(id: 7, user: _inspectorA),
      ],
    );

    await tester.pumpWidget(
      _editApp(
        masterData: MasterDataStore(
          api: FakeMasterDataApi(
            teams: const <Team>[Team(id: 3, name: 'Line 1', plantId: 1)],
            partTypes: const <PartType>[PartType(id: 2, name: 'Upper')],
            samples: const <Sample>[
              Sample(id: 5, code: 'SMP-0001', partTypeId: 2),
              Sample(id: 6, code: 'SMP-0002', partTypeId: 2),
            ],
          ),
        ),
        users: UsersStore(
          api: _FakeUserApi(<PagedList<User>>[
            _userPage(
              const <User>[_inspectorA, _inspectorB],
              page: 1,
              lastPage: 1,
            ),
          ]),
        ),
        sessions: SessionDetailStore(api: sessionApi),
        session: draft,
      ),
    );
    await tester.tap(find.text('edit'));
    await tester.pumpAndSettle();

    expect(find.text('Ubah draf sesi'), findsOneWidget);
    expect(
      find.text(
        'Tim tidak dapat diubah. Tipe part asal sesi tetap disertakan; tipe part lain dapat ditambah atau dihapus lewat sampel.',
      ),
      findsOneWidget,
    );
    final pickers = find.byType(AppPickerField);
    expect(pickers, findsOneWidget);
    expect(tester.widget<AppPickerField>(pickers.first).enabled, isFalse);
    expect(find.text('Line 1'), findsOneWidget);
    // The draft's part types are pre-selected; the original one is locked and
    // no part type is presented as a "primary" above the others.
    final partTypeChip = find.widgetWithText(FilterChip, 'Upper');
    expect(partTypeChip, findsOneWidget);
    expect(tester.widget<FilterChip>(partTypeChip).selected, isTrue);
    expect(tester.widget<FilterChip>(partTypeChip).onSelected, isNull);
    expect(find.text('Utama'), findsNothing);
    expect(find.text('1 inspektur dipilih'), findsOneWidget);

    // Saving without a change must not send an empty or redundant PATCH.
    await _tapSave(tester);
    expect(sessionApi.request, isNull);

    await tester.tap(find.text('edit'));
    await tester.pumpAndSettle();

    await _tapText(tester, 'SMP-0002');
    await _tapText(tester, 'Inspector B');

    expect(find.text('2 inspektur dipilih'), findsOneWidget);

    await _tapSave(tester);

    final request = sessionApi.request;
    expect(request, isNotNull);
    expect(request!.sessionDate, isNull);
    expect(request.responseTimeLimitMs, isNull);
    expect(request.sampleIds, <int>[5, 6]);
    expect(request.participantIds, <String>['uuid-a', 'uuid-b']);
  });

  testWidgets('filters the edit participant list by name or TT ID', (
    tester,
  ) async {
    await tester.pumpWidget(
      _editApp(
        masterData: MasterDataStore(
          api: FakeMasterDataApi(
            teams: const <Team>[Team(id: 3, name: 'Line 1', plantId: 1)],
            partTypes: const <PartType>[PartType(id: 2, name: 'Upper')],
            samples: const <Sample>[
              Sample(id: 5, code: 'SMP-0001', partTypeId: 2),
            ],
          ),
        ),
        users: UsersStore(
          api: _FakeUserApi(<PagedList<User>>[
            _userPage(
              const <User>[_inspectorA, _inspectorB],
              page: 1,
              lastPage: 1,
            ),
          ]),
        ),
        sessions: SessionDetailStore(api: _FakeUpdateSessionApi()),
        session: const SessionDetail(
          id: 'uuid-session',
          teamId: 3,
          team: Team(id: 3, name: 'Line 1', plantId: 1),
          partTypeId: 2,
          partType: PartType(id: 2, name: 'Upper'),
          status: SessionStatus.draft,
          sessionSamples: <SessionSample>[
            SessionSample(id: 41, sampleId: 5, code: 'SMP-0001', position: 1),
          ],
          participants: <SessionParticipant>[],
        ),
      ),
    );
    await tester.tap(find.text('edit'));
    await tester.pumpAndSettle();

    expect(find.text('Inspector A'), findsOneWidget);
    expect(find.text('Inspector B'), findsOneWidget);

    // The search matches the name and the TT ID, and only hides rows: it must
    // not reload the users list or change the draft selection.
    await tester.enterText(
      find.widgetWithText(AppTextField, 'Cari inspektur'),
      'EMP-B',
    );
    await tester.pumpAndSettle();

    expect(find.text('Inspector A'), findsNothing);
    expect(find.text('Inspector B'), findsOneWidget);
  });

  testWidgets(
    'filters the create participant list without changing the submission',
    (tester) async {
      final sessionApi = _FakeCreateSessionApi();
      await tester.pumpWidget(
        _app(
          masterData: MasterDataStore(
            api: FakeMasterDataApi(
              teams: const <Team>[Team(id: 3, name: 'Line 1', plantId: 1)],
              partTypes: const <PartType>[PartType(id: 2, name: 'Upper')],
              samples: const <Sample>[
                Sample(id: 5, code: 'SMP-0001', partTypeId: 2),
              ],
            ),
          ),
          users: UsersStore(
            api: _FakeUserApi(<PagedList<User>>[
              _userPage(
                const <User>[_inspectorA, _inspectorB],
                page: 1,
                lastPage: 1,
              ),
            ]),
          ),
          sessions: SessionDetailStore(api: sessionApi),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(AppPickerField).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pilih'));
      await tester.pumpAndSettle();

      expect(find.text('Inspector A'), findsOneWidget);
      expect(find.text('Inspector B'), findsOneWidget);

      // The search only hides chips. Create pre-selects every active team
      // inspector, so a search term never changes the submission.
      await tester.enterText(
        find.widgetWithText(AppTextField, 'Cari inspektur'),
        'EMP-B',
      );
      await tester.pumpAndSettle();

      expect(find.text('Inspector A'), findsNothing);
      expect(find.text('Inspector B'), findsOneWidget);
      expect(find.text('2 inspektur dipilih'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilterChip, 'Upper'));
      await tester.pumpAndSettle();
      await _tapText(tester, 'SMP-0001');
      await _tapSave(tester);

      final request = sessionApi.request;
      expect(request, isNotNull);
      expect(request!.participantIds, <String>['uuid-a', 'uuid-b']);
    },
  );

  testWidgets('selects every inspector by default and allows unchecking', (
    tester,
  ) async {
    final sessionApi = _FakeCreateSessionApi();
    await tester.pumpWidget(
      _app(
        masterData: MasterDataStore(
          api: FakeMasterDataApi(
            teams: const <Team>[Team(id: 3, name: 'Line 1', plantId: 1)],
            partTypes: const <PartType>[PartType(id: 2, name: 'Upper')],
            samples: const <Sample>[
              Sample(id: 5, code: 'SMP-0001', partTypeId: 2),
            ],
          ),
        ),
        users: UsersStore(
          api: _FakeUserApi(<PagedList<User>>[
            _userPage(
              const <User>[_inspectorA, _inspectorB],
              page: 1,
              lastPage: 1,
            ),
          ]),
        ),
        sessions: SessionDetailStore(api: sessionApi),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AppPickerField).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pilih'));
    await tester.pumpAndSettle();

    // Choosing a team selects every active inspector of that team.
    expect(find.text('2 inspektur dipilih'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilterChip, 'Upper'));
    await tester.pumpAndSettle();
    await _tapText(tester, 'SMP-0001');

    // The admin can still uncheck an inspector before saving.
    await _tapText(tester, 'Inspector A');
    expect(find.text('1 inspektur dipilih'), findsOneWidget);

    await _tapSave(tester);

    expect(sessionApi.request, isNotNull);
    expect(sessionApi.request!.participantIds, <String>['uuid-b']);
  });

  testWidgets('requires at least one inspector in a new session', (
    tester,
  ) async {
    final sessionApi = _FakeCreateSessionApi();
    await tester.pumpWidget(
      _app(
        masterData: MasterDataStore(
          api: FakeMasterDataApi(
            teams: const <Team>[Team(id: 3, name: 'Line 1', plantId: 1)],
            partTypes: const <PartType>[PartType(id: 2, name: 'Upper')],
            samples: const <Sample>[
              Sample(id: 5, code: 'SMP-0001', partTypeId: 2),
            ],
          ),
        ),
        users: UsersStore(
          api: _FakeUserApi(<PagedList<User>>[
            _userPage(
              const <User>[_inspectorA, _inspectorB],
              page: 1,
              lastPage: 1,
            ),
          ]),
        ),
        sessions: SessionDetailStore(api: sessionApi),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AppPickerField).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pilih'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilterChip, 'Upper'));
    await tester.pumpAndSettle();
    await _tapText(tester, 'SMP-0001');
    await _tapText(tester, 'Inspector A');
    await _tapText(tester, 'Inspector B');
    expect(find.text('0 inspektur dipilih'), findsOneWidget);

    await _tapSave(tester);

    expect(find.text('Pilih minimal satu inspektur.'), findsOneWidget);
    expect(sessionApi.request, isNull);
  });

  testWidgets('selects part types before showing their samples', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        masterData: MasterDataStore(
          api: FakeMasterDataApi(
            teams: const <Team>[Team(id: 3, name: 'Line 1', plantId: 1)],
            partTypes: const <PartType>[
              PartType(id: 2, name: 'Upper'),
              PartType(id: 7, name: 'Lower'),
            ],
            samples: const <Sample>[
              Sample(id: 5, code: 'SMP-0001', partTypeId: 2),
              Sample(id: 6, code: 'SMP-0002', partTypeId: 7),
            ],
          ),
        ),
        users: UsersStore(
          api: _FakeUserApi(<PagedList<User>>[
            _userPage(const <User>[_inspectorA], page: 1, lastPage: 1),
          ]),
        ),
        sessions: SessionDetailStore(api: _FakeCreateSessionApi()),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // Every part type is offered without a primary/subordinate hierarchy, and
    // no sample is shown before at least one part type is selected.
    expect(find.text('Tipe Part'), findsOneWidget);
    expect(
      find.text(
        'Pilih satu atau beberapa tipe part. Sampel dari semua tipe terpilih tersedia dalam sesi yang sama.',
      ),
      findsOneWidget,
    );
    expect(find.text('Utama'), findsNothing);
    expect(find.text('Cari sampel'), findsNothing);
    expect(find.text('SMP-0001'), findsNothing);
    expect(find.text('SMP-0002'), findsNothing);

    await tester.tap(find.widgetWithText(FilterChip, 'Upper'));
    await tester.pumpAndSettle();
    expect(find.text('SMP-0001'), findsOneWidget);
    expect(find.text('SMP-0002'), findsNothing);

    await tester.tap(find.widgetWithText(FilterChip, 'Lower'));
    await tester.pumpAndSettle();
    expect(find.text('SMP-0001'), findsOneWidget);
    expect(find.text('SMP-0002'), findsOneWidget);
  });

  testWidgets('creates a session with samples from several part types', (
    tester,
  ) async {
    final sessionApi = _FakeCreateSessionApi();
    final masterData = MasterDataStore(
      api: FakeMasterDataApi(
        teams: const <Team>[Team(id: 3, name: 'Line 1', plantId: 1)],
        partTypes: const <PartType>[
          PartType(id: 2, name: 'Upper'),
          PartType(id: 7, name: 'Lower'),
        ],
        samples: const <Sample>[
          Sample(id: 5, code: 'SMP-0001', partTypeId: 2),
          Sample(id: 6, code: 'SMP-0002', partTypeId: 7),
          Sample(id: 8, code: 'SMP-0003', partTypeId: 7),
        ],
      ),
    );

    await tester.pumpWidget(
      _app(
        masterData: masterData,
        users: UsersStore(
          api: _FakeUserApi(<PagedList<User>>[
            _userPage(const <User>[_inspectorA], page: 1, lastPage: 1),
          ]),
        ),
        sessions: SessionDetailStore(api: sessionApi),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AppPickerField).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pilih'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilterChip, 'Upper'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'Lower'));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<FilterChip>(find.widgetWithText(FilterChip, 'Upper'))
          .selected,
      isTrue,
    );
    expect(
      tester
          .widget<FilterChip>(find.widgetWithText(FilterChip, 'Lower'))
          .selected,
      isTrue,
    );
    expect(find.text('Utama'), findsNothing);
    expect(
      find.text('Urutan inspeksi mengikuti urutan pemilihan sampel.'),
      findsOneWidget,
    );

    // Selection order is the inspection order, regardless of part type.
    await _tapText(tester, 'SMP-0002');
    await _tapText(tester, 'SMP-0001');
    await _tapText(tester, 'SMP-0003');

    await _tapSave(tester);

    final request = sessionApi.request;
    expect(request, isNotNull);
    expect(request!.partTypeId, 2);
    expect(request.sampleIds, <int>[6, 5, 8]);
  });

  testWidgets(
    "rejects removing every sample of the draft's original part type",
    (tester) async {
      final sessionApi = _FakeUpdateSessionApi();
      final draft = SessionDetail(
        id: 'uuid-session',
        teamId: 3,
        team: const Team(id: 3, name: 'Line 1', plantId: 1),
        partTypeId: 2,
        partType: const PartType(id: 2, name: 'Upper'),
        sessionDate: DateTime(2026, 11, 12),
        status: SessionStatus.draft,
        responseTimeLimitMs: 90000,
        sessionSamples: const <SessionSample>[
          SessionSample(
            id: 41,
            sampleId: 5,
            code: 'SMP-0001',
            position: 1,
            partTypeId: 2,
            partTypeName: 'Upper',
          ),
        ],
        participants: const <SessionParticipant>[
          SessionParticipant(id: 7, user: _inspectorA),
        ],
      );

      await tester.pumpWidget(
        _editApp(
          masterData: MasterDataStore(
            api: FakeMasterDataApi(
              teams: const <Team>[Team(id: 3, name: 'Line 1', plantId: 1)],
              partTypes: const <PartType>[
                PartType(id: 2, name: 'Upper'),
                PartType(id: 7, name: 'Lower'),
              ],
              samples: const <Sample>[
                Sample(id: 5, code: 'SMP-0001', partTypeId: 2),
                Sample(id: 6, code: 'SMP-0002', partTypeId: 7),
              ],
            ),
          ),
          users: UsersStore(
            api: _FakeUserApi(<PagedList<User>>[
              _userPage(const <User>[_inspectorA], page: 1, lastPage: 1),
            ]),
          ),
          sessions: SessionDetailStore(api: sessionApi),
          session: draft,
        ),
      );
      await tester.tap(find.text('edit'));
      await tester.pumpAndSettle();

      // Another part type may be added, but the backend keeps the original
      // `part_type_id`, so one of its samples must stay selected.
      await tester.tap(find.widgetWithText(FilterChip, 'Lower'));
      await tester.pumpAndSettle();
      await _tapText(tester, 'SMP-0002');
      await _tapText(tester, 'SMP-0001');
      await _tapSave(tester);

      expect(
        find.text(
          'Minimal satu sampel dari tipe part asal sesi harus tetap dipilih.',
        ),
        findsOneWidget,
      );
      expect(sessionApi.request, isNull);
    },
  );

  testWidgets('adds an additional part type to a draft through sample_ids', (
    tester,
  ) async {
    final sessionApi = _FakeUpdateSessionApi();
    final draft = SessionDetail(
      id: 'uuid-session',
      teamId: 3,
      team: const Team(id: 3, name: 'Line 1', plantId: 1),
      partTypeId: 2,
      partType: const PartType(id: 2, name: 'Upper'),
      sessionDate: DateTime(2026, 11, 12),
      status: SessionStatus.draft,
      responseTimeLimitMs: 90000,
      sessionSamples: const <SessionSample>[
        SessionSample(
          id: 41,
          sampleId: 5,
          code: 'SMP-0001',
          position: 1,
          partTypeId: 2,
          partTypeName: 'Upper',
        ),
      ],
      participants: const <SessionParticipant>[
        SessionParticipant(id: 7, user: _inspectorA),
      ],
    );

    await tester.pumpWidget(
      _editApp(
        masterData: MasterDataStore(
          api: FakeMasterDataApi(
            teams: const <Team>[Team(id: 3, name: 'Line 1', plantId: 1)],
            partTypes: const <PartType>[
              PartType(id: 2, name: 'Upper'),
              PartType(id: 7, name: 'Lower'),
            ],
            samples: const <Sample>[
              Sample(id: 5, code: 'SMP-0001', partTypeId: 2),
              Sample(id: 6, code: 'SMP-0002', partTypeId: 7),
            ],
          ),
        ),
        users: UsersStore(
          api: _FakeUserApi(<PagedList<User>>[
            _userPage(const <User>[_inspectorA], page: 1, lastPage: 1),
          ]),
        ),
        sessions: SessionDetailStore(api: sessionApi),
        session: draft,
      ),
    );
    await tester.tap(find.text('edit'));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<FilterChip>(find.widgetWithText(FilterChip, 'Upper'))
          .selected,
      isTrue,
    );
    expect(
      tester
          .widget<FilterChip>(find.widgetWithText(FilterChip, 'Lower'))
          .selected,
      isFalse,
    );
    expect(find.text('Utama'), findsNothing);

    // Samples of a part type that is not selected are not offered yet.
    expect(find.text('SMP-0002'), findsNothing);
    await tester.tap(find.widgetWithText(FilterChip, 'Lower'));
    await tester.pumpAndSettle();
    expect(find.text('SMP-0002'), findsOneWidget);

    await _tapText(tester, 'SMP-0002');
    await _tapSave(tester);

    final request = sessionApi.request;
    expect(request, isNotNull);
    expect(request!.sampleIds, <int>[5, 6]);
    expect(request.sessionDate, isNull);
    expect(request.responseTimeLimitMs, isNull);
    expect(request.participantIds, isNull);
  });

  testWidgets(
    'removes an additional part type from a draft through sample_ids',
    (tester) async {
      final sessionApi = _FakeUpdateSessionApi();
      final draft = SessionDetail(
        id: 'uuid-session',
        teamId: 3,
        team: const Team(id: 3, name: 'Line 1', plantId: 1),
        partTypeId: 2,
        partType: const PartType(id: 2, name: 'Upper'),
        sessionDate: DateTime(2026, 11, 12),
        status: SessionStatus.draft,
        responseTimeLimitMs: 90000,
        sessionSamples: const <SessionSample>[
          SessionSample(
            id: 41,
            sampleId: 5,
            code: 'SMP-0001',
            position: 1,
            partTypeId: 2,
            partTypeName: 'Upper',
          ),
          SessionSample(
            id: 42,
            sampleId: 6,
            code: 'SMP-0002',
            position: 2,
            partTypeId: 7,
            partTypeName: 'Lower',
          ),
        ],
        participants: const <SessionParticipant>[
          SessionParticipant(id: 7, user: _inspectorA),
        ],
      );

      await tester.pumpWidget(
        _editApp(
          masterData: MasterDataStore(
            api: FakeMasterDataApi(
              teams: const <Team>[Team(id: 3, name: 'Line 1', plantId: 1)],
              partTypes: const <PartType>[
                PartType(id: 2, name: 'Upper'),
                PartType(id: 7, name: 'Lower'),
              ],
              samples: const <Sample>[
                Sample(id: 5, code: 'SMP-0001', partTypeId: 2),
                Sample(id: 6, code: 'SMP-0002', partTypeId: 7),
              ],
            ),
          ),
          users: UsersStore(
            api: _FakeUserApi(<PagedList<User>>[
              _userPage(const <User>[_inspectorA], page: 1, lastPage: 1),
            ]),
          ),
          sessions: SessionDetailStore(api: sessionApi),
          session: draft,
        ),
      );
      await tester.tap(find.text('edit'));
      await tester.pumpAndSettle();

      // Removing a part type also removes the samples that belong to it.
      await tester.tap(find.widgetWithText(FilterChip, 'Lower'));
      await tester.pumpAndSettle();
      await _tapSave(tester);

      expect(sessionApi.request, isNotNull);
      expect(sessionApi.request!.sampleIds, <int>[5]);
    },
  );
}
