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
          Stack(
            alignment: AlignmentDirectional.topEnd,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 38),
                child: Center(
                  child: Text(
                    text(ChatText.ratingResolved),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: ChatBrandColors.resolve(theme).foreground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 22, 24, 8),
                child: Center(
                  child: Text(
                    text(ChatText.ratingQuestion),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: text(ChatText.close),
                alignment: AlignmentDirectional.topEnd,
                padding: EdgeInsets.zero,
                onPressed: _sending
                    ? null
                    : () => setState(() => _dismissed = true),
                icon: const Icon(Icons.close, size: 18),
              ),
            ],
          ),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [
              for (var i = 0; i < 5; i++)
                Semantics(
                  selected: _selected == i + 1,
                  child: IconButton(
                    tooltip: '${i + 1}/5',
                    style: IconButton.styleFrom(
                      shape: const CircleBorder(),
                      minimumSize: const Size.square(48),
                      padding: const EdgeInsets.all(4),
                      side: _selected == i + 1
                          ? BorderSide(
                              width: 2,
                              color: ChatBrandColors.resolve(theme).foreground,
                            )
                          : null,
                    ),
                    onPressed: _sending
                        ? null
                        : () => setState(() => _selected = i + 1),
                    icon: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        CircleAvatar(
                          radius: 19,
                          backgroundColor: colors[i],
                          child: Icon(
                            faces[i],
                            color: Colors.black87,
                            size: 32,
                          ),
                        ),
                        if (_selected == i + 1)
                          PositionedDirectional(
                            end: -3,
                            bottom: -3,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surface,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.check_circle,
                                color: ChatBrandColors.resolve(
                                  theme,
                                ).foreground,
                                size: 16,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  text(ChatText.ratingLow),
                  style: theme.textTheme.bodySmall,
                ),
              ),
              Flexible(
                child: Text(
                  text(ChatText.ratingHigh),
                  textAlign: TextAlign.end,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
          if (_selected != null) ...[
            const SizedBox(height: 16),
            TextField(
              controller: _comment,
              enabled: !_sending,
              maxLength: 1000,
              maxLines: 3,
              minLines: 1,
              decoration: InputDecoration(
                labelText: text(ChatText.ratingComment),
                hintText: text(ChatText.ratingHint),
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
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                text(_sending ? ChatText.loading : ChatText.submitRating),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
