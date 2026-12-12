import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/form_validators.dart';
import '../core/utils/ui_feedback.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_scaffold.dart';

/// Pantalla 1: inicio de sesión con correo y contraseña.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final AuthProvider auth = context.read<AuthProvider>();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    final bool ok =
        await auth.login(email: _email.text, password: _password.text);
    if (!mounted) return;
    if (!ok && auth.errorMessage != null) {
      _password.clear();
      showErrorSnackBar(context, auth.errorMessage!);
    }
  }

  Future<void> _forgotPassword() async {
    final String? emailError = FormValidators.validateEmail(_email.text);
    if (emailError != null) {
      showErrorSnackBar(context, 'Escribe tu correo arriba para recuperar tu contraseña.');
      return;
    }
    final AuthProvider auth = context.read<AuthProvider>();
    final bool ok = await auth.resetPassword(_email.text);
    if (!mounted) return;
    if (ok) {
      showSuccessSnackBar(
        context,
        'Si el correo está registrado, recibirás un enlace para restablecerla.',
      );
    } else if (auth.errorMessage != null) {
      showErrorSnackBar(context, auth.errorMessage!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool loading = context.watch<AuthProvider>().isLoading;

    return AuthScaffold(
      title: AppConstants.appName,
      subtitle: AppConstants.appTagline,
      heroAsset: AppConstants.imgLogo,
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text('Iniciar sesión', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text('Qué gusto verte de nuevo.',
                  style: theme.textTheme.bodyMedium),
              const SizedBox(height: AppConstants.spacingLg),
              TextFormField(
                controller: _email,
                enabled: !loading,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const <String>[AutofillHints.email],
                autocorrect: false,
                maxLength: FormValidators.maxEmailLength,
                buildCounter: _noCounter,
                validator: FormValidators.validateEmail,
                decoration: const InputDecoration(
                  labelText: 'Correo electrónico',
                  hintText: 'tu@correo.com',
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
                textInputAction: TextInputAction.done,
                autofillHints: const <String>[AutofillHints.password],
                validator: FormValidators.validateLoginPassword,
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: 'Contraseña',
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
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: loading ? null : _forgotPassword,
                  child: const Text('¿Olvidaste tu contraseña?'),
                ),
              ),
              const SizedBox(height: AppConstants.spacingSm),
              LoadingButton(label: 'Entrar', loading: loading, onPressed: _submit),
              const SizedBox(height: AppConstants.spacingMd),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text('¿Primera vez aquí?',
                      style: theme.textTheme.bodyMedium),
                  TextButton(
                    onPressed: loading
                        ? null
                        : () => Navigator.of(context)
                            .pushNamed(AppConstants.routeRegister),
                    child: const Text('Crear cuenta'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget? _noCounter(
  BuildContext context, {
  required int currentLength,
  required bool isFocused,
  required int? maxLength,
}) =>
    null;
