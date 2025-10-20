import 'package:cse_exam_prep_app/features/user/presentation/state/user_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';

import '../providers/user_providers.dart';
import 'dashboard_page.dart';
import '../../domain/entities/user_profile.dart';

class EmailAuthPage extends ConsumerStatefulWidget {
  const EmailAuthPage({super.key});

  @override
  ConsumerState<EmailAuthPage> createState() => _EmailAuthPageState();
}

class _EmailAuthPageState extends ConsumerState<EmailAuthPage> {
  final _fbKey = GlobalKey<FormBuilderState>();
  bool _isSignUp = true;

  void _pickExamDate() async {
    // handled by FormBuilderDateTimePicker field
  }

  Future<void> _submit() async {
    final formState = _fbKey.currentState;
    if (formState == null) return;

    final valid = formState.saveAndValidate();
    if (!valid) return;

    final values = formState.value;
    final email = (values['email'] as String?)?.trim() ?? '';
    final password = (values['password'] as String?) ?? '';
    final confirm = (values['confirm'] as String?) ?? '';
    final examLevel = values['examLevel'] as ExamLevel?;
    final examDate = values['examDate'] as DateTime?;

    if (_isSignUp && password != confirm) {
      // mark confirm field error
      // validate the confirm field (will trigger its validator) and show an error message
      formState.fields['confirm']?.validate();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Passwords do not match')));
      return;
    }

    final notifier = ref.read(userNotifierProvider.notifier);

    if (_isSignUp) {
      await notifier.register(
        email: email,
        password: password,
        displayName: null,
        examLevel: examLevel,
        examDate: examDate,
      );
    } else {
      await notifier.loginWithCredentials(email: email, password: password);
    }

    final newState = ref.read(userNotifierProvider);
    if (newState.status == UserStatus.authenticated) {
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const DashboardPage()),
        (_) => false,
      );
    } else if (newState.status == UserStatus.error &&
        newState.errorMessage != null) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(newState.errorMessage!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(userNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: Text(_isSignUp ? 'Sign up' : 'Login')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: FormBuilder(
          key: _fbKey,
          autovalidateMode: AutovalidateMode.disabled,
          child: SingleChildScrollView(
            child: Column(
              children: [
                FormBuilderTextField(
                  name: 'email',
                  decoration: const InputDecoration(labelText: 'Email'),
                  keyboardType: TextInputType.emailAddress,
                  validator: FormBuilderValidators.compose([
                    FormBuilderValidators.required(errorText: 'Enter email'),
                    FormBuilderValidators.email(errorText: 'Invalid email'),
                  ]),
                ),
                const SizedBox(height: 12),
                FormBuilderTextField(
                  name: 'password',
                  decoration: const InputDecoration(labelText: 'Password'),
                  obscureText: true,
                  validator: FormBuilderValidators.compose([
                    FormBuilderValidators.required(errorText: 'Enter password'),
                    FormBuilderValidators.minLength(
                      6,
                      errorText: 'Password >= 6',
                    ),
                  ]),
                ),
                const SizedBox(height: 12),
                if (_isSignUp)
                  FormBuilderTextField(
                    name: 'confirm',
                    decoration: const InputDecoration(
                      labelText: 'Confirm password',
                    ),
                    obscureText: true,
                    validator: FormBuilderValidators.required(
                      errorText: 'Confirm password',
                    ),
                  ),
                const SizedBox(height: 16),
                if (_isSignUp) ...[
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Exam level'),
                  ),
                  FormBuilderRadioGroup<ExamLevel>(
                    name: 'examLevel',
                    initialValue: ExamLevel.subProfessional,
                    options: const [
                      FormBuilderFieldOption(
                        value: ExamLevel.professional,
                        child: Text('Professional'),
                      ),
                      FormBuilderFieldOption(
                        value: ExamLevel.subProfessional,
                        child: Text('Sub-Professional'),
                      ),
                    ],
                    validator: FormBuilderValidators.required(
                      errorText: 'Select exam level',
                    ),
                  ),
                  const SizedBox(height: 8),
                  FormBuilderDateTimePicker(
                    name: 'examDate',
                    inputType: InputType.date,
                    decoration: const InputDecoration(
                      labelText: 'Exam date (optional)',
                    ),
                    firstDate: DateTime.now(),
                    lastDate: DateTime(DateTime.now().year + 5),
                  ),
                  const SizedBox(height: 12),
                ],
                if (state.status == UserStatus.loading)
                  const CircularProgressIndicator(),
                if (state.status == UserStatus.error &&
                    state.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      state.errorMessage!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: state.status == UserStatus.loading
                      ? null
                      : _submit,
                  child: Text(_isSignUp ? 'Create account' : 'Login'),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => setState(() => _isSignUp = !_isSignUp),
                  child: Text(
                    _isSignUp
                        ? 'Already have an account? Login'
                        : 'Create new account',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
