import 'package:flutter/material.dart';

// =============================================================================
// EXACT BACKEND ENUMS (Section 5 of Backend Handoff Guide)
// =============================================================================

enum StaffRole {
  superAdmin('super_admin', 'Super Admin'),
  campaignManager('campaign_manager', 'Campaign Manager'),
  operator('operator', 'Operator');

  const StaffRole(this.apiValue, this.displayName);
  final String apiValue;
  final String displayName;

  static StaffRole fromApi(String? value) {
    return StaffRole.values.firstWhere(
      (e) => e.apiValue == value,
      orElse: () => StaffRole.operator,
    );
  }
}

enum ConsentStatus {
  pending('pending'),
  approved('approved'),
  revoked('revoked');

  const ConsentStatus(this.apiValue);
  final String apiValue;

  static ConsentStatus fromApi(String? value) {
    return ConsentStatus.values.firstWhere(
      (e) => e.apiValue == value,
      orElse: () => ConsentStatus.pending,
    );
  }
}

enum ConsentChannel {
  voice('voice'),
  sms('sms'),
  whatsapp('whatsapp');

  const ConsentChannel(this.apiValue);
  final String apiValue;

  static ConsentChannel fromApi(String? value) =>
      ConsentChannel.values.firstWhere(
        (e) => e.apiValue == value,
        orElse: () => ConsentChannel.voice,
      );
}

enum SuppressionChannel {
  all('all'),
  voice('voice'),
  sms('sms'),
  whatsapp('whatsapp');

  const SuppressionChannel(this.apiValue);
  final String apiValue;

  static SuppressionChannel fromApi(String? value) =>
      SuppressionChannel.values.firstWhere(
        (e) => e.apiValue == value,
        orElse: () => SuppressionChannel.all,
      );
}

enum SuppressionReason {
  dnd('dnd'),
  optOutIvr('opt_out_ivr'),
  optOutSms('opt_out_sms'),
  optOutWhatsapp('opt_out_whatsapp'),
  manualBlock('manual_block'),
  complaint('complaint');

  const SuppressionReason(this.apiValue);
  final String apiValue;

  static SuppressionReason fromApi(String? value) =>
      SuppressionReason.values.firstWhere(
        (e) => e.apiValue == value,
        orElse: () => SuppressionReason.manualBlock,
      );
}

enum CampaignStatus {
  draft('draft'),
  validating('validating'),
  approved('approved'),
  scheduled('scheduled'),
  queued('queued'),
  running('running'),
  paused('paused'),
  completed('completed'),
  failed('failed'),
  cancelled('cancelled');

  const CampaignStatus(this.apiValue);
  final String apiValue;

  static CampaignStatus fromApi(String? value) =>
      CampaignStatus.values.firstWhere(
        (e) => e.apiValue == value,
        orElse: () => CampaignStatus.draft,
      );
}

enum ComplianceStatus {
  pending('pending'),
  approved('approved'),
  rejected('rejected');

  const ComplianceStatus(this.apiValue);
  final String apiValue;

  static ComplianceStatus fromApi(String? value) =>
      ComplianceStatus.values.firstWhere(
        (e) => e.apiValue == value,
        orElse: () => ComplianceStatus.pending,
      );
}

enum IvrActionType {
  interested('interested'),
  notInterested('not_interested'),
  callback('callback'),
  optOut('opt_out'),
  transfer('transfer'),
  custom('custom');

  const IvrActionType(this.apiValue);
  final String apiValue;

  static IvrActionType fromApi(String? value) =>
      IvrActionType.values.firstWhere(
        (e) => e.apiValue == value,
        orElse: () => IvrActionType.custom,
      );
}

enum RecipientStatus {
  pending('pending'),
  queued('queued'),
  inProgress('in_progress'),
  completed('completed'),
  failed('failed'),
  skippedCompliance('skipped_compliance'),
  optedOut('opted_out');

  const RecipientStatus(this.apiValue);
  final String apiValue;

  static RecipientStatus fromApi(String? value) =>
      RecipientStatus.values.firstWhere(
        (e) => e.apiValue == value,
        orElse: () => RecipientStatus.pending,
      );
}

enum LeadStatus {
  none('none'),
  interested('interested'),
  notInterested('not_interested'),
  callback('callback'),
  optOut('opt_out'),
  noResponse('no_response');

  const LeadStatus(this.apiValue);
  final String apiValue;

  static LeadStatus fromApi(String? value) => LeadStatus.values.firstWhere(
    (e) => e.apiValue == value,
    orElse: () => LeadStatus.none,
  );
}

enum CallAttemptStatus {
  queued('queued'),
  initiated('initiated'),
  ringing('ringing'),
  answered('answered'),
  completed('completed'),
  busy('busy'),
  noAnswer('no_answer'),
  failed('failed');

  const CallAttemptStatus(this.apiValue);
  final String apiValue;

  static CallAttemptStatus fromApi(String? value) =>
      CallAttemptStatus.values.firstWhere(
        (e) => e.apiValue == value,
        orElse: () => CallAttemptStatus.queued,
      );
}

enum SmsTemplateApprovalStatus {
  draft('draft'),
  pendingDlt('pending_dlt'),
  approved('approved'),
  rejected('rejected');

  const SmsTemplateApprovalStatus(this.apiValue);
  final String apiValue;

  static SmsTemplateApprovalStatus fromApi(String? value) =>
      SmsTemplateApprovalStatus.values.firstWhere(
        (e) => e.apiValue == value,
        orElse: () => SmsTemplateApprovalStatus.draft,
      );
}

enum SmsLogStatus {
  queued('queued'),
  sent('sent'),
  delivered('delivered'),
  failed('failed'),
  skippedCompliance('skipped_compliance');

  const SmsLogStatus(this.apiValue);
  final String apiValue;

  static SmsLogStatus fromApi(String? value) => SmsLogStatus.values.firstWhere(
    (e) => e.apiValue == value,
    orElse: () => SmsLogStatus.queued,
  );
}

enum WhatsappTemplateApprovalStatus {
  draft('draft'),
  pendingMeta('pending_meta'),
  approved('approved'),
  rejected('rejected');

  const WhatsappTemplateApprovalStatus(this.apiValue);
  final String apiValue;

  static WhatsappTemplateApprovalStatus fromApi(String? value) =>
      WhatsappTemplateApprovalStatus.values.firstWhere(
        (e) => e.apiValue == value,
        orElse: () => WhatsappTemplateApprovalStatus.draft,
      );
}

