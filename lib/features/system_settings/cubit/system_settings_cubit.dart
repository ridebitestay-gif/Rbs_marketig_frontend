import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/app_models.dart';

class SystemSettingsCubit extends Cubit<SystemSettingsModel> {
  SystemSettingsCubit()
    : super(
        const SystemSettingsModel(
          organizationName: 'RideBiteStay Technologies Pvt. Ltd.',
          defaultTimezone: 'Asia/Kolkata (IST +05:30)',
          defaultWindowStart: '10:00:00',
          defaultWindowEnd: '17:00:00',
          enforceStrictConsent: true,
          enforceDndScrubbing: true,
          requireRecordingDisclosure: true,
          mockSimulationMode: true,
          dailyCallCap: 1000,
          autoPauseCreditThresholdInr: 500.0,
        ),
      );

  void update(SystemSettingsModel updated) => emit(updated);
}
