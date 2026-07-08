import 'package:flutter/material.dart';
import '../models/note_model.dart';
import '../theme/colors.dart';

class NoteEditorScreen extends StatefulWidget {
  const NoteEditorScreen({super.key, this.note});
  final Note? note;

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _contentController = TextEditingController(text: widget.note?.content ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _save() {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (title.isEmpty && content.isEmpty) {
      Navigator.of(context).pop();
      return;
    }

    final now = DateTime.now();

    if (widget.note != null) {
      widget.note!.title = title.isEmpty ? 'Untitled' : title;
      widget.note!.content = content;
      widget.note!.updatedAt = now;
      Navigator.of(context).pop(widget.note);
    } else {
      final newNote = Note(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title.isEmpty ? 'Untitled' : title,
        content: content,
        createdAt: now,
        updatedAt: now,
      );
      Navigator.of(context).pop(newNote);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 20, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: _save,
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.white, size: 18),
                  ),
                  const Spacer(),
                  if (widget.note != null)
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(_DeleteSignal(widget.note!)),
                      icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error, size: 20),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _titleController,
                      style: const TextStyle(color: AppColors.white, fontSize: 22, fontWeight: FontWeight.w700),
                      cursorColor: AppColors.purple,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Title',
                        hintStyle: TextStyle(color: AppColors.textTertiary, fontWeight: FontWeight.w700, fontSize: 22),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: TextField(
                        controller: _contentController,
                        maxLines: null,
                        expands: true,
                        textAlignVertical: TextAlignVertical.top,
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 15, height: 1.6),
                        cursorColor: AppColors.purple,
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          hintText: 'Start writing...',
                          hintStyle: TextStyle(color: AppColors.textTertiary),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Internal signal type used to tell the caller a delete was requested.
class _DeleteSignal {
  _DeleteSignal(this.note);
  final Note note;
}