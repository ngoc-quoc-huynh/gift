import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/domain.dart';

/// Logs errors that cubits and blocs do not handle.
class AppBlocObserver extends BlocObserver {
  const AppBlocObserver(this._loggerRepository);

  final LoggerRepository _loggerRepository;

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    _loggerRepository.logError(
      'Unhandled error in ${bloc.runtimeType}.',
      error: error,
      stackTrace: stackTrace,
    );
    super.onError(bloc, error, stackTrace);
  }
}
