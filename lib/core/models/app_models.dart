import 'package:flutter/material.dart';

enum ConsentStatus { approved, pending, denied }

enum CampaignStatus {
  draft,
  validating,
  approved,
  scheduled,
  running,
  paused,
  completed,
  cancelled,
}

enum CallState { queued, ringing, answered, completed, failed, noAnswer }

enum IvrResponseType { interested, notInterested, callback, optOut, noInput }

enum DeliveryStatus { queued, sent, delivered, failed }

enum StaffRole { admin, manager, operator }

class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.description,
    required this.subCategories,
    required this.contactCount,
    required this.isActive,
    required this.iconName,
  });

  final String id;
  final String name;
  final String description;
  final List<String> subCategories;
  final int contactCount;
  final bool isActive;
  final String iconName;

  CategoryModel copyWith({
    String? id,
    String? name,
    String? description,
    List<String>? subCategories,
    int? contactCount,
    bool? isActive,
    String? iconName,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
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
    required this.businessName,
    required this.contactPerson,
    required this.mobile,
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
  final String businessName;
  final String contactPerson;
  final String mobile;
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

  ContactModel copyWith({
    String? id,
    String? businessName,
    String? contactPerson,
    String? mobile,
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
      businessName: businessName ?? this.businessName,
      contactPerson: contactPerson ?? this.contactPerson,
      mobile: mobile ?? this.mobile,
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
    required this.businessName,
    required this.contactPerson,
    required this.mobile,
    required this.city,
    required this.contactType,
    required this.source,
    required this.consentStatus,
    required this.consentProof,
    required this.validationState,
    required this.reason,
  });

  final int rowNumber;
  final String businessName;
  final String contactPerson;
  final String mobile;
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
    required this.fileName,
    required this.categoryId,
    required this.categoryName,
    required this.columnMapping,
    required this.rows,
    required this.isApproved,
  });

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
    String? fileName,
    String? categoryId,
    String? categoryName,
    Map<String, String>? columnMapping,
    List<CsvPreviewRow>? rows,
    bool? isApproved,
  }) {
    return CsvImportSession(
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
  final String language;
  final String categoryName;
  final int durationSeconds;
  final String version;
  final String uploadedBy;
  final String uploadedAt;
  final String transcript;
  final bool isApproved;

  VoiceAssetModel copyWith({
    String? id,
    String? title,
    String? fileName,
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
    required this.responseType,
    required this.autoSmsTemplateId,
    required this.autoWhatsappTemplateId,
    required this.suppressContact,
  });

  final String id;
  final String digit;
  final String label;
  final String actionType;
  final IvrResponseType responseType;
  final String? autoSmsTemplateId;
  final String? autoWhatsappTemplateId;
  final bool suppressContact;

  IvrOptionModel copyWith({
    String? id,
    String? digit,
    String? label,
    String? actionType,
    IvrResponseType? responseType,
    String? autoSmsTemplateId,
    String? autoWhatsappTemplateId,
    bool? suppressContact,
  }) {
    return IvrOptionModel(
      id: id ?? this.id,
      digit: digit ?? this.digit,
      label: label ?? this.label,
      actionType: actionType ?? this.actionType,
      responseType: responseType ?? this.responseType,
      autoSmsTemplateId: autoSmsTemplateId ?? this.autoSmsTemplateId,
      autoWhatsappTemplateId:
          autoWhatsappTemplateId ?? this.autoWhatsappTemplateId,
      suppressContact: suppressContact ?? this.suppressContact,
    );
  }
}

class IvrFlowModel {
  const IvrFlowModel({
    required this.id,
    required this.name,
    required this.categoryName,
    required this.voiceAssetId,
    required this.voiceTitle,
    required this.promptScript,
    required this.timeoutSeconds,
    required this.maxRetries,
    required this.options,
  });

  final String id;
  final String name;
  final String categoryName;
  final String voiceAssetId;
  final String voiceTitle;
  final String promptScript;
  final int timeoutSeconds;
  final int maxRetries;
  final List<IvrOptionModel> options;

  IvrFlowModel copyWith({
    String? id,
    String? name,
    String? categoryName,
    String? voiceAssetId,
    String? voiceTitle,
    String? promptScript,
    int? timeoutSeconds,
    int? maxRetries,
    List<IvrOptionModel>? options,
  }) {
    return IvrFlowModel(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryName: categoryName ?? this.categoryName,
      voiceAssetId: voiceAssetId ?? this.voiceAssetId,
      voiceTitle: voiceTitle ?? this.voiceTitle,
      promptScript: promptScript ?? this.promptScript,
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
    required this.status,
    required this.totalContacts,
    required this.eligibleContacts,
    required this.completedCalls,
    required this.answeredCalls,
    required this.interestedLeads,
    required this.failedCalls,
    required this.startTime,
    required this.endTime,
    required this.scheduleDate,
    required this.allowedDays,
    required this.maxAttempts,
    required this.retryIntervalMinutes,
    required this.maxConcurrentCalls,
    required this.complianceApproved,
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
  final CampaignStatus status;
  final int totalContacts;
  final int eligibleContacts;
  final int completedCalls;
  final int answeredCalls;
  final int interestedLeads;
  final int failedCalls;
  final String startTime;
  final String endTime;
  final String scheduleDate;
  final List<String> allowedDays;
  final int maxAttempts;
  final int retryIntervalMinutes;
  final int maxConcurrentCalls;
  final bool complianceApproved;
  final bool autoStopOnComplete;
  final double estimatedCostInr;

  double get progress => eligibleContacts == 0
      ? 0
      : (completedCalls / eligibleContacts).clamp(0, 1);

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
    CampaignStatus? status,
    int? totalContacts,
    int? eligibleContacts,
    int? completedCalls,
    int? answeredCalls,
    int? interestedLeads,
    int? failedCalls,
    String? startTime,
    String? endTime,
    String? scheduleDate,
    List<String>? allowedDays,
    int? maxAttempts,
    int? retryIntervalMinutes,
    int? maxConcurrentCalls,
    bool? complianceApproved,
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
      status: status ?? this.status,
      totalContacts: totalContacts ?? this.totalContacts,
      eligibleContacts: eligibleContacts ?? this.eligibleContacts,
      completedCalls: completedCalls ?? this.completedCalls,
      answeredCalls: answeredCalls ?? this.answeredCalls,
      interestedLeads: interestedLeads ?? this.interestedLeads,
      failedCalls: failedCalls ?? this.failedCalls,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      scheduleDate: scheduleDate ?? this.scheduleDate,
      allowedDays: allowedDays ?? this.allowedDays,
      maxAttempts: maxAttempts ?? this.maxAttempts,
      retryIntervalMinutes: retryIntervalMinutes ?? this.retryIntervalMinutes,
      maxConcurrentCalls: maxConcurrentCalls ?? this.maxConcurrentCalls,
      complianceApproved: complianceApproved ?? this.complianceApproved,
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
    required this.businessName,
    required this.mobile,
    required this.categoryName,
    required this.state,
    required this.dtmfInput,
    required this.responseType,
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
  final String businessName;
  final String mobile;
  final String categoryName;
  final CallState state;
  final String dtmfInput;
  final IvrResponseType responseType;
  final int durationSeconds;
  final int attemptNumber;
  final String timestamp;
  final bool smsTriggered;
  final bool whatsappTriggered;
  final String followUpStatus;
  final String notes;

  CallRecordModel copyWith({
    String? id,
    String? providerCallId,
    String? campaignId,
    String? campaignName,
    String? contactName,
    String? businessName,
    String? mobile,
    String? categoryName,
    CallState? state,
    String? dtmfInput,
    IvrResponseType? responseType,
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
      businessName: businessName ?? this.businessName,
      mobile: mobile ?? this.mobile,
      categoryName: categoryName ?? this.categoryName,
      state: state ?? this.state,
      dtmfInput: dtmfInput ?? this.dtmfInput,
      responseType: responseType ?? this.responseType,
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
    required this.body,
    required this.isActive,
    required this.autoSend,
  });

  final String id;
  final String name;
  final String dltTemplateId;
  final String senderHeader;
  final String ivrTrigger;
  final String body;
  final bool isActive;
  final bool autoSend;

  SmsTemplateModel copyWith({
    String? id,
    String? name,
    String? dltTemplateId,
    String? senderHeader,
    String? ivrTrigger,
    String? body,
    bool? isActive,
    bool? autoSend,
  }) {
    return SmsTemplateModel(
      id: id ?? this.id,
      name: name ?? this.name,
      dltTemplateId: dltTemplateId ?? this.dltTemplateId,
      senderHeader: senderHeader ?? this.senderHeader,
      ivrTrigger: ivrTrigger ?? this.ivrTrigger,
      body: body ?? this.body,
      isActive: isActive ?? this.isActive,
      autoSend: autoSend ?? this.autoSend,
    );
  }
}

class SmsLogModel {
  const SmsLogModel({
    required this.id,
    required this.recipientName,
    required this.mobile,
    required this.templateName,
    required this.triggerEvent,
    required this.status,
    required this.sentAt,
    required this.providerRef,
  });

  final String id;
  final String recipientName;
  final String mobile;
  final String templateName;
  final String triggerEvent;
  final DeliveryStatus status;
  final String sentAt;
  final String providerRef;

  SmsLogModel copyWith({DeliveryStatus? status}) {
    return SmsLogModel(
      id: id,
      recipientName: recipientName,
      mobile: mobile,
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
    required this.bspName,
    required this.category,
    required this.language,
    required this.approvalStatus,
    required this.ivrTrigger,
    required this.body,
    required this.optInRequired,
  });

  final String id;
  final String name;
  final String bspName;
  final String category;
  final String language;
  final String approvalStatus;
  final String ivrTrigger;
  final String body;
  final bool optInRequired;

  WhatsappTemplateModel copyWith({
    String? id,
    String? name,
    String? bspName,
    String? category,
    String? language,
    String? approvalStatus,
    String? ivrTrigger,
    String? body,
    bool? optInRequired,
  }) {
    return WhatsappTemplateModel(
      id: id ?? this.id,
      name: name ?? this.name,
      bspName: bspName ?? this.bspName,
      category: category ?? this.category,
      language: language ?? this.language,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      ivrTrigger: ivrTrigger ?? this.ivrTrigger,
      body: body ?? this.body,
      optInRequired: optInRequired ?? this.optInRequired,
    );
  }
}

class WhatsappLogModel {
  const WhatsappLogModel({
    required this.id,
    required this.recipientName,
    required this.mobile,
    required this.templateName,
    required this.bspName,
    required this.status,
    required this.sentAt,
  });

  final String id;
  final String recipientName;
  final String mobile;
  final String templateName;
  final String bspName;
  final DeliveryStatus status;
  final String sentAt;

  WhatsappLogModel copyWith({DeliveryStatus? status}) {
    return WhatsappLogModel(
      id: id,
      recipientName: recipientName,
      mobile: mobile,
      templateName: templateName,
      bspName: bspName,
      status: status ?? this.status,
      sentAt: sentAt,
    );
  }
}

class SuppressionEntryModel {
  const SuppressionEntryModel({
    required this.id,
    required this.mobile,
    required this.contactName,
    required this.reason,
    required this.source,
    required this.addedAt,
  });

  final String id;
  final String mobile;
  final String contactName;
  final String reason;
  final String source;
  final String addedAt;
}

class ProviderConfigModel {
  const ProviderConfigModel({
    required this.id,
    required this.channel,
    required this.providerName,
    required this.isMockMode,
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
  final String channel; // Telephony / SMS / WhatsApp BSP
  final String providerName;
  final bool isMockMode;
  final bool isConfigured;
  final String callerIdOrHeader;
  final String apiKeyPlaceholder;
  final String apiSecretPlaceholder;
  final String webhookUrl;
  final int maxConcurrentCalls;
  final int callsPerSecond;
  final int dailyLimit;

  ProviderConfigModel copyWith({
    String? providerName,
    bool? isMockMode,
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
      isMockMode: isMockMode ?? this.isMockMode,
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
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.isActive,
    required this.twoFactorEnabled,
    required this.lastLogin,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final StaffRole role;
  final bool isActive;
  final bool twoFactorEnabled;
  final String lastLogin;

  StaffMemberModel copyWith({
    String? name,
    String? email,
    String? phone,
    StaffRole? role,
    bool? isActive,
    bool? twoFactorEnabled,
    String? lastLogin,
  }) {
    return StaffMemberModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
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
      return const Color(0xFFDC2626);
  }
}
