import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/note.dart';
import '../services/notes_service.dart';
import '../services/auth_service.dart';
import '../utils/app_strings.dart';
import '../utils/app_text_field.dart'; // <-- Import your custom AppTextField

class NoteEditScreen extends StatefulWidget {
  final Note? note;
  const NoteEditScreen({super.key, this.note});

  @override
  State<NoteEditScreen> createState() => _NoteEditScreenState();
}

class _NoteEditScreenState extends State<NoteEditScreen> {
  final titleController = TextEditingController();
  final contentController = TextEditingController();
  bool loading = false;

  final _formKey = GlobalKey<FormState>(); // <-- Form key for validation

  @override
  void initState() {
    super.initState();
    if (widget.note != null) {
      titleController.text = widget.note!.title;
      contentController.text = widget.note!.content;
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    final notesService = NotesService();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        elevation: 0,
        title: Text(
          widget.note == null ? AppStrings.addNote : AppStrings.editNote,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0A1E5E), Color(0xFF132F8C)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: widget.note != null
            ? [
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.redAccent),
            onPressed: () async {
              final shouldDelete = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  title: Row(
                    children: const [
                      Icon(Icons.delete_forever, color: Colors.red),
                      SizedBox(width: 10),
                      Text(AppStrings.deleteNote),
                    ],
                  ),
                  content: const Text(AppStrings.deleteNoteConfirm),
                  actions: [
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context, false),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        AppStrings.no,
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        AppStrings.yes,
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              );

              if (shouldDelete == true) {
                await notesService.deleteNote(widget.note!.id);
                Navigator.pop(context);
              }
            },
          ),
        ]
            : null,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey, // <-- Wrap in Form
          child: Column(
            children: [
              /// Title Field
              AppTextField(
                controller: titleController,
                label: AppStrings.title,
                prefixIcon: Icons.title,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return AppStrings.titleRequired;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              /// Content Field
              AppTextField(
                controller: contentController,
                label: AppStrings.content,
                prefixIcon: Icons.note,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return AppStrings.contentRequired;
                  }
                  return null;
                },
                keyboardType: TextInputType.multiline,
                obscureText: false,
                suffixIcon: null,
                minLines: 3,   // Minimum visible lines
                maxLines: null, // Let it expand dynamically
              ),

              const SizedBox(height: 16),

              /// Save Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: loading
                      ? null
                      : () async {
                    if (!_formKey.currentState!.validate()) return;

                    setState(() => loading = true);

                    final note = Note(
                      id: widget.note?.id ?? '',
                      title: titleController.text.trim(),
                      content: contentController.text.trim(),
                      createdAt:
                      widget.note?.createdAt ?? DateTime.now(),
                      updatedAt: DateTime.now(),
                      userId: auth.user!.uid,
                    );

                    if (widget.note == null) {
                      await notesService.addNote(note);
                    } else {
                      await notesService.updateNote(note);
                    }

                    setState(() => loading = false);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0A1E5E),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                    AppStrings.save,
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
