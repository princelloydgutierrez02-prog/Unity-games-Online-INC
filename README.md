# Unity Games Online for INC — Android starter

An independent Flutter starter project using an emerald-green and gold visual theme.

## Current implementation
- Welcome screen and Member / Non-Member registration
- Filipino / English language preference field
- Member application status starts as `pending`
- Non-Member status is `not_applicable`
- Game-center starter dashboard and community/profile placeholders
- Supabase client integration point
- Initial database schema with row-level security

## Not yet implemented
This is a starter implementation, not a production-ready APK or complete multiplayer platform.
Real-time multiplayer games, friend search, chat, image uploads, timer synchronization,
spectator/commentator tools, big-screen casting, admin role verification, admin codes,
bulletins, moderation, push notifications, and production membership approval still require development.

## Requirements
- Flutter SDK (stable)
- Android Studio / Android SDK
- A Supabase project for online accounts and database

## Create Android platform files
From this project directory run:

```bash
flutter create . --platforms=android
flutter pub get
```

## Configure Supabase
1. Create a Supabase project.
2. Open SQL Editor and run `supabase/schema.sql`.
3. Copy the Project URL and anon/public key from Supabase project settings.
4. Run:

```bash
flutter run --dart-define=SUPABASE_URL=YOUR_PROJECT_URL --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
```

Never put the Supabase `service_role` key in the app.

## Build APK

```bash
flutter build apk --release   --dart-define=SUPABASE_URL=YOUR_PROJECT_URL   --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
```

The APK will be generated at:
`build/app/outputs/flutter-apk/app-release.apk`

## Membership approval design
Member registration creates a pending application. A trusted server-side approval workflow must:
- verify the member through an authorized Lokal administrator;
- record who approved and when;
- generate a unique `INC` + 11-digit reference code;
- grant member-only permissions only after approval;
- support rejection, appeal, and code revocation/reissue controls.

Do not implement admin authority based only on a user-entered title or a generated code.


## Phase 1B — Admin verification scaffold
- `lib/services/admin_service.dart`: checks server-issued admin role and calls protected approval/rejection RPCs.
- `lib/screens/admin_screen.dart`: pending application review UI.
- `supabase/phase_1b_admin_approval.sql`: scoped Lokal/Purok admin roles, audit trail, and protected approval functions.

Before use:
1. Apply `phase_1b_admin_approval.sql` after the base schema.
2. Have the project owner establish the first verified admin through a trusted, documented process.
3. Add navigation to `AdminScreen` only as a convenience; the database RPCs remain the actual security boundary.
4. Test with separate member, non-member, unauthorized, and authorized admin accounts.
5. Have the relevant organization authorize the membership verification process and data collection.


## Phase 2 – Game Center (local playable prototype)

Added `lib/screens/game_center_screen.dart` and connected it to the Games tab.

Playable locally:
- Tic-Tac-Toe for two people taking turns on one device
- Basketball Shooting practice using an upward swipe gesture
- Ludo dice-roll practice (dice only, not a complete Ludo board)

Also included:
- Game room timer duration selector (configuration UI only; it does not yet run a countdown)
- Commentator / monitor selector (demo choices only)
- Presentation / big-screen layout toggle

Not yet implemented:
- Online multiplayer, matchmaking, player invites, live 2v2 court gameplay
- Full Ludo, Chess, Checkers and Dominoes rules
- Server-synchronised timers, tournament brackets, real moderator accounts or external display casting

These features require backend services, authenticated roles, game-state synchronisation and additional testing. Do not use demo monitor choices as real admin permissions.


## Phase 3 – Online room and invite foundation

Added:
- `lib/services/multiplayer_service.dart`
- `lib/screens/online_lobby_screen.dart`
- `supabase/phase_3_multiplayer.sql`
- Home screen entry to Online Multiplayer Lobby

Backend capabilities after SQL is applied:
- Create a public or private game room
- Generate a six-character invite code server-side
- Join a private room with the invite code
- Join a public waiting room
- List public waiting rooms
- Watch room participants through Supabase Realtime (after enabling the table publication)

Setup:
1. Run `supabase/schema.sql`.
2. Run `supabase/phase_1b_admin_approval.sql`.
3. Run `supabase/phase_3_multiplayer.sql`.
4. In Supabase Dashboard > Database > Publications, enable `game_room_players` for `supabase_realtime`.
5. Build with the Supabase project URL and anon/publishable key using `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`.
6. Create accounts and sign in before trying online rooms.

Security and limitations:
- The mobile app must use only the anon/publishable key; never bundle the service_role key.
- RLS restricts room visibility and participant lists to public waiting rooms or rooms the signed-in user joined.
- Room create/join/leave operations use database RPC functions; no direct client writes to room tables.
- This phase provides room creation, joining and participant presence only. It does NOT yet synchronize turns, shots, board state, matchmaking queues, chat, tournament clocks or 2v2 gameplay.
- Before public release, have the SQL reviewed and tested in a separate Supabase project, add rate limits/abuse controls, account moderation, privacy policy, age-appropriate safeguards and data deletion workflows. This is an independent community app, not an official INC service.
