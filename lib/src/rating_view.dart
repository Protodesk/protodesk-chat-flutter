part of 'chat_screen.dart';

class _RatingView extends StatefulWidget {
  const _RatingView({
    super.key,
    required this.chat,
    required this.client,
    required this.strings,
  });
  final ChatConversation chat;
  final ProtodeskChatClient client;
  final ChatLocalizations strings;
  @override
  State<_RatingView> createState() => _RatingViewState();
}

class _RatingViewState extends State<_RatingView>
    with AutomaticKeepAliveClientMixin {
  final _comment = TextEditingController();
  int? _selected, _saved;
  bool _sending = false, _failed = false, _dismissed = false;
  @override
  bool get wantKeepAlive => true;
  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_sending || _selected == null) return;
    setState(() {
      _sending = true;
      _failed = false;
    });
    try {
      final saved = await widget.client.submitRating(
        widget.chat.id,
        _selected!,
        comment: _comment.text,
      );
      if (mounted) setState(() => _saved = saved);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final text = widget.strings.text;
    final rating = _saved ?? widget.chat.rating;
    if (rating != null) {
      return _ThreadNote(
        '${text(ChatText.ratingThanks)} · $rating/5',
        live: true,
      );
    }
    if (_dismissed) return const SizedBox.shrink();
    const faces = [
      Icons.sentiment_very_dissatisfied,
      Icons.sentiment_dissatisfied,
      Icons.sentiment_neutral,
      Icons.sentiment_satisfied,
      Icons.sentiment_very_satisfied,
    ];
    const colors = [
      Color(0xffffaaa4),
      Color(0xffffca98),
      Color(0xffffe596),
      Color(0xffbee9a3),
      Color(0xff6be1ce),
    ];
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  text(ChatText.ratingQuestion),
                  style: theme.textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: text(ChatText.close),
                onPressed: _sending
                    ? null
                    : () => setState(() => _dismissed = true),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          Wrap(
            alignment: WrapAlignment.spaceEvenly,
            children: [
              for (var i = 0; i < 5; i++)
                Semantics(
                  selected: _selected == i + 1,
                  child: IconButton(
                    tooltip: '${i + 1}/5',
                    style: IconButton.styleFrom(
                      minimumSize: const Size.square(48),
                      side: _selected == i + 1
                          ? BorderSide(
                              width: 2,
                              color: theme.colorScheme.onPrimaryContainer,
                            )
                          : null,
                    ),
                    onPressed: _sending
                        ? null
                        : () => setState(() => _selected = i + 1),
                    icon: CircleAvatar(
                      radius: 16,
                      backgroundColor: colors[i],
                      child: Icon(faces[i], color: Colors.black87, size: 26),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _comment,
            enabled: !_sending,
            maxLength: 1000,
            maxLines: 3,
            minLines: 1,
            decoration: InputDecoration(
              labelText: text(ChatText.ratingComment),
              counterText: '',
              border: const OutlineInputBorder(),
            ),
          ),
          if (_failed) _ThreadNote(text(ChatText.ratingFailed), live: true),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _sending || _selected == null ? null : _submit,
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.onSurface,
              foregroundColor: theme.colorScheme.surface,
              minimumSize: const Size.fromHeight(48),
            ),
            child: Text(
              text(_sending ? ChatText.loading : ChatText.submitRating),
            ),
          ),
        ],
      ),
    );
  }
}
