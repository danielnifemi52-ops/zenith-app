# Zenith — Project Context

## Project
- **App name**: Zenith — a free productivity app (Focus, Tasks, Habits, Notes, App Blocking)
- **Platforms**: Flutter (mobile — Android & iOS) + Windows desktop
- **Backend**: Node.js (Express) + Supabase (PostgreSQL + Auth)

## Tech Stack
- **Frontend**: Flutter (Dart) — Riverpod, Dio, Hive, GoRouter
- **Backend**: Node.js + Express (REST API)
- **Database & Auth**: Supabase
- **Blocking**: Android (Accessibility/UsageStats) & Windows (Win32 API/FFI)

## Design Tokens
- **Background**: `#07090F`
- **Card**: `#0D1117`
- **Border**: `#1E2A3A`
- **Accent**: `#A78BFA`
- **Cyan**: `#67E8F9`
- **Green**: `#6EE7B7`
- **Text Primary**: `#E2E8F0`
- **Text Muted**: `#4B5563`
- **Heading Font**: `Syne`
- **Body Font**: `DM Mono`

## Directory Structure
- `lib/core/`: Theme, router, and client configurations
- `lib/features/`: Feature-specific UI and providers
- `lib/services/`: API, Auth, and Blocking business logic
- `zenith-backend/`: Node.js Express server and routes
