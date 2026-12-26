import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/domain.dart';
import 'package:gift_box/ui.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:gift_box_satisfactory/ui/blocs/gift_box/gift_box_bloc.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/resources/config.dart';
import 'package:gift_box_satisfactory/ui/utils/build_context_extension.dart';
import 'package:material_ui/material_ui.dart';

class const GiftPage({required final String? photo, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final gift = context.t.pages.gift;
    return MultiBlocProvider(
      providers: [
        BlocProvider<GiftBoxBloc>(
          create: (_) => Injector.instance<GiftBoxBloc>()
            ..add(
              const GiftBoxInitializeEvent(aid: Config.aid, pin: Config.pin),
            ),
        ),
        BlocProvider<NfcStatusCubit>(
          create: (_) =>
              Injector.instance<NfcStatusCubit>()..check().unawaited(),
        ),
      ],
      child: Scaffold(
        body: BlocBuilder<GiftBoxBloc, GiftBoxState>(
          builder: (context, state) => PhotoGift(
            photo: photo,
            skin: Config.skin,
            isOpen: state is GiftBoxOpenOnSuccess,
            wrongKeys: switch (state) {
              GiftBoxOpenOnFailure(:final wrongKeys) => wrongKeys,
              GiftBoxIdle() ||
              GiftBoxOpenOnSuccess() ||
              GiftBoxEmulationOnFailure() => 0,
            },
            isStopped: state is GiftBoxEmulationOnFailure,
            labels: GiftLabels(
              holdKey: gift.holdKey,
              wrongKey: gift.wrongKey,
              turnOnNfc: gift.turnOnNfc,
              nfcSettingsFailed: gift.nfcSettingsFailed,
              opened: gift.opened,
              stopped: gift.emulationStopped,
            ),
            onOpened: () => context.goRoute(.sink),
          ),
        ),
      ),
    );
  }
}
