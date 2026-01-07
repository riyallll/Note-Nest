import 'package:flutter/material.dart' hide SearchBar;
import 'package:note_nest/screens/signup_screen.dart';
import 'package:provider/provider.dart';

import '../services/auth_service.dart';
import '../services/notes_service.dart';
import '../services/connectivity_service.dart';
import '../models/note.dart';
import '../widgets/note_tile.dart';
import '../widgets/search_bar.dart';
import '../utils/app_strings.dart';
import 'login_screen.dart';
import 'note_edit_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    final connectivity = Provider.of<ConnectivityService>(context);
    final notesService = NotesService();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        elevation: 0,

        title:  Text(
          AppStrings.myNotes,
          style: TextStyle(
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
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              final shouldLogout = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text(AppStrings.logoutTitle),
                  content: const Text(AppStrings.logoutMessage),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text(AppStrings.no),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text(AppStrings.yes),
                    ),
                  ],
                ),
              );

              if (shouldLogout == true) {
                await auth.signOut(); // sign out the user

                // Navigate to Signup/Login screen and remove all previous routes
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>  LoginScreen(), // <- replace with your signup screen
                  ),
                      (route) => false, // remove all previous routes
                );
              }
            },
          ),
        ],

      ),
      body: Column(
        children: [
          /// Search Bar Container
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 6,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: SearchBar(
              hintText: AppStrings.searchNotes,
              onChanged: (val) {
                setState(() {
                  searchQuery = val;
                });
              },
            ),
          ),

          /// Notes List
          Expanded(
            child: connectivity.isOnline
                ? StreamBuilder<List<Note>>(
              stream:
              notesService.getNotesStream(auth.user?.uid ?? ''),
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (snapshot.hasError) {
                  return _InfoState(
                    icon: Icons.error_outline,
                    message:
                    '${AppStrings.errorPrefix}${snapshot.error}',
                  );
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const _InfoState(
                    icon: Icons.note_alt_outlined,
                    message: AppStrings.noNotes,
                  );
                }

                /// Filter search
                List<Note> notes = snapshot.data!;
                if (searchQuery.isNotEmpty) {
                  notes = notes
                      .where(
                        (n) => n.title
                        .toLowerCase()
                        .contains(searchQuery.toLowerCase()),
                  )
                      .toList();
                }

                if (notes.isEmpty) {
                  return const _InfoState(
                    icon: Icons.search_off,
                    message: AppStrings.noSearchResults,
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: notes.length,
                  itemBuilder: (context, index) {
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: NoteTile(note: notes[index]),
                    );
                  },
                );
              },
            )
                : const _InfoState(
              icon: Icons.wifi_off,
              message: AppStrings.offlineMessage,
            ),
          ),
        ],
      ),

      /// FAB
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF0A1E5E),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const NoteEditScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add,color: Colors.white),
        label: const Text('Add Note',style: TextStyle(color: Colors.white),),
      ),
    );
  }
}

/// Reusable Empty/Error UI
class _InfoState extends StatelessWidget {
  final IconData icon;
  final String message;

  const _InfoState({
    required this.icon,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 64, color: Colors.grey),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
