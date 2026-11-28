import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/models/gift_key.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/image/image_cubit.dart';
import 'package:gift_keys/ui/blocs/value/value_cubit.dart';
import 'package:gift_keys/ui/widgets/form_field/page/body.dart';
import 'package:gift_keys/ui/widgets/responsive_box.dart';
import 'package:material_ui/material_ui.dart';

typedef FormFieldSubmitCallback = void Function(
  String imagePath,
  String name,
  DateTime birthday,
  String aid,
  String password,
);

class const FormFieldPage({
  required final String title,
  required final String buttonTitle,
  required final FormFieldSubmitCallback onSubmitted,
  final GiftKey? giftKey,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: ResponsiveBox(
          child: AutofillGroup(
            child: Form(
              child: MultiBlocProvider(
                providers: [
                  BlocProvider<DateTimeValueCubit>(
                    create: (_) => DateTimeValueCubit(giftKey?.birthday),
                  ),
                  BlocProvider<ImageCubit>(
                    create: (_) {
                      final cubit = Injector.instance<ImageCubit>();
                      if (giftKey case GiftKey(:final id)) {
                        cubit.load(id);
                      }

                      return cubit;
                    },
                  ),
                ],
                child: FormFieldPageBody(
                  buttonTitle: buttonTitle,
                  giftKey: giftKey,
                  onSubmitted: onSubmitted,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
