import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/domain/repositories/asset_repository.dart';
import 'package:gift_box_satisfactory/domain/utils/extensions/list.dart';
import 'package:gift_box_satisfactory/injector.dart';

part 'event.dart';
part 'state.dart';

final class ImagesBloc extends Bloc<ImagesEvent, ImagesState> {
  ImagesBloc() : super(const ImagesLoadInProgress()) {
    on<ImagesInitializeEvent>(
      _onImagesInitializeEvent,
      transformer: droppable(),
    );
  }

  static final _assetRepository = Injector.instance<AssetRepository>();

  Future<void> _onImagesInitializeEvent(
    ImagesInitializeEvent event,
    Emitter<ImagesState> emit,
  ) async {
    final paths = await _assetRepository.loadImagePaths();
    emit(ImagesLoadOnSuccess(paths..shuffleSeeded()));
  }
}
