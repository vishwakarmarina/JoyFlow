import 'package:flutter/material.dart';
import '../models/note_model.dart';
import '../services/note_storage_service.dart';
import '../theme/colors.dart';
import '../widgets/glass_card.dart';
import 'note_editor_screen.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final _storage = NoteStorageService();
  List<Note> _notes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    final notes = await _storage.loadNotes();
    setState(() {
      _notes = notes;
      _loading = false;
    });
  }

  Future<void> _openEditor({Note? note}) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => NoteEditorScreen(note: note)),
    );

    if (result == null) return;

    if (result is Note) {
      setState(() {
        _notes.removeWhere((n) => n.id == result.id);
        _notes.insert(0, result);
      });
      await _storage.saveNotes(_notes);
    } else {
      // Delete signal
      final deletedId = (result as dynamic).note.id as String;
      setState(() => _notes.removeWhere((n) => n.id == deletedId));
      await _storage.saveNotes(_notes);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.purple));
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.white, size: 18),
                    padding: EdgeInsets.zero,
                  ),
                  const Text('Notes', style: TextStyle(color: AppColors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                  GestureDetector(
                    onTap: () => _openEditor(),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: AppColors.purple, borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.add_rounded, color: AppColors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _notes.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.note_alt_outlined, color: AppColors.textTertiary, size: 32),
                          SizedBox(height: 10),
                          Text('No notes yet', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                          SizedBox(height: 4),
                          Text('Tap + to create one', style: TextStyle(color: AppColors.textTertiary, fontSize: 12)),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      color: AppColors.purple,
                      backgroundColor: AppColors.surfaceElevated,
                      onRefresh: _loadNotes,
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                        itemCount: _notes.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final note = _notes[i];
                          return GlassCard(
                            borderRadius: 16,
                            blur: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            onTap: () => _openEditor(note: note),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        note.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(color: AppColors.white, fontSize: 15, fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                    Text(note.updatedLabel, style: const TextStyle(color: AppColors.textTertiary, fontSize: 11)),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  note.preview,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: AppColors.textTertiary, fontSize: 13, height: 1.4),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}