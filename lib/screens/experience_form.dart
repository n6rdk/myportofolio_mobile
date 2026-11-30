import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class ExperienceFormPage extends StatefulWidget {
  const ExperienceFormPage({super.key});

  @override
  State<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends State<ExperienceFormPage> {
  final _formKey = GlobalKey<FormState>();

  String _title = '';
  String _description = '';
  String _category = 'volunteer';
  String _thumbnailUrl = '';
  String _startedAt = '';
  String _endedAt = '';
  bool _isSubmitting = false;

  String? _validateYear(String? value, {bool optional = false}) {
    final year = value?.trim() ?? '';
    if (year.isEmpty) return optional ? null : 'Enter a year (YYYY).';
    if (!RegExp(r'^\d{4}$').hasMatch(year)) {
      return 'Enter a valid year (YYYY).';
    }
    return null;
  }

  String? _validateEndYear(String? value) {
    final error = _validateYear(value, optional: true);
    if (error != null) return error;

    if ((value?.trim().isEmpty ?? true) && _startedAt.trim().isEmpty) {
      return 'Enter a start year or an end year.';
    }

    final endYear = int.tryParse(value?.trim() ?? '');
    final startYear = int.tryParse(_startedAt.trim());
    if (endYear != null && startYear != null && endYear < startYear) {
      return 'End year must be after the start year.';
    }
    return null;
  }

  String? _validateThumbnail(String? value) {
    final url = value?.trim() ?? '';
    if (url.isEmpty) return null;

    final uri = Uri.tryParse(url);
    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      return 'Enter a valid URL starting with http:// or https://.';
    }
    return null;
  }

  String _apiErrorDetails(String responseBody) {
    final body = responseBody.trim();
    if (body.isEmpty) return '';

    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final detail = decoded['detail'];
        if (detail != null) return _errorValue(detail);

        return decoded.entries
            .map(
              (entry) =>
                  '${_fieldLabel(entry.key)}: ${_errorValue(entry.value)}',
            )
            .where((message) => !message.endsWith(': '))
            .join('\n');
      }
      if (decoded is List) {
        return decoded.map(_errorValue).join('\n');
      }
      return _errorValue(decoded);
    } on FormatException {
      const maxLength = 300;
      return body.length <= maxLength
          ? body
          : '${body.substring(0, maxLength)}…';
    }
  }

  String _errorValue(Object? value) {
    if (value is List) return value.map(_errorValue).join(', ');
    if (value is Map) {
      return value.entries
          .map(
            (entry) =>
                '${_fieldLabel(entry.key.toString())}: ${_errorValue(entry.value)}',
          )
          .join('; ');
    }
    return value?.toString() ?? '';
  }

  String _fieldLabel(String field) => field
      .replaceAll('_', ' ')
      .split(' ')
      .map(
        (word) => word.isEmpty
            ? word
            : '${word[0].toUpperCase()}${word.substring(1)}',
      )
      .join(' ');

  Future<void> _submit() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;
    if (!await ensureLoggedIn(context) || !mounted) return;

    final authState = context.read<AuthState>();
    final token = authState.token;
    if (token == null) return;

    setState(() => _isSubmitting = true);
    final experience = Experience(
      title: _title.trim(),
      description: _description.trim(),
      category: _category,
      thumbnail: _thumbnailUrl.trim().isEmpty ? null : _thumbnailUrl.trim(),
      startedAt: int.tryParse(_startedAt.trim()),
      endedAt: int.tryParse(_endedAt.trim()),
    );

    try {
      await context.read<ApiClient>().createExperience(
        experience,
        token: token,
      );
      if (!mounted) return;

      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Experience added successfully!'),
          content: Text('"${experience.title}" has been created.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      if (!mounted) return;
      _formKey.currentState!.reset();
      setState(() {
        _title = '';
        _description = '';
        _category = 'volunteer';
        _thumbnailUrl = '';
        _startedAt = '';
        _endedAt = '';
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.statusCode == 401) {
        try {
          await authState.logout();
        } catch (_) {
          // AuthState clears the local token even if the logout request fails.
        }
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Session expired. Please log in again.'),
          ),
        );
        final didLogIn = await ensureLoggedIn(context);
        if (didLogIn && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please submit the experience again.'),
            ),
          );
        }
      } else {
        final details = _apiErrorDetails(error.message);
        final normalizedDetails = details.toLowerCase();
        final apiTarget = context.read<ApiClient>().baseUrl;
        final message =
            error.statusCode == 403 &&
                normalizedDetails.contains(
                  'authentication credentials were not provided',
                )
            ? 'The API did not recognize the authentication token (403). '
                  'The app sends it using the Authorization: Token header. '
                  'Check that the backend enables TokenAuthentication for this endpoint. '
                  'API target: $apiTarget'
            : error.statusCode == 403
            ? 'Access denied (403). '
                  '${details.isEmpty ? 'This account is not allowed to add experiences.' : details}'
                  '\nMake sure the account is a superuser and the endpoint allows superusers to create experiences.'
            : 'Could not save experience (${error.statusCode}). '
                  '${details.isEmpty ? 'The server did not provide more details.' : details}';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 8),
            content: Text(message),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not connect to the server: $error')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  InputDecoration _decoration(String label, {String? hint, String? helper}) =>
      InputDecoration(
        labelText: label,
        hintText: hint,
        helperText: helper,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(27)),
      );

  String _categoryLabel(String category) =>
      '${category[0].toUpperCase()}${category.substring(1)}'.replaceAll(
        '-',
        ' ',
      );

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Experience Form'),
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
      ),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                decoration: _decoration('Title'),
                onChanged: (value) => _title = value,
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Title cannot be empty.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                maxLines: 5,
                decoration: _decoration('Description'),
                onChanged: (value) => _description = value,
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Description cannot be empty.'
                    : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                decoration: _decoration('Category'),
                initialValue: _category,
                items: Experience.categories
                    .map(
                      (category) => DropdownMenuItem(
                        value: category,
                        child: Text(_categoryLabel(category)),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                keyboardType: TextInputType.url,
                decoration: _decoration('Thumbnail URL (Optional)'),
                onChanged: (value) => _thumbnailUrl = value,
                validator: _validateThumbnail,
              ),
              const SizedBox(height: 12),
              TextFormField(
                keyboardType: TextInputType.number,
                decoration: _decoration(
                  'Year Started',
                  hint: '2023',
                  helper: 'Enter at least one year.',
                ),
                onChanged: (value) => _startedAt = value,
                validator: (value) {
                  final error = _validateYear(value, optional: true);
                  if (error != null) return error;
                  if ((value?.trim().isEmpty ?? true) &&
                      _endedAt.trim().isEmpty) {
                    return 'Enter a start year or an end year.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                keyboardType: TextInputType.number,
                decoration: _decoration('Year Ended (Optional)', hint: '2024'),
                onChanged: (value) => _endedAt = value,
                validator: _validateEndYear,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.all(colors.primary),
                ),
                onPressed: _isSubmitting ? null : _submit,
                child: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text('Save', style: TextStyle(color: colors.onPrimary)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
