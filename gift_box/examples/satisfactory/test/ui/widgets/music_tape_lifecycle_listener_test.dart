import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/ui/blocs/music_tape/music_tape_bloc.dart';
import 'package:gift_box_satisfactory/ui/widgets/music_tape_lifecycle_listener.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  testWidgets('pauses the music while the app is hidden.', (tester) async {
    final bloc = MockMusicTapeBloc();
    await tester.pumpWidget(
      BlocProvider<MusicTapeBloc>.value(
        value: bloc,
        child: const MusicTapeLifecycleListener(child: SizedBox()),
      ),
    );

    tester.binding
      ..handleAppLifecycleStateChanged(.inactive)
      ..handleAppLifecycleStateChanged(.hidden);
    verify(() => bloc.add(const MusicTapePauseEvent())).called(1);
    verifyNever(() => bloc.add(const MusicTapeResumeEvent()));

    tester.binding
      ..handleAppLifecycleStateChanged(.inactive)
      ..handleAppLifecycleStateChanged(.resumed);
    verify(() => bloc.add(const MusicTapeResumeEvent())).called(1);
    verifyNever(() => bloc.add(const MusicTapePauseEvent()));
  });
}
