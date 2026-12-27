# PMCC Mobile Application

A cross-platform Flutter application for PMCC featuring live broadcasting, sermon library, daily devotions, interactive prayer wall, online giving portal, offline Bible hub, and Supabase cloud synchronization.

---

## 🗄️ Supabase Database Architecture & Migrations

The database is built on PostgreSQL via Supabase with **13 core tables**, **atomic RPC functions**, **Row Level Security (RLS) policies**, and **Public Storage Buckets**.

### 📋 Database Tables Summary

1. `profiles`: Member and user profile data linked to `auth.users(id)`.
2. `sermons`: Audio/video sermons, transcripts, sermon notes, series, and view counters.
3. `prayer_requests`: Intercession requests, category tags, author info, and prayed count.
4. `prayer_interactions`: Unique tracking table linking users to prayer requests for atomic intercession counters.
5. `devotions`: Daily spiritual devotions, scripture references, content, and closing prayers.
6. `events`: Church calendar, summits, crusades, location details, and event dates.
7. `testimonies`: Miracle testimonies, category tags, and featured stories.
8. `notifications`: Push notification history, categories, user-specific and broadcast alerts.
9. `announcements`: Official church announcements banner and target audience filters.
10. `giving_records`: Tithes, love offerings, building fund transactions, currencies, USSD references, and status.
11. `bible_bookmarks`: Saved Bible bookmarks synchronized per user profile.
12. `bible_notes`: User-created Bible study notes synchronized per user profile.
13. `bible_highlights`: Verse color highlights synchronized per user profile.

---

## 🚀 How to Apply Database Migrations to Supabase

### Option A: Supabase Dashboard SQL Editor (Quickest)
1. Open your [Supabase Dashboard Project](https://supabase.com/dashboard).
2. Go to the **SQL Editor** tab.
3. Open `supabase/migrations/20261226000000_initial_schema.sql` from this repository, copy its entire contents, paste it into the SQL Editor, and click **RUN**.
4. (Optional) Open `supabase/seed.sql`, paste its contents into the SQL Editor, and click **RUN** to populate sample data for sermons, devotions, events, and announcements.

### Option B: Supabase CLI
```bash
# Link your local project to Supabase
npx supabase link --project-ref xjbyrroadxapaqmlsfyp

# Push all migrations
npx supabase db push

# Seed initial data
npx supabase db reset
```

---

## ⚙️ Stored Procedures & Atomic RPC Functions

- `handle_new_user()`: PostgreSQL trigger that automatically creates a profile record in `public.profiles` whenever a user registers through Supabase Auth.
- `increment_sermon_view_count(p_sermon_id)`: Atomic view counter increment for sermon media items.
- `toggle_prayer_interaction(p_prayer_request_id, p_user_id)`: Atomic toggle for prayer intercessions preventing duplicate counts per user.
- `mark_all_notifications_read(p_user_id)`: Marks all notifications for a user as read.

---

## 🪣 Storage Buckets
The migration automatically configures the following public storage buckets:
- `sermon-thumbnails`, `sermon-media`, `devotion-images`, `event-images`, `testimony-images`, `profile-avatars`, `announcement-images`.

---

## 🧪 Verification & Running Tests

To verify local repositories and data layer compatibility:
```bash
flutter test
```
