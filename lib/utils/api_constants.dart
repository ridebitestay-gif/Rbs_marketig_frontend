/// Centralized API, Media & Socket.IO endpoint configuration.
/// Override at build/run time using `--dart-define=API_BASE_URL=...` or change defaults here.
class ApiConstants {
  ApiConstants._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.ridebitestay.shop/api/v1',
  );

  static const String mediaBaseUrl = String.fromEnvironment(
    'MEDIA_BASE_URL',
    defaultValue: 'https://api.ridebitestay.shop/uploads',
  );

  static const String socketUrl = String.fromEnvironment(
    'SOCKET_URL',
    defaultValue: 'https://api.ridebitestay.shop',
  );

  static const String providerMode = String.fromEnvironment(
    'COMMUNICATION_PROVIDER_MODE',
    defaultValue: 'mock',
  );

  // Health
  static const String health = '/health';

  // Auth & RBAC
  static const String authRegister = '/auth/register';
  static const String authLogin = '/auth/login';
  static const String authRefresh = '/auth/refresh';
  static const String authMe = '/auth/me';

  // Staff & Roles
  static const String admins = '/admins';
  static const String roles = '/roles';
  static String roleById(String id) => '/roles/$id';

  // Categories
  static const String categories = '/categories';
  static String categoryById(String id) => '/categories/$id';

  // Contacts & CSV Import
  static const String contacts = '/contacts';
  static const String contactsImport = '/contacts/import';
  static String contactsImportApprove(String id) =>
      '/contacts/import/$id/approve';

  // Consent & Suppression
  static const String consents = '/consents';
  static const String suppression = '/suppression';

  // Voice Library
  static const String voiceAssets = '/voice-assets';

  // IVR Flow Builder
  static const String ivrFlows = '/ivr-flows';

  // Campaigns & Calling Controls
  static const String campaigns = '/campaigns';
  static String campaignValidate(String id) => '/campaigns/$id/validate';
  static String campaignStart(String id) => '/campaigns/$id/start';
  static String campaignPause(String id) => '/campaigns/$id/pause';
  static String campaignResume(String id) => '/campaigns/$id/resume';
  static String campaignAnalytics(String id) => '/campaigns/$id/analytics';

  // Call History & IVR Responses
  static const String callingCalls = '/calling/calls';
  static const String callingResponses = '/calling/responses';

  // SMS & WhatsApp Management
  static const String smsTemplates = '/sms/templates';
  static const String smsLogs = '/sms/logs';
  static const String whatsappTemplates = '/whatsapp/templates';
  static const String whatsappLogs = '/whatsapp/logs';

  // Providers & Audit Logs
  static const String providers = '/providers';
  static const String auditLogs = '/audit-logs';

  // Socket.IO Events
  static const String socketJoinCampaign = 'join_campaign';
  static const String socketCallStatusUpdate = 'call_status_update';
  static const String socketLiveCallEvent = 'live_call_event';
}
