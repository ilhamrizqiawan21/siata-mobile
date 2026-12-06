import 'package:material_ui/material_ui.dart';

import '../../core/theme/design_tokens.dart';
import '../../core/widgets/siata_text_field.dart';

/// Password fields section (`Frame3` in `FrmOptions.frm.txt`).
class GantiPasswordFields extends StatelessWidget {
  const GantiPasswordFields({
    super.key,
    required this.usernameController,
    required this.oldPasswordController,
    required this.newPasswordController,
    required this.repeatPasswordController,
  });

  final TextEditingController usernameController;
  final TextEditingController oldPasswordController;
  final TextEditingController newPasswordController;
  final TextEditingController repeatPasswordController;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SiataTextField(
          label: 'Username',
          controller: usernameController,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: SiataSpacing.s3),
        SiataTextField(
          label: 'Password Lama',
          controller: oldPasswordController,
          obscureText: true,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: SiataSpacing.s3),
        SiataTextField(
          label: 'Password Baru',
          controller: newPasswordController,
          obscureText: true,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: SiataSpacing.s3),
        SiataTextField(
          label: 'Ulang Password Baru',
          controller: repeatPasswordController,
          obscureText: true,
          textInputAction: TextInputAction.done,
        ),
      ],
    );
  }
}
