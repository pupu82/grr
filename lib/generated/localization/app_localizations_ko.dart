// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => 'Attribute Agreement Analysis';

  @override
  String get brandSubtitle => '속성 일치도 분석 검사 시스템';

  @override
  String get actionRetry => '다시 시도';

  @override
  String get actionOk => '확인';

  @override
  String get loginTitle => '로그인';

  @override
  String get loginSubtitle => '사원 코드와 비밀번호를 입력하세요.';

  @override
  String get employeeCodeLabel => 'TT ID';

  @override
  String get employeeCodePlaceholder => '예: TT12345678';

  @override
  String get employeeCodeRequired => 'TT ID를 입력해야 합니다.';

  @override
  String get passwordLabel => '비밀번호';

  @override
  String get passwordPlaceholder => '비밀번호를 입력하세요';

  @override
  String get passwordRequired => '비밀번호를 입력해야 합니다.';

  @override
  String get signInAction => '로그인';

  @override
  String get noAccountPrompt => '계정이 없으신가요?';

  @override
  String get registerAction => '회원가입';

  @override
  String get viewComponentsAction => 'UI 컴포넌트 보기';

  @override
  String get settingsAction => '설정';

  @override
  String get registerPageTitle => '계정 만들기';

  @override
  String get registerHeadline => '검사원 계정 만들기';

  @override
  String get registerSubtitle => '회원가입은 항상 승인 대기 상태의 검사원 계정을 만듭니다.';

  @override
  String get fullNameLabel => '이름';

  @override
  String get fullNamePlaceholder => '회사 기록과 동일한 이름';

  @override
  String get fullNameRequired => '이름을 입력해야 합니다.';

  @override
  String get confirmPasswordLabel => '비밀번호 확인';

  @override
  String get confirmPasswordPlaceholder => '비밀번호를 다시 입력하세요';

  @override
  String get passwordMismatch => '비밀번호 확인이 일치하지 않습니다.';

  @override
  String get changePasswordTitle => '비밀번호 변경';

  @override
  String get changePasswordSubtitle => '현재 비밀번호를 입력한 뒤 새 비밀번호를 설정하세요.';

  @override
  String get changePasswordForcedTitle => '비밀번호를 변경해야 합니다';

  @override
  String get changePasswordForcedMessage =>
      '이 계정은 아직 임시 비밀번호를 사용하고 있습니다. 계속하려면 새 비밀번호를 설정하세요.';

  @override
  String get currentPasswordLabel => '현재 비밀번호';

  @override
  String get currentPasswordPlaceholder => '현재 비밀번호 입력';

  @override
  String get currentPasswordRequired => '현재 비밀번호를 입력해야 합니다.';

  @override
  String get newPasswordLabel => '새 비밀번호';

  @override
  String get newPasswordPlaceholder => '새 비밀번호 입력';

  @override
  String get passwordMinLength => '비밀번호는 8자 이상이어야 합니다.';

  @override
  String get passwordSameAsCurrent => '새 비밀번호는 현재 비밀번호와 달라야 합니다.';

  @override
  String get changePasswordAction => '비밀번호 변경';

  @override
  String get passwordChangedTitle => '비밀번호 변경 완료';

  @override
  String get passwordChangedMessage => '비밀번호가 변경되었습니다.';

  @override
  String get submitRegistrationAction => '가입 신청';

  @override
  String get registrationSuccessTitle => '요청 접수됨';

  @override
  String get registrationSuccessMessage =>
      '감사합니다. 제출한 정보가 요건을 충족하면 관리자가 검토합니다. 자세한 내용은 관리자에게 문의하세요.';

  @override
  String get dashboardWelcome => '환영합니다';

  @override
  String get dashboardLogout => '로그아웃';

  @override
  String get dashboardSummaryTitle => '검사 요약';

  @override
  String get dashboardSummaryBody =>
      '평가 지표, 검사 세션, 보고서는 이 계정에서 사용할 수 있게 되면 여기에 표시됩니다.';

  @override
  String get unknownUser => '사용자';

  @override
  String get unknownValue => '-';

  @override
  String get roleUnknown => '알 수 없는 역할';

  @override
  String get roleAdmin => '관리자';

  @override
  String get roleManager => '매니저';

  @override
  String get roleInspector => '검사원';

  @override
  String get statusPending => '대기 중';

  @override
  String get statusActive => '활성';

  @override
  String get statusInactive => '비활성';

  @override
  String get verdictGood => '양호';

  @override
  String get verdictDefect => '불량';

  @override
  String get settingsPageTitle => '설정';

  @override
  String get settingsLanguageSection => '언어';

  @override
  String get settingsLanguageDescription => '애플리케이션 인터페이스 언어를 선택하세요.';

  @override
  String get settingsThemeSection => '화면';

  @override
  String get settingsThemeDescription => '애플리케이션 인터페이스 테마를 선택하세요.';

  @override
  String get themeModeSystem => '시스템 설정 따르기';

  @override
  String get themeModeLight => '라이트';

  @override
  String get themeModeDark => '다크';

  @override
  String get themeToggleToLight => '라이트 테마로 전환';

  @override
  String get themeToggleToDark => '다크 테마로 전환';

  @override
  String get settingsSecuritySection => '보안';

  @override
  String get settingsChangePasswordDescription =>
      '현재 비밀번호를 확인한 뒤 새 비밀번호를 설정합니다.';

  @override
  String get languageIndonesian => 'Bahasa Indonesia';

  @override
  String get languageEnglish => 'English (US)';

  @override
  String get languageKorean => '한국어';

  @override
  String get componentsPageTitle => 'UI 컴포넌트';

  @override
  String get componentsButtonsTitle => '버튼';

  @override
  String get componentsButtonsDescription => '기본 사용법, 변형, 로딩 상태, 비활성 상태입니다.';

  @override
  String get componentsPrimaryAction => '기본 동작';

  @override
  String get componentsTonalVariant => '톤 변형';

  @override
  String get componentsOutlineVariant => '아웃라인 변형';

  @override
  String get componentsTextVariant => '텍스트 변형';

  @override
  String get componentsLoadingIdle => '로딩 상태 보기';

  @override
  String get componentsLoadingBusy => '처리 중…';

  @override
  String get componentsDisabledAction => '동작 없는 비활성 버튼';

  @override
  String get componentsInputsTitle => '텍스트 입력';

  @override
  String get componentsInputsDescription => '레이블, 도움말, 오류, 비밀번호, 비활성 상태입니다.';

  @override
  String get componentsHelperText => '예시용이며 전송되는 데이터가 없습니다.';

  @override
  String get componentsErrorFieldLabel => '오류가 있는 입력';

  @override
  String get componentsErrorFieldPlaceholder => '내용을 입력해 보세요';

  @override
  String get componentsErrorFieldMessage => '이 필드의 유효성 검사 메시지 예시입니다.';

  @override
  String get componentsPasswordFieldLabel => '비밀번호';

  @override
  String get componentsDisabledFieldLabel => '비활성 입력';

  @override
  String get componentsDisabledFieldValue => '비활성';

  @override
  String get componentsInteractionTitle => '데스크톱 및 모바일 상호작용';

  @override
  String get componentsInteractionDescription =>
      '탭, 클릭, 키보드 동작을 확인하는 접이식 영역입니다.';

  @override
  String get componentsShowDetails => '세부 정보 보기';

  @override
  String get componentsHideDetails => '세부 정보 숨기기';

  @override
  String get componentsInteractionBody =>
      '이 콘텐츠는 정적 애니메이션이 아니라 실제 상태에서 표시됩니다. Tab으로 포커스를 이동하고 Enter로 버튼을 활성화하세요.';

  @override
  String get errorNetwork => '연결할 수 없습니다. 연결 상태를 확인하세요.';

  @override
  String get errorTimeout => '요청 시간이 초과되었습니다. 다시 시도하세요.';

  @override
  String get errorUnauthorized => '세션이 만료되었습니다. 다시 로그인하세요.';

  @override
  String get errorForbidden => '이 작업에 대한 권한이 없습니다.';

  @override
  String get errorValidation => '전송한 데이터가 올바르지 않습니다. 입력 내용을 확인하세요.';

  @override
  String get errorNotFound => '요청한 데이터를 찾을 수 없습니다.';

  @override
  String get errorConflict => '요청이 현재 데이터와 충돌합니다.';

  @override
  String get errorServer => '문제가 발생했습니다. 나중에 다시 시도하세요.';

  @override
  String get errorInvalidResponse => '받은 결과를 인식할 수 없습니다. 문제가 계속되면 관리자에게 문의하세요.';

  @override
  String get errorCancelled => '요청이 취소되었습니다.';

  @override
  String get errorUnknown => '예기치 않은 오류가 발생했습니다. 다시 시도하세요.';

  @override
  String get errorSessionRestoreFailed => '저장된 세션을 읽을 수 없습니다. 다시 로그인하세요.';

  @override
  String get errorSessionStorageFailed => '세션을 기기에 저장할 수 없습니다. 다시 시도하세요.';

  @override
  String get errorSessionClearFailed =>
      '로컬 세션을 완전히 삭제하지 못했습니다. 앱을 종료한 후 다시 로그인하세요.';

  @override
  String get errorUnauthenticated => '세션이 만료되었습니다. 다시 로그인하세요.';

  @override
  String get errorInvalidCredentials => 'TT ID 또는 비밀번호가 올바르지 않습니다.';

  @override
  String get errorAccountPending => '계정이 아직 관리자 승인을 기다리고 있습니다.';

  @override
  String get errorAccountInactive => '계정이 비활성 상태입니다. 관리자에게 문의하세요.';

  @override
  String get errorPasswordChangeRequired => '계속하려면 비밀번호를 변경해야 합니다.';

  @override
  String get errorMethodNotAllowed => '지원되지 않는 요청입니다.';

  @override
  String get errorTooManyRequests => '시도가 너무 많습니다. 잠시 후 다시 시도하세요.';

  @override
  String errorTooManyRequestsRetry(int seconds) {
    return '시도가 너무 많습니다. $seconds초 후에 다시 시도하세요.';
  }

  @override
  String get errorHttpError => '예기치 않은 오류가 발생했습니다. 다시 시도하세요.';

  @override
  String get companyName => 'PT TKG TAEKWANG INDONESIA';

  @override
  String get digitalAaaSystem => 'Digital AAA System';

  @override
  String get qualityControlPlatform => 'QUALITY CONTROL PLATFORM';

  @override
  String get heroTitle => 'Measurement you can trust.';

  @override
  String get heroSubtitle => '일관되고 정확하며 감사가 가능한 측정 시스템 평가.';

  @override
  String get welcomeTitle => '환영합니다';

  @override
  String get welcomeSubtitle => 'TT ID로 로그인하세요.';

  @override
  String get rememberMe => '로그인 상태 유지';

  @override
  String get forgotPassword => '비밀번호 찾기';

  @override
  String get forgotPasswordMessage => '계정 비밀번호를 재설정하려면 회사 시스템 관리자에게 문의해 주십시오.';

  @override
  String get securityBadge => '암호화 및 보호된 사내 전용 시스템';

  @override
  String get alreadyHaveAccount => '이미 계정이 있으신가요?';

  @override
  String get registerHeroSubtitle => '사내 품질 검사 시스템에 참여하세요.';

  @override
  String get evaluationPageTitle => '세션 평가';

  @override
  String get evaluationAgreementTitle => '세션 일치도';

  @override
  String get evaluationBetweenAgreement => '평가자 간 일치도';

  @override
  String get evaluationAllVsStandard => '표준 대비 일치도';

  @override
  String get evaluationComparedSamples => '비교된 샘플';

  @override
  String get evaluationExcludedSamples => '제외된 샘플';

  @override
  String get evaluationParticipantsCompared => '비교된 평가자';

  @override
  String get evaluationNotAvailable => '사용할 수 없음';

  @override
  String get evaluationAgreementUnavailableHint =>
      '일치도는 세션을 완료한 평가자가 두 명 이상이고 비교 가능한 샘플이 하나 이상 있어야 계산됩니다.';

  @override
  String get evaluationSessionToken => '세션 토큰';

  @override
  String get evaluationSessionDate => '세션 날짜';

  @override
  String get evaluationSessionStatus => '세션 상태';

  @override
  String get evaluationSamplesCount => '샘플 수';

  @override
  String get evaluationParticipantsCount => '평가자 수';

  @override
  String get evaluationParticipantsTitle => '평가자 평가 지표';

  @override
  String get evaluationParticipantName => '평가자';

  @override
  String get evaluationEffectiveness => '유효성';

  @override
  String get evaluationMissRate => '미스율';

  @override
  String get evaluationFalseAlarmRate => '오경보율';

  @override
  String get evaluationStatusHint => '상태';

  @override
  String get evaluationPartTypesTitle => '파트 유형별 평가';

  @override
  String get evaluationPartTypePrimary => '주요';

  @override
  String get statusIncomplete => '미완료';

  @override
  String get sessionStatusDraft => '초안';

  @override
  String get sessionStatusInProgress => '진행 중';

  @override
  String get sessionStatusCompleted => '완료';

  @override
  String get sessionStatusUnknown => '알 수 없는 상태';

  @override
  String get dashboardActiveSessions => '활성 세션';

  @override
  String get dashboardInspectionProgress => '검사 진행 상황';

  @override
  String get dashboardLastEffectiveness => '최근 유효성';

  @override
  String get dashboardQuickStart => '세션 빠른 시작';

  @override
  String get dashboardSystemEffectiveness => '시스템 유효성 (전체 vs 표준)';

  @override
  String get dashboardJudgementDistribution => '판단 분포';

  @override
  String get dashboardAgreementTrend => '일치 트렌드';

  @override
  String get dashboardAuditAttention => '주의 필요';

  @override
  String get dashboardSystemHealth => '시스템 상태';

  @override
  String get dashboardPendingUsers => '대기 중인 사용자';

  @override
  String get dashboardForceClose => '강제 종료';

  @override
  String get judgementAcceptable => '합격';

  @override
  String get judgementMarginal => '경계';

  @override
  String get judgementUnacceptable => '불합격';

  @override
  String get actionCancel => '취소';

  @override
  String get actionLoadMore => '더 보기';

  @override
  String get forceCloseConfirmMessage =>
      '이 세션을 강제 종료하시겠습니까? 미완료된 참가자는 저장된 답변을 유지하지만 평가되지 않습니다.';

  @override
  String get dashboardCompletedSessions => '완료된 세션';

  @override
  String get dashboardTotalSessions => '전체 세션';

  @override
  String dashboardSamplesCount(int count) {
    return '$count개 샘플';
  }

  @override
  String dashboardParticipantsCount(int count) {
    return '$count명 참가자';
  }

  @override
  String get dashboardNoActiveSessionsTitle => '활성 세션이 없습니다';

  @override
  String get dashboardNoActiveSessionsMessage => '현재 진행 중인 검사 세션이 없습니다.';

  @override
  String get dashboardNoCompletedSessionsTitle => '완료된 세션이 없습니다';

  @override
  String get dashboardNoCompletedSessionsMessage => '완료된 세션은 여기에 표시됩니다.';

  @override
  String get dashboardNoSessionsTitle => '세션이 없습니다';

  @override
  String get dashboardNoSessionsMessage => '배정된 검사 세션이 여기에 표시됩니다.';

  @override
  String get dashboardRefresh => '새로고침';

  @override
  String get dashboardLoadFailed => '세션을 불러오지 못했습니다';

  @override
  String get dashboardLoadingSessions => '세션을 불러오는 중…';

  @override
  String get dashboardLoadingSessionsHint => '최신 검사 세션을 가져오는 중입니다.';

  @override
  String get dashboardLoadingEvaluation => '평가를 불러오는 중…';

  @override
  String get dashboardLoadingEvaluationHint => '최신 세션 일치도를 준비하고 있습니다.';

  @override
  String get dashboardLatestEvaluation => '최근 평가';

  @override
  String get dashboardLatestEvaluationHint => '가장 최근에 완료된 세션의 값입니다.';

  @override
  String get dashboardOpenEvaluation => '평가 열기';

  @override
  String get dashboardForceCloseSuccess => '세션이 종료되었습니다.';

  @override
  String get featureComingSoon => '이 기능은 아직 사용할 수 없습니다.';

  @override
  String get navDashboard => '대시보드';

  @override
  String get navSessions => '세션';

  @override
  String get navSettings => '설정';

  @override
  String get dashboardEyebrow => '운영 개요';

  @override
  String dashboardGreeting(String name) {
    return '$name님, 안녕하세요';
  }

  @override
  String get dashboardHeroSubtitle => '검사 세션과 측정 시스템 일치도를 한곳에서 확인하세요.';

  @override
  String get dashboardMoreActions => '추가 작업';

  @override
  String get sessionsTabEyebrow => '검사 세션';

  @override
  String get sessionsTabTitle => '검사 세션';

  @override
  String get sessionsTabSubtitle => '역할과 상태에 따라 세션을 살펴보세요.';

  @override
  String get sessionsFilterAll => '전체';

  @override
  String get sessionsFilterTeam => '팀';

  @override
  String get sessionsFilterPartType => '부품 유형';

  @override
  String get sessionsAllTeams => '모든 팀';

  @override
  String get sessionsAllPartTypes => '모든 부품 유형';

  @override
  String get sessionsEmptyFilterTitle => '해당 상태의 세션이 없습니다';

  @override
  String get sessionsEmptyFilterMessage => '다른 상태를 선택하거나 전체 세션을 표시하세요.';

  @override
  String get settingsHeroEyebrow => '환경 설정';

  @override
  String get settingsHeroSubtitle => '애플리케이션 인터페이스 언어를 선택하세요.';

  @override
  String get chartAgreementStandardAxis => '표준';

  @override
  String get chartAgreementBetweenAxis => '평가자 간';

  @override
  String get dashboardSessionComposition => '세션 구성';

  @override
  String get dashboardSessionCompositionHint => '현재 세션 목록을 기준으로 집계합니다.';

  @override
  String get dashboardSessionTotal => '전체';

  @override
  String get navMasterData => '마스터 데이터';

  @override
  String get dashboardOpenMenu => '메뉴 열기';

  @override
  String get sidebarMasterData => '마스터 데이터';

  @override
  String get sidebarGeneral => '일반';

  @override
  String get masterDataEyebrow => '마스터 데이터';

  @override
  String get masterDataTitle => '마스터 데이터';

  @override
  String get masterDataSubtitle => '공장, 라인, 부품 유형, 팀, 검사 샘플을 관리하세요.';

  @override
  String get masterDataPlants => '공장';

  @override
  String get masterDataLines => '라인';

  @override
  String get masterDataPartTypes => '부품 유형';

  @override
  String get masterDataTeams => '팀';

  @override
  String get masterDataSamples => '샘플';

  @override
  String get masterDataAddPlant => '공장 추가';

  @override
  String get masterDataAddPartType => '부품 유형 추가';

  @override
  String get masterDataAddTeam => '팀 추가';

  @override
  String get masterDataAddSample => '샘플 추가';

  @override
  String get masterDataEditPlant => '공장 수정';

  @override
  String get masterDataEditPartType => '부품 유형 수정';

  @override
  String get masterDataEditTeam => '팀 수정';

  @override
  String get masterDataEditSample => '샘플 수정';

  @override
  String get masterDataAddLine => '라인 추가';

  @override
  String get masterDataEditLine => '라인 수정';

  @override
  String get masterDataMoreActions => '추가 작업';

  @override
  String get masterDataEditAction => '수정';

  @override
  String get masterDataHistoryAction => '정답 키 기록';

  @override
  String get masterDataDeleteAction => '삭제';

  @override
  String get masterDataSaveAction => '저장';

  @override
  String get masterDataSelectAction => '선택';

  @override
  String get masterDataCloseAction => '닫기';

  @override
  String get masterDataClearSearch => '검색 지우기';

  @override
  String get masterDataCodeLabel => '코드';

  @override
  String get masterDataCodePlaceholder => '예: PLT-01';

  @override
  String get masterDataNameLabel => '이름';

  @override
  String get masterDataNamePlaceholder => '마스터 데이터 이름';

  @override
  String get masterDataActiveLabel => '활성';

  @override
  String get masterDataActiveHint => '비활성 데이터는 저장되지만 새 데이터에 사용되지 않습니다.';

  @override
  String get masterDataPlantLabel => '공장';

  @override
  String get masterDataPartTypeLabel => '부품 유형';

  @override
  String get masterDataAnswerKeyLabel => '정답 키';

  @override
  String get masterDataPlantFilterLabel => '공장 필터';

  @override
  String get masterDataPartTypeFilterLabel => '부품 유형 필터';

  @override
  String get masterDataAllPlants => '모든 공장';

  @override
  String get masterDataAllPartTypes => '모든 부품 유형';

  @override
  String get masterDataFilterLabel => '필터';

  @override
  String get masterDataFilterAll => '모두';

  @override
  String masterDataActiveFilterCount(int count) {
    return '활성 필터 $count개';
  }

  @override
  String get masterDataClearFilter => '필터 지우기';

  @override
  String get masterDataPlantCodeFilterHint => '공장 코드';

  @override
  String get masterDataLineCodeFilterHint => '라인 코드';

  @override
  String get masterDataPartTypeNameFilterHint => '부품 유형 이름';

  @override
  String get masterDataTeamNameFilterHint => '팀 이름';

  @override
  String get masterDataSampleCodeFilterHint => '샘플 코드';

  @override
  String get masterDataSelectPlant => '공장 선택';

  @override
  String get masterDataSelectPartType => '부품 유형 선택';

  @override
  String get masterDataCodeRequired => '코드는 필수입니다.';

  @override
  String masterDataCodeTooLong(int max) {
    return '코드는 최대 $max자입니다.';
  }

  @override
  String get masterDataNameRequired => '이름은 필수입니다.';

  @override
  String masterDataNameTooLong(int max) {
    return '이름은 최대 $max자입니다.';
  }

  @override
  String get masterDataPlantRequired => '공장을 선택하세요.';

  @override
  String get masterDataPartTypeRequired => '부품 유형을 선택하세요.';

  @override
  String get masterDataAnswerKeyRequired => '정답 키를 선택하세요.';

  @override
  String get masterDataNoPlantsAvailable => '공장이 없습니다. 먼저 공장을 추가하세요.';

  @override
  String get masterDataNoPartTypesAvailable => '부품 유형이 없습니다. 먼저 부품 유형을 추가하세요.';

  @override
  String get masterDataLoading => '마스터 데이터를 불러오는 중…';

  @override
  String get masterDataLoadingHint => '최신 데이터를 가져오는 중입니다.';

  @override
  String get masterDataLoadFailed => '마스터 데이터를 불러오지 못했습니다';

  @override
  String get masterDataEmptyTitle => '데이터가 없습니다';

  @override
  String get masterDataEmptyPlants => '공장을 추가하여 마스터 데이터 관리를 시작하세요.';

  @override
  String get masterDataEmptyPartTypes => '샘플을 분류할 부품 유형을 추가하세요.';

  @override
  String get masterDataEmptyTeams => '팀을 추가하고 공장에 연결하세요.';

  @override
  String get masterDataEmptySamples => '정답 키와 함께 샘플을 추가하세요.';

  @override
  String get masterDataEmptyLines => '생산 라인을 추가하고 공장과 연결하세요.';

  @override
  String get masterDataSearchHint => '마스터 데이터 검색';

  @override
  String masterDataRecordCount(int count) {
    return '$count개';
  }

  @override
  String get masterDataLoadMore => '더 보기';

  @override
  String masterDataSamplesCount(int count) {
    return '샘플 $count개';
  }

  @override
  String masterDataTeamPlant(String plant) {
    return '공장: $plant';
  }

  @override
  String masterDataSamplePartType(String partType) {
    return '부품 유형: $partType';
  }

  @override
  String get masterDataSaved => '마스터 데이터가 저장되었습니다.';

  @override
  String get masterDataDeleted => '마스터 데이터가 삭제되었습니다.';

  @override
  String get masterDataDeleteTitle => '마스터 데이터를 삭제할까요?';

  @override
  String masterDataDeleteMessage(String name) {
    return '\"$name\"이(가) 삭제됩니다. 이 작업은 되돌릴 수 없습니다.';
  }

  @override
  String get masterDataKeyHistoryTitle => '정답 키 기록';

  @override
  String get masterDataLoadingHistory => '기록을 불러오는 중…';

  @override
  String get masterDataLoadingHistoryHint => '정답 키 변경 기록을 가져오는 중입니다.';

  @override
  String get masterDataKeyHistoryEmptyTitle => '기록이 없습니다';

  @override
  String get masterDataKeyHistoryEmpty => '이 샘플의 정답 키 변경 기록이 여기에 표시됩니다.';

  @override
  String masterDataKeyHistoryChangedBy(String name) {
    return '$name이(가) 변경함';
  }

  @override
  String get actionCopy => '복사';

  @override
  String get actionClose => '닫기';

  @override
  String get actionSave => '저장';

  @override
  String get actionSelect => '선택';

  @override
  String get sidebarAdministration => '관리';

  @override
  String get sidebarUsers => '사용자';

  @override
  String get sidebarActivityLogs => '활동 로그';

  @override
  String get activityLogsTitle => '활동 로그';

  @override
  String get activityLogsSubtitle => '읽기 전용 관리 기록입니다.';

  @override
  String activityLogsRecordCount(int count) {
    return '$count건';
  }

  @override
  String get activityLogsLoading => '활동 로그 불러오는 중';

  @override
  String get activityLogsLoadingHint => '최근 기록을 준비하고 있습니다.';

  @override
  String get activityLogsLoadFailed => '활동 로그를 불러오지 못했습니다';

  @override
  String get activityLogsEmptyTitle => '활동 기록 없음';

  @override
  String get activityLogsEmptyMessage => '현재 필터와 일치하는 기록이 없습니다.';

  @override
  String get activityLogsLoadMore => '더 불러오기';

  @override
  String get activityLogsFilter => '필터';

  @override
  String get activityLogsAllActions => '모든 동작';

  @override
  String get activityLogsFilterAction => '동작';

  @override
  String get activityLogsFilterActor => '실행자 ID';

  @override
  String get activityLogsFilterActorHint => '사용자 UUID, 여러 개는 쉼표로 구분';

  @override
  String get activityLogsFilterSubjectType => '대상 유형';

  @override
  String get activityLogsAllSubjectTypes => '모든 유형';

  @override
  String get activityLogsFilterSubject => '대상 ID';

  @override
  String get activityLogsFilterSubjectHint => '사용자 또는 세션 UUID, 쉼표로 구분';

  @override
  String get activityLogsFilterDateFrom => '시작 날짜';

  @override
  String get activityLogsFilterDateTo => '종료 날짜';

  @override
  String get activityLogsDateHint => 'YYYY-MM-DD';

  @override
  String get activityLogsClearFilters => '필터 지우기';

  @override
  String get activityLogsApplyFilters => '필터 적용';

  @override
  String get activityLogsActionLabel => '동작';

  @override
  String get activityLogsActorLabel => '실행자';

  @override
  String get activityLogsSubjectLabel => '대상';

  @override
  String get activityLogsTimeLabel => '시간';

  @override
  String get activityLogsSystemActor => '시스템';

  @override
  String get activityLogsUnknownSubject => '알 수 없는 대상';

  @override
  String get activityLogsSubjectUser => '사용자';

  @override
  String get activityLogsSubjectSession => '세션';

  @override
  String get activityLogActionUserCreated => '사용자 생성';

  @override
  String get activityLogActionUserUpdated => '사용자 수정';

  @override
  String get activityLogActionUserImported => '사용자 가져오기';

  @override
  String get activityLogActionUserApproved => '사용자 승인';

  @override
  String get activityLogActionUserReactivated => '사용자 재활성화';

  @override
  String get activityLogActionUserDeactivated => '사용자 비활성화';

  @override
  String get activityLogActionUserDeleted => '사용자 삭제';

  @override
  String get activityLogActionUserPasswordReset => '사용자 비밀번호 재설정';

  @override
  String get activityLogActionSessionCreated => '세션 생성';

  @override
  String get activityLogActionSessionUpdated => '세션 수정';

  @override
  String get activityLogActionSessionStarted => '세션 시작';

  @override
  String get activityLogActionSessionClosed => '세션 종료';

  @override
  String get activityLogActionSessionDeleted => '세션 삭제';

  @override
  String get usersTitle => '사용자';

  @override
  String get usersSubtitle => '계정, 역할, 상태 및 팀을 관리합니다.';

  @override
  String get usersAddAction => '사용자 추가';

  @override
  String get usersCreateTitle => '사용자 추가';

  @override
  String get usersEditTitle => '사용자 수정';

  @override
  String get usersEmployeeCodeLabel => '사원 번호';

  @override
  String get usersEmployeeCodePlaceholder => '예: EMP-0001';

  @override
  String get usersEmployeeCodeRequired => '사원 번호는 필수입니다.';

  @override
  String usersEmployeeCodeTooLong(int max) {
    return '사원 번호는 $max자 이하여야 합니다.';
  }

  @override
  String get usersNameLabel => '이름';

  @override
  String get usersNamePlaceholder => '사용자 이름';

  @override
  String get usersNameRequired => '이름은 필수입니다.';

  @override
  String usersNameTooLong(int max) {
    return '이름은 $max자 이하여야 합니다.';
  }

  @override
  String get usersRoleLabel => '역할';

  @override
  String get usersRoleRequired => '역할을 선택해야 합니다.';

  @override
  String get usersTeamLabel => '팀';

  @override
  String get usersTeamRequired => '팀을 선택해야 합니다.';

  @override
  String get usersNoTeam => '소속 없음';

  @override
  String get usersNoTeamsAvailable => '팀이 없습니다. 마스터 데이터에서 팀을 추가하세요.';

  @override
  String get usersSelectTeamTitle => '팀 선택';

  @override
  String get usersSearchHint => '이름 또는 직원 코드로 검색';

  @override
  String get usersAllStatuses => '전체 상태';

  @override
  String get usersAllRoles => '전체 역할';

  @override
  String get usersAllTeams => '전체 팀';

  @override
  String get usersFilterStatus => '상태';

  @override
  String get usersFilterRole => '역할';

  @override
  String get usersFilterTeam => '팀';

  @override
  String get usersLoading => '사용자를 불러오는 중...';

  @override
  String get usersLoadingHint => '사용자를 불러오는 중입니다.';

  @override
  String get usersLoadFailed => '사용자를 불러오지 못했습니다.';

  @override
  String get usersEmptyTitle => '아직 사용자가 없습니다.';

  @override
  String get usersEmptyMessage => '사용자를 추가하여 계정을 관리하세요.';

  @override
  String usersRecordCount(int count) {
    return '$count명';
  }

  @override
  String get usersLoadMore => '더 보기';

  @override
  String get usersMoreActions => '추가 작업';

  @override
  String get usersEditAction => '수정';

  @override
  String get usersApproveAction => '승인';

  @override
  String get usersApproveTitle => '사용자 승인';

  @override
  String usersApproveMessage(String name) {
    return '\"$name\"에게 팀을 선택한 뒤 계정을 승인하세요.';
  }

  @override
  String get usersResetPasswordAction => '비밀번호 재설정';

  @override
  String get usersResetPasswordTitle => '비밀번호를 재설정할까요?';

  @override
  String usersResetPasswordMessage(String name) {
    return '\"$name\"에게 새 임시 비밀번호가 발급됩니다. 이 세션은 종료됩니다.';
  }

  @override
  String get usersTemporaryPasswordTitle => '임시 비밀번호';

  @override
  String usersTemporaryPasswordMessage(String name) {
    return '\"$name\", 이 임시 비밀번호를 지금 입력하세요. 비밀번호는 한 번만 표시됩니다.';
  }

  @override
  String get usersPasswordCopied => '비밀번호가 복사되었습니다.';

  @override
  String get usersApproved => '사용자가 승인되었습니다.';

  @override
  String get usersUpdated => '사용자가 저장되었습니다.';

  @override
  String get usersReactivated => '사용자가 다시 활성화되었습니다.';

  @override
  String get usersDeactivated => '사용자가 비활성화되었습니다.';

  @override
  String get usersDeleted => '사용자가 삭제되었습니다.';

  @override
  String get usersDeactivateTitle => '사용자를 비활성화할까요?';

  @override
  String usersDeactivateMessage(String name) {
    return '\"$name\"는 다시 활성화할 때까지 로그인할 수 없습니다.';
  }

  @override
  String get usersDeleteTitle => '사용자를 삭제할까요?';

  @override
  String usersDeleteMessage(String name) {
    return '\"$name\"이(가) 삭제됩니다. 이 작업은 되돌릴 수 없습니다.';
  }

  @override
  String get usersMustChangePassword => '비밀번호 변경 필요';

  @override
  String get usersSelfBadge => '본인';

  @override
  String usersTeamValue(String team) {
    return '팀: $team';
  }

  @override
  String usersLineValue(String line) {
    return '라인: $line';
  }

  @override
  String get usersCreated => '사용자가 생성되었습니다.';

  @override
  String get usersReactivateTitle => '사용자 다시 활성화';

  @override
  String usersReactivateMessage(String name) {
    return '이 계정에 소속 팀이 없으므로 \"$name\"에게 팀을 선택하세요.';
  }

  @override
  String get usersDeactivateAction => '비활성화';

  @override
  String get usersDeleteAction => '삭제';

  @override
  String get usersReactivateAction => '다시 활성화';

  @override
  String get sessionsCreateTitle => '검사 세션 생성';

  @override
  String get sessionsDateLabel => '검사 날짜';

  @override
  String get sessionsDateRequired => '검사 날짜를 입력하세요.';

  @override
  String get sessionsTeamLabel => '팀';

  @override
  String get sessionsSelectTeam => '팀 선택';

  @override
  String get sessionsTeamRequired => '팀을 선택하세요.';

  @override
  String get sessionsPartTypeLabel => '부품 유형';

  @override
  String get sessionsDetailPartTypes => '파트 유형 목록';

  @override
  String get sessionsPartTypeRequired => '부품 유형을 하나 이상 선택하세요.';

  @override
  String get sessionsPartTypeHint =>
      '부품 유형을 하나 이상 선택하세요. 선택한 모든 유형의 샘플을 같은 세션에서 사용할 수 있습니다.';

  @override
  String get sessionsSampleRequired => '최소 하나의 샘플을 선택하세요.';

  @override
  String get sessionsPrimarySampleRequired => '세션 원래 부품 유형의 샘플을 하나 이상 유지하세요.';

  @override
  String get sessionsNoActiveInspectors => '이 팀에 활성 검사원이 없습니다.';

  @override
  String get sessionsParticipantRequired => '검사자를 하나 이상 선택하세요.';

  @override
  String sessionsResponseTimeLabel(int seconds) {
    return '응답 시간 제한 ($seconds초)';
  }

  @override
  String sessionsSampleCount(int count) {
    return '$count개의 샘플 사용 가능';
  }

  @override
  String get sessionsSampleOrderHint => '검사 순서는 샘플을 선택한 순서를 따릅니다.';

  @override
  String get sessionsSampleSearchLabel => '샘플 검색';

  @override
  String get sessionsSampleSearchHint => '샘플 코드 입력';

  @override
  String get sessionsInspectorSearchLabel => '검사자 검색';

  @override
  String get sessionsInspectorSearchHint => '이름 또는 TT ID 입력';

  @override
  String sessionsParticipantsLabel(int count) {
    return '검사자 $count명 선택됨';
  }

  @override
  String get sessionsNoSamples => '사용 가능한 샘플이 없습니다. 마스터 데이터에서 샘플을 추가하세요.';

  @override
  String get sessionsCreating => '세션을 생성 중입니다...';

  @override
  String get sessionsNoReferenceData =>
      '참조 데이터(팀, 부품 유형, 검사원)가 준비되지 않았습니다. 마스터 데이터를 먼저 채워주세요.';

  @override
  String get sessionsCreateAction => '새 세션 만들기';

  @override
  String get sessionsCreateDescription =>
      '검사 세션을 생성할 수 있습니다. 먼저 마스터 데이터를 채워주세요 (팀, 부품 유형, 샘플, 검사원).';

  @override
  String get sessionsEditTitle => '세션 초안 수정';

  @override
  String get sessionsImmutableHint =>
      '팀은 변경할 수 없습니다. 세션 원래 부품 유형은 유지되며, 다른 부품 유형은 샘플을 통해 추가하거나 제거할 수 있습니다.';

  @override
  String get sessionsDetailEditAction => '세션 수정';

  @override
  String get sessionsDetailEditSuccess => '세션 초안이 업데이트되었습니다.';

  @override
  String get sessionsDetailTitle => '세션 상세';

  @override
  String get sessionsDetailDate => '날짜';

  @override
  String get sessionsDetailTimeLimit => '시간 제한';

  @override
  String sessionsDetailSeconds(int seconds) {
    return '$seconds초';
  }

  @override
  String sessionsDetailSamples(int count) {
    return '샘플 $count개';
  }

  @override
  String sessionsDetailParticipants(int count) {
    return '참가자 $count명';
  }

  @override
  String get sessionsDetailAnswerKey => '정답';

  @override
  String get sessionsDetailComplete => '완료';

  @override
  String get sessionsDetailInProgress => '진행 중';

  @override
  String get sessionsDetailNoSamples => '아직 샘플이 없습니다.';

  @override
  String get sessionsDetailNoParticipants => '아직 참가자가 없습니다.';

  @override
  String get sessionsDetailNotFound => '세션을 찾을 수 없습니다.';

  @override
  String get sessionsDetailStartAction => '세션 시작';

  @override
  String get sessionsDetailStartTitle => '이 세션을 시작할까요?';

  @override
  String get sessionsDetailStartMessage => '시작하면 샘플, 참가자, 시간 제한을 변경할 수 없습니다.';

  @override
  String get sessionsDetailStartSuccess => '세션이 시작되었습니다.';

  @override
  String get sessionsDetailDeleteAction => '세션 삭제';

  @override
  String get sessionsDetailDeleteTitle => '이 세션을 삭제할까요?';

  @override
  String get sessionsDetailDeleteMessage => '임시 세션이 영구적으로 삭제됩니다.';

  @override
  String get outcomeAnswered => '응답함';

  @override
  String get outcomeTimedOut => '시간 초과';

  @override
  String get outcomeUnknown => '알 수 없는 결과';

  @override
  String get resultsPageTitle => '검사 결과';

  @override
  String get resultsOpenAction => '결과 보기';

  @override
  String get resultsEmpty => '저장된 결과가 없습니다. 초안이거나 아직 시작하지 않은 세션에는 결과가 없습니다.';

  @override
  String get resultsNoResults => '이 검사원은 아직 결과를 저장하지 않았습니다.';

  @override
  String resultsStoredCount(int count) {
    return '저장된 결과 $count개';
  }

  @override
  String resultsTimedOutCount(int count) {
    return '시간 초과 $count개';
  }

  @override
  String get resultsVerdict => '판정';

  @override
  String get resultsResponseTime => '응답 시간';

  @override
  String get resultsAnsweredAt => '응답 시각';

  @override
  String resultsResponseTimeValue(String seconds) {
    return '$seconds초';
  }

  @override
  String get inspectionRunTitle => '검사';

  @override
  String get inspectionRunPreparing => '검사를 준비하는 중...';

  @override
  String get inspectionRunLoadFailed => '검사를 불러올 수 없습니다';

  @override
  String inspectionRunProgress(int answered, int total) {
    return '$total개 샘플 중 $answered개 응답함';
  }

  @override
  String inspectionRunSamplePosition(int position, int total) {
    return '$total개 중 $position번째 샘플';
  }

  @override
  String inspectionRunSamplePositionOnly(int position) {
    return '$position번째 샘플';
  }

  @override
  String inspectionRunElapsed(String seconds) {
    return '응답 시간 $seconds초';
  }

  @override
  String inspectionRunRemaining(String seconds) {
    return '남은 시간 $seconds초';
  }

  @override
  String get inspectionRunAnswerPrompt => '이 샘플의 검사 결과를 선택하세요.';

  @override
  String get inspectionRunTimeLimitNote => '시간 제한에 도달하면 샘플이 자동으로 시간 초과로 기록됩니다.';

  @override
  String get inspectionRunSaving => '답변을 저장하는 중...';

  @override
  String get inspectionRunSubmitFailed =>
      '답변이 저장되지 않았습니다. 같은 답변을 다시 보내거나 샘플을 새로 고치세요.';

  @override
  String get inspectionRunRetrySubmit => '다시 보내기';

  @override
  String get inspectionRunReload => '샘플 새로 고침';

  @override
  String get inspectionRunFinishedTitle => '검사 완료';

  @override
  String get inspectionRunFinishedMessage => '모든 샘플에 응답했고 저장되었습니다.';

  @override
  String get inspectionRunClosedTitle => '다음 샘플이 없습니다';

  @override
  String get inspectionRunClosedMessage =>
      '세션이 종료되었거나 닫혔습니다. 새 샘플에 응답할 수 없습니다.';

  @override
  String get inspectionRunOpenResults => '내 결과 보기';

  @override
  String get inspectionRunStartAction => '검사 시작';

  @override
  String get sessionsDetailDeleteSuccess => '세션이 삭제되었습니다.';

  @override
  String get usersImportAction => '사용자 가져오기';

  @override
  String get usersImportTitle => '사용자 가져오기';

  @override
  String get usersImportSubtitle => 'CSV 또는 XLSX 파일을 선택해 변경 내용을 확인한 후 적용하세요.';

  @override
  String get usersImportTemplateTitle => '템플릿 다운로드';

  @override
  String get usersImportTemplateSubtitle => '빈 템플릿을 다운로드한 다음 사용자 데이터를 입력하세요.';

  @override
  String get usersImportTemplateFormatXlsx => 'Excel (.xlsx)';

  @override
  String get usersImportTemplateFormatCsv => 'CSV (.csv)';

  @override
  String get usersImportTemplateDownload => '템플릿 다운로드';

  @override
  String get usersImportTemplateLoading => '템플릿 다운로드 중...';

  @override
  String usersImportTemplateOpened(String fileName) {
    return '템플릿 열림: $fileName';
  }

  @override
  String get usersImportPickFile => '파일 선택';

  @override
  String usersImportSelectedFile(String fileName) {
    return '파일: $fileName';
  }

  @override
  String get usersImportPreviewAction => '검토';

  @override
  String get usersImportPreviewLoading => '검토 준비 중...';

  @override
  String get usersImportPreviewTitle => '가져오기 검토';

  @override
  String usersImportExpiresAt(String time) {
    return '$time까지 유효';
  }

  @override
  String usersImportCounts(int create, int update, int skip) {
    return '생성 $create, 수정 $update, 건너뛰기 $skip';
  }

  @override
  String usersImportRow(int row) {
    return '$row행';
  }

  @override
  String get usersImportActionCreate => '생성';

  @override
  String get usersImportActionUpdate => '수정';

  @override
  String get usersImportActionSkip => '건너뛰기';

  @override
  String get usersImportActionCreated => '생성됨';

  @override
  String get usersImportActionUpdated => '수정됨';

  @override
  String get usersImportActionReset => '비밀번호 재설정';

  @override
  String get usersImportActionSkipped => '건너뜀';

  @override
  String get usersImportConfirm => '가져오기 적용';

  @override
  String get usersImportConfirming => '적용 중...';

  @override
  String get usersImportConfirmTitle => '가져오기 결과';

  @override
  String usersImportConfirmCounts(
    int created,
    int updated,
    int reset,
    int skipped,
  ) {
    return '생성 $created, 수정 $updated, 재설정 $reset, 건너뜀 $skipped';
  }

  @override
  String usersImportTemporaryPassword(String password) {
    return '임시 비밀번호: $password';
  }

  @override
  String get usersImportCopyPassword => '비밀번호 복사';

  @override
  String get usersImportPasswordNotice => '임시 비밀번호는 한 번만 표시됩니다. 지금 복사하세요.';

  @override
  String get usersImportClose => '닫기';

  @override
  String get usersImportInvalidFile => 'CSV 또는 XLSX 파일을 선택하세요.';

  @override
  String get usersImportSuccess => '가져오기가 적용되었습니다.';

  @override
  String get usersImportIssueEmployeeCodeRequired => '사원 코드를 입력해야 합니다.';

  @override
  String get usersImportIssueEmployeeCodeTooLong => '사원 코드가 너무 깁니다.';

  @override
  String get usersImportIssueNameRequired => '이름을 입력해야 합니다.';

  @override
  String get usersImportIssueNameTooLong => '이름이 너무 깁니다.';

  @override
  String get usersImportIssueResetPasswordInvalid => '비밀번호 재설정 값이 올바르지 않습니다.';

  @override
  String get usersImportIssueTeamNotFound => '팀을 찾을 수 없습니다.';

  @override
  String get usersImportIssueTeamNameAmbiguous => '팀 이름이 고유하지 않습니다.';

  @override
  String get usersImportIssueLineNotFound => '생산 라인을 찾을 수 없습니다.';

  @override
  String get usersImportIssueDuplicateInFile => '파일에 사원 코드가 중복되었습니다.';

  @override
  String get usersImportIssueEmployeeCodeDeleted => '이 사원 코드는 다시 사용할 수 없습니다.';

  @override
  String get reportExportAction => '평가 내보내기';

  @override
  String get reportExportTitle => '평가 내보내기';

  @override
  String get reportExportFormatLabel => '형식';

  @override
  String get reportExportFormatXlsx => 'XLSX';

  @override
  String get reportExportFormatCsv => 'CSV';

  @override
  String get reportExportQueue => '파일 만들기';

  @override
  String get reportExportQueueing => '파일을 만드는 중...';

  @override
  String get reportExportQueued => '파일을 만들고 있습니다.';

  @override
  String get reportExportStatusPending => '대기 중';

  @override
  String get reportExportStatusProcessing => '처리 중';

  @override
  String get reportExportStatusCompleted => '완료';

  @override
  String get reportExportStatusFailed => '실패';

  @override
  String reportExportFileName(String fileName) {
    return '파일 이름: $fileName';
  }

  @override
  String get reportExportOpen => '파일 열기';

  @override
  String get reportExportRefresh => '상태 새로 고침';

  @override
  String get reportExportUnavailable => '아직 파일을 사용할 수 없습니다.';

  @override
  String get reportExportFailed => '내보내기에 실패했습니다. 다시 시도하세요.';

  @override
  String get reportExportUnknownStatus => '알 수 없는 상태';

  @override
  String get reportExportPollingStopped =>
      '폴링 횟수 제한으로 상태 확인이 중지되었습니다. \"상태 새로 고침\"을 눌러 다시 시도하세요.';

  @override
  String get agreementJudgement => '판정';
}
