import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/models/key.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/image_cubit.dart';
import 'package:gift_keys/ui/blocs/value_cubit.dart';
import 'package:gift_keys/ui/widgets/form_field/page/body.dart';
import 'package:gift_keys/ui/widgets/responsive_box.dart';
import 'package:material_ui/material_ui.dart';

typedef FormFieldSubmitCallback =
    void Function(
      String imagePath,
      String name,
      DateTime birthday,
      String aid,
      String password,
    );

class FormFieldPage extends StatelessWidget {
  const FormFieldPage({
    required this.title,
    required this.buttonTitle,
    required this.onSubmitted,
    this.giftKey,
    super.key,
  });

  final String title;
  final String buttonTitle;
  final GiftKey? giftKey;
  final FormFieldSubmitCallback onSubmitted;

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
