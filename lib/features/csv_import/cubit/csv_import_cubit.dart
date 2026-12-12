import 'dart:convert';
import 'dart:typed_data';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';
import '../../../utils/api_constants.dart';
import '../../../utils/api_service.dart';
import '../../../utils/csv_number_parser.dart';
import '../../contacts/cubit/contacts_cubit.dart';

class CsvImportState extends Equatable {
  const CsvImportState({
    this.session,
    this.isUploading = false,
    this.isApproving = false,
    this.errorMessage,
  });

  final CsvImportSession? session;
  final bool isUploading;
  final bool isApproving;
  final String? errorMessage;

  CsvImportState copyWith({
    CsvImportSession? session,
    bool? isUploading,
    bool? isApproving,
    String? errorMessage,
  }) {
    return CsvImportState(
      session: session ?? this.session,
      isUploading: isUploading ?? this.isUploading,
      isApproving: isApproving ?? this.isApproving,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [session, isUploading, isApproving, errorMessage];
}

class CsvImportCubit extends Cubit<CsvImportState> {
  CsvImportCubit(this._api, this._contactsCubit)
    : super(const CsvImportState());

  final ApiService _api;
  final ContactsCubit _contactsCubit;

  Future<String?> uploadCsvMultipart({
    required Uint8List bytes,
    required String fileName,
    required String categoryId,
    required String categoryName,
    bool markConsentApproved = false,
  }) async {
    emit(state.copyWith(isUploading: true, errorMessage: null));
    try {
      final prepared = CsvNumberParser.prepareCsvBytes(
        bytes,
        fileName: fileName,
        markConsentApproved: markConsentApproved,
      );
      if (prepared.detectedNumbersOnly && prepared.extractedCount == 0) {
        emit(
          state.copyWith(
            isUploading: false,
            errorMessage: 'No valid mobile numbers found in the uploaded file.',
          ),
        );
        return 'No valid mobile numbers found in the uploaded file.';
      }
      final data = await _api.uploadMultipart(
        ApiConstants.contactsImport,
        fileField: 'file',
        bytes: prepared.bytes,
        filename: prepared.normalizedFileName,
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
              validationState: CsvRowValidationState.invalid,
              reason: reason,
            ),
          );
        }

        emit(
          CsvImportState(
            isUploading: false,
            session: CsvImportSession(
              importId: (importRecord['id'] ?? '').toString(),
              fileName: fileName,
              categoryId: categoryId,
              categoryName: categoryName,
              totalRows:
                  (preview['totalRows'] as num?)?.toInt() ?? parsedRows.length,
              validCount:
                  (preview['validCount'] as num?)?.toInt() ?? validList.length,
              invalidCount:
                  (preview['invalidCount'] as num?)?.toInt() ??
                  invalidList.length,
              rows: parsedRows,
              isApproved: false,
            ),
          ),
        );
        return null;
      }
      emit(
        state.copyWith(
          isUploading: false,
          errorMessage: 'Unexpected response from CSV import API',
        ),
      );
      return 'Unexpected response from CSV import API';
    } on ApiException catch (e) {
      emit(state.copyWith(isUploading: false, errorMessage: e.message));
      return e.message;
    } catch (e) {
      emit(state.copyWith(isUploading: false, errorMessage: e.toString()));
      return e.toString();
    }
  }

  Future<(int?, String?)> approveAndImportValidRows() async {
    final current = state.session;
    if (current == null || current.isApproved) return (0, null);
    emit(state.copyWith(isApproving: true, errorMessage: null));
    try {
      final data = await _api.post(
        ApiConstants.contactsImportApprove(current.importId),
      );
      if (data is Map<String, dynamic>) {
        final imported = (data['importedCount'] as num?)?.toInt() ?? 0;
        emit(
          state.copyWith(
            isApproving: false,
            session: current.copyWith(isApproved: true),
          ),
        );
        await _contactsCubit.loadContacts();
        return (imported, null);
      }
      emit(state.copyWith(isApproving: false));
      return (0, 'Unexpected approval response');
    } on ApiException catch (e) {
      emit(state.copyWith(isApproving: false, errorMessage: e.message));
      return (null, e.message);
    } catch (e) {
      emit(state.copyWith(isApproving: false, errorMessage: e.toString()));
      return (null, e.toString());
    }
  }

  Future<String?> uploadRawNumbersText({
    required String rawNumbersText,
    required String categoryId,
    required String categoryName,
    bool markConsentApproved = false,
  }) {
    final bytes = Uint8List.fromList(utf8.encode(rawNumbersText));
    return uploadCsvMultipart(
      bytes: bytes,
      fileName: 'pasted_numbers.csv',
      categoryId: categoryId,
      categoryName: categoryName,
      markConsentApproved: markConsentApproved,
    );
  }
}
