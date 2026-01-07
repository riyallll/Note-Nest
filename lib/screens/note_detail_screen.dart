import 'package:flutter/material.dart';
import '../models/note.dart';
import 'note_edit_screen.dart';
import 'package:intl/intl.dart';
import '../utils/app_strings.dart'; // <-- import strings

class NoteDetailScreen extends StatelessWidget {
  final Note note;
  const NoteDetailScreen({super.key, required this.note});

  String _formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy, hh:mm a').format(date.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: Text(
          AppStrings.noteDetails,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF0A1E5E),
        iconTheme: const IconThemeData(
          color: Colors.white, // back button color
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              note.title,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0A1E5E),
              ),
            ),
             SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  '${AppStrings.created} ${_formatDate(note.createdAt)}', // <-- from string file
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                ),
              ],
            ),
            const SizedBox(height: 4),

            Row(
              children: [
                const Icon(Icons.update, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  '${AppStrings.updated} ${_formatDate(note.updatedAt)}', // <-- from string file
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(thickness: 1.2),

            const SizedBox(height: 12),
            Text(
              note.content,
              style: const TextStyle(fontSize: 18, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
