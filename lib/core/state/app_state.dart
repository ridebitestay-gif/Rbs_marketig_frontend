import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/app_models.dart';

class AuthState {
  const AuthState({
    required this.isAuthenticated,
    required this.userName,
    required this.userEmail,
    required this.role,
  });

  final bool isAuthenticated;
  final String userName;
  final String userEmail;
  final StaffRole role;

  AuthState copyWith({
    bool? isAuthenticated,
    String? userName,
    String? userEmail,
    StaffRole? role,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      role: role ?? this.role,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    return const AuthState(
      isAuthenticated: false,
      userName: 'Aarav Kulkarni',
      userEmail: 'admin@ridebitestay.in',
      role: StaffRole.admin,
    );
  }

  void login({
    required String email,
    required String name,
    required StaffRole role,
  }) {
    state = AuthState(
      isAuthenticated: true,
      userName: name,
      userEmail: email,
      role: role,
    );
    ref
        .read(auditLogsProvider.notifier)
        .log(
          actorName: name,
          actorRole: role.name.toUpperCase(),
          module: 'Auth',
          action: 'Admin Login',
          details: 'Signed into RBS Smart Calling Admin Control Center',
        );
  }

  void logout() {
    ref
        .read(auditLogsProvider.notifier)
        .log(
          actorName: state.userName,
          actorRole: state.role.name.toUpperCase(),
          module: 'Auth',
          action: 'Logout',
          details: 'User logged out of session',
        );
    state = state.copyWith(isAuthenticated: false);
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

// =============================================================================
// CATEGORIES
// =============================================================================
class CategoriesNotifier extends Notifier<List<CategoryModel>> {
  @override
  List<CategoryModel> build() => const [
    CategoryModel(
      id: 'cat_hosp',
      name: 'Hospitals',
      description: 'Hospital Owners, Clinic Heads & Healthcare Administrators',
      subCategories: [
        'Multi-specialty Hospitals',
        'Clinics',
        'Diagnostic Centres',
        'Nursing Homes',
      ],
      contactCount: 420,
      isActive: true,
      iconName: 'local_hospital',
    ),
    CategoryModel(
      id: 'cat_hotel',
      name: 'Hotels',
      description: 'Partner Hotels, Lodges & Guest Stay Operators',
      subCategories: [
        'Budget Hotels',
        'Boutique Stays',
        'Resorts',
        'Serviced Apartments',
      ],
      contactCount: 315,
      isActive: true,
      iconName: 'hotel',
    ),
    CategoryModel(
      id: 'cat_rest',
      name: 'Restaurants',
      description: 'Food Partners, Cloud Kitchens & Highway Dhabas',
      subCategories: [
        'Family Restaurants',
        'Cloud Kitchens',
        'Cafes',
        'Highway Diners',
      ],
      contactCount: 280,
      isActive: true,
      iconName: 'restaurant',
    ),
    CategoryModel(
      id: 'cat_drv',
      name: 'Drivers',
      description: 'Fleet Owners, Cab Drivers & Delivery Riders',
      subCategories: [
        'Sedan Fleet',
        'SUV Outstation',
        'Auto Partners',
        'Two-Wheeler Riders',
      ],
      contactCount: 540,
      isActive: true,
      iconName: 'directions_car',
    ),
  ];

  void addCategory(CategoryModel category) {
    state = [category, ...state];
    _audit('Categories', 'Create Category', 'Added ${category.name}');
  }

  void updateCategory(CategoryModel updated) {
    state = [
      for (final c in state)
        if (c.id == updated.id) updated else c,
    ];
    _audit('Categories', 'Update Category', 'Updated ${updated.name}');
  }

  void toggleActive(String id) {
    state = [
      for (final c in state)
        if (c.id == id) c.copyWith(isActive: !c.isActive) else c,
    ];
    _audit('Categories', 'Toggle Status', 'Toggled category $id');
  }

  void deleteCategory(String id) {
    final target = state.where((c) => c.id == id).firstOrNull;
    state = state.where((c) => c.id != id).toList();
    _audit('Categories', 'Delete Category', 'Removed ${target?.name ?? id}');
  }

  void _audit(String module, String action, String details) {
    final auth = ref.read(authProvider);
    ref
        .read(auditLogsProvider.notifier)
        .log(
          actorName: auth.userName,
          actorRole: auth.role.name.toUpperCase(),
          module: module,
          action: action,
          details: details,
        );
  }
}

final categoriesProvider =
    NotifierProvider<CategoriesNotifier, List<CategoryModel>>(
      CategoriesNotifier.new,
    );

// =============================================================================
// CONTACTS
// =============================================================================
class ContactsNotifier extends Notifier<List<ContactModel>> {
  @override
  List<ContactModel> build() => const [
    ContactModel(
      id: 'cnt_01',
      businessName: 'Sahyadri Care Hospital',
      contactPerson: 'Dr. Rohan Deshmukh',
      mobile: '+919822011223',
      city: 'Pune',
      categoryId: 'cat_hosp',
      categoryName: 'Hospitals',
      contactType: 'Hospital Owner',
      source: 'Partner Portal Form',
      consentStatus: ConsentStatus.approved,
      consentDate: '2026-11-18',
      consentProof: 'FORM-RBS-8821',
      isDnd: false,
      isSuppressed: false,
    ),
    ContactModel(
      id: 'cnt_02',
      businessName: 'Deccan Multispeciality Clinic',
      contactPerson: 'Dr. Sneha Joshi',
      mobile: '+919823044556',
      city: 'Pune',
      categoryId: 'cat_hosp',
      categoryName: 'Hospitals',
      contactType: 'Administrator',
      source: 'Website Inquiry',
      consentStatus: ConsentStatus.approved,
      consentDate: '2026-11-22',
      consentProof: 'WEB-OTP-4410',
      isDnd: false,
      isSuppressed: false,
    ),
    ContactModel(
      id: 'cnt_03',
      businessName: 'Hotel Emerald Orchid',
      contactPerson: 'VikramadityaPatil',
      mobile: '+919850122334',
      city: 'Nashik',
      categoryId: 'cat_hotel',
      categoryName: 'Hotels',
      contactType: 'Hotel Proprietor',
      source: 'Onboarding Lead Form',
      consentStatus: ConsentStatus.approved,
      consentDate: '2026-11-25',
      consentProof: 'CONSENT-HTL-109',
      isDnd: false,
      isSuppressed: false,
    ),
    ContactModel(
      id: 'cnt_04',
      businessName: 'Spice Garden Kitchen',
      contactPerson: 'Meera Sawant',
      mobile: '+919765088991',
      city: 'Mumbai',
      categoryId: 'cat_rest',
      categoryName: 'Restaurants',
      contactType: 'Restaurant Partner',
      source: 'Trade Expo Sign-up',
      consentStatus: ConsentStatus.pending,
      consentDate: '2026-12-01',
      consentProof: 'PENDING-VERIFY',
      isDnd: false,
      isSuppressed: false,
    ),
    ContactModel(
      id: 'cnt_05',
      businessName: 'Kokan Highway Dhaba',
      contactPerson: 'Suresh Parab',
      mobile: '+919422077889',
      city: 'Kolhapur',
      categoryId: 'cat_rest',
      categoryName: 'Restaurants',
      contactType: 'Owner',
      source: 'Manual Referral',
      consentStatus: ConsentStatus.denied,
      consentDate: '2026-11-10',
      consentProof: 'OPT-OUT-IVR9',
      isDnd: true,
      isSuppressed: true,
    ),
    ContactModel(
      id: 'cnt_06',
      businessName: 'Shree Ganesh Travels Fleet',
      contactPerson: 'Mahesh Shinde',
      mobile: '+919890556677',
      city: 'Pune',
      categoryId: 'cat_drv',
      categoryName: 'Drivers',
      contactType: 'Fleet Operator',
      source: 'Driver App Opt-in',
      consentStatus: ConsentStatus.approved,
      consentDate: '2026-12-02',
      consentProof: 'APP-OPTIN-7721',
      isDnd: false,
      isSuppressed: false,
    ),
    ContactModel(
      id: 'cnt_07',
      businessName: 'Noble Diagnostics & Care',
      contactPerson: 'Dr. Anjali Gokhale',
      mobile: '+919822990011',
      city: 'Nagpur',
      categoryId: 'cat_hosp',
      categoryName: 'Hospitals',
      contactType: 'Director',
      source: 'Partner Portal Form',
      consentStatus: ConsentStatus.approved,
      consentDate: '2026-11-29',
      consentProof: 'FORM-RBS-9102',
      isDnd: false,
      isSuppressed: false,
    ),
    ContactModel(
      id: 'cnt_08',
      businessName: 'Royal Courtyard Stay',
      contactPerson: 'Karan Malhotra',
      mobile: '+919819223344',
      city: 'Thane',
      categoryId: 'cat_hotel',
      categoryName: 'Hotels',
      contactType: 'General Manager',
      source: 'Website Inquiry',
      consentStatus: ConsentStatus.approved,
      consentDate: '2026-12-03',
      consentProof: 'WEB-OTP-5532',
      isDnd: false,
      isSuppressed: false,
    ),
    ContactModel(
      id: 'cnt_09',
      businessName: 'Maratha Pride Fleet',
      contactPerson: 'Ganesh Bhosale',
      mobile: '+919762334455',
      city: 'Satara',
      categoryId: 'cat_drv',
      categoryName: 'Drivers',
      contactType: 'Cab Owner',
      source: 'Driver App Opt-in',
      consentStatus: ConsentStatus.pending,
      consentDate: '2026-12-04',
      consentProof: 'AWAITING-OTP',
      isDnd: false,
      isSuppressed: false,
    ),
    ContactModel(
      id: 'cnt_10',
      businessName: 'Lotus Care Nursing Home',
      contactPerson: 'Dr.Prashant Kale',
      mobile: '+919823887766',
      city: 'Aurangabad',
      categoryId: 'cat_hosp',
      categoryName: 'Hospitals',
      contactType: 'Hospital Owner',
      source: 'Field Registration',
      consentStatus: ConsentStatus.approved,
      consentDate: '2026-12-05',
      consentProof: 'FIELD-SIGN-304',
      isDnd: false,
      isSuppressed: false,
    ),
  ];

  void addContact(ContactModel contact) {
    state = [contact, ...state];
  }

  void addImportedContacts(List<ContactModel> contacts) {
    state = [...contacts, ...state];
  }

  void updateContact(ContactModel updated) {
    state = [
      for (final c in state)
        if (c.id == updated.id) updated else c,
    ];
  }

  void deleteContact(String id) {
    state = state.where((c) => c.id != id).toList();
  }

  void suppressByMobile(String mobile) {
    state = [
      for (final c in state)
        if (c.mobile == mobile)
          c.copyWith(isSuppressed: true, consentStatus: ConsentStatus.denied)
        else
          c,
    ];
  }
}

final contactsProvider = NotifierProvider<ContactsNotifier, List<ContactModel>>(
  ContactsNotifier.new,
);

// =============================================================================
// CSV IMPORT SESSION
// =============================================================================
class CsvImportNotifier extends Notifier<CsvImportSession?> {
  @override
  CsvImportSession? build() => _buildSampleSession(
    fileName: 'hospital_contacts_pune_batch.csv',
    categoryId: 'cat_hosp',
    categoryName: 'Hospitals',
  );

  CsvImportSession _buildSampleSession({
    required String fileName,
    required String categoryId,
    required String categoryName,
  }) {
    return CsvImportSession(
      fileName: fileName,
      categoryId: categoryId,
      categoryName: categoryName,
      columnMapping: const {
        'Hospital / Business Name': 'business_name',
        'Contact Person': 'contact_person',
        'Mobile Number': 'mobile_number',
        'City': 'city',
        'Contact Type': 'contact_type',
        'Source': 'source',
        'Consent Status': 'consent_status',
        'Consent Proof': 'consent_proof',
      },
      isApproved: false,
      rows: const [
        CsvPreviewRow(
          rowNumber: 1,
          businessName: 'Arogya Seva Hospital',
          contactPerson: 'Dr. Milind Joshi',
          mobile: '+919822445511',
          city: 'Pune',
          contactType: 'Hospital Owner',
          source: 'Website Form',
          consentStatus: ConsentStatus.approved,
          consentProof: 'WEB-2026-991',
          validationState: CsvRowValidationState.valid,
          reason: 'Valid & Consent Verified',
        ),
        CsvPreviewRow(
          rowNumber: 2,
          businessName: 'LifeLine Diagnostics',
          contactPerson: 'Dr. Kavita Rao',
          mobile: '+919823556622',
          city: 'Pune',
          contactType: 'Director',
          source: 'Partner Portal',
          consentStatus: ConsentStatus.approved,
          consentProof: 'PRT-2026-412',
          validationState: CsvRowValidationState.valid,
          reason: 'Valid & Consent Verified',
        ),
        CsvPreviewRow(
          rowNumber: 3,
          businessName: 'Sahyadri Care Hospital',
          contactPerson: 'Dr. Rohan Deshmukh',
          mobile: '+919822011223',
          city: 'Pune',
          contactType: 'Hospital Owner',
          source: 'Website Form',
          consentStatus: ConsentStatus.approved,
          consentProof: 'FORM-RBS-8821',
          validationState: CsvRowValidationState.duplicate,
          reason: 'Duplicate mobile already in Contacts',
        ),
        CsvPreviewRow(
          rowNumber: 4,
          businessName: 'City Ortho Clinic',
          contactPerson: 'Dr. Nitin Kulkarni',
          mobile: '98220-INVALID',
          city: 'Nashik',
          contactType: 'Clinic Head',
          source: 'Field Sheet',
          consentStatus: ConsentStatus.approved,
          consentProof: 'FLD-102',
          validationState: CsvRowValidationState.invalidPhone,
          reason: 'Invalid E.164 mobile number format',
        ),
        CsvPreviewRow(
          rowNumber: 5,
          businessName: 'Kokan Highway Clinic',
          contactPerson: 'Suresh Parab',
          mobile: '+919422077889',
          city: 'Kolhapur',
          contactType: 'Owner',
          source: 'Manual List',
          consentStatus: ConsentStatus.denied,
          consentProof: 'OPT-OUT-IVR9',
          validationState: CsvRowValidationState.dndBlocked,
          reason: 'Blocked: In DND / Suppression List',
        ),
        CsvPreviewRow(
          rowNumber: 6,
          businessName: 'Apex Medical Centre',
          contactPerson: 'Dr. Sunil Pawar',
          mobile: '+919850778899',
          city: 'Satara',
          contactType: 'Administrator',
          source: 'Directory',
          consentStatus: ConsentStatus.pending,
          consentProof: 'NO-PROOF',
          validationState: CsvRowValidationState.missingConsent,
          reason: 'Ineligible: Verified consent required',
        ),
      ],
    );
  }

  void startNewSession({
    required String fileName,
    required String categoryId,
    required String categoryName,
    Map<String, String>? columnMapping,
  }) {
    final base = _buildSampleSession(
      fileName: fileName,
      categoryId: categoryId,
      categoryName: categoryName,
    );
    state = base.copyWith(columnMapping: columnMapping ?? base.columnMapping);
  }

  void updateColumnMapping(String csvColumn, String targetField) {
    final current = state;
    if (current == null) return;
    final nextMap = Map<String, String>.from(current.columnMapping);
    nextMap[csvColumn] = targetField;
    state = current.copyWith(columnMapping: nextMap);
  }

  int approveAndImportValidRows() {
    final current = state;
    if (current == null || current.isApproved) return 0;
    final validRows = current.rows
        .where((r) => r.validationState == CsvRowValidationState.valid)
        .toList();
    final newContacts = [
      for (var i = 0; i < validRows.length; i++)
        ContactModel(
          id: 'imp_${DateTime.now().millisecondsSinceEpoch}_$i',
          businessName: validRows[i].businessName,
          contactPerson: validRows[i].contactPerson,
          mobile: validRows[i].mobile,
          city: validRows[i].city,
          categoryId: current.categoryId,
          categoryName: current.categoryName,
          contactType: validRows[i].contactType,
          source: validRows[i].source,
          consentStatus: validRows[i].consentStatus,
          consentDate: '2026-12-07',
          consentProof: validRows[i].consentProof,
          isDnd: false,
          isSuppressed: false,
        ),
    ];
    ref.read(contactsProvider.notifier).addImportedContacts(newContacts);
    state = current.copyWith(isApproved: true);
    final auth = ref.read(authProvider);
    ref
        .read(auditLogsProvider.notifier)
        .log(
          actorName: auth.userName,
          actorRole: auth.role.name.toUpperCase(),
          module: 'CSV Import',
          action: 'Approved CSV Import',
          details:
              'Imported ${newContacts.length} verified contacts from ${current.fileName}',
        );
    return newContacts.length;
  }
}

final csvImportProvider =
    NotifierProvider<CsvImportNotifier, CsvImportSession?>(
      CsvImportNotifier.new,
    );

// =============================================================================
// VOICE LIBRARY
// =============================================================================
class VoiceLibraryNotifier extends Notifier<List<VoiceAssetModel>> {
  @override
  List<VoiceAssetModel> build() => const [
    VoiceAssetModel(
      id: 'voc_01',
      title: 'Hospital Partnership Intro (Marathi)',
      fileName: 'hospital_intro_mr_v2.mp3',
      language: 'Marathi (mr-IN)',
      categoryName: 'Hospitals',
      durationSeconds: 38,
      version: 'v2.1',
      uploadedBy: 'Aarav Kulkarni',
      uploadedAt: '2026-12-01',
      transcript:
          'नमस्कार! RideBiteStay कडून आपल्याशी संपर्क साधत आहोत. आमच्या हॉस्पिटल पार्टनरशिपबद्दल अधिक माहिती हवी असल्यास 1 दाबा. प्रतिनिधीकडून संपर्क हवा नसल्यास 2 दाबा. भविष्यात असे कॉल नको असल्यास 9 दाबा.',
      isApproved: true,
    ),
    VoiceAssetModel(
      id: 'voc_02',
      title: 'Hotel Onboarding Welcome (Marathi)',
      fileName: 'hotel_partner_mr_v1.mp3',
      language: 'Marathi (mr-IN)',
      categoryName: 'Hotels',
      durationSeconds: 42,
      version: 'v1.4',
      uploadedBy: 'Priya Deshpande',
      uploadedAt: '2026-11-28',
      transcript:
          'नमस्कार! RideBiteStay हॉटेल पार्टनर प्रोग्राममध्ये आपले स्वागत आहे. रूम बुकिंग पार्टनरशिपसाठी 1 दाबा, माहितीसाठी 2 दाबा किंवा डू-नॉट-कॉलसाठी 9 दाबा.',
      isApproved: true,
    ),
    VoiceAssetModel(
      id: 'voc_03',
      title: 'Restaurant & Dhaba Tie-Up (Hindi/Marathi)',
      fileName: 'restaurant_tieup_v1.wav',
      language: 'Marathi + Hindi',
      categoryName: 'Restaurants',
      durationSeconds: 34,
      version: 'v1.0',
      uploadedBy: 'Aarav Kulkarni',
      uploadedAt: '2026-12-04',
      transcript:
          'नमस्कार! प्रवाशांसाठी RideBiteStay फूड पार्टनर नेटवर्कमध्ये सहभागी होण्यासाठी 1 दाबा.',
      isApproved: true,
    ),
    VoiceAssetModel(
      id: 'voc_04',
      title: 'Driver Fleet Registration Drive',
      fileName: 'driver_fleet_mr_v3.mp3',
      language: 'Marathi (mr-IN)',
      categoryName: 'Drivers',
      durationSeconds: 29,
      version: 'v3.0',
      uploadedBy: 'Omkar Jadhav',
      uploadedAt: '2026-12-06',
      transcript:
          'नमस्कार ड्रायव्हर बंधू! RideBiteStay सोबत रोजच्या राईड बुकिंगसाठी नोंदणी हवी असल्यास 1 दाबा.',
      isApproved: false,
    ),
  ];

  void addVoiceAsset(VoiceAssetModel asset) {
    state = [asset, ...state];
  }

  void toggleApproval(String id) {
    state = [
      for (final v in state)
        if (v.id == id) v.copyWith(isApproved: !v.isApproved) else v,
    ];
  }

  void deleteVoiceAsset(String id) {
    state = state.where((v) => v.id != id).toList();
  }
}

final voiceLibraryProvider =
    NotifierProvider<VoiceLibraryNotifier, List<VoiceAssetModel>>(
      VoiceLibraryNotifier.new,
    );

// =============================================================================
// IVR BUILDER
// =============================================================================
class IvrFlowsNotifier extends Notifier<List<IvrFlowModel>> {
  @override
  List<IvrFlowModel> build() => const [
    IvrFlowModel(
      id: 'ivr_hosp',
      name: 'Hospital Partnership IVR Flow',
      categoryName: 'Hospitals',
      voiceAssetId: 'voc_01',
      voiceTitle: 'Hospital Partnership Intro (Marathi)',
      promptScript:
          'नमस्कार! RideBiteStay कडून संपर्क साधत आहोत. हॉस्पिटल पार्टनरशिप माहितीसाठी 1 दाबा, नको असल्यास 2 दाबा, भविष्यात कॉल बंद करण्यासाठी 9 दाबा.',
      timeoutSeconds: 8,
      maxRetries: 2,
      options: [
        IvrOptionModel(
          id: 'opt_1',
          digit: '1',
          label: 'Interested - Request Callback & Info',
          actionType: 'Create Lead + Trigger Follow-up SMS',
          responseType: IvrResponseType.interested,
          autoSmsTemplateId: 'sms_hosp_followup',
          autoWhatsappTemplateId: 'wa_hosp_brochure',
          suppressContact: false,
        ),
        IvrOptionModel(
          id: 'opt_2',
          digit: '2',
          label: 'Not Interested',
          actionType: 'Save Response & Close Lead',
          responseType: IvrResponseType.notInterested,
          autoSmsTemplateId: null,
          autoWhatsappTemplateId: null,
          suppressContact: false,
        ),
        IvrOptionModel(
          id: 'opt_9',
          digit: '9',
          label: 'Opt-Out / Do Not Call',
          actionType: 'Add to Suppression List Immediately',
          responseType: IvrResponseType.optOut,
          autoSmsTemplateId: null,
          autoWhatsappTemplateId: null,
          suppressContact: true,
        ),
      ],
    ),
    IvrFlowModel(
      id: 'ivr_hotel',
      name: 'Hotel Onboarding IVR Flow',
      categoryName: 'Hotels',
      voiceAssetId: 'voc_02',
      voiceTitle: 'Hotel Onboarding Welcome (Marathi)',
      promptScript:
          'नमस्कार! RideBiteStay हॉटेल पार्टनर नेटवर्कसाठी 1 दाबा, Callback साठी 3 दाबा, Opt-out साठी 9 दाबा.',
      timeoutSeconds: 10,
      maxRetries: 1,
      options: [
        IvrOptionModel(
          id: 'opt_h1',
          digit: '1',
          label: 'Interested in Room Listing',
          actionType: 'Create Lead + Send Onboarding Link',
          responseType: IvrResponseType.interested,
          autoSmsTemplateId: 'sms_hotel_welcome',
          autoWhatsappTemplateId: 'wa_hotel_kit',
          suppressContact: false,
        ),
        IvrOptionModel(
          id: 'opt_h3',
          digit: '3',
          label: 'Schedule Callback Later',
          actionType: 'Assign to Relationship Manager',
          responseType: IvrResponseType.callback,
          autoSmsTemplateId: null,
          autoWhatsappTemplateId: null,
          suppressContact: false,
        ),
        IvrOptionModel(
          id: 'opt_h9',
          digit: '9',
          label: 'Opt-Out',
          actionType: 'Suppress Contact',
          responseType: IvrResponseType.optOut,
          autoSmsTemplateId: null,
          autoWhatsappTemplateId: null,
          suppressContact: true,
        ),
      ],
    ),
  ];

  void addFlow(IvrFlowModel flow) {
    state = [flow, ...state];
  }

  void updateFlow(IvrFlowModel updated) {
    state = [
      for (final f in state)
        if (f.id == updated.id) updated else f,
    ];
  }

  void addOption(String flowId, IvrOptionModel option) {
    state = [
      for (final f in state)
        if (f.id == flowId) f.copyWith(options: [...f.options, option]) else f,
    ];
  }

  void updateOption(String flowId, IvrOptionModel option) {
    state = [
      for (final f in state)
        if (f.id == flowId)
          f.copyWith(
            options: [
              for (final o in f.options)
                if (o.id == option.id) option else o,
            ],
          )
        else
          f,
    ];
  }

  void deleteOption(String flowId, String optionId) {
    state = [
      for (final f in state)
        if (f.id == flowId)
          f.copyWith(options: f.options.where((o) => o.id != optionId).toList())
        else
          f,
    ];
  }
}

final ivrFlowsProvider = NotifierProvider<IvrFlowsNotifier, List<IvrFlowModel>>(
  IvrFlowsNotifier.new,
);

// =============================================================================
// CAMPAIGNS
// =============================================================================
class CampaignsNotifier extends Notifier<List<CampaignModel>> {
  @override
  List<CampaignModel> build() => const [
    CampaignModel(
      id: 'cmp_01',
      name: 'Pune Hospital Partnership Drive',
      categoryId: 'cat_hosp',
      categoryName: 'Hospitals',
      contactListLabel: 'hospital_contacts_pune.csv (Validated)',
      voiceAssetId: 'voc_01',
      voiceTitle: 'hospital_intro_mr_v2.mp3',
      ivrFlowId: 'ivr_hosp',
      ivrFlowName: 'Hospital Partnership IVR Flow',
      status: CampaignStatus.running,
      totalContacts: 1000,
      eligibleContacts: 860,
      completedCalls: 540,
      answeredCalls: 392,
      interestedLeads: 94,
      failedCalls: 42,
      startTime: '10:00 AM',
      endTime: '05:00 PM',
      scheduleDate: '2026-12-07',
      allowedDays: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'],
      maxAttempts: 2,
      retryIntervalMinutes: 45,
      maxConcurrentCalls: 5,
      complianceApproved: true,
      autoStopOnComplete: true,
      estimatedCostInr: 430.00,
    ),
    CampaignModel(
      id: 'cmp_02',
      name: 'Nashik & Thane Hotel Onboarding',
      categoryId: 'cat_hotel',
      categoryName: 'Hotels',
      contactListLabel: 'hotel_stays_maharashtra.csv',
      voiceAssetId: 'voc_02',
      voiceTitle: 'hotel_partner_mr_v1.mp3',
      ivrFlowId: 'ivr_hotel',
      ivrFlowName: 'Hotel Onboarding IVR Flow',
      status: CampaignStatus.scheduled,
      totalContacts: 450,
      eligibleContacts: 410,
      completedCalls: 0,
      answeredCalls: 0,
      interestedLeads: 0,
      failedCalls: 0,
      startTime: '10:30 AM',
      endTime: '04:30 PM',
      scheduleDate: '2026-12-08',
      allowedDays: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
      maxAttempts: 2,
      retryIntervalMinutes: 60,
      maxConcurrentCalls: 4,
      complianceApproved: true,
      autoStopOnComplete: true,
      estimatedCostInr: 205.00,
    ),
    CampaignModel(
      id: 'cmp_03',
      name: 'Highway Restaurants Partnership Q4',
      categoryId: 'cat_rest',
      categoryName: 'Restaurants',
      contactListLabel: 'highway_diners_q4.csv',
      voiceAssetId: 'voc_03',
      voiceTitle: 'restaurant_tieup_v1.wav',
      ivrFlowId: 'ivr_hosp',
      ivrFlowName: 'Hospital Partnership IVR Flow',
      status: CampaignStatus.paused,
      totalContacts: 320,
      eligibleContacts: 275,
      completedCalls: 140,
      answeredCalls: 98,
      interestedLeads: 26,
      failedCalls: 18,
      startTime: '11:00 AM',
      endTime: '05:00 PM',
      scheduleDate: '2026-12-07',
      allowedDays: ['Mon', 'Wed', 'Fri'],
      maxAttempts: 3,
      retryIntervalMinutes: 30,
      maxConcurrentCalls: 3,
      complianceApproved: true,
      autoStopOnComplete: true,
      estimatedCostInr: 137.50,
    ),
    CampaignModel(
      id: 'cmp_04',
      name: 'Pune Fleet Drivers Expansion',
      categoryId: 'cat_drv',
      categoryName: 'Drivers',
      contactListLabel: 'pune_drivers_optin.csv',
      voiceAssetId: 'voc_04',
      voiceTitle: 'driver_fleet_mr_v3.mp3',
      ivrFlowId: 'ivr_hotel',
      ivrFlowName: 'Hotel Onboarding IVR Flow',
      status: CampaignStatus.completed,
      totalContacts: 540,
      eligibleContacts: 510,
      completedCalls: 510,
      answeredCalls: 388,
      interestedLeads: 132,
      failedCalls: 29,
      startTime: '09:30 AM',
      endTime: '06:00 PM',
      scheduleDate: '2026-12-05',
      allowedDays: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'],
      maxAttempts: 2,
      retryIntervalMinutes: 30,
      maxConcurrentCalls: 6,
      complianceApproved: true,
      autoStopOnComplete: true,
      estimatedCostInr: 255.00,
    ),
  ];

  void addCampaign(CampaignModel campaign) {
    state = [campaign, ...state];
  }

  void updateStatus(String id, CampaignStatus nextStatus) {
    state = [
      for (final c in state)
        if (c.id == id) c.copyWith(status: nextStatus) else c,
    ];
    final auth = ref.read(authProvider);
    ref
        .read(auditLogsProvider.notifier)
        .log(
          actorName: auth.userName,
          actorRole: auth.role.name.toUpperCase(),
          module: 'Campaigns',
          action: 'Status -> ${nextStatus.name}',
          details: 'Campaign $id changed to ${nextStatus.name}',
        );
  }

  void updateSchedule({
    required String id,
    required String scheduleDate,
    required String startTime,
    required String endTime,
    required int maxConcurrentCalls,
    required int maxAttempts,
    required int retryIntervalMinutes,
    required List<String> allowedDays,
  }) {
    state = [
      for (final c in state)
        if (c.id == id)
          c.copyWith(
            scheduleDate: scheduleDate,
            startTime: startTime,
            endTime: endTime,
            maxConcurrentCalls: maxConcurrentCalls,
            maxAttempts: maxAttempts,
            retryIntervalMinutes: retryIntervalMinutes,
            allowedDays: allowedDays,
          )
        else
          c,
    ];
  }

  void deleteCampaign(String id) {
    state = state.where((c) => c.id != id).toList();
  }
}

final campaignsProvider =
    NotifierProvider<CampaignsNotifier, List<CampaignModel>>(
      CampaignsNotifier.new,
    );

// =============================================================================
// CALLS & RESPONSES
// =============================================================================
class CallsNotifier extends Notifier<List<CallRecordModel>> {
  @override
  List<CallRecordModel> build() => const [
    CallRecordModel(
      id: 'call_001',
      providerCallId: 'MOCK-EXO-99201',
      campaignId: 'cmp_01',
      campaignName: 'Pune Hospital Partnership Drive',
      contactName: 'Dr. Rohan Deshmukh',
      businessName: 'Sahyadri Care Hospital',
      mobile: '+919822011223',
      categoryName: 'Hospitals',
      state: CallState.completed,
      dtmfInput: '1',
      responseType: IvrResponseType.interested,
      durationSeconds: 47,
      attemptNumber: 1,
      timestamp: '2026-12-07 10:14:22',
      smsTriggered: true,
      whatsappTriggered: true,
      followUpStatus: 'Callback Scheduled',
      notes: 'Requested rate card for patient family stay.',
    ),
    CallRecordModel(
      id: 'call_002',
      providerCallId: 'MOCK-EXO-99202',
      campaignId: 'cmp_01',
      campaignName: 'Pune Hospital Partnership Drive',
      contactName: 'Dr. Sneha Joshi',
      businessName: 'Deccan Multispeciality Clinic',
      mobile: '+919823044556',
      categoryName: 'Hospitals',
      state: CallState.answered,
      dtmfInput: '-',
      responseType: IvrResponseType.noInput,
      durationSeconds: 21,
      attemptNumber: 1,
      timestamp: '2026-12-07 10:16:05',
      smsTriggered: false,
      whatsappTriggered: false,
      followUpStatus: 'Pending',
      notes: 'Audio playing - awaiting DTMF input.',
    ),
    CallRecordModel(
      id: 'call_003',
      providerCallId: 'MOCK-EXO-99203',
      campaignId: 'cmp_01',
      campaignName: 'Pune Hospital Partnership Drive',
      contactName: 'Dr. Anjali Gokhale',
      businessName: 'Noble Diagnostics & Care',
      mobile: '+919822990011',
      categoryName: 'Hospitals',
      state: CallState.ringing,
      dtmfInput: '-',
      responseType: IvrResponseType.noInput,
      durationSeconds: 0,
      attemptNumber: 1,
      timestamp: '2026-12-07 10:17:40',
      smsTriggered: false,
      whatsappTriggered: false,
      followUpStatus: 'Live',
      notes: 'Ringing via Mock Telephony Worker.',
    ),
    CallRecordModel(
      id: 'call_004',
      providerCallId: 'MOCK-EXO-99204',
      campaignId: 'cmp_01',
      campaignName: 'Pune Hospital Partnership Drive',
      contactName: 'Dr. Prashant Kale',
      businessName: 'Lotus Care Nursing Home',
      mobile: '+919823887766',
      categoryName: 'Hospitals',
      state: CallState.queued,
      dtmfInput: '-',
      responseType: IvrResponseType.noInput,
      durationSeconds: 0,
      attemptNumber: 1,
      timestamp: '2026-12-07 10:18:00',
      smsTriggered: false,
      whatsappTriggered: false,
      followUpStatus: 'In BullMQ Queue',
      notes: 'Waiting for worker slot.',
    ),
    CallRecordModel(
      id: 'call_005',
      providerCallId: 'MOCK-EXO-99205',
      campaignId: 'cmp_03',
      campaignName: 'Highway Restaurants Partnership Q4',
      contactName: 'Meera Sawant',
      businessName: 'Spice Garden Kitchen',
      mobile: '+919765088991',
      categoryName: 'Restaurants',
      state: CallState.completed,
      dtmfInput: '2',
      responseType: IvrResponseType.notInterested,
      durationSeconds: 32,
      attemptNumber: 1,
      timestamp: '2026-12-07 11:05:14',
      smsTriggered: false,
      whatsappTriggered: false,
      followUpStatus: 'Closed',
      notes: 'Pressed 2 - Not interested this quarter.',
    ),
    CallRecordModel(
      id: 'call_006',
      providerCallId: 'MOCK-EXO-99206',
      campaignId: 'cmp_03',
      campaignName: 'Highway Restaurants Partnership Q4',
      contactName: 'Suresh Parab',
      businessName: 'Kokan Highway Dhaba',
      mobile: '+919422077889',
      categoryName: 'Restaurants',
      state: CallState.completed,
      dtmfInput: '9',
      responseType: IvrResponseType.optOut,
      durationSeconds: 18,
      attemptNumber: 1,
      timestamp: '2026-12-07 11:08:50',
      smsTriggered: false,
      whatsappTriggered: false,
      followUpStatus: 'Suppressed',
      notes: 'Pressed 9 - Auto-added to DND Suppression List.',
    ),
    CallRecordModel(
      id: 'call_007',
      providerCallId: 'MOCK-EXO-99207',
      campaignId: 'cmp_04',
      campaignName: 'Pune Fleet Drivers Expansion',
      contactName: 'Mahesh Shinde',
      businessName: 'Shree Ganesh Travels Fleet',
      mobile: '+919890556677',
      categoryName: 'Drivers',
      state: CallState.completed,
      dtmfInput: '1',
      responseType: IvrResponseType.interested,
      durationSeconds: 44,
      attemptNumber: 1,
      timestamp: '2026-12-05 14:22:11',
      smsTriggered: true,
      whatsappTriggered: true,
      followUpStatus: 'Onboarded',
      notes: 'Pressed 1 - Interested in 6-car fleet onboarding.',
    ),
    CallRecordModel(
      id: 'call_008',
      providerCallId: 'MOCK-EXO-99208',
      campaignId: 'cmp_04',
      campaignName: 'Pune Fleet Drivers Expansion',
      contactName: 'Ganesh Bhosale',
      businessName: 'Maratha Pride Fleet',
      mobile: '+919762334455',
      categoryName: 'Drivers',
      state: CallState.failed,
      dtmfInput: '-',
      responseType: IvrResponseType.noInput,
      durationSeconds: 0,
      attemptNumber: 2,
      timestamp: '2026-12-05 15:10:00',
      smsTriggered: false,
      whatsappTriggered: false,
      followUpStatus: 'Retry Exhausted',
      notes: 'Network unreachable after 2 attempts.',
    ),
  ];

  void simulateLiveTick() {
    state = [
      for (final call in state)
        if (call.state == CallState.queued)
          call.copyWith(
            state: CallState.ringing,
            followUpStatus: 'Live',
            notes: 'Dialing via Mock Telephony...',
          )
        else if (call.state == CallState.ringing)
          call.copyWith(
            state: CallState.answered,
            durationSeconds: 12,
            notes: 'Customer answered - Marathi IVR playing',
          )
        else if (call.state == CallState.answered)
          call.copyWith(
            state: CallState.completed,
            dtmfInput: '1',
            responseType: IvrResponseType.interested,
            durationSeconds: 45,
            smsTriggered: true,
            followUpStatus: 'Callback Required',
            notes: 'Pressed 1 (Simulated DTMF)',
          )
        else
          call,
    ];
  }

  void updateFollowUp({
    required String id,
    required String followUpStatus,
    required String notes,
  }) {
    state = [
      for (final c in state)
        if (c.id == id)
          c.copyWith(followUpStatus: followUpStatus, notes: notes)
        else
          c,
    ];
  }
}

final callsProvider = NotifierProvider<CallsNotifier, List<CallRecordModel>>(
  CallsNotifier.new,
);

// =============================================================================
// SMS TEMPLATES & LOGS
// =============================================================================
class SmsTemplatesNotifier extends Notifier<List<SmsTemplateModel>> {
  @override
  List<SmsTemplateModel> build() => const [
    SmsTemplateModel(
      id: 'sms_hosp_followup',
      name: 'Hospital Partnership Follow-Up',
      dltTemplateId: '1707169823410091234',
      senderHeader: 'RBSCON',
      ivrTrigger: 'Press 1 (Interested)',
      body:
          'Thank you for your interest in RideBiteStay Hospital Partnership. Our coordinator will call you shortly. Ref: {#var#}',
      isActive: true,
      autoSend: true,
    ),
    SmsTemplateModel(
      id: 'sms_hotel_welcome',
      name: 'Hotel Onboarding Info',
      dltTemplateId: '1707169823410095678',
      senderHeader: 'RBSCON',
      ivrTrigger: 'Press 1 (Interested)',
      body:
          'Namaskar! Explore RideBiteStay Hotel Partner benefits & tariff sheet: {#var#}. Reply STOP to opt out.',
      isActive: true,
      autoSend: true,
    ),
    SmsTemplateModel(
      id: 'sms_callback_ack',
      name: 'Callback Confirmation',
      dltTemplateId: '1707169823410099988',
      senderHeader: 'RBSINF',
      ivrTrigger: 'Press 3 (Callback Required)',
      body:
          'We have scheduled your RideBiteStay callback request for {#var#}. Thank you.',
      isActive: true,
      autoSend: false,
    ),
  ];

  void addTemplate(SmsTemplateModel template) {
    state = [template, ...state];
  }

  void updateTemplate(SmsTemplateModel updated) {
    state = [
      for (final t in state)
        if (t.id == updated.id) updated else t,
    ];
  }

  void deleteTemplate(String id) {
    state = state.where((t) => t.id != id).toList();
  }
}

final smsTemplatesProvider =
    NotifierProvider<SmsTemplatesNotifier, List<SmsTemplateModel>>(
      SmsTemplatesNotifier.new,
    );

class SmsLogsNotifier extends Notifier<List<SmsLogModel>> {
  @override
  List<SmsLogModel> build() => const [
    SmsLogModel(
      id: 's_01',
      recipientName: 'Dr. Rohan Deshmukh',
      mobile: '+919822011223',
      templateName: 'Hospital Partnership Follow-Up',
      triggerEvent: 'IVR Press 1',
      status: DeliveryStatus.delivered,
      sentAt: '2026-12-07 10:14:28',
      providerRef: 'MOCK-SMS-7101',
    ),
    SmsLogModel(
      id: 's_02',
      recipientName: 'Mahesh Shinde',
      mobile: '+919890556677',
      templateName: 'Callback Confirmation',
      triggerEvent: 'IVR Press 1',
      status: DeliveryStatus.delivered,
      sentAt: '2026-12-05 14:22:19',
      providerRef: 'MOCK-SMS-6908',
    ),
    SmsLogModel(
      id: 's_03',
      recipientName: 'Vikramaditya Patil',
      mobile: '+919850122334',
      templateName: 'Hotel Onboarding Info',
      triggerEvent: 'Manual Trigger',
      status: DeliveryStatus.failed,
      sentAt: '2026-12-06 16:40:11',
      providerRef: 'MOCK-SMS-7044',
    ),
  ];

  void retryLog(String id) {
    state = [
      for (final l in state)
        if (l.id == id) l.copyWith(status: DeliveryStatus.queued) else l,
    ];
  }
}

final smsLogsProvider = NotifierProvider<SmsLogsNotifier, List<SmsLogModel>>(
  SmsLogsNotifier.new,
);

// =============================================================================
// WHATSAPP TEMPLATES & LOGS
// =============================================================================
class WhatsappTemplatesNotifier extends Notifier<List<WhatsappTemplateModel>> {
  @override
  List<WhatsappTemplateModel> build() => const [
    WhatsappTemplateModel(
      id: 'wa_hosp_brochure',
      name: 'hospital_partner_brochure_mr',
      bspName: 'Gupshup (Mock BSP)',
      category: 'UTILITY',
      language: 'Marathi (mr)',
      approvalStatus: 'APPROVED',
      ivrTrigger: 'Press 1 (Interested)',
      body:
          'नमस्कार {{1}}, RideBiteStay हॉस्पिटल पार्टनरशिप बद्दल माहिती मागितल्याबद्दल धन्यवाद. ब्रोशर पाहण्यासाठी खालील बटण दाबा.',
      optInRequired: true,
    ),
    WhatsappTemplateModel(
      id: 'wa_hotel_kit',
      name: 'hotel_onboarding_kit_en',
      bspName: 'Interakt (Mock BSP)',
      category: 'MARKETING',
      language: 'English (en)',
      approvalStatus: 'APPROVED',
      ivrTrigger: 'Press 1 (Interested)',
      body:
          'Hello {{1}}, welcome to RideBiteStay Stay Partner Network! Tap below to complete KYC & room inventory setup.',
      optInRequired: true,
    ),
    WhatsappTemplateModel(
      id: 'wa_driver_docs',
      name: 'driver_kyc_checklist',
      bspName: 'AiSensy (Mock BSP)',
      category: 'UTILITY',
      language: 'Marathi (mr)',
      approvalStatus: 'PENDING_BSP',
      ivrTrigger: 'Manual Follow-up',
      body:
          'नमस्कार {{1}}, RideBiteStay ड्रायव्हर नोंदणीसाठी RC, DL आणि परमिट फोटो येथे शेअर करा.',
      optInRequired: true,
    ),
  ];

  void addTemplate(WhatsappTemplateModel template) {
    state = [template, ...state];
  }

  void updateTemplate(WhatsappTemplateModel updated) {
    state = [
      for (final t in state)
        if (t.id == updated.id) updated else t,
    ];
  }

  void deleteTemplate(String id) {
    state = state.where((t) => t.id != id).toList();
  }
}

final whatsappTemplatesProvider =
    NotifierProvider<WhatsappTemplatesNotifier, List<WhatsappTemplateModel>>(
      WhatsappTemplatesNotifier.new,
    );

class WhatsappLogsNotifier extends Notifier<List<WhatsappLogModel>> {
  @override
  List<WhatsappLogModel> build() => const [
    WhatsappLogModel(
      id: 'wl_1',
      recipientName: 'Dr. Rohan Deshmukh',
      mobile: '+919822011223',
      templateName: 'hospital_partner_brochure_mr',
      bspName: 'Gupshup (Mock)',
      status: DeliveryStatus.delivered,
      sentAt: '2026-12-07 10:14:30',
    ),
    WhatsappLogModel(
      id: 'wl_2',
      recipientName: 'Mahesh Shinde',
      mobile: '+919890556677',
      templateName: 'driver_kyc_checklist',
      bspName: 'AiSensy (Mock)',
      status: DeliveryStatus.sent,
      sentAt: '2026-12-05 14:25:00',
    ),
  ];
}

final whatsappLogsProvider =
    NotifierProvider<WhatsappLogsNotifier, List<WhatsappLogModel>>(
      WhatsappLogsNotifier.new,
    );

// =============================================================================
// SUPPRESSION & DND LIST
// =============================================================================
class SuppressionNotifier extends Notifier<List<SuppressionEntryModel>> {
  @override
  List<SuppressionEntryModel> build() => const [
    SuppressionEntryModel(
      id: 'sup_1',
      mobile: '+919422077889',
      contactName: 'Suresh Parab (Kokan Highway Dhaba)',
      reason: 'IVR Press 9 Opt-Out',
      source: 'IVR Webhook',
      addedAt: '2026-12-07 11:08',
    ),
    SuppressionEntryModel(
      id: 'sup_2',
      mobile: '+919820012345',
      contactName: 'Unknown Caller (TRAI DND Registry)',
      reason: 'TRAI NDNC Fully Blocked',
      source: 'Pre-Call Scrubbing',
      addedAt: '2026-11-30 09:15',
    ),
  ];

  void addEntry(SuppressionEntryModel entry) {
    state = [entry, ...state];
    ref.read(contactsProvider.notifier).suppressByMobile(entry.mobile);
  }

  void removeEntry(String id) {
    state = state.where((e) => e.id != id).toList();
  }
}

final suppressionProvider =
    NotifierProvider<SuppressionNotifier, List<SuppressionEntryModel>>(
      SuppressionNotifier.new,
    );

// =============================================================================
// PROVIDER CONFIGURATION (PLACEHOLDER ONLY - NO REAL SECRETS)
// =============================================================================
class ProviderConfigsNotifier extends Notifier<List<ProviderConfigModel>> {
  @override
  List<ProviderConfigModel> build() => const [
    ProviderConfigModel(
      id: 'prov_tel',
      channel: 'Cloud Telephony (Voice & IVR)',
      providerName: 'Exotel (Adapter Ready - Mock Mode)',
      isMockMode: true,
      isConfigured: false,
      callerIdOrHeader: '020-XXXX-XXXX (Placeholder)',
      apiKeyPlaceholder: 'TELEPHONY_API_KEY (Not Set)',
      apiSecretPlaceholder: 'TELEPHONY_API_SECRET (Not Set)',
      webhookUrl: 'https://api.yourdomain.com/webhooks/telephony/exotel',
      maxConcurrentCalls: 5,
      callsPerSecond: 2,
      dailyLimit: 1000,
    ),
    ProviderConfigModel(
      id: 'prov_sms',
      channel: 'DLT Compliant SMS Gateway',
      providerName: 'Exotel / DLT SMS (Adapter Ready - Mock Mode)',
      isMockMode: true,
      isConfigured: false,
      callerIdOrHeader: 'RBSCON (Principal Entity Pending)',
      apiKeyPlaceholder: 'SMS_API_KEY (Not Set)',
      apiSecretPlaceholder: 'SMS_DLT_ENTITY_ID (Not Set)',
      webhookUrl: 'https://api.yourdomain.com/webhooks/sms/provider',
      maxConcurrentCalls: 10,
      callsPerSecond: 5,
      dailyLimit: 2500,
    ),
    ProviderConfigModel(
      id: 'prov_wa',
      channel: 'Official WhatsApp Business BSP',
      providerName: 'Gupshup / Interakt / AiSensy (Mock Mode)',
      isMockMode: true,
      isConfigured: false,
      callerIdOrHeader: '+91-XXXXXXXXXX (WABA Pending)',
      apiKeyPlaceholder: 'WHATSAPP_API_KEY (Not Set)',
      apiSecretPlaceholder: 'WHATSAPP_BSP_APP_ID (Not Set)',
      webhookUrl: 'https://api.yourdomain.com/webhooks/whatsapp/bsp',
      maxConcurrentCalls: 10,
      callsPerSecond: 5,
      dailyLimit: 2000,
    ),
  ];

  void updateConfig(ProviderConfigModel updated) {
    state = [
      for (final p in state)
        if (p.id == updated.id) updated else p,
    ];
  }
}

final providerConfigsProvider =
    NotifierProvider<ProviderConfigsNotifier, List<ProviderConfigModel>>(
      ProviderConfigsNotifier.new,
    );

// =============================================================================
// STAFF & ROLES
// =============================================================================
class StaffNotifier extends Notifier<List<StaffMemberModel>> {
  @override
  List<StaffMemberModel> build() => const [
    StaffMemberModel(
      id: 'stf_1',
      name: 'Aarav Kulkarni',
      email: 'admin@ridebitestay.in',
      phone: '+919822000001',
      role: StaffRole.admin,
      isActive: true,
      twoFactorEnabled: true,
      lastLogin: '2026-12-07 09:45',
    ),
    StaffMemberModel(
      id: 'stf_2',
      name: 'Priya Deshpande',
      email: 'priya.mgr@ridebitestay.in',
      phone: '+919822000002',
      role: StaffRole.manager,
      isActive: true,
      twoFactorEnabled: true,
      lastLogin: '2026-12-07 10:12',
    ),
    StaffMemberModel(
      id: 'stf_3',
      name: 'Omkar Jadhav',
      email: 'omkar.ops@ridebitestay.in',
      phone: '+919822000003',
      role: StaffRole.operator,
      isActive: true,
      twoFactorEnabled: false,
      lastLogin: '2026-12-06 18:20',
    ),
  ];

  void addStaff(StaffMemberModel member) {
    state = [member, ...state];
  }

  void updateStaff(StaffMemberModel updated) {
    state = [
      for (final s in state)
        if (s.id == updated.id) updated else s,
    ];
  }

  void toggleActive(String id) {
    state = [
      for (final s in state)
        if (s.id == id) s.copyWith(isActive: !s.isActive) else s,
    ];
  }
}

final staffProvider = NotifierProvider<StaffNotifier, List<StaffMemberModel>>(
  StaffNotifier.new,
);

class RolePermissionsNotifier
    extends Notifier<Map<StaffRole, Map<String, bool>>> {
  @override
  Map<StaffRole, Map<String, bool>> build() => {
    StaffRole.admin: {
      'Manage Categories & Contacts': true,
      'Approve CSV Imports': true,
      'Create & Start Campaigns': true,
      'Access Call Recordings': true,
      'Manage IVR & Voice Library': true,
      'Configure Providers & APIs': true,
      'Manage Staff & Roles': true,
      'Export Reports & Audit Logs': true,
    },
    StaffRole.manager: {
      'Manage Categories & Contacts': true,
      'Approve CSV Imports': true,
      'Create & Start Campaigns': true,
      'Access Call Recordings': false,
      'Manage IVR & Voice Library': true,
      'Configure Providers & APIs': false,
      'Manage Staff & Roles': false,
      'Export Reports & Audit Logs': true,
    },
    StaffRole.operator: {
      'Manage Categories & Contacts': true,
      'Approve CSV Imports': false,
      'Create & Start Campaigns': false,
      'Access Call Recordings': false,
      'Manage IVR & Voice Library': false,
      'Configure Providers & APIs': false,
      'Manage Staff & Roles': false,
      'Export Reports & Audit Logs': false,
    },
  };

  void togglePermission(StaffRole role, String permission) {
    final next = Map<StaffRole, Map<String, bool>>.from(state);
    final roleMap = Map<String, bool>.from(next[role] ?? {});
    roleMap[permission] = !(roleMap[permission] ?? false);
    next[role] = roleMap;
    state = next;
  }
}

final rolePermissionsProvider =
    NotifierProvider<
      RolePermissionsNotifier,
      Map<StaffRole, Map<String, bool>>
    >(RolePermissionsNotifier.new);

// =============================================================================
// AUDIT LOGS
// =============================================================================
class AuditLogsNotifier extends Notifier<List<AuditLogModel>> {
  @override
  List<AuditLogModel> build() => const [
    AuditLogModel(
      id: 'aud_1',
      actorName: 'Aarav Kulkarni',
      actorRole: 'ADMIN',
      module: 'Campaigns',
      action: 'Started Campaign',
      details:
          'Pune Hospital Partnership Drive started in Mock Queue Mode (5 concurrent)',
      ipAddress: '103.24.112.14',
      timestamp: '2026-12-07 10:02:11',
    ),
    AuditLogModel(
      id: 'aud_2',
      actorName: 'Priya Deshpande',
      actorRole: 'MANAGER',
      module: 'Consent & DND',
      action: 'Suppressed Number',
      details: 'Added +919422077889 via IVR Press 9 Opt-Out webhook',
      ipAddress: '103.24.112.28',
      timestamp: '2026-12-07 11:09:00',
    ),
    AuditLogModel(
      id: 'aud_3',
      actorName: 'Aarav Kulkarni',
      actorRole: 'ADMIN',
      module: 'Voice Library',
      action: 'Uploaded Audio',
      details: 'Uploaded hospital_intro_mr_v2.mp3 (38s, Marathi)',
      ipAddress: '103.24.112.14',
      timestamp: '2026-12-06 17:45:30',
    ),
  ];

  void log({
    required String actorName,
    required String actorRole,
    required String module,
    required String action,
    required String details,
  }) {
    final now = DateTime.now();
    final ts =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} '
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';
    state = [
      AuditLogModel(
        id: 'aud_${now.millisecondsSinceEpoch}',
        actorName: actorName,
        actorRole: actorRole,
        module: module,
        action: action,
        details: details,
        ipAddress: '127.0.0.1 (Local Session)',
        timestamp: ts,
      ),
      ...state,
    ];
  }
}

final auditLogsProvider =
    NotifierProvider<AuditLogsNotifier, List<AuditLogModel>>(
      AuditLogsNotifier.new,
    );

// =============================================================================
// SYSTEM SETTINGS
// =============================================================================
class SystemSettingsNotifier extends Notifier<SystemSettingsModel> {
  @override
  SystemSettingsModel build() => const SystemSettingsModel(
    organizationName: 'RideBiteStay Technologies Pvt. Ltd.',
    defaultTimezone: 'Asia/Kolkata (IST +05:30)',
    defaultWindowStart: '09:30 AM',
    defaultWindowEnd: '06:30 PM',
    enforceStrictConsent: true,
    enforceDndScrubbing: true,
    requireRecordingDisclosure: true,
    mockSimulationMode: true,
    dailyCallCap: 1000,
    autoPauseCreditThresholdInr: 500.0,
  );

  void update(SystemSettingsModel updated) {
    state = updated;
  }
}

final systemSettingsProvider =
    NotifierProvider<SystemSettingsNotifier, SystemSettingsModel>(
      SystemSettingsNotifier.new,
    );
