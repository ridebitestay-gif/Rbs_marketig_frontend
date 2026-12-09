import 'dart:typed_data';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../utils/api_constants.dart';
import '../../../utils/api_service.dart';
import '../../contacts/cubit/contacts_cubit.dart';

class CsvImportState extends Equatable {
  const CsvImportState({
    this.session,
    this.isUploading = false,
    this.errorMessage,
  });

  final CsvImportSession? session;
  final bool isUploading;
  final String? errorMessage;

  CsvImportState copyWith({
    CsvImportSession? session,
    bool? isUploading,
    String? errorMessage,
  }) {
    return CsvImportState(
      session: session ?? this.session,
      isUploading: isUploading ?? this.isUploading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [session, isUploading, errorMessage];
}

class CsvImportCubit extends Cubit<CsvImportState> {
  CsvImportCubit(this._api, this._contactsCubit)
    : super(
        CsvImportState(
          session: _buildSampleSession(
            fileName: 'hospital_contacts_pune_batch.csv',
            categoryId: '1',
            categoryName: 'Hospitals',
          ),
        ),
      );

  final ApiService _api;
  final ContactsCubit _contactsCubit;

  static CsvImportSession _buildSampleSession({
    required String fileName,
    required String categoryId,
    required String categoryName,
    String importId = 'demo_import_1',
  }) {
    return CsvImportSession(
      importId: importId,
      fileName: fileName,
      categoryId: categoryId,
      categoryName: categoryName,
      columnMapping: const {
        'hospital_name': 'organization_name',
        'contact_person': 'contact_person',
        'mobile_number': 'mobile_number',
        'city': 'city',
        'contact_type': 'contact_type',
        'source': 'source',
        'consent_status': 'consent_status',
      },
      isApproved: false,
      rows: const [
        CsvPreviewRow(
          rowNumber: 1,
          organizationName: 'Arogya Seva Hospital',
          contactPerson: 'Dr. Milind Joshi',
          mobileNumber: '+919822445511',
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
          organizationName: 'LifeLine Diagnostics',
          contactPerson: 'Dr. Kavita Rao',
          mobileNumber: '+919823556622',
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
          organizationName: 'Sahyadri Care Hospital',
          contactPerson: 'Dr. Rohan Deshmukh',
          mobileNumber: '+919822011223',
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
          organizationName: 'City Ortho Clinic',
          contactPerson: 'Dr. Nitin Kulkarni',
          mobileNumber: '98220-INVALID',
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
          organizationName: 'Kokan Highway Clinic',
          contactPerson: 'Suresh Parab',
          mobileNumber: '+919422077889',
          city: 'Kolhapur',
          contactType: 'Owner',
          source: 'Manual List',
          consentStatus: ConsentStatus.revoked,
          consentProof: 'OPT-OUT-IVR9',
          validationState: CsvRowValidationState.dndBlocked,
          reason: 'Blocked: In DND / Suppression List',
        ),
        CsvPreviewRow(
          rowNumber: 6,
          organizationName: 'Apex Medical Centre',
          contactPerson: 'Dr. Sunil Pawar',
          mobileNumber: '+919850778899',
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

  Future<void> uploadCsvMultipart({
    required Uint8List bytes,
    required String fileName,
    required String categoryId,
    required String categoryName,
  }) async {
    emit(state.copyWith(isUploading: true, errorMessage: null));
    try {
      final data = await _api.uploadMultipart(
        ApiConstants.contactsImport,
        fileField: 'file',
        bytes: bytes,
        filename: fileName,
        fields: {'category_id': categoryId},
      );
      if (data is Map<String, dynamic>) {
        final importRecord =
            data['importRecord'] as Map<String, dynamic>? ?? {};
        final preview = data['preview'] as Map<String, dynamic>? ?? {};
        final validList = (preview['valid'] as List<dynamic>? ?? []);
        final invalidList = (preview['invalid'] as List<dynamic>? ?? []);

        final parsedRows = <CsvPreviewRow>[];
        var idx = 1;
        for (final item in validList) {
          final m = item as Map<String, dynamic>;
          parsedRows.add(
            CsvPreviewRow(
              rowNumber: idx++,
              organizationName:
                  (m['organization_name'] ?? m['hospital_name'] ?? 'Partner')
                      .toString(),
              contactPerson: (m['contact_person'] ?? '').toString(),
              mobileNumber: (m['mobile_number'] ?? m['phone'] ?? '').toString(),
              city: (m['city'] ?? '').toString(),
              contactType: (m['contact_type'] ?? '').toString(),
              source: (m['source'] ?? 'CSV').toString(),
              consentStatus: ConsentStatus.fromApi(
                m['consent_status']?.toString(),
              ),
              consentProof: (m['consent_proof'] ?? 'CSV-VERIFIED').toString(),
              validationState: CsvRowValidationState.valid,
              reason: 'Valid & Eligible',
            ),
          );
        }
        for (final item in invalidList) {
          final m = item as Map<String, dynamic>;
          final row = (m['row'] as Map<String, dynamic>? ?? {});
          final reason = (m['reason'] ?? 'Validation failed').toString();
          parsedRows.add(
            CsvPreviewRow(
              rowNumber: (m['rowIndex'] as num?)?.toInt() ?? idx++,
              organizationName:
                  (row['organization_name'] ?? row['hospital_name'] ?? 'Row')
                      .toString(),
              contactPerson: (row['contact_person'] ?? '').toString(),
              mobileNumber: (row['mobile_number'] ?? row['phone'] ?? '')
                  .toString(),
              city: (row['city'] ?? '').toString(),
              contactType: (row['contact_type'] ?? '').toString(),
              source: (row['source'] ?? 'CSV').toString(),
              consentStatus: ConsentStatus.fromApi(
                row['consent_status']?.toString(),
              ),
              consentProof: 'N/A',
              validationState: reason.toLowerCase().contains('dnd')
                  ? CsvRowValidationState.dndBlocked
                  : reason.toLowerCase().contains('dup')
                  ? CsvRowValidationState.duplicate
                  : reason.toLowerCase().contains('consent')
                  ? CsvRowValidationState.missingConsent
                  : CsvRowValidationState.invalidPhone,
              reason: reason,
            ),
          );
        }

        emit(
          CsvImportState(
            isUploading: false,
            session: CsvImportSession(
              importId: (importRecord['id'] ?? '1').toString(),
              fileName: fileName,
              categoryId: categoryId,
              categoryName: categoryName,
              columnMapping: state.session?.columnMapping ?? const {},
              rows: parsedRows,
              isApproved: false,
            ),
          ),
        );
        return;
      }
    } catch (_) {}

    emit(
      CsvImportState(
        isUploading: false,
        session: _buildSampleSession(
          fileName: fileName,
          categoryId: categoryId,
          categoryName: categoryName,
        ),
      ),
    );
  }

  void startSampleSession({
    required String fileName,
    required String categoryId,
    required String categoryName,
  }) {
    emit(
      CsvImportState(
        session: _buildSampleSession(
          fileName: fileName,
          categoryId: categoryId,
          categoryName: categoryName,
        ),
      ),
    );
  }

  void updateColumnMapping(String csvColumn, String targetField) {
    final current = state.session;
    if (current == null) return;
    final nextMap = Map<String, String>.from(current.columnMapping);
    nextMap[csvColumn] = targetField;
    emit(state.copyWith(session: current.copyWith(columnMapping: nextMap)));
  }

  Future<int> approveAndImportValidRows() async {
    final current = state.session;
    if (current == null || current.isApproved) return 0;

    try {
      final data = await _api.post(
        ApiConstants.contactsImportApprove(current.importId),
      );
      if (data is Map<String, dynamic>) {
        final imported = (data['importedCount'] as num?)?.toInt() ?? 0;
        emit(state.copyWith(session: current.copyWith(isApproved: true)));
        await _contactsCubit.loadContacts();
        return imported;
      }
    } catch (_) {}

    final validRows = current.rows
        .where((r) => r.validationState == CsvRowValidationState.valid)
        .toList();
    final newContacts = [
      for (var i = 0; i < validRows.length; i++)
        ContactModel(
          id: 'imp_${DateTime.now().millisecondsSinceEpoch}_$i',
          organizationName: validRows[i].organizationName,
          contactPerson: validRows[i].contactPerson,
          mobileNumber: validRows[i].mobileNumber,
          city: validRows[i].city,
          categoryId: current.categoryId,
          categoryName: current.categoryName,
          contactType: validRows[i].contactType,
          source: validRows[i].source,
          consentStatus: validRows[i].consentStatus,
          consentDate: '2026-12-08',
          consentProof: validRows[i].consentProof,
          isDnd: false,
          isSuppressed: false,
        ),
    ];
    _contactsCubit.addImportedContacts(newContacts);
    emit(state.copyWith(session: current.copyWith(isApproved: true)));
    return newContacts.length;
  }
}