enum WhatsappLogStatus {
  queued('queued'),
  sent('sent'),
  delivered('delivered'),
  read('read'),
  failed('failed'),
  skippedCompliance('skipped_compliance');

  const WhatsappLogStatus(this.apiValue);
  final String apiValue;

  static WhatsappLogStatus fromApi(String? value) =>
      WhatsappLogStatus.values.firstWhere(
        (e) => e.apiValue == value,
        orElse: () => WhatsappLogStatus.queued,
      );
}

enum ProviderChannel {
  telephony('telephony'),
  sms('sms'),
  whatsapp('whatsapp'),
  storage('storage');

  const ProviderChannel(this.apiValue);
  final String apiValue;

  static ProviderChannel fromApi(String? value) =>
      ProviderChannel.values.firstWhere(
        (e) => e.apiValue == value,
        orElse: () => ProviderChannel.telephony,
      );
}

enum ProviderMode {
  mock('mock'),
  live('live');

  const ProviderMode(this.apiValue);
  final String apiValue;

  static ProviderMode fromApi(String? value) => ProviderMode.values.firstWhere(
    (e) => e.apiValue == value,
    orElse: () => ProviderMode.mock,
  );
}

// =============================================================================
// DOMAIN MODELS WITH JSON SERIALIZATION MATCHING NESTJS BACKEND
// =============================================================================

class HealthStatusModel {
  const HealthStatusModel({
    required this.service,
    required this.environment,
    required this.providerMode,
    required this.database,
    required this.uptimeSeconds,
    required this.isBackendReachable,
  });

  final String service;
  final String environment;
  final String providerMode;
  final String database;
  final int uptimeSeconds;
  final bool isBackendReachable;

  factory HealthStatusModel.fromJson(Map<String, dynamic> json) {
    return HealthStatusModel(
      service: json['service']?.toString() ?? 'rbs-marketing-backend',
      environment: json['environment']?.toString() ?? 'development',
      providerMode: json['providerMode']?.toString() ?? 'mock',
      database: json['database']?.toString() ?? 'unknown',
      uptimeSeconds: (json['uptimeSeconds'] as num?)?.toInt() ?? 0,
      isBackendReachable: true,
    );
  }
}

