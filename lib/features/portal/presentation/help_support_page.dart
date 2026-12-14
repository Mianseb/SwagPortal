import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/core/theme/app_text_styles.dart';
import 'package:swagportal/core/widgets/app_widgets.dart';
import 'package:swagportal/l10n/app_strings.dart';

/// Help and support form. Requests remain local until an approved support API
/// is provided; the UI never claims that a request has been sent.
class HelpSupportPage extends StatefulWidget {
  const HelpSupportPage({super.key});

  @override
  State<HelpSupportPage> createState() => _HelpSupportPageState();
}

class _HelpSupportPageState extends State<HelpSupportPage> {
  static const _issueAreas = <String>[
    'Home', 'Dashboard', 'Inventory', 'Item Catalog',
    'Employee Management', 'Employee Scan', 'Checkout', 'Points',
    'Transactions', 'Analytics', 'Kiosk', 'Other / General',
  ];
  static const _accessNeeds = <String>[
    'Onboard a new site',
    'Admin access (site already live)',
    'Super access',
    'Opening balances / welcome bonus',
    'Opening stock at go-live',
  ];
  static const _divisions = <String>['AMZL', 'ATS', 'FC'];
  static const _maxFiles = 10;
  static const _maxBytes = 2 * 1024 * 1024;

  final _issueDescription = TextEditingController();
  final _siteCode = TextEditingController();
  final _country = TextEditingController();
  final _headcount = TextEditingController();
  final _approverAlias = TextEditingController();
  final _admins = TextEditingController();
  final _openingStock = TextEditingController();
  final _additionalInfo = TextEditingController();
  final _picker = ImagePicker();
  final _issueFormKey = GlobalKey<FormState>();
  final _accessFormKey = GlobalKey<FormState>();
  final _selectedAreas = <String>{};
  final _attachments = <XFile>[];

  bool _accessTab = false;
  bool _isPicking = false;
  String? _selectedNeed;
  String? _division;
  DateTime? _goLiveDate;

  @override
  void dispose() {
    _issueDescription.dispose();
    _siteCode.dispose();
    _country.dispose();
    _headcount.dispose();
    _approverAlias.dispose();
    _admins.dispose();
    _openingStock.dispose();
    _additionalInfo.dispose();
    super.dispose();
  }

  Future<void> _pickScreenshots() async {
    if (_isPicking || _attachments.length >= _maxFiles) return;
    setState(() => _isPicking = true);
    try {
      final picked = await _picker.pickMultiImage(
        limit: _maxFiles - _attachments.length,
      );
      if (!mounted || picked.isEmpty) return;
      var added = 0;
      var tooLarge = 0;
      var unsupported = 0;
      for (final file in picked) {
        if (_attachments.length >= _maxFiles) break;
        final extension = file.name.split('.').last.toLowerCase();
        if (!{'jpg', 'jpeg', 'png', 'webp'}.contains(extension)) {
          unsupported++;
          continue;
        }
        if (await file.length() > _maxBytes) {
          tooLarge++;
          continue;
        }
        if (_attachments.any((item) => item.path == file.path)) continue;
        _attachments.add(file);
        added++;
      }
      if (!mounted) return;
      setState(() {});
      final messages = <String>[];
      if (added > 0) messages.add('$added image(s) added');
      if (tooLarge > 0) messages.add('$tooLarge file(s) exceeded 2 MB');
      if (unsupported > 0) messages.add('$unsupported unsupported file(s)');
      if (messages.isNotEmpty) _showMessage(messages.join(' · '));
    } catch (_) {
      if (mounted) {
        _showMessage('Could not open your photos. Check photo access and try again.');
      }
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  Future<void> _selectGoLiveDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _goLiveDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
            primary: AppColors.purple,
            surface: context.colors.surface,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null && mounted) setState(() => _goLiveDate = picked);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _submitIssue() {
    if (!_issueFormKey.currentState!.validate()) return;
    if (_selectedAreas.isEmpty) {
      _showMessage('Select at least one affected area.');
      return;
    }
    _showPreparedDialog(
      'Issue report prepared',
      'Your issue details and selected screenshots are still on this device. '
      'No support service is configured in this build, so nothing has been sent. '
      'Connect your organisation-approved support API to enable submission.',
    );
  }

  void _submitAccessRequest() {
    if (_selectedNeed == null) {
      _showMessage('Choose what you need before raising the request.');
      return;
    }
    if (!_accessFormKey.currentState!.validate()) return;
    final count = int.tryParse(_headcount.text.trim());
    if (count != null && count < 0) {
      _showMessage('Headcount cannot be negative.');
      return;
    }
    _showPreparedDialog(
      'Access request prepared',
      'Your access and onboarding details have been collected in this form. '
      'No request has been transmitted because a support submission service '
      'has not been configured yet.',
    );
  }

  void _showPreparedDialog(String title, String message) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppTopBar(
        title: context.tr('Help & Support'),
        onBack: () => context.pop(),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text('How can we help?', style: AppTextStyles.titleMedium),
          const SizedBox(height: 6),
          Text(
            'Report a problem or request access and site onboarding support.',
            style: AppTextStyles.caption.copyWith(color: context.colors.muted),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: context.colors.tile,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: context.colors.border),
            ),
            child: Row(
              children: [
                _SupportTab(
                  label: '🔴  Report an issue',
                  selected: !_accessTab,
                  onTap: () => setState(() => _accessTab = false),
                ),
                _SupportTab(
                  label: '🔑  Access & onboarding',
                  selected: _accessTab,
                  onTap: () => setState(() => _accessTab = true),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_accessTab) _buildAccessForm() else _buildIssueForm(),
        ],
      ),
    );
  }

  Widget _buildIssueForm() => Form(
    key: _issueFormKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('AFFECTED TAB(S)'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final area in _issueAreas)
              _choiceChip(
                label: area,
                selected: _selectedAreas.contains(area),
                onSelected: (selected) => setState(() {
                  if (selected) {
                    _selectedAreas.add(area);
                  } else {
                    _selectedAreas.remove(area);
                  }
                }),
              ),
          ],
        ),
        const SizedBox(height: 20),
        _sectionLabel('DESCRIBE THE ISSUE'),
        const SizedBox(height: 8),
        TextFormField(
          controller: _issueDescription,
          minLines: 4,
          maxLines: 7,
          maxLength: 2000,
          textCapitalization: TextCapitalization.sentences,
          decoration: _inputDecoration(
            'What went wrong? What did you expect to happen?',
          ),
          validator: (value) => (value ?? '').trim().length < 10
              ? 'Please describe the issue in at least 10 characters.'
              : null,
        ),
        const SizedBox(height: 18),
        _buildAttachments(),
        const SizedBox(height: 18),
        _primaryButton('Send to team', _submitIssue),
        const SizedBox(height: 8),
        _privacyNote('Attachments stay on this device until a support service is connected.'),
      ],
    ),
  );

  Widget _buildAccessForm() => Form(
    key: _accessFormKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _formCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionLabel('WHAT DO YOU NEED?  REQUIRED'),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 9,
                children: [
                  for (final need in _accessNeeds)
                    _choiceChip(
                      label: need,
                      selected: _selectedNeed == need,
                      onSelected: (_) => setState(() => _selectedNeed = need),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _formCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionLabel('THE SITE THIS IS FOR'),
              const SizedBox(height: 12),
              _twoColumnFields(
                _field(
                  'Site code  REQUIRED',
                  _siteCode,
                  hint: 'DBY2, BCN4, LBA8…',
                  validator: _requiredValidator,
                  textCapitalization: TextCapitalization.characters,
                ),
                _dropdownField(),
              ),
              const SizedBox(height: 12),
              _twoColumnFields(
                _field('Country', _country, hint: 'Germany, Spain, UK…'),
                _dateField(),
              ),
              const SizedBox(height: 12),
              _twoColumnFields(
                _field(
                  'Approx. headcount in scope (L1-L6)',
                  _headcount,
                  hint: 'e.g. 450',
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if ((value ?? '').trim().isEmpty) return null;
                    final number = int.tryParse(value!.trim());
                    if (number == null || number < 0) return 'Enter a valid number';
                    return null;
                  },
                ),
                _field(
                  'Site manager approving (alias)',
                  _approverAlias,
                  hint: 'alias only, no @',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _formCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionLabel('SITE SWAGHUB ADMINS — ALIAS + JOB LEVEL, ONE PER LINE'),
              const SizedBox(height: 9),
              TextFormField(
                controller: _admins,
                minLines: 3,
                maxLines: 5,
                textCapitalization: TextCapitalization.none,
                decoration: _inputDecoration('jdoe L4\nasmith L5'),
                validator: (value) {
                  if ((value ?? '').trim().isEmpty) return null;
                  final lines = value!.split('\n').where((line) => line.trim().isNotEmpty);
                  for (final line in lines) {
                    if (!RegExp(r'^\S+\s+L[1-6]$', caseSensitive: false)
                        .hasMatch(line.trim())) {
                      return 'Use one alias and job level per line, e.g. jdoe L4.';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 7),
              Text(
                'Only L1-L6 can hold swag points, but an admin can be any level.',
                style: AppTextStyles.tiny.copyWith(color: context.colors.muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _formCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionLabel('ANYTHING ALREADY ON SITE THAT MUST BE LOADED AS OPENING STOCK'),
              const SizedBox(height: 9),
              TextFormField(
                controller: _openingStock,
                minLines: 2,
                maxLines: 4,
                maxLength: 1000,
                decoration: _inputDecoration(
                  'e.g. 120 hoodies (mixed sizes), 300 bottles — leave blank if none',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _formCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionLabel('ANYTHING ELSE WE SHOULD KNOW'),
              const SizedBox(height: 9),
              TextFormField(
                controller: _additionalInfo,
                minLines: 2,
                maxLines: 4,
                maxLength: 1500,
                decoration: _inputDecoration('Context, deadlines, who asked for this…'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _buildAttachments(),
        const SizedBox(height: 14),
        _primaryButton('Raise request', _submitAccessRequest),
        const SizedBox(height: 8),
        _privacyNote('Do not include passwords, one-time codes, or other sign-in secrets.'),
      ],
    ),
  );

  Widget _twoColumnFields(Widget first, Widget second) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth < 440) {
        return Column(
          children: [first, const SizedBox(height: 12), second],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: first),
          const SizedBox(width: 10),
          Expanded(child: second),
        ],
      );
    },
  );

  Widget _field(
    String label,
    TextEditingController controller, {
    String? hint,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    TextCapitalization textCapitalization = TextCapitalization.sentences,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 6),
      TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        textCapitalization: textCapitalization,
        validator: validator,
        decoration: _inputDecoration(hint ?? ''),
      ),
    ],
  );

  Widget _dropdownField() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Division', style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 6),
      DropdownButtonFormField<String>(
        value: _division,
        isExpanded: true,
        decoration: _inputDecoration('Select…'),
        items: [
          for (final division in _divisions)
            DropdownMenuItem(value: division, child: Text(division)),
        ],
        onChanged: (value) => setState(() => _division = value),
      ),
    ],
  );

  Widget _dateField() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Go-live date wanted', style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 6),
      InkWell(
        onTap: _selectGoLiveDate,
        borderRadius: BorderRadius.circular(14),
        child: InputDecorator(
          decoration: _inputDecoration('mm/dd/yyyy'),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _goLiveDate == null
                      ? 'mm/dd/yyyy'
                      : '${_goLiveDate!.month.toString().padLeft(2, '0')}/${_goLiveDate!.day.toString().padLeft(2, '0')}/${_goLiveDate!.year}',
                  style: AppTextStyles.caption.copyWith(
                    color: _goLiveDate == null ? context.colors.muted : context.colors.text,
                  ),
                ),
              ),
              const Icon(Icons.calendar_month_outlined, size: 18),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _buildAttachments() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _sectionLabel('SCREENSHOTS (OPTIONAL)'),
      const SizedBox(height: 8),
      _formCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            OutlinedButton.icon(
              onPressed: _isPicking || _attachments.length >= _maxFiles
                  ? null
                  : _pickScreenshots,
              icon: _isPicking
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.add_photo_alternate_outlined),
              label: Text(_isPicking ? 'Opening photos…' : 'Add screenshots'),
            ),
            const SizedBox(height: 6),
            Text(
              'Screenshots / images only (no Excel or other files). Attach up to 10, max 2 MB each.',
              style: AppTextStyles.tiny.copyWith(color: context.colors.muted),
            ),
            if (_attachments.isNotEmpty) ...[
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _attachments.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemBuilder: (context, index) {
                  final file = _attachments[index];
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.file(File(file.path), fit: BoxFit.cover),
                      ),
                      Positioned(
                        top: 3,
                        right: 3,
                        child: IconButton.filled(
                          visualDensity: VisualDensity.compact,
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.black.withValues(alpha: .72),
                          ),
                          onPressed: () => setState(() => _attachments.removeAt(index)),
                          icon: const Icon(Icons.close, size: 16, color: Colors.white),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ],
        ),
      ),
    ],
  );

  Widget _choiceChip({
    required String label,
    required bool selected,
    required ValueChanged<bool> onSelected,
  }) {
    final colors = context.colors;
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
      selectedColor: AppColors.purple,
      checkmarkColor: AppColors.white,
      backgroundColor: colors.tile,
      side: BorderSide(
        color: selected ? AppColors.purple : colors.border,
        width: selected ? 1.5 : 1,
      ),
      labelStyle: AppTextStyles.caption.copyWith(
        color: selected ? AppColors.white : colors.text,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _formCard({required Widget child}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: context.colors.card,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: context.colors.border),
    ),
    child: child,
  );

  Widget _sectionLabel(String label) => Text(
    label,
    style: AppTextStyles.tiny.copyWith(
      color: context.colors.muted,
      fontWeight: FontWeight.w800,
      letterSpacing: .65,
    ),
  );

  Widget _primaryButton(String label, VoidCallback onPressed) => SizedBox(
    height: 50,
    child: FilledButton.icon(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.purple,
        foregroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      icon: const Icon(Icons.send_rounded, size: 18),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
    ),
  );

  Widget _privacyNote(String message) => Text(
    message,
    textAlign: TextAlign.center,
    style: AppTextStyles.tiny.copyWith(color: context.colors.muted),
  );

  String? _requiredValidator(String? value) =>
      (value ?? '').trim().isEmpty ? 'This field is required.' : null;

  InputDecoration _inputDecoration(String hint) => InputDecoration(
    hintText: hint,
    alignLabelWithHint: true,
    filled: true,
    fillColor: context.colors.tile,
    hintStyle: AppTextStyles.caption.copyWith(color: context.colors.muted),
    contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: context.colors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: context.colors.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.purple, width: 1.4),
    ),
    errorBorder: const OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
      borderSide: BorderSide(color: Colors.redAccent),
    ),
  );
}

class _SupportTab extends StatelessWidget {
  const _SupportTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = context.colors;

    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.purple
                  : (isDark ? AppColors.navy2 : colors.tile),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: AppTextStyles.caption.copyWith(
                color: selected ? AppColors.white : colors.text,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
