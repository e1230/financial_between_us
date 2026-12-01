import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/accent_color.dart';
import '../../../../core/widgets/fbu_dialog.dart';
import '../../../../core/widgets/fbu_primary_button.dart';
import '../../../../core/widgets/fbu_toast.dart';
import '../../../auth/data/auth_providers.dart';
import '../../../auth/presentation/widgets/auth_banner.dart';
import '../../../auth/presentation/widgets/fbu_text_field.dart';
import '../../../home/presentation/dialogs/dialog_parts.dart';
import '../../../profile/presentation/widgets/accent_color_picker.dart';
import '../../data/contacts_providers.dart';
import '../../domain/contact.dart';
import '../../domain/contact_validators.dart';
import '../contacts_strings.dart';

/// "Nueva persona", or "Editar persona" with [contact]: the name and the
/// color of the avatar. Completes with the id of the saved contact (and
/// confirms it with a toast), or `null` when cancelled.
Future<String?> showContactDialog(
  BuildContext context, {
  ExternalContact? contact,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final contacts = await container.read(myContactsProvider.future);
  if (!context.mounted) return null;
  if (contact == null && !ContactValidators.canAdd(contacts.length)) {
    FbuToast.show(context, ContactsStrings.limitReached);
    return null;
  }
  final id = await showFbuDialog<String>(
    context: context,
    builder: (_) => ContactDialog(contact: contact, others: contacts),
  );
  if (id != null && context.mounted) {
    FbuToast.show(
      context,
      contact == null ? ContactsStrings.created : ContactsStrings.updated,
    );
  }
  return id;
}

class ContactDialog extends ConsumerStatefulWidget {
  const ContactDialog({super.key, this.contact, this.others = const []});

  /// The contact being edited; `null` to create one.
  final ExternalContact? contact;

  /// The catalog when the popup opened (the edited one is skipped), to
  /// avoid repeated names.
  final List<ExternalContact> others;

  @override
  ConsumerState<ContactDialog> createState() => _ContactDialogState();
}

class _ContactDialogState extends ConsumerState<ContactDialog> {
  late final TextEditingController _name = TextEditingController(
    text: widget.contact?.name ?? '',
  );
  final FocusNode _nameFocus = FocusNode();

  /// A new contact takes the next preset, so they look different.
  late int _color =
      widget.contact?.colorValue ??
      AccentColor.presets[(widget.others.length + 1) %
          AccentColor.presets.length];
  bool _submitted = false;
  bool _busy = false;
  Object? _failure;

  bool get _isEdit => widget.contact != null;

  ContactNameIssue? get _nameIssue => ContactValidators.name(
    _name.text,
    others: [
      for (final c in widget.others)
        if (c.id != widget.contact?.id) c,
    ],
  );

  @override
  void initState() {
    super.initState();
    if (!_isEdit) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _nameFocus.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _submitted = true;
      _failure = null;
    });
    if (_nameIssue != null) return;
    final uid = ref.read(authStateChangesProvider).value?.uid;
    if (uid == null) return;
    setState(() => _busy = true);
    final repository = ref.read(contactsRepositoryProvider);
    try {
      final edited = widget.contact;
      final String id;
      if (edited == null) {
        id = await repository.create(
          uid: uid,
          contact: ExternalContact(
            id: '',
            name: _name.text.trim(),
            colorValue: _color,
          ),
        );
      } else {
        await repository.update(
          uid: uid,
          contact: edited.copyWith(name: _name.text.trim(), colorValue: _color),
        );
        id = edited.id;
      }
      if (mounted) Navigator.of(context).pop(id);
    } catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _failure = error;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final issue = _submitted ? _nameIssue : null;
    final failure = _failure;
    final edited = widget.contact;
    final changed =
        edited == null ||
        edited.name != _name.text.trim() ||
        edited.colorValue != _color;
    final title = _isEdit
        ? ContactsStrings.editTitle
        : ContactsStrings.newTitle;

    return FbuDialog(
      semanticsLabel: title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DialogHeading(
            title: title,
            subtitle: _isEdit
                ? ContactsStrings.editSubtitle
                : ContactsStrings.newSubtitle,
          ),
          SizedBox(height: tokens.space3),
          FbuTextField(
            label: ContactsStrings.name,
            hint: ContactsStrings.nameHint,
            controller: _name,
            focusNode: _nameFocus,
            enabled: !_busy,
            errorText: issue == null ? null : ContactsStrings.nameIssue(issue),
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            inputFormatters: [
              LengthLimitingTextInputFormatter(ContactValidators.nameMax),
            ],
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _save(),
          ),
          SizedBox(height: tokens.space2),
          AccentColorPicker(
            colorValue: _color,
            enabled: !_busy,
            onChanged: (value) => setState(() => _color = value),
          ),
          if (failure != null) ...[
            SizedBox(height: tokens.space2),
            AuthBanner(
              key: ValueKey(failure),
              message: ContactsStrings.failure(failure),
            ),
          ],
          SizedBox(height: tokens.space3),
          FbuPrimaryButton(
            onPressed: changed ? _save : null,
            isLoading: _busy,
            loadingSemanticsLabel: ContactsStrings.saving,
            child: Text(
              _isEdit ? ContactsStrings.save : ContactsStrings.create,
            ),
          ),
          SizedBox(height: tokens.space1),
          DialogCancelButton(
            onPressed: _busy ? null : () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
