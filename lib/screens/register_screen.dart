import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/form_validators.dart';
import '../core/utils/ui_feedback.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_scaffold.dart';

/// Pantalla 2: registro de cuenta nueva.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  bool _obscure = true;
  int _strength = 0;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final AuthProvider auth = context.read<AuthProvider>();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    final bool ok = await auth.register(
      name: _name.text,
      email: _email.text,
      password: _password.text,
    );
    if (!mounted) return;
    if (ok) {
      // AuthWrapper ya muestra Home; regresamos a la raíz.
      Navigator.of(context).popUntil((Route<dynamic> r) => r.isFirst);
    } else if (auth.errorMessage != null) {
      showErrorSnackBar(context, auth.errorMessage!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool loading = context.watch<AuthProvider>().isLoading;
    const List<String> labels = <String>[
      'Muy débil', 'Débil', 'Aceptable', 'Buena', 'Excelente',
    ];
    const List<Color> strengthColors = <Color>[
      AppTheme.error, Color(0xFFE57373), AppTheme.accent,
      Color(0xFF66BB6A), AppTheme.primary,
    ];

    return AuthScaffold(
      showBack: true,
      title: 'Planta tu primera semilla',
      subtitle: 'Crea tu cuenta en menos de un minuto',
      heroAsset: AppConstants.imgLogo,
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text('Crear cuenta', style: theme.textTheme.headlineMedium),
              const SizedBox(height: AppConstants.spacingLg),
              TextFormField(
                controller: _name,
                enabled: !loading,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const <String>[AutofillHints.name],
                maxLength: 30,
                validator: FormValidators.validateName,
                decoration: const InputDecoration(
                  labelText: '¿Cómo te llamas?',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
              ),
              const SizedBox(height: AppConstants.spacingSm),
              TextFormField(
                controller: _email,
                enabled: !loading,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const <String>[AutofillHints.email],
                autocorrect: false,
                validator: FormValidators.validateEmail,
                decoration: const InputDecoration(
                  labelText: 'Correo electrónico',
                  prefixIcon: Icon(Icons.mail_outline_rounded),
                ),
              ),
              const SizedBox(height: AppConstants.spacingMd),
              TextFormField(
                controller: _password,
                enabled: !loading,
                obscureText: _obscure,
                enableSuggestions: false,
                autocorrect: false,
                textInputAction: TextInputAction.next,
                autofillHints: const <String>[AutofillHints.newPassword],
                validator: FormValidators.validateNewPassword,
                onChanged: (String v) => setState(
                    () => _strength = FormValidators.passwordStrength(v)),
                decoration: InputDecoration(
                  labelText: 'Contraseña',
                  helperText: 'Mínimo 8 caracteres, con letras y números',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    tooltip: _obscure ? 'Mostrar' : 'Ocultar',
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(_obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined),
                  ),
                ),
              ),
              if (_password.text.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppConstants.spacingSm),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: (_strength + 1) / 5,
                          minHeight: 6,
                          color: strengthColors[_strength],
                          backgroundColor: AppTheme.outline,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(labels[_strength], style: theme.textTheme.bodyMedium),
                  ],
                ),
              ],
              const SizedBox(height: AppConstants.spacingMd),
              TextFormField(
                controller: _confirm,
                enabled: !loading,
                obscureText: _obscure,
                enableSuggestions: false,
                autocorrect: false,
                textInputAction: TextInputAction.done,
                validator: (String? v) =>
                    v != _password.text ? 'Las contraseñas no coinciden.' : null,
                onFieldSubmitted: (_) => _submit(),
                decoration: const InputDecoration(
                  labelText: 'Confirmar contraseña',
                  prefixIcon: Icon(Icons.lock_reset_rounded),
                ),
              ),
              const SizedBox(height: AppConstants.spacingLg),
              LoadingButton(
                label: 'Crear cuenta',
                loading: loading,
                onPressed: _submit,
              ),
              const SizedBox(height: AppConstants.spacingSm),
              TextButton(
                onPressed: loading ? null : () => Navigator.of(context).pop(),
                child: const Text('Ya tengo cuenta'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
