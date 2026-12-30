import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/ui/blocs/music_tape/music_tape_bloc.dart';

/// Pauses the music while the app is hidden.
class const MusicTapeLifecycleListener({required final Widget child, super.key})
    extends StatefulWidget {
  @override
  State<MusicTapeLifecycleListener> createState() =>
      _MusicTapeLifecycleListenerState();
}

class _MusicTapeLifecycleListenerState()
    extends State<MusicTapeLifecycleListener> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    final bloc = context.read<MusicTapeBloc>();
    _lifecycle = AppLifecycleListener(
      onHide: () => bloc.add(const MusicTapePauseEvent()),
      onShow: () => bloc.add(const MusicTapeResumeEvent()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
