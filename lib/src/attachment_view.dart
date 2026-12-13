part of 'chat_screen.dart';

/// Optional host capabilities. The SDK never scans device storage, requests
/// camera access or saves a private image without a host callback.
class ChatAttachmentOptions {
  const ChatAttachmentOptions({
    this.camera,
    this.photos,
    this.recentFiles = const [],
    this.onSaveImage,
  });

  /// Called after the user chooses Camera or Photos, respectively.
  final ChatAttachmentPicker? camera, photos;

  /// Files the host is authorized to show to this user. Supply a small list of
  /// in-memory sources scoped to this session. Only checked files are uploaded.
  final List<ChatAttachmentSource> recentFiles;

  /// Provide this to enable Save in the viewer. Throw if saving fails.
  final Future<void> Function(ChatAttachment image, Uint8List bytes)?
  onSaveImage;

  bool get _hasSources =>
      camera != null || photos != null || recentFiles.isNotEmpty;
}

class _AttachmentSheet extends StatefulWidget {
  const _AttachmentSheet({
    super.key,
    required this.options,
    required this.browse,
    required this.strings,
  });
  final ChatAttachmentOptions options;
  final ChatAttachmentPicker? browse;
  final ChatLocalizations strings;

  @override
  State<_AttachmentSheet> createState() => _AttachmentSheetState();
}

// A source callback is invoked only after the sheet has closed. Returning a
// deferred selection also keeps native permission prompts outside this route.
typedef _Selection = Future<List<ChatAttachmentSource>> Function();

class _AttachmentSheetState extends State<_AttachmentSheet> {
  final _checked = <ChatAttachmentSource>{};

  void _choose(ChatAttachmentPicker picker) {
    Navigator.pop<_Selection>(context, () async => [?await picker()]);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = widget.strings.text;
    final options = widget.options;
    final actions = [
      if (options.camera case final picker?)
        (Icons.photo_camera_outlined, ChatText.camera, picker),
      if (options.photos case final picker?)
        (Icons.photo_outlined, ChatText.photos, picker),
      if (widget.browse case final picker?)
        (Icons.folder_outlined, ChatText.browseFiles, picker),
    ];
    final count = _checked.length;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: scheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      text(ChatText.attachFiles),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: text(ChatText.close),
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (icon, label, picker) in actions) ...[
                    if (icon != actions.first.$1) const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 74),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 8,
                          ),
                          foregroundColor: scheme.onSurface,
                          side: BorderSide(color: scheme.outlineVariant),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => _choose(picker),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              icon,
                              size: 24,
                              color: ChatBrandColors.resolve(theme).foreground,
                            ),
                            const SizedBox(height: 7),
                            Text(text(label), textAlign: TextAlign.center),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
            if (options.recentFiles.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text(
                text(ChatText.recentFiles),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              for (final (index, file) in options.recentFiles.indexed) ...[
                if (index > 0) Divider(height: 1, color: scheme.outlineVariant),
                _file(file),
              ],
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: count == 0
                    ? null
                    : () => Navigator.pop<_Selection>(
                        context,
                        () async => _checked.toList(),
                      ),
                child: Text(switch (count) {
                  0 => text(ChatText.selectFiles),
                  1 => text(ChatText.attachOne),
                  _ => widget.strings.format(ChatText.attachMany, {
                    'count': widget.strings.number(count),
                  }),
                }),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _file(ChatAttachmentSource file) {
    final scheme = Theme.of(context).colorScheme;
    final selected = _checked.contains(file);
    return Semantics(
      checked: selected,
      child: InkWell(
        onTap: () => setState(() {
          if (!_checked.add(file)) _checked.remove(file);
        }),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 70),
          child: Row(
            children: [
              _FileThumbnail(file, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      file.filename,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${file.filename.split('.').last.toUpperCase()} · ${widget.strings.fileSize(file.sizeBytes)}',
                      style: TextStyle(
                        fontSize: 13,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                selected ? Icons.check_circle : Icons.circle_outlined,
                color: selected ? scheme.primary : scheme.outline,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FileThumbnail extends StatelessWidget {
  const _FileThumbnail(this.file, {required this.size});
  final ChatAttachmentSource file;
  final double size;
  @override
  Widget build(BuildContext context) {
    final pdf = file.contentType == 'application/pdf';
    return ClipRRect(
      borderRadius: BorderRadius.circular(size == 64 ? 12 : 8),
      child: SizedBox.square(
        dimension: size,
        child: file.contentType.startsWith('image/')
            ? _AttachmentImage(
                bytes: file.bytes,
                cacheWidth: (size * MediaQuery.devicePixelRatioOf(context))
                    .ceil(),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    const Icon(Icons.broken_image_outlined),
              )
            : ColoredBox(
                color: pdf
                    ? const Color(0x18D93C3C)
                    : Theme.of(context).colorScheme.surfaceContainerLow,
                child: Icon(
                  pdf
                      ? Icons.picture_as_pdf_rounded
                      : Icons.insert_drive_file_outlined,
                  color: pdf ? const Color(0xffd93c3c) : null,
                  size: 28,
                ),
              ),
      ),
    );
  }
}

class _PhotoViewer extends StatefulWidget {
  const _PhotoViewer({
    required this.attachment,
    required this.bytes,
    required this.strings,
    required this.save,
    required this.sender,
    required this.date,
  });
  final ChatAttachment attachment;
  final Uint8List bytes;
  final ChatLocalizations strings;
  final Future<void> Function()? save;
  final String sender, date;
  @override
  State<_PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<_PhotoViewer> {
  bool _saving = false, _saved = false, _failed = false;
  Future<void> _save() async {
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await widget.save!();
      if (mounted) setState(() => _saved = true);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.strings.text;
    return Material(
      color: const Color(0xff101012),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  IconButton.filledTonal(
                    tooltip: text(ChatText.close),
                    onPressed: () => Navigator.pop(context),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white12,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.close),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.sender,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          widget.date,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (widget.save != null)
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.white12,
                        disabledForegroundColor: Colors.white70,
                      ),
                      onPressed: _saving || _saved ? null : _save,
                      icon: Icon(
                        _saved ? Icons.check : Icons.download_outlined,
                        size: 18,
                      ),
                      label: Text(
                        text(
                          _saved
                              ? ChatText.savedImage
                              : _saving
                              ? ChatText.loading
                              : ChatText.saveImage,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: InteractiveViewer(
                maxScale: 5,
                child: Center(
                  child: _AttachmentImage(
                    bytes: widget.bytes,
                    semanticLabel: widget.attachment.filename,
                    cacheWidth: 1440,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => Text(
                      text(ChatText.previewUnavailable),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Semantics(
                liveRegion: _failed,
                child: Text(
                  text(_failed ? ChatText.requestError : ChatText.pinchZoom),
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
