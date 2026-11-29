import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/key_metas/key_metas_cubit.dart';
import 'package:material_ui/material_ui.dart';

class const KeyMetasProvider({required final Widget child, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider<KeyMetasCubit>(
      create: (_) {
        final cubit = Injector.instance<KeyMetasCubit>();
        unawaited(cubit.watch());

        return cubit;
      },
      child: child,
    );
  }
}
