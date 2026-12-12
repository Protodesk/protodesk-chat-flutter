part of 'chat_screen.dart';

/// Pre-chat form and routing choices shown before a new conversation, with
/// the web widget's validation (`pre-chat.ts`). The server revalidates
/// everything; these checks only give immediate, specific feedback.
class _ConversationSetup extends StatefulWidget {
  const _ConversationSetup({
    super.key,
    required this.config,
    required this.strings,
    required this.submitting,
    required this.onSubmit,
    this.status,
    this.initialValues = const {},
    this.initialRouting,
  });
  final ChatAppConfiguration config;
  final ChatLocalizations strings;
  final bool submitting;
  final String? status, initialRouting;
  final Map<String, dynamic> initialValues;
  final void Function(Map<String, Object> preChat, String? routingChoiceId)
  onSubmit;

  @override
  State<_ConversationSetup> createState() => _ConversationSetupState();
}

class _ConversationSetupState extends State<_ConversationSetup> {
  final _text = <String, TextEditingController>{};
  final _focus = <String, FocusNode>{};
  final _selected = <String, String?>{};
  final _checked = <String, bool>{};
  final _errors = <String, String>{};
  final _routingFocus = FocusNode();
  String? _routing, _routingError;

  List<ChatPreChatField> get _fields => widget.config.preChatForm.enabled
      ? widget.config.preChatForm.fields
      : const [];
  String _t(ChatText key) => widget.strings.text(key);

  @override
  void initState() {
    super.initState();
    _routing = widget.initialRouting;
    for (final field in _fields) {
      final value = widget.initialValues[field.id];
      if (value is bool) {
        _checked[field.id] = value;
      }
      if (value is String) {
        if (field.type == ChatPreChatFieldType.select) {
          _selected[field.id] = value;
        } else {
          _controller(field.id).text = value;
        }
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _text.values) {
      controller.dispose();
    }
    for (final node in _focus.values) {
      node.dispose();
    }
    _routingFocus.dispose();
    super.dispose();
  }

  TextEditingController _controller(String id) =>
      _text.putIfAbsent(id, TextEditingController.new);
  FocusNode _node(String id) => _focus.putIfAbsent(id, FocusNode.new);

  void _submit() {
    final errors = <String, String>{};
    final values = <String, Object>{};
    for (final field in _fields) {
      switch (field.type) {
        case ChatPreChatFieldType.checkbox:
          final checked = _checked[field.id] ?? false;
          if (field.required && !checked) {
            errors[field.id] = _t(ChatText.checkboxRequired);
          } else {
            values[field.id] = checked;
          }
        case ChatPreChatFieldType.select:
          final value = _selected[field.id];
          if (value == null) {
            if (field.required) errors[field.id] = _t(ChatText.fieldRequired);
          } else if (!field.options.contains(value)) {
            errors[field.id] = _t(ChatText.invalidOption);
          } else {
            values[field.id] = value;
          }
        case ChatPreChatFieldType.text || ChatPreChatFieldType.email:
          final value = _controller(field.id).text.trim();
          if (value.isEmpty) {
            if (field.required) errors[field.id] = _t(ChatText.fieldRequired);
          } else if (value.runes.length > 1024) {
            errors[field.id] = _t(ChatText.valueTooLong);
          } else if (field.type == ChatPreChatFieldType.email &&
              !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value)) {
            errors[field.id] = _t(ChatText.invalidEmail);
          } else {
            values[field.id] = value;
          }
      }
    }
    final choices = widget.config.routingChoices;
    final routingError = choices.isNotEmpty && _routing == null
        ? _t(ChatText.routingRequired)
        : null;
    setState(() {
      _errors
        ..clear()
        ..addAll(errors);
      _routingError = routingError;
    });
    if (errors.isNotEmpty) {
      final first = _fields.firstWhere((f) => errors.containsKey(f.id));
      _node(first.id).requestFocus();
      return;
    }
    if (routingError != null) {
      _routingFocus.requestFocus();
      return;
    }
    widget.onSubmit(values, _routing);
  }

  Widget _label(ChatPreChatField field, ThemeData theme) => Text.rich(
    TextSpan(
      text: field.label,
      style: theme.textTheme.labelMedium?.copyWith(
        color: theme.colorScheme.onSurface,
        fontWeight: FontWeight.w700,
      ),
      children: [
        if (field.required)
          TextSpan(
            text: ' *',
            semanticsLabel: ', ${_t(ChatText.required)}',
            style: TextStyle(color: theme.colorScheme.error),
          ),
      ],
    ),
  );

  Widget _field(ChatPreChatField field, ThemeData theme) {
    final error = _errors[field.id];
    final enabled = !widget.submitting;
    switch (field.type) {
      case ChatPreChatFieldType.checkbox:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CheckboxListTile(
              focusNode: _node(field.id),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _checked[field.id] ?? false,
              onChanged: enabled
                  ? (value) => setState(() {
                      _checked[field.id] = value ?? false;
                      _errors.remove(field.id);
                    })
                  : null,
              title: _label(field, theme),
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: _ChatStatus(
                  error,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
          ],
        );
      case ChatPreChatFieldType.select:
        return DropdownButtonFormField<String>(
          focusNode: _node(field.id),
          initialValue: _selected[field.id],
          isExpanded: true,
          hint: Text(_t(ChatText.chooseOption)),
          decoration: InputDecoration(errorText: error),
          items: [
            for (final option in field.options)
              DropdownMenuItem(value: option, child: Text(option)),
          ],
          onChanged: enabled
              ? (value) => setState(() {
                  _selected[field.id] = value;
                  _errors.remove(field.id);
                })
              : null,
        );
      case ChatPreChatFieldType.text || ChatPreChatFieldType.email:
        final email = field.type == ChatPreChatFieldType.email;
        final name = RegExp(
          r'^(name|full[._-]?name)$',
          caseSensitive: false,
        ).hasMatch(field.id);
        return TextField(
          controller: _controller(field.id),
          focusNode: _node(field.id),
          enabled: enabled,
          keyboardType: email ? TextInputType.emailAddress : TextInputType.text,
          autocorrect: !email,
          autofillHints: email
              ? const [AutofillHints.email]
              : name
              ? const [AutofillHints.name]
              : null,
          textInputAction: TextInputAction.next,
          inputFormatters: [LengthLimitingTextInputFormatter(1024)],
          onChanged: (_) {
            if (_errors.containsKey(field.id)) {
              setState(() => _errors.remove(field.id));
            }
          },
          decoration: InputDecoration(
            isDense: true,
            constraints: const BoxConstraints(minHeight: 43),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 11,
              vertical: 10,
            ),
            hintText: field.placeholder,
            errorText: error,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final config = widget.config;
    final intro = config.preChatForm.enabled ? config.preChatForm.intro : '';
    final choices = config.routingChoices;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, .35],
          colors: [
            Color.lerp(
              theme.scaffoldBackgroundColor,
              theme.colorScheme.primary,
              .05,
            )!,
            theme.scaffoldBackgroundColor,
          ],
        ),
      ),
      child: ListView(
        key: const ValueKey('conversation-setup'),
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        children: [
          Text(
            config.name.toUpperCase(),
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              letterSpacing: 1.32,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          Semantics(
            header: true,
            child: Text(
              config.greeting.isEmpty
                  ? _t(ChatText.setupTitle)
                  : config.greeting,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (intro.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              intro,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          if (widget.status != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: _ChatStatus(
                widget.status!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onErrorContainer,
                ),
              ),
            ),
          ],
          for (final field in _fields) ...[
            const SizedBox(height: 16),
            KeyedSubtree(
              key: ValueKey('pre-chat-${field.id}'),
              child: field.type == ChatPreChatFieldType.checkbox
                  ? _field(field, theme)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ExcludeSemantics(child: _label(field, theme)),
                        const SizedBox(height: 6),
                        Semantics(
                          label: field.label,
                          child: _field(field, theme),
                        ),
                      ],
                    ),
            ),
          ],
          if (choices.isNotEmpty) ...[
            const SizedBox(height: 20),
            Semantics(
              header: true,
              child: Text(
                _t(ChatText.routingLegend),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Focus(
              focusNode: _routingFocus,
              child: Column(
                children: [
                  for (final choice in choices)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Semantics(
                        checked: _routing == choice.id,
                        inMutuallyExclusiveGroup: true,
                        child: OutlinedButton(
                          key: ValueKey('routing-${choice.id}'),
                          style: OutlinedButton.styleFrom(
                            alignment: AlignmentDirectional.centerStart,
                            minimumSize: const Size(double.infinity, 42),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 9,
                            ),
                            backgroundColor: _routing == choice.id
                                ? theme.colorScheme.primaryContainer
                                : theme.colorScheme.surface,
                            side: BorderSide(
                              color: _routing == choice.id
                                  ? theme.colorScheme.primary
                                  : ChatBrandColors.resolve(theme).borderStrong,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: widget.submitting
                              ? null
                              : () => setState(() {
                                  _routing = choice.id;
                                  _routingError = null;
                                }),
                          child: Text(
                            choice.label,
                            style: theme.textTheme.labelMedium,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (_routingError != null)
              Padding(
                // Aligns with Material's field error text.
                padding: const EdgeInsets.only(left: 12),
                child: _ChatStatus(
                  _routingError!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
          ],
          const SizedBox(height: 24),
          _StartButton(
            setup: true,
            onPressed: widget.submitting ? null : _submit,
            label: _t(
              widget.submitting ? ChatText.starting : ChatText.continueLabel,
            ),
          ),
        ],
      ),
    );
  }
}
