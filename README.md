# MindProtection

An Android app for people who want less phone and more life: it blocks distracting
apps, times focused work, keeps habits and tasks, and helps with recovery from an
addiction. It works without an account and without a network.

![Four pages of the app](docs/pages.png)

## What it does

| Area | Features |
| --- | --- |
| **Blocking** | Apps that are always closed, apps closed during focus sessions, schedules (also past midnight), daily time limits, own list of websites, filter for adult sites, Shorts and Reels closed without closing the whole app, Emergency Shield that closes everything for 15 minutes. Phone, home screen and settings always stay open. |
| **Focus** | Pomodoro, own lengths, stopwatch, breaks, Deep Focus. The timer goes by the clock, so it is right after the app was closed. Notifications of blocked apps wait in a vault. |
| **Planning** | Tasks with time and repetition, routines that start fresh each day, goals with progress. |
| **Habits** | Daily or some days a week, reminders, streaks, freezes, a map of the year. |
| **Health** | Water, sleep, mood, breathing, written meditations with sounds made on the phone. |
| **Recovery** | Days free, a journal of urges and relapses, your own triggers and risky hours, grounding with the five senses, a message to a person you trust. |
| **Guards** | PIN for the start of the app, for changing protection and for leaving a session; protection against removal. |
| **Coach** | Answers from the phone, or from Gemini with your own key. In a crisis it always shows where to find help and asks no model. |
| **Together** | Rooms, buddies by code, weekly list. You are only visible if you choose it. |
| **Your data** | Backup file, table of sessions, sync between phones, delete everything. |

Every number on the screen is worked out from what you entered. When there is not
enough data, the app says so.

## Start

You need Flutter 3.44 or newer and an Android phone with Android 7 or newer.

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

On the phone, open **Guard → App blocker** and allow the accessibility service.
Without it no app can be closed. Time limits also need the right to usage data.

### Your own server (optional)

Accounts, sync and the community use [Supabase](https://supabase.com).

1. Make a backup if the project already has data.
2. Run [`supabase_schema.sql`](supabase_schema.sql) in the SQL editor. It also
   brings a database of version 1.0 up to date and can be run more than once.
3. Build with your own address:

```sh
flutter build apk --dart-define=SUPABASE_URL=https://xyz.supabase.co \
                  --dart-define=SUPABASE_ANON_KEY=your-public-key
```

The public key may be in the app. What a person can read is decided by the rules
in the schema. Never put a `service_role` key into the app.

## Privacy

- Which app is open and which address a browser shows is only looked at on the
  phone. It is not saved and not sent.
- With an account, entries are copied over an encrypted connection to the server.
  They are **not** end-to-end encrypted: whoever runs the server could read them.
- The recovery journal stays on the phone until you switch its sync on.
- With a Gemini key, messages to the coach go to Google. Your numbers are only
  added if you switch that on.

## Tests

```sh
flutter test                         # logic, sync, every page on two screen sizes
(cd android && ./gradlew :app:testDebugUnitTest)   # blocking, usage time, reminders, sounds
./test/sql/run.sh                    # rules of the database, needs Docker
```

`flutter test --dart-define=SHOTS=/some/folder test/pages_test.dart` saves a
picture of every page. The Dart tests with a database expect 64-bit Linux.

## How it is built

- `lib/core` – settings, sync, theme, backup
- `lib/features/*` – one folder for each area: data, domain, presentation
- `android/app/src/main/kotlin` – the blocker, reminders, vault and sounds.
  `BlockPolicy.kt` decides, the accessibility service only acts on it.

Data is saved in Isar first. `SyncedStore` then sends what changed; if two phones
changed the same row, the later change wins.

## Limits

- Android only. On iOS the app starts, but it cannot block other apps.
- Websites are recognised by the address bar of the known browsers.
- Someone who wants to switch the protection off can do so in the Android
  settings. The guards make that slower, not impossible.
- This app does not replace treatment.
