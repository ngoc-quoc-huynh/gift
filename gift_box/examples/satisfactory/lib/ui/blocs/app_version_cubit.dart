import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/domain/use_cases/load_app_version_use_case.dart';

class AppVersionCubit extends Cubit<String> {
  AppVersionCubit(LoadAppVersionUseCase loadAppVersion)
    : super(loadAppVersion());
}