class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.description,
    required this.subCategories,
    required this.contactCount,
    required this.isActive,
    required this.iconName,
  });

  final String id;
  final String name;
  final String slug;
  final String description;
  final List<String> subCategories;
  final int contactCount;
  final bool isActive;
  final String iconName;

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    final name = json['name']?.toString() ?? '';
    final subs =
        (json['sub_categories'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        const <String>[];
    final lower = name.toLowerCase();
    final icon = lower.contains('hosp')
        ? 'local_hospital'
        : lower.contains('hotel')
        ? 'hotel'
        : lower.contains('rest')
        ? 'restaurant'
        : 'directions_car';
    return CategoryModel(
      id: json['id'].toString(),
      name: name,
      slug: json['slug']?.toString() ?? lower.replaceAll(' ', '-'),
      description: json['description']?.toString() ?? '',
      subCategories: subs,
      contactCount:
          (json['contact_count'] as num?)?.toInt() ??
          (json['_count'] is Map
              ? ((json['_count']['contacts'] as num?)?.toInt() ?? 0)
              : 0),
      isActive: json['is_active'] as bool? ?? true,
      iconName: icon,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'slug': slug,
    'description': description,
    'sub_categories': subCategories,
    'is_active': isActive,
  };

  CategoryModel copyWith({
    String? id,
    String? name,
    String? slug,
    String? description,
    List<String>? subCategories,
    int? contactCount,
    bool? isActive,
    String? iconName,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      description: description ?? this.description,
      subCategories: subCategories ?? this.subCategories,
      contactCount: contactCount ?? this.contactCount,
      isActive: isActive ?? this.isActive,
      iconName: iconName ?? this.iconName,
    );
  }
}

class ContactModel {
  const ContactModel({
    required this.id,
    required this.organizationName,
    required this.contactPerson,
    required this.mobileNumber,
    required this.city,
    required this.categoryId,
    required this.categoryName,
    required this.contactType,
    required this.source,
    required this.consentStatus,
    required this.consentDate,
    required this.consentProof,
    required this.isDnd,
    required this.isSuppressed,
  });

  final String id;
  final String organizationName;
  final String contactPerson;
  final String mobileNumber;
  final String city;
  final String categoryId;
  final String categoryName;
  final String contactType;
  final String source;
  final ConsentStatus consentStatus;
  final String consentDate;
  final String consentProof;
  final bool isDnd;
  final bool isSuppressed;

  bool get isEligibleForCalling =>
      consentStatus == ConsentStatus.approved && !isDnd && !isSuppressed;

  factory ContactModel.fromJson(Map<String, dynamic> json) {
    final categoryObj = json['category'] is Map<String, dynamic>
        ? json['category'] as Map<String, dynamic>
        : null;
    return ContactModel(
      id: json['id'].toString(),
      organizationName:
          json['organization_name']?.toString() ??
          json['hospital_name']?.toString() ??
          '',
      contactPerson: json['contact_person']?.toString() ?? '',
      mobileNumber: json['mobile_number']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      categoryId: json['category_id']?.toString() ?? '',
      categoryName:
          categoryObj?['name']?.toString() ??
          json['category_name']?.toString() ??
          'General',
      contactType: json['contact_type']?.toString() ?? '',
      source: json['source']?.toString() ?? '',
      consentStatus: ConsentStatus.fromApi(json['consent_status']?.toString()),
      consentDate:
          json['consent_date']?.toString() ??
          json['created_at']?.toString().split('T').first ??
          '',
      consentProof: json['consent_proof']?.toString() ?? 'N/A',
      isDnd: json['is_dnd'] as bool? ?? false,
      isSuppressed: json['is_suppressed'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toCreateJson() => {
    'category_id': int.tryParse(categoryId) ?? categoryId,
    'mobile_number': mobileNumber,
    'organization_name': organizationName,
    'contact_person': contactPerson,
    'city': city,
    'contact_type': contactType,
    'source': source,
    'consent_status': consentStatus.apiValue,
  };

  ContactModel copyWith({
    String? id,
    String? organizationName,
    String? contactPerson,
    String? mobileNumber,
    String? city,
    String? categoryId,
    String? categoryName,
    String? contactType,
    String? source,
    ConsentStatus? consentStatus,
    String? consentDate,
    String? consentProof,
    bool? isDnd,
    bool? isSuppressed,
  }) {
    return ContactModel(
      id: id ?? this.id,
      organizationName: organizationName ?? this.organizationName,
      contactPerson: contactPerson ?? this.contactPerson,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      city: city ?? this.city,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      contactType: contactType ?? this.contactType,
      source: source ?? this.source,
      consentStatus: consentStatus ?? this.consentStatus,
      consentDate: consentDate ?? this.consentDate,
      consentProof: consentProof ?? this.consentProof,
      isDnd: isDnd ?? this.isDnd,
      isSuppressed: isSuppressed ?? this.isSuppressed,
    );
  }
}

enum CsvRowValidationState {
  valid,
  duplicate,
  invalidPhone,
  dndBlocked,
  missingConsent,
}

class CsvPreviewRow {
  const CsvPreviewRow({
    required this.rowNumber,
    required this.organizationName,
    required this.contactPerson,
    required this.mobileNumber,
    required this.city,
    required this.contactType,
    required this.source,
    required this.consentStatus,
    required this.consentProof,
    required this.validationState,
    required this.reason,
  });

  final int rowNumber;
  final String organizationName;
  final String contactPerson;
  final String mobileNumber;
  final String city;
  final String contactType;
  final String source;
  final ConsentStatus consentStatus;
  final String consentProof;
  final CsvRowValidationState validationState;
  final String reason;
}

class CsvImportSession {
  const CsvImportSession({
    required this.importId,
    required this.fileName,
    required this.categoryId,
    required this.categoryName,
    required this.columnMapping,
    required this.rows,
    required this.isApproved,
  });

  final String importId;
  final String fileName;
  final String categoryId;
  final String categoryName;
  final Map<String, String> columnMapping;
  final List<CsvPreviewRow> rows;
  final bool isApproved;

  int get validCount => rows
      .where((r) => r.validationState == CsvRowValidationState.valid)
      .length;
  int get duplicateCount => rows
      .where((r) => r.validationState == CsvRowValidationState.duplicate)
      .length;
  int get invalidCount => rows
      .where((r) => r.validationState == CsvRowValidationState.invalidPhone)
      .length;
  int get dndCount => rows
      .where((r) => r.validationState == CsvRowValidationState.dndBlocked)
      .length;
  int get missingConsentCount => rows
      .where((r) => r.validationState == CsvRowValidationState.missingConsent)
      .length;

  CsvImportSession copyWith({
    String? importId,
    String? fileName,
    String? categoryId,
    String? categoryName,
    Map<String, String>? columnMapping,
    List<CsvPreviewRow>? rows,
    bool? isApproved,
  }) {
    return CsvImportSession(
      importId: importId ?? this.importId,
      fileName: fileName ?? this.fileName,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      columnMapping: columnMapping ?? this.columnMapping,
      rows: rows ?? this.rows,
      isApproved: isApproved ?? this.isApproved,
    );
  }
}

class VoiceAssetModel {
  const VoiceAssetModel({
    required this.id,
    required this.title,
    required this.fileName,
    required this.fileUrl,
    required this.language,
    required this.categoryName,
    required this.durationSeconds,
    required this.version,
    required this.uploadedBy,
    required this.uploadedAt,
    required this.transcript,
    required this.isApproved,
  });

  final String id;
  final String title;
  final String fileName;
  final String fileUrl;
  final String language;
  final String categoryName;
  final int durationSeconds;
  final String version;
  final String uploadedBy;
  final String uploadedAt;
  final String transcript;
  final bool isApproved;

  factory VoiceAssetModel.fromJson(Map<String, dynamic> json) {
    final url = json['file_url']?.toString() ?? '';
    return VoiceAssetModel(
      id: json['id'].toString(),
      title: json['title']?.toString() ?? '',
      fileName: url.split('/').last.isEmpty
          ? (json['file_name']?.toString() ?? 'voice.mp3')
          : url.split('/').last,
      fileUrl: url,
      language: json['language']?.toString() ?? 'mr-IN',
      categoryName: json['category_name']?.toString() ?? 'General',
      durationSeconds: (json['duration_seconds'] as num?)?.toInt() ?? 30,
      version: json['version']?.toString() ?? 'v1.0',
      uploadedBy: json['uploaded_by']?.toString() ?? 'Admin',
      uploadedAt: json['created_at']?.toString().split('T').first ?? '',
      transcript: json['transcript']?.toString() ?? '',
      isApproved: json['is_approved'] as bool? ?? true,
    );
  }

  VoiceAssetModel copyWith({
    String? id,
    String? title,
    String? fileName,
    String? fileUrl,
    String? language,
    String? categoryName,
    int? durationSeconds,
    String? version,
    String? uploadedBy,
    String? uploadedAt,
    String? transcript,
    bool? isApproved,
  }) {
    return VoiceAssetModel(
      id: id ?? this.id,
      title: title ?? this.title,
      fileName: fileName ?? this.fileName,
      fileUrl: fileUrl ?? this.fileUrl,
      language: language ?? this.language,
      categoryName: categoryName ?? this.categoryName,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      version: version ?? this.version,
      uploadedBy: uploadedBy ?? this.uploadedBy,
      uploadedAt: uploadedAt ?? this.uploadedAt,
      transcript: transcript ?? this.transcript,
      isApproved: isApproved ?? this.isApproved,
    );
  }
}

class IvrOptionModel {
  const IvrOptionModel({
    required this.id,
    required this.digit,
    required this.label,
    required this.actionType,
    required this.triggerSmsTemplateId,
    required this.triggerWhatsappTemplateId,
    required this.suppressOnSelect,
  });

  final String id;
  final String digit;
  final String label;
  final IvrActionType actionType;
  final String? triggerSmsTemplateId;
  final String? triggerWhatsappTemplateId;
  final bool suppressOnSelect;

  factory IvrOptionModel.fromJson(Map<String, dynamic> json) {
    return IvrOptionModel(
      id: (json['id'] ?? json['digit']).toString(),
      digit: json['digit']?.toString() ?? '1',
      label: json['label']?.toString() ?? '',
      actionType: IvrActionType.fromApi(json['action_type']?.toString()),
      triggerSmsTemplateId: json['trigger_sms_template_id']?.toString(),
      triggerWhatsappTemplateId: json['trigger_whatsapp_template_id']
          ?.toString(),
      suppressOnSelect: json['suppress_on_select'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'digit': digit,
    'label': label,
    'action_type': actionType.apiValue,
    if (triggerSmsTemplateId != null &&
        int.tryParse(triggerSmsTemplateId!) != null)
      'trigger_sms_template_id': int.parse(triggerSmsTemplateId!),
    'suppress_on_select': suppressOnSelect,
  };

  IvrOptionModel copyWith({
    String? id,
    String? digit,
    String? label,
    IvrActionType? actionType,
    String? triggerSmsTemplateId,
    String? triggerWhatsappTemplateId,
    bool? suppressOnSelect,
  }) {
    return IvrOptionModel(
      id: id ?? this.id,
      digit: digit ?? this.digit,
      label: label ?? this.label,
      actionType: actionType ?? this.actionType,
      triggerSmsTemplateId: triggerSmsTemplateId ?? this.triggerSmsTemplateId,
      triggerWhatsappTemplateId:
          triggerWhatsappTemplateId ?? this.triggerWhatsappTemplateId,
      suppressOnSelect: suppressOnSelect ?? this.suppressOnSelect,
    );
  }
}

class IvrFlowModel {
  const IvrFlowModel({
    required this.id,
    required this.name,
    required this.description,
    required this.categoryName,
    required this.voiceAssetId,
    required this.voiceTitle,
    required this.promptScript,
    required this.maxDigits,
    required this.timeoutSeconds,
    required this.maxRetries,
    required this.options,
  });

  final String id;
  final String name;
  final String description;
  final String categoryName;
  final String voiceAssetId;
  final String voiceTitle;
  final String promptScript;
  final int maxDigits;
  final int timeoutSeconds;
  final int maxRetries;
  final List<IvrOptionModel> options;

  factory IvrFlowModel.fromJson(Map<String, dynamic> json) {
    final voiceObj = json['voiceAsset'] is Map<String, dynamic>
        ? json['voiceAsset'] as Map<String, dynamic>
        : null;
    final opts =
        (json['options'] as List<dynamic>?)
            ?.map((e) => IvrOptionModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const <IvrOptionModel>[];
    return IvrFlowModel(
      id: json['id'].toString(),
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      categoryName: json['category_name']?.toString() ?? 'General',
      voiceAssetId: json['voice_asset_id']?.toString() ?? '',
      voiceTitle: voiceObj?['title']?.toString() ?? 'Voice Prompt',
      promptScript: json['description']?.toString() ?? '',
      maxDigits: (json['max_digits'] as num?)?.toInt() ?? 1,
      timeoutSeconds: (json['timeout_seconds'] as num?)?.toInt() ?? 10,
      maxRetries: (json['max_retries'] as num?)?.toInt() ?? 2,
      options: opts,
    );
  }

  Map<String, dynamic> toCreateJson() => {
    'name': name,
    'description': description,
    'voice_asset_id': int.tryParse(voiceAssetId) ?? 1,
    'max_digits': maxDigits,
    'timeout_seconds': timeoutSeconds,
    'options': [for (final o in options) o.toJson()],
  };

  IvrFlowModel copyWith({
    String? id,
    String? name,
    String? description,
    String? categoryName,
    String? voiceAssetId,
    String? voiceTitle,
    String? promptScript,
    int? maxDigits,
    int? timeoutSeconds,
    int? maxRetries,
    List<IvrOptionModel>? options,
  }) {
    return IvrFlowModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      categoryName: categoryName ?? this.categoryName,
      voiceAssetId: voiceAssetId ?? this.voiceAssetId,
      voiceTitle: voiceTitle ?? this.voiceTitle,
      promptScript: promptScript ?? this.promptScript,
      maxDigits: maxDigits ?? this.maxDigits,
      timeoutSeconds: timeoutSeconds ?? this.timeoutSeconds,
      maxRetries: maxRetries ?? this.maxRetries,
      options: options ?? this.options,
    );
  }
}

class CampaignModel {
  const CampaignModel({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.categoryName,
    required this.contactListLabel,
    required this.voiceAssetId,
    required this.voiceTitle,
    required this.ivrFlowId,
    required this.ivrFlowName,
    required this.providerAccountId,
    required this.status,
    required this.complianceStatus,
    required this.totalContacts,
    required this.eligibleContacts,
    required this.completedCalls,
    required this.answeredCalls,
    required this.interestedLeads,
    required this.failedCalls,
    required this.startDate,
    required this.endDate,
    required this.windowStartTime,
    required this.windowEndTime,
    required this.allowedDays,
    required this.maxAttempts,
    required this.retryIntervalMinutes,
    required this.maxConcurrentCalls,
    required this.callsPerSecond,
    required this.autoStopOnComplete,
    required this.estimatedCostInr,
  });

  final String id;
  final String name;
  final String categoryId;
  final String categoryName;
  final String contactListLabel;
  final String voiceAssetId;
  final String voiceTitle;
  final String ivrFlowId;
  final String ivrFlowName;
  final String providerAccountId;
  final CampaignStatus status;
  final ComplianceStatus complianceStatus;
  final int totalContacts;
  final int eligibleContacts;
  final int completedCalls;
  final int answeredCalls;
  final int interestedLeads;
  final int failedCalls;
  final String startDate;
  final String endDate;
  final String windowStartTime;
  final String windowEndTime;
  final List<String> allowedDays;
  final int maxAttempts;
  final int retryIntervalMinutes;
  final int maxConcurrentCalls;
  final int callsPerSecond;
  final bool autoStopOnComplete;
  final double estimatedCostInr;

  bool get complianceApproved => complianceStatus == ComplianceStatus.approved;

  double get progress => eligibleContacts == 0
      ? 0
      : (completedCalls / eligibleContacts).clamp(0, 1);

  factory CampaignModel.fromJson(Map<String, dynamic> json) {
    final categoryObj = json['category'] is Map<String, dynamic>
        ? json['category'] as Map<String, dynamic>
        : null;
    final voiceObj = json['voiceAsset'] is Map<String, dynamic>
        ? json['voiceAsset'] as Map<String, dynamic>
        : null;
    final ivrObj = json['ivrFlow'] is Map<String, dynamic>
        ? json['ivrFlow'] as Map<String, dynamic>
        : null;
    final total = (json['total_recipients'] as num?)?.toInt() ?? 0;
    final eligible = (json['eligible_count'] as num?)?.toInt() ?? total;
    return CampaignModel(
      id: json['id'].toString(),
      name: json['name']?.toString() ?? '',
      categoryId: json['category_id']?.toString() ?? '',
      categoryName: categoryObj?['name']?.toString() ?? 'Category',
      contactListLabel: json['contact_list_label']?.toString() ?? 'API Cohort',
      voiceAssetId: json['voice_asset_id']?.toString() ?? '',
      voiceTitle: voiceObj?['title']?.toString() ?? 'Voice Asset',
      ivrFlowId: json['ivr_flow_id']?.toString() ?? '',
      ivrFlowName: ivrObj?['name']?.toString() ?? 'IVR Flow',
      providerAccountId: json['provider_account_id']?.toString() ?? '1',
      status: CampaignStatus.fromApi(json['status']?.toString()),
      complianceStatus: ComplianceStatus.fromApi(
        json['compliance_status']?.toString(),
      ),
      totalContacts: total,
      eligibleContacts: eligible,
      completedCalls: (json['completed_calls'] as num?)?.toInt() ?? 0,
      answeredCalls: (json['answered_calls'] as num?)?.toInt() ?? 0,
      interestedLeads: (json['interested_count'] as num?)?.toInt() ?? 0,
      failedCalls: (json['failed_calls'] as num?)?.toInt() ?? 0,
      startDate: json['start_date']?.toString().split('T').first ?? '',
      endDate: json['end_date']?.toString().split('T').first ?? '',
      windowStartTime: json['window_start_time']?.toString() ?? '10:00:00',
      windowEndTime: json['window_end_time']?.toString() ?? '17:00:00',
      allowedDays:
          (json['allowed_days'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const ['mon', 'tue', 'wed', 'thu', 'fri'],
      maxAttempts: (json['max_attempts'] as num?)?.toInt() ?? 2,
      retryIntervalMinutes:
          (json['retry_interval_minutes'] as num?)?.toInt() ?? 60,
      maxConcurrentCalls: (json['max_concurrent_calls'] as num?)?.toInt() ?? 2,
      callsPerSecond: (json['calls_per_second'] as num?)?.toInt() ?? 1,
      autoStopOnComplete: true,
      estimatedCostInr: (json['estimated_cost'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toCreateJson({required List<int> contactIds}) => {
    'name': name,
    'category_id': int.tryParse(categoryId) ?? 1,
    'voice_asset_id': int.tryParse(voiceAssetId) ?? 1,
    'ivr_flow_id': int.tryParse(ivrFlowId) ?? 1,
    'provider_account_id': int.tryParse(providerAccountId) ?? 1,
    'start_date': startDate,
    'end_date': endDate,
    'window_start_time': windowStartTime,
    'window_end_time': windowEndTime,
    'allowed_days': allowedDays,
    'max_attempts': maxAttempts,
    'retry_interval_minutes': retryIntervalMinutes,
    'max_concurrent_calls': maxConcurrentCalls,
    'calls_per_second': callsPerSecond,
    'contact_ids': contactIds,
  };

  CampaignModel copyWith({
    String? id,
    String? name,
    String? categoryId,
    String? categoryName,
    String? contactListLabel,
    String? voiceAssetId,
    String? voiceTitle,
    String? ivrFlowId,
    String? ivrFlowName,
    String? providerAccountId,
    CampaignStatus? status,
    ComplianceStatus? complianceStatus,
    int? totalContacts,
    int? eligibleContacts,
    int? completedCalls,
    int? answeredCalls,
    int? interestedLeads,
    int? failedCalls,
    String? startDate,
    String? endDate,
    String? windowStartTime,
    String? windowEndTime,
    List<String>? allowedDays,
    int? maxAttempts,
    int? retryIntervalMinutes,
    int? maxConcurrentCalls,
    int? callsPerSecond,
    bool? autoStopOnComplete,
    double? estimatedCostInr,
  }) {
    return CampaignModel(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      contactListLabel: contactListLabel ?? this.contactListLabel,
      voiceAssetId: voiceAssetId ?? this.voiceAssetId,
      voiceTitle: voiceTitle ?? this.voiceTitle,
      ivrFlowId: ivrFlowId ?? this.ivrFlowId,
      ivrFlowName: ivrFlowName ?? this.ivrFlowName,
      providerAccountId: providerAccountId ?? this.providerAccountId,
      status: status ?? this.status,
      complianceStatus: complianceStatus ?? this.complianceStatus,
      totalContacts: totalContacts ?? this.totalContacts,
      eligibleContacts: eligibleContacts ?? this.eligibleContacts,
      completedCalls: completedCalls ?? this.completedCalls,
      answeredCalls: answeredCalls ?? this.answeredCalls,
      interestedLeads: interestedLeads ?? this.interestedLeads,
      failedCalls: failedCalls ?? this.failedCalls,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      windowStartTime: windowStartTime ?? this.windowStartTime,
      windowEndTime: windowEndTime ?? this.windowEndTime,
      allowedDays: allowedDays ?? this.allowedDays,
      maxAttempts: maxAttempts ?? this.maxAttempts,
      retryIntervalMinutes: retryIntervalMinutes ?? this.retryIntervalMinutes,
      maxConcurrentCalls: maxConcurrentCalls ?? this.maxConcurrentCalls,
      callsPerSecond: callsPerSecond ?? this.callsPerSecond,
      autoStopOnComplete: autoStopOnComplete ?? this.autoStopOnComplete,
      estimatedCostInr: estimatedCostInr ?? this.estimatedCostInr,
    );
  }
}

class CallRecordModel {
  const CallRecordModel({
    required this.id,
    required this.providerCallId,
    required this.campaignId,
    required this.campaignName,
    required this.contactName,
    required this.organizationName,
    required this.mobileNumber,
    required this.categoryName,
    required this.status,
    required this.dtmfInput,
    required this.leadStatus,
    required this.durationSeconds,
    required this.attemptNumber,
    required this.timestamp,
    required this.smsTriggered,
    required this.whatsappTriggered,
    required this.followUpStatus,
    required this.notes,
  });

  final String id;
  final String providerCallId;
  final String campaignId;
  final String campaignName;
  final String contactName;
  final String organizationName;
  final String mobileNumber;
  final String categoryName;
  final CallAttemptStatus status;
  final String dtmfInput;
  final LeadStatus leadStatus;
  final int durationSeconds;
  final int attemptNumber;
  final String timestamp;
  final bool smsTriggered;
  final bool whatsappTriggered;
  final String followUpStatus;
  final String notes;

  factory CallRecordModel.fromJson(Map<String, dynamic> json) {
    final contact = json['contact'] is Map<String, dynamic>
        ? json['contact'] as Map<String, dynamic>
        : null;
    final campaign = json['campaign'] is Map<String, dynamic>
        ? json['campaign'] as Map<String, dynamic>
        : null;
    return CallRecordModel(
      id: (json['id'] ?? json['attemptId']).toString(),
      providerCallId: json['provider_call_id']?.toString() ?? 'MOCK-CALL',
      campaignId: json['campaign_id']?.toString() ?? '',
      campaignName: campaign?['name']?.toString() ?? 'Campaign',
      contactName: contact?['contact_person']?.toString() ?? 'Contact',
      organizationName:
          contact?['organization_name']?.toString() ??
          json['organization_name']?.toString() ??
          'Partner',
      mobileNumber:
          contact?['mobile_number']?.toString() ??
          json['mobile_number']?.toString() ??
          '',
      categoryName: json['category_name']?.toString() ?? 'Partner',
      status: CallAttemptStatus.fromApi(json['status']?.toString()),
      dtmfInput: json['dtmf_digit']?.toString() ?? '-',
      leadStatus: LeadStatus.fromApi(json['lead_status']?.toString()),
      durationSeconds: (json['duration_seconds'] as num?)?.toInt() ?? 0,
      attemptNumber: (json['attempt_number'] as num?)?.toInt() ?? 1,
      timestamp: json['created_at']?.toString() ?? '',
      smsTriggered: json['sms_triggered'] as bool? ?? false,
      whatsappTriggered: json['whatsapp_triggered'] as bool? ?? false,
      followUpStatus: json['lead_status']?.toString() ?? 'none',
      notes: json['notes']?.toString() ?? '',
    );
  }

  CallRecordModel copyWith({
    String? id,
    String? providerCallId,
    String? campaignId,
    String? campaignName,
    String? contactName,
    String? organizationName,
    String? mobileNumber,
    String? categoryName,
    CallAttemptStatus? status,
    String? dtmfInput,
    LeadStatus? leadStatus,
    int? durationSeconds,
    int? attemptNumber,
    String? timestamp,
    bool? smsTriggered,
    bool? whatsappTriggered,
    String? followUpStatus,
    String? notes,
  }) {
    return CallRecordModel(
      id: id ?? this.id,
      providerCallId: providerCallId ?? this.providerCallId,
      campaignId: campaignId ?? this.campaignId,
      campaignName: campaignName ?? this.campaignName,
      contactName: contactName ?? this.contactName,
      organizationName: organizationName ?? this.organizationName,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      categoryName: categoryName ?? this.categoryName,
      status: status ?? this.status,
      dtmfInput: dtmfInput ?? this.dtmfInput,
      leadStatus: leadStatus ?? this.leadStatus,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      attemptNumber: attemptNumber ?? this.attemptNumber,
      timestamp: timestamp ?? this.timestamp,
      smsTriggered: smsTriggered ?? this.smsTriggered,
      whatsappTriggered: whatsappTriggered ?? this.whatsappTriggered,
      followUpStatus: followUpStatus ?? this.followUpStatus,
      notes: notes ?? this.notes,
    );
  }
}

class SmsTemplateModel {
  const SmsTemplateModel({
    required this.id,
    required this.name,
    required this.dltTemplateId,
    required this.senderHeader,
    required this.ivrTrigger,
    required this.content,
    required this.approvalStatus,
    required this.autoSend,
  });

  final String id;
  final String name;
  final String dltTemplateId;
  final String senderHeader;
  final String ivrTrigger;
  final String content;
  final SmsTemplateApprovalStatus approvalStatus;
  final bool autoSend;

  factory SmsTemplateModel.fromJson(Map<String, dynamic> json) {
    return SmsTemplateModel(
      id: json['id'].toString(),
      name: json['name']?.toString() ?? '',
      dltTemplateId: json['dlt_template_id']?.toString() ?? '',
      senderHeader: json['sender_header']?.toString() ?? 'RBSCON',
      ivrTrigger: json['ivr_trigger']?.toString() ?? 'Press 1 (Interested)',
      content: json['content']?.toString() ?? '',
      approvalStatus: SmsTemplateApprovalStatus.fromApi(
        json['approval_status']?.toString(),
      ),
      autoSend: json['auto_send'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toCreateJson() => {
    'name': name,
    'dlt_template_id': dltTemplateId,
    'sender_header': senderHeader,
    'content': content,
  };
}

class SmsLogModel {
  const SmsLogModel({
    required this.id,
    required this.recipientName,
    required this.mobileNumber,
    required this.templateName,
    required this.triggerEvent,
    required this.status,
    required this.sentAt,
    required this.providerRef,
  });

  final String id;
  final String recipientName;
  final String mobileNumber;
  final String templateName;
  final String triggerEvent;
  final SmsLogStatus status;
  final String sentAt;
  final String providerRef;

  factory SmsLogModel.fromJson(Map<String, dynamic> json) {
    return SmsLogModel(
      id: json['id'].toString(),
      recipientName: json['recipient_name']?.toString() ?? 'Contact',
      mobileNumber: json['mobile_number']?.toString() ?? '',
      templateName: json['template_name']?.toString() ?? 'SMS Template',
      triggerEvent: json['trigger_event']?.toString() ?? 'IVR Trigger',
      status: SmsLogStatus.fromApi(json['status']?.toString()),
      sentAt: json['created_at']?.toString() ?? '',
      providerRef: json['provider_message_id']?.toString() ?? 'MOCK-SMS',
    );
  }

  SmsLogModel copyWith({SmsLogStatus? status}) {
    return SmsLogModel(
      id: id,
      recipientName: recipientName,
      mobileNumber: mobileNumber,
      templateName: templateName,
      triggerEvent: triggerEvent,
      status: status ?? this.status,
      sentAt: sentAt,
      providerRef: providerRef,
    );
  }
}

class WhatsappTemplateModel {
  const WhatsappTemplateModel({
    required this.id,
    required this.name,
    required this.bspTemplateId,
    required this.bspName,
    required this.category,
    required this.language,
    required this.approvalStatus,
    required this.ivrTrigger,
    required this.bodyText,
    required this.optInRequired,
  });

  final String id;
  final String name;
  final String bspTemplateId;
  final String bspName;
  final String category;
  final String language;
  final WhatsappTemplateApprovalStatus approvalStatus;
  final String ivrTrigger;
  final String bodyText;
  final bool optInRequired;

  factory WhatsappTemplateModel.fromJson(Map<String, dynamic> json) {
    return WhatsappTemplateModel(
      id: json['id'].toString(),
      name: json['name']?.toString() ?? '',
      bspTemplateId: json['bsp_template_id']?.toString() ?? '',
      bspName: json['bsp_name']?.toString() ?? 'Official BSP',
      category: json['category']?.toString() ?? 'MARKETING',
      language: json['language']?.toString() ?? 'mr',
      approvalStatus: WhatsappTemplateApprovalStatus.fromApi(
        json['approval_status']?.toString(),
      ),
      ivrTrigger: json['ivr_trigger']?.toString() ?? 'Press 1',
      bodyText: json['body_text']?.toString() ?? '',
      optInRequired: true,
    );
  }

  Map<String, dynamic> toCreateJson() => {
    'name': name,
    'bsp_template_id': bspTemplateId,
    'language': language,
    'category': category,
    'body_text': bodyText,
  };
}

class WhatsappLogModel {
  const WhatsappLogModel({
    required this.id,
    required this.recipientName,
    required this.mobileNumber,
    required this.templateName,
    required this.bspName,
    required this.status,
    required this.sentAt,
  });

  final String id;
  final String recipientName;
  final String mobileNumber;
  final String templateName;
  final String bspName;
  final WhatsappLogStatus status;
  final String sentAt;

  factory WhatsappLogModel.fromJson(Map<String, dynamic> json) {
    return WhatsappLogModel(
      id: json['id'].toString(),
      recipientName: json['recipient_name']?.toString() ?? 'Contact',
      mobileNumber: json['mobile_number']?.toString() ?? '',
      templateName: json['template_name']?.toString() ?? 'WhatsApp Template',
      bspName: json['bsp_name']?.toString() ?? 'BSP',
      status: WhatsappLogStatus.fromApi(json['status']?.toString()),
      sentAt: json['created_at']?.toString() ?? '',
    );
  }
}

class SuppressionEntryModel {
  const SuppressionEntryModel({
    required this.id,
    required this.mobileNumber,
    required this.contactName,
    required this.channel,
    required this.reason,
    required this.source,
    required this.addedAt,
  });

  final String id;
  final String mobileNumber;
  final String contactName;
  final SuppressionChannel channel;
  final SuppressionReason reason;
  final String source;
  final String addedAt;

  factory SuppressionEntryModel.fromJson(Map<String, dynamic> json) {
    return SuppressionEntryModel(
      id: json['id'].toString(),
      mobileNumber: json['mobile_number']?.toString() ?? '',
      contactName: json['contact_name']?.toString() ?? 'Suppressed Number',
      channel: SuppressionChannel.fromApi(json['channel']?.toString()),
      reason: SuppressionReason.fromApi(json['reason']?.toString()),
      source: json['source']?.toString() ?? 'API',
      addedAt: json['created_at']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toCreateJson() => {
    'mobile_number': mobileNumber,
    'channel': channel.apiValue,
    'reason': reason.apiValue,
    'source': source,
  };
}

class ProviderConfigModel {
  const ProviderConfigModel({
    required this.id,
    required this.channel,
    required this.providerName,
    required this.displayName,
    required this.mode,
    required this.isConfigured,
    required this.callerIdOrHeader,
    required this.apiKeyPlaceholder,
    required this.apiSecretPlaceholder,
    required this.webhookUrl,
    required this.maxConcurrentCalls,
    required this.callsPerSecond,
    required this.dailyLimit,
  });

  final String id;
  final ProviderChannel channel;
  final String providerName;
  final String displayName;
  final ProviderMode mode;
  final bool isConfigured;
  final String callerIdOrHeader;
  final String apiKeyPlaceholder;
  final String apiSecretPlaceholder;
  final String webhookUrl;
  final int maxConcurrentCalls;
  final int callsPerSecond;
  final int dailyLimit;

  bool get isMockMode => mode == ProviderMode.mock;

  factory ProviderConfigModel.fromJson(Map<String, dynamic> json) {
    return ProviderConfigModel(
      id: json['id'].toString(),
      channel: ProviderChannel.fromApi(json['channel']?.toString()),
      providerName: json['provider_name']?.toString() ?? '',
      displayName: json['display_name']?.toString() ?? '',
      mode: ProviderMode.fromApi(json['mode']?.toString()),
      isConfigured: json['is_active'] as bool? ?? false,
      callerIdOrHeader: 'Placeholder (See .env)',
      apiKeyPlaceholder: 'Configured in Backend .env',
      apiSecretPlaceholder: 'Configured in Backend .env',
      webhookUrl: '/webhooks/${json['channel']}/${json['provider_name']}',
      maxConcurrentCalls: 5,
      callsPerSecond: 2,
      dailyLimit: 1000,
    );
  }

  Map<String, dynamic> toCreateJson() => {
    'channel': channel.apiValue,
    'provider_name': providerName,
    'display_name': displayName,
    'mode': mode.apiValue,
    'config_json': {
      'caller_id_or_header': callerIdOrHeader,
      'max_concurrent_calls': maxConcurrentCalls,
      'calls_per_second': callsPerSecond,
      'daily_limit': dailyLimit,
    },
  };

  ProviderConfigModel copyWith({
    String? providerName,
    String? displayName,
    ProviderMode? mode,
    bool? isConfigured,
    String? callerIdOrHeader,
    String? apiKeyPlaceholder,
    String? apiSecretPlaceholder,
    String? webhookUrl,
    int? maxConcurrentCalls,
    int? callsPerSecond,
    int? dailyLimit,
  }) {
    return ProviderConfigModel(
      id: id,
      channel: channel,
      providerName: providerName ?? this.providerName,
      displayName: displayName ?? this.displayName,
      mode: mode ?? this.mode,
      isConfigured: isConfigured ?? this.isConfigured,
      callerIdOrHeader: callerIdOrHeader ?? this.callerIdOrHeader,
      apiKeyPlaceholder: apiKeyPlaceholder ?? this.apiKeyPlaceholder,
      apiSecretPlaceholder: apiSecretPlaceholder ?? this.apiSecretPlaceholder,
      webhookUrl: webhookUrl ?? this.webhookUrl,
      maxConcurrentCalls: maxConcurrentCalls ?? this.maxConcurrentCalls,
      callsPerSecond: callsPerSecond ?? this.callsPerSecond,
      dailyLimit: dailyLimit ?? this.dailyLimit,
    );
  }
}

class StaffMemberModel {
  const StaffMemberModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.mobile,
    required this.role,
    required this.roleId,
    required this.isActive,
    required this.twoFactorEnabled,
    required this.lastLogin,
  });

  final String id;
  final String fullName;
  final String email;
  final String mobile;
  final StaffRole role;
  final int roleId;
  final bool isActive;
  final bool twoFactorEnabled;
  final String lastLogin;

  factory StaffMemberModel.fromJson(Map<String, dynamic> json) {
    final roleObj = json['role'] is Map<String, dynamic>
        ? json['role'] as Map<String, dynamic>
        : null;
    return StaffMemberModel(
      id: json['id'].toString(),
      fullName: json['full_name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      mobile: json['mobile']?.toString() ?? '',
      role: StaffRole.fromApi(roleObj?['name']?.toString()),
      roleId: (json['role_id'] as num?)?.toInt() ?? 1,
      isActive: json['is_active'] as bool? ?? true,
      twoFactorEnabled: true,
      lastLogin: json['updated_at']?.toString() ?? '',
    );
  }

  StaffMemberModel copyWith({
    String? fullName,
    String? email,
    String? mobile,
    StaffRole? role,
    int? roleId,
    bool? isActive,
    bool? twoFactorEnabled,
    String? lastLogin,
  }) {
    return StaffMemberModel(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      mobile: mobile ?? this.mobile,
      role: role ?? this.role,
      roleId: roleId ?? this.roleId,
      isActive: isActive ?? this.isActive,
      twoFactorEnabled: twoFactorEnabled ?? this.twoFactorEnabled,
      lastLogin: lastLogin ?? this.lastLogin,
    );
  }
}

class AuditLogModel {
  const AuditLogModel({
    required this.id,
    required this.actorName,
    required this.actorRole,
    required this.module,
    required this.action,
    required this.details,
    required this.ipAddress,
    required this.timestamp,
  });

  final String id;
  final String actorName;
  final String actorRole;
  final String module;
  final String action;
  final String details;
  final String ipAddress;
  final String timestamp;

  factory AuditLogModel.fromJson(Map<String, dynamic> json) {
    final admin = json['admin'] is Map<String, dynamic>
        ? json['admin'] as Map<String, dynamic>
        : null;
    return AuditLogModel(
      id: json['id'].toString(),
      actorName: admin?['full_name']?.toString() ?? 'Admin',
      actorRole: admin?['role']?.toString() ?? 'SUPER_ADMIN',
      module: json['entity_type']?.toString() ?? 'System',
      action: json['action']?.toString() ?? '',
      details:
          json['details']?.toString() ?? json['new_values']?.toString() ?? '',
      ipAddress: json['ip_address']?.toString() ?? '127.0.0.1',
      timestamp: json['created_at']?.toString() ?? '',
    );
  }
}

class SystemSettingsModel {
  const SystemSettingsModel({
    required this.organizationName,
    required this.defaultTimezone,
    required this.defaultWindowStart,
    required this.defaultWindowEnd,
    required this.enforceStrictConsent,
    required this.enforceDndScrubbing,
    required this.requireRecordingDisclosure,
    required this.mockSimulationMode,
    required this.dailyCallCap,
    required this.autoPauseCreditThresholdInr,
  });

  final String organizationName;
  final String defaultTimezone;
  final String defaultWindowStart;
  final String defaultWindowEnd;
  final bool enforceStrictConsent;
  final bool enforceDndScrubbing;
  final bool requireRecordingDisclosure;
  final bool mockSimulationMode;
  final int dailyCallCap;
  final double autoPauseCreditThresholdInr;

  SystemSettingsModel copyWith({
    String? organizationName,
    String? defaultTimezone,
    String? defaultWindowStart,
    String? defaultWindowEnd,
    bool? enforceStrictConsent,
    bool? enforceDndScrubbing,
    bool? requireRecordingDisclosure,
    bool? mockSimulationMode,
    int? dailyCallCap,
    double? autoPauseCreditThresholdInr,
  }) {
    return SystemSettingsModel(
      organizationName: organizationName ?? this.organizationName,
      defaultTimezone: defaultTimezone ?? this.defaultTimezone,
      defaultWindowStart: defaultWindowStart ?? this.defaultWindowStart,
      defaultWindowEnd: defaultWindowEnd ?? this.defaultWindowEnd,
      enforceStrictConsent: enforceStrictConsent ?? this.enforceStrictConsent,
      enforceDndScrubbing: enforceDndScrubbing ?? this.enforceDndScrubbing,
      requireRecordingDisclosure:
          requireRecordingDisclosure ?? this.requireRecordingDisclosure,
      mockSimulationMode: mockSimulationMode ?? this.mockSimulationMode,
      dailyCallCap: dailyCallCap ?? this.dailyCallCap,
      autoPauseCreditThresholdInr:
          autoPauseCreditThresholdInr ?? this.autoPauseCreditThresholdInr,
    );
  }
}

Color statusColor(CampaignStatus status) {
  switch (status) {
    case CampaignStatus.running:
    case CampaignStatus.queued:
      return const Color(0xFF16A34A);
    case CampaignStatus.scheduled:
      return const Color(0xFF0284C7);
    case CampaignStatus.approved:
      return const Color(0xFF4F46E5);
    case CampaignStatus.paused:
      return const Color(0xFFD97706);
    case CampaignStatus.completed:
      return const Color(0xFF0F766E);
    case CampaignStatus.validating:
      return const Color(0xFF7C3AED);
    case CampaignStatus.draft:
      return const Color(0xFF64748B);
    case CampaignStatus.cancelled:
    case CampaignStatus.failed:
      return const Color(0xFFDC2626);
  }
}
