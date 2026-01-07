NoteNest

NoteNest is a simple Android notes application built with **Flutter** and **Firebase.*  
The app allows users to securely create and manage personal notes with authentication, real-time updates, offline safety, and search functionality.
 
---

## Overview

This application demonstrates:
- Firebase authentication
- Secure per-user data access
- Full CRUD operations
- Offline-safe behavior
- Client-side search
- Android APK delivery

The focus of this project is clean implementation, correctness, and stability rather than complex UI or extra features.
 
---

## Key Features

### User Authentication
- Email and password registration
- Login and logout
- Automatic session restoration after app restart

Firebase Authentication is used to manage user sessions securely.
 
---

### Notes Management

Users can:
- Create new notes
- Edit existing notes
- Delete notes
- View a list of their notes

Each note is linked to the authenticated user and stored securely in Firestore.

*Note fields:**
- `id`
- `title`
- `content`
- `created_at`
- `updated_at`
- `user_id`

---

## Offline & Search Support

### Offline Handling
- The app remains stable when the device is offline
- Displays a clear offline or error message when data cannot be fetched


### Search Notes
- Notes can be searched by title
- Search is performed locally for fast results

 
---

## Technology Stack

- Flutter
- Firebase Authentication
- Cloud Firestore
- Android (APK build)

No third-party backend services are used.
 
---

## Project Structure