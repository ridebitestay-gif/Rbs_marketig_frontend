import 'package:flutter/material.dart';

// =============================================================================
// EXACT BACKEND ENUMS (Section 3 & 5 of Backend Handoff Guide)
// =============================================================================

enum AdminUserType {
  admin('admin', 'Admin'),
  subAdmin('sub-admin', 'Sub-Admin');

  const AdminUserType(this.apiValue, this.displayName);
  final String apiValue;
  final String displayName;

  static AdminUserType fromApi(String? value) {
    return AdminUserType.values.firstWhere(
      (e) => e.apiValue == value,
      orElse: () => AdminUserType.admin,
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
    final normalized = value?.trim().toLowerCase();
    return ConsentStatus.values.firstWhere(
      (e) => e.apiValue == normalized,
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

class RoleModel {
  const RoleModel({
    required this.id,
    required this.name,
    required this.description,
    required this.isSystem,
    required this.isFullAccess,
    required this.permissions,
  });

  final String id;
  final String name;
  final String description;
  final bool isSystem;
  final bool isFullAccess;
  final List<String> permissions;

  bool hasPermission(String key) =>
      isFullAccess || permissions.contains('*') || permissions.contains(key);

  factory RoleModel.fromJson(Map<String, dynamic> json) {
    final rawPerms = json['permissions'];
    final perms = rawPerms is List
        ? rawPerms.map((e) => e.toString()).toList()
        : const <String>[];
    return RoleModel(
      id: json['id'].toString(),
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      isSystem: json['is_system'] as bool? ?? false,
      isFullAccess: json['is_full_access'] as bool? ?? false,
      permissions: perms,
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
      categoryId:
          json['category_id']?.toString() ??
          categoryObj?['id']?.toString() ??
          '',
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
    if (organizationName.isNotEmpty) 'organization_name': organizationName,
    if (contactPerson.isNotEmpty) 'contact_person': contactPerson,
    if (city.isNotEmpty) 'city': city,
    if (contactType.isNotEmpty) 'contact_type': contactType,
    if (source.isNotEmpty) 'source': source,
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

enum CsvRowValidationState { valid, invalid }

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
  final CsvRowValidationState validationState;
  final String reason;
}

class CsvImportSession {
  const CsvImportSession({
    required this.importId,
    required this.fileName,
    required this.categoryId,
    required this.categoryName,
    required this.totalRows,
    required this.validCount,
    required this.invalidCount,
    required this.rows,
    required this.isApproved,
  });

  final String importId;
  final String fileName;
  final String categoryId;
  final String categoryName;
  final int totalRows;
  final int validCount;
  final int invalidCount;
  final List<CsvPreviewRow> rows;
  final bool isApproved;

  CsvImportSession copyWith({bool? isApproved}) {
    return CsvImportSession(
      importId: importId,
      fileName: fileName,
      categoryId: categoryId,
      categoryName: categoryName,
      totalRows: totalRows,
      validCount: validCount,
      invalidCount: invalidCount,
      rows: rows,
      isApproved: isApproved ?? this.isApproved,
    );
  }
}

class ConsentRecordModel {
  const ConsentRecordModel({
    required this.id,
    required this.contactId,
    required this.channel,
    required this.status,
    required this.source,
    required this.proofReference,
    required this.createdAt,
  });

  final String id;
  final String contactId;
  final ConsentChannel channel;
  final ConsentStatus status;
  final String source;
  final String proofReference;
  final String createdAt;

  factory ConsentRecordModel.fromJson(Map<String, dynamic> json) {
    return ConsentRecordModel(
      id: json['id'].toString(),
      contactId: json['contact_id']?.toString() ?? '',
      channel: ConsentChannel.fromApi(json['channel']?.toString()),
      status: ConsentStatus.fromApi(json['status']?.toString()),
      source: json['source']?.toString() ?? '',
      proofReference: json['proof_reference']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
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
    required this.durationSeconds,
    required this.uploadedAt,
    required this.isApproved,
  });

  final String id;
  final String title;
  final String fileName;
  final String fileUrl;
  final String language;
  final int durationSeconds;
  final String uploadedAt;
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
      durationSeconds: (json['duration_seconds'] as num?)?.toInt() ?? 0,
      uploadedAt: json['created_at']?.toString().split('T').first ?? '',
      isApproved: json['is_approved'] as bool? ?? true,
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
    required this.suppressOnSelect,
  });

  final String id;
  final String digit;
  final String label;
  final IvrActionType actionType;
  final String? triggerSmsTemplateId;
  final bool suppressOnSelect;

  factory IvrOptionModel.fromJson(Map<String, dynamic> json) {
    return IvrOptionModel(
      id: (json['id'] ?? json['digit']).toString(),
      digit: json['digit']?.toString() ?? '1',
      label: json['label']?.toString() ?? '',
      actionType: IvrActionType.fromApi(json['action_type']?.toString()),
      triggerSmsTemplateId: json['trigger_sms_template_id']?.toString(),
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
}

class IvrFlowModel {
  const IvrFlowModel({
    required this.id,
    required this.name,
    required this.description,
    required this.voiceAssetId,
    required this.voiceTitle,
    required this.maxDigits,
    required this.timeoutSeconds,
    required this.options,
  });

  final String id;
  final String name;
  final String description;
  final String voiceAssetId;
  final String voiceTitle;
  final int maxDigits;
  final int timeoutSeconds;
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
      voiceAssetId: json['voice_asset_id']?.toString() ?? '',
      voiceTitle: voiceObj?['title']?.toString() ?? 'Voice Prompt',
      maxDigits: (json['max_digits'] as num?)?.toInt() ?? 1,
      timeoutSeconds: (json['timeout_seconds'] as num?)?.toInt() ?? 10,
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
}

class CampaignModel {
  const CampaignModel({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.categoryName,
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
    required this.estimatedCostInr,
  });

  final String id;
  final String name;
  final String categoryId;
  final String categoryName;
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
    final total =
        (json['total_recipients'] as num?)?.toInt() ??
        (json['_count'] is Map
            ? ((json['_count']['recipients'] as num?)?.toInt() ?? 0)
            : 0);
    final eligible = (json['eligible_count'] as num?)?.toInt() ?? total;
    return CampaignModel(
      id: json['id'].toString(),
      name: json['name']?.toString() ?? '',
      categoryId: json['category_id']?.toString() ?? '',
      categoryName:
          categoryObj?['name']?.toString() ??
          json['category_name']?.toString() ??
          'Category',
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
      completedCalls:
          (json['completed_calls'] as num?)?.toInt() ??
          (json['dialed_count'] as num?)?.toInt() ??
          0,
      answeredCalls:
          (json['answered_calls'] as num?)?.toInt() ??
          (json['answered_count'] as num?)?.toInt() ??
          0,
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
    CampaignStatus? status,
    ComplianceStatus? complianceStatus,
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
  }) {
    return CampaignModel(
      id: id,
      name: name,
      categoryId: categoryId,
      categoryName: categoryName,
      voiceAssetId: voiceAssetId,
      voiceTitle: voiceTitle,
      ivrFlowId: ivrFlowId,
      ivrFlowName: ivrFlowName,
      providerAccountId: providerAccountId,
      status: status ?? this.status,
      complianceStatus: complianceStatus ?? this.complianceStatus,
      totalContacts: totalContacts,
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
      estimatedCostInr: estimatedCostInr,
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
    required this.status,
    required this.dtmfInput,
    required this.leadStatus,
    required this.durationSeconds,
    required this.attemptNumber,
    required this.timestamp,
    required this.notes,
  });

  final String id;
  final String providerCallId;
  final String campaignId;
  final String campaignName;
  final String contactName;
  final String organizationName;
  final String mobileNumber;
  final CallAttemptStatus status;
  final String dtmfInput;
  final LeadStatus leadStatus;
  final int durationSeconds;
  final int attemptNumber;
  final String timestamp;
  final String notes;

  factory CallRecordModel.fromJson(Map<String, dynamic> json) {
    final recipient = json['recipient'] is Map<String, dynamic>
        ? json['recipient'] as Map<String, dynamic>
        : null;
    final contact =
        (json['contact'] ?? recipient?['contact']) is Map<String, dynamic>
        ? ((json['contact'] ?? recipient?['contact']) as Map<String, dynamic>)
        : null;
    final campaign = json['campaign'] is Map<String, dynamic>
        ? json['campaign'] as Map<String, dynamic>
        : null;
    return CallRecordModel(
      id: (json['id'] ?? json['attemptId'] ?? '').toString(),
      providerCallId: json['provider_call_id']?.toString() ?? '-',
      campaignId: (json['campaign_id'] ?? recipient?['campaign_id'] ?? '')
          .toString(),
      campaignName:
          campaign?['name']?.toString() ??
          'Campaign #${json['campaign_id'] ?? ''}',
      contactName: contact?['contact_person']?.toString() ?? 'Contact',
      organizationName:
          contact?['organization_name']?.toString() ??
          json['organization_name']?.toString() ??
          'Partner',
      mobileNumber:
          contact?['mobile_number']?.toString() ??
          json['mobile_number']?.toString() ??
          '',
      status: CallAttemptStatus.fromApi(json['status']?.toString()),
      dtmfInput: (json['dtmf_digit'] ?? json['dtmf_input'] ?? '-').toString(),
      leadStatus: LeadStatus.fromApi(
        (json['lead_status'] ?? recipient?['lead_status'])?.toString(),
      ),
      durationSeconds: (json['duration_seconds'] as num?)?.toInt() ?? 0,
      attemptNumber: (json['attempt_number'] as num?)?.toInt() ?? 1,
      timestamp: json['created_at']?.toString() ?? '',
      notes: json['notes']?.toString() ?? '',
    );
  }

  CallRecordModel copyWith({
    CallAttemptStatus? status,
    String? dtmfInput,
    LeadStatus? leadStatus,
    String? notes,
  }) {
    return CallRecordModel(
      id: id,
      providerCallId: providerCallId,
      campaignId: campaignId,
      campaignName: campaignName,
      contactName: contactName,
      organizationName: organizationName,
      mobileNumber: mobileNumber,
      status: status ?? this.status,
      dtmfInput: dtmfInput ?? this.dtmfInput,
      leadStatus: leadStatus ?? this.leadStatus,
      durationSeconds: durationSeconds,
      attemptNumber: attemptNumber,
      timestamp: timestamp,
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
    required this.content,
    required this.approvalStatus,
  });

  final String id;
  final String name;
  final String dltTemplateId;
  final String senderHeader;
  final String content;
  final SmsTemplateApprovalStatus approvalStatus;

  factory SmsTemplateModel.fromJson(Map<String, dynamic> json) {
    return SmsTemplateModel(
      id: json['id'].toString(),
      name: json['name']?.toString() ?? '',
      dltTemplateId: json['dlt_template_id']?.toString() ?? '',
      senderHeader: json['sender_header']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      approvalStatus: SmsTemplateApprovalStatus.fromApi(
        json['approval_status']?.toString(),
      ),
    );
  }
}

class SmsLogModel {
  const SmsLogModel({
    required this.id,
    required this.mobileNumber,
    required this.templateName,
    required this.status,
    required this.sentAt,
    required this.providerRef,
  });

  final String id;
  final String mobileNumber;
  final String templateName;
  final SmsLogStatus status;
  final String sentAt;
  final String providerRef;

  factory SmsLogModel.fromJson(Map<String, dynamic> json) {
    final templateObj = json['template'] is Map<String, dynamic>
        ? json['template'] as Map<String, dynamic>
        : null;
    return SmsLogModel(
      id: json['id'].toString(),
      mobileNumber: json['mobile_number']?.toString() ?? '',
      templateName:
          templateObj?['name']?.toString() ??
          json['template_name']?.toString() ??
          'Template #${json['template_id'] ?? ''}',
      status: SmsLogStatus.fromApi(json['status']?.toString()),
      sentAt: json['created_at']?.toString() ?? '',
      providerRef: json['provider_message_id']?.toString() ?? '-',
    );
  }
}

class WhatsappTemplateModel {
  const WhatsappTemplateModel({
    required this.id,
    required this.name,
    required this.bspTemplateId,
    required this.category,
    required this.language,
    required this.approvalStatus,
    required this.bodyText,
  });

  final String id;
  final String name;
  final String bspTemplateId;
  final String category;
  final String language;
  final WhatsappTemplateApprovalStatus approvalStatus;
  final String bodyText;

  factory WhatsappTemplateModel.fromJson(Map<String, dynamic> json) {
    return WhatsappTemplateModel(
      id: json['id'].toString(),
      name: json['name']?.toString() ?? '',
      bspTemplateId: json['bsp_template_id']?.toString() ?? '',
      category: json['category']?.toString() ?? 'MARKETING',
      language: json['language']?.toString() ?? 'mr',
      approvalStatus: WhatsappTemplateApprovalStatus.fromApi(
        json['approval_status']?.toString(),
      ),
      bodyText: json['body_text']?.toString() ?? '',
    );
  }
}

class WhatsappLogModel {
  const WhatsappLogModel({
    required this.id,
    required this.mobileNumber,
    required this.templateName,
    required this.status,
    required this.sentAt,
  });

  final String id;
  final String mobileNumber;
  final String templateName;
  final WhatsappLogStatus status;
  final String sentAt;

  factory WhatsappLogModel.fromJson(Map<String, dynamic> json) {
    final templateObj = json['template'] is Map<String, dynamic>
        ? json['template'] as Map<String, dynamic>
        : null;
    return WhatsappLogModel(
      id: json['id'].toString(),
      mobileNumber: json['mobile_number']?.toString() ?? '',
      templateName:
          templateObj?['name']?.toString() ??
          json['template_name']?.toString() ??
          'Template #${json['template_id'] ?? ''}',
      status: WhatsappLogStatus.fromApi(json['status']?.toString()),
      sentAt: json['created_at']?.toString() ?? '',
    );
  }
}

class SuppressionEntryModel {
  const SuppressionEntryModel({
    required this.id,
    required this.mobileNumber,
    required this.channel,
    required this.reason,
    required this.source,
    required this.addedAt,
  });

  final String id;
  final String mobileNumber;
  final SuppressionChannel channel;
  final SuppressionReason reason;
  final String source;
  final String addedAt;

  factory SuppressionEntryModel.fromJson(Map<String, dynamic> json) {
    return SuppressionEntryModel(
      id: json['id'].toString(),
      mobileNumber: json['mobile_number']?.toString() ?? '',
      channel: SuppressionChannel.fromApi(json['channel']?.toString()),
      reason: SuppressionReason.fromApi(json['reason']?.toString()),
      source: json['source']?.toString() ?? '',
      addedAt: json['created_at']?.toString() ?? '',
    );
  }
}

class ProviderConfigModel {
  const ProviderConfigModel({
    required this.id,
    required this.channel,
    required this.providerName,
    required this.displayName,
    required this.mode,
    required this.isActive,
    required this.configJson,
  });

  final String id;
  final ProviderChannel channel;
  final String providerName;
  final String displayName;
  final ProviderMode mode;
  final bool isActive;
  final Map<String, dynamic> configJson;

  bool get isMockMode => mode == ProviderMode.mock;

  factory ProviderConfigModel.fromJson(Map<String, dynamic> json) {
    return ProviderConfigModel(
      id: json['id'].toString(),
      channel: ProviderChannel.fromApi(json['channel']?.toString()),
      providerName: json['provider_name']?.toString() ?? '',
      displayName: json['display_name']?.toString() ?? '',
      mode: ProviderMode.fromApi(json['mode']?.toString()),
      isActive: json['is_active'] as bool? ?? true,
      configJson: json['config_json'] is Map<String, dynamic>
          ? json['config_json'] as Map<String, dynamic>
          : const {},
    );
  }
}

class StaffMemberModel {
  const StaffMemberModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.mobile,
    required this.usertype,
    required this.roleId,
    required this.roleName,
    required this.isActive,
    required this.lastLogin,
  });

  final String id;
  final String fullName;
  final String email;
  final String mobile;
  final AdminUserType usertype;
  final int? roleId;
  final String roleName;
  final bool isActive;
  final String lastLogin;

  factory StaffMemberModel.fromJson(Map<String, dynamic> json) {
    final roleObj = json['role'] is Map<String, dynamic>
        ? json['role'] as Map<String, dynamic>
        : null;
    final usertype = AdminUserType.fromApi(json['usertype']?.toString());
    return StaffMemberModel(
      id: json['id'].toString(),
      fullName: json['full_name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      mobile: json['mobile']?.toString() ?? '',
      usertype: usertype,
      roleId: (json['role_id'] as num?)?.toInt(),
      roleName: roleObj?['name']?.toString() ?? usertype.apiValue,
      isActive: json['is_active'] as bool? ?? true,
      lastLogin: json['updated_at']?.toString() ?? '',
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
      actorRole: admin?['usertype']?.toString() ?? 'admin',
      module: json['entity_type']?.toString() ?? 'system',
      action: json['action']?.toString() ?? '',
      details: (json['details'] ?? json['new_values'] ?? '').toString(),
      ipAddress: json['ip_address']?.toString() ?? '-',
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
