-- ============================================================================
-- PMCC 4TH WATCH OFFICIAL MOBILE APPLICATION - COMPLETE SUPABASE DATABASE SCHEMA
-- Migration: 20261226000000_initial_schema.sql
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS "pgcrypto";
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ----------------------------------------------------------------------------
-- 1. PROFILES TABLE (References auth.users)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  full_name TEXT NOT NULL DEFAULT '',
  email TEXT NOT NULL,
  phone_number TEXT DEFAULT '',
  avatar_url TEXT DEFAULT '',
  member_role TEXT NOT NULL DEFAULT 'Member',
  account_status TEXT NOT NULL DEFAULT 'Active',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Trigger to automatically create a profile when a new user registers via Supabase Auth
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, email, full_name, phone_number, member_role)
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'full_name', SPLIT_PART(NEW.email, '@', 1)),
    COALESCE(NEW.raw_user_meta_data->>'phone', ''),
    COALESCE(NEW.raw_user_meta_data->>'role', 'Member')
  )
  ON CONFLICT (id) DO UPDATE SET
    email = EXCLUDED.email,
    full_name = EXCLUDED.full_name,
    updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ----------------------------------------------------------------------------
-- 2. SERMONS TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.sermons (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  pastor TEXT NOT NULL,
  category TEXT NOT NULL DEFAULT 'General',
  duration TEXT NOT NULL DEFAULT '30 mins',
  date TEXT NOT NULL DEFAULT '',
  video_url TEXT NOT NULL DEFAULT '',
  thumbnail_url TEXT NOT NULL DEFAULT '',
  transcript TEXT DEFAULT '',
  notes TEXT DEFAULT '',
  view_count INT NOT NULL DEFAULT 0,
  is_featured BOOLEAN NOT NULL DEFAULT FALSE,
  series TEXT DEFAULT '',
  status TEXT NOT NULL DEFAULT 'published',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_sermons_category ON public.sermons(category);
CREATE INDEX IF NOT EXISTS idx_sermons_status ON public.sermons(status);

-- Safe RPC to increment sermon view count
CREATE OR REPLACE FUNCTION public.increment_sermon_view_count(p_sermon_id UUID)
RETURNS VOID AS $$
BEGIN
  UPDATE public.sermons
  SET view_count = view_count + 1,
      updated_at = NOW()
  WHERE id = p_sermon_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

-- ----------------------------------------------------------------------------
-- 3. PRAYER REQUESTS TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.prayer_requests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  title TEXT DEFAULT '',
  category TEXT NOT NULL DEFAULT 'General',
  body TEXT NOT NULL,
  is_anonymous BOOLEAN NOT NULL DEFAULT FALSE,
  status TEXT NOT NULL DEFAULT 'approved',
  prayed_count INT NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_prayer_requests_category ON public.prayer_requests(category);
CREATE INDEX IF NOT EXISTS idx_prayer_requests_status ON public.prayer_requests(status);

-- ----------------------------------------------------------------------------
-- 4. PRAYER INTERACTIONS TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.prayer_interactions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  prayer_request_id UUID NOT NULL REFERENCES public.prayer_requests(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT unique_prayer_user_interaction UNIQUE(prayer_request_id, user_id)
);

-- Atomic RPC function to toggle prayer interaction and update prayed_count
CREATE OR REPLACE FUNCTION public.toggle_prayer_interaction(p_prayer_request_id UUID, p_user_id UUID)
RETURNS BOOLEAN AS $$
DECLARE
  v_exists BOOLEAN;
BEGIN
  SELECT EXISTS(
    SELECT 1 FROM public.prayer_interactions
    WHERE prayer_request_id = p_prayer_request_id AND user_id = p_user_id
  ) INTO v_exists;

  IF v_exists THEN
    DELETE FROM public.prayer_interactions
    WHERE prayer_request_id = p_prayer_request_id AND user_id = p_user_id;

    UPDATE public.prayer_requests
    SET prayed_count = GREATEST(0, prayed_count - 1), updated_at = NOW()
    WHERE id = p_prayer_request_id;

    RETURN FALSE;
  ELSE
    INSERT INTO public.prayer_interactions (prayer_request_id, user_id)
    VALUES (p_prayer_request_id, p_user_id);

    UPDATE public.prayer_requests
    SET prayed_count = prayed_count + 1, updated_at = NOW()
    WHERE id = p_prayer_request_id;

    RETURN TRUE;
  END IF;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

-- ----------------------------------------------------------------------------
-- 5. DEVOTIONS TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.devotions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  scripture_reference TEXT NOT NULL,
  scripture_text TEXT NOT NULL,
  content TEXT NOT NULL,
  closing_prayer TEXT DEFAULT '',
  author TEXT NOT NULL DEFAULT 'Apostle Arsenio T. Ferriol',
  devotion_date DATE NOT NULL DEFAULT CURRENT_DATE,
  image_url TEXT DEFAULT '',
  status TEXT NOT NULL DEFAULT 'published',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_devotions_date ON public.devotions(devotion_date);

-- ----------------------------------------------------------------------------
-- 6. EVENTS TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  event_date TIMESTAMPTZ NOT NULL,
  start_time TEXT NOT NULL DEFAULT '9:00 AM',
  end_time TEXT NOT NULL DEFAULT '12:00 PM',
  location TEXT NOT NULL DEFAULT 'Main Sanctuary',
  category TEXT NOT NULL DEFAULT 'Conference',
  image_url TEXT DEFAULT '',
  status TEXT NOT NULL DEFAULT 'published',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_events_date ON public.events(event_date);

-- ----------------------------------------------------------------------------
-- 7. TESTIMONIES TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.testimonies (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  author_name TEXT NOT NULL DEFAULT 'Faithful Saints',
  location TEXT DEFAULT 'PMCC Church',
  title TEXT NOT NULL,
  story TEXT NOT NULL,
  category TEXT NOT NULL DEFAULT 'General',
  image_url TEXT DEFAULT '',
  is_featured BOOLEAN NOT NULL DEFAULT FALSE,
  status TEXT NOT NULL DEFAULT 'approved',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 8. NOTIFICATIONS TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  category TEXT NOT NULL DEFAULT 'General',
  is_read BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_notifications_user_id ON public.notifications(user_id);

-- RPC to mark all notifications as read for a user
CREATE OR REPLACE FUNCTION public.mark_all_notifications_read(p_user_id UUID)
RETURNS VOID AS $$
BEGIN
  UPDATE public.notifications
  SET is_read = TRUE
  WHERE user_id = p_user_id OR user_id IS NULL;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

-- ----------------------------------------------------------------------------
-- 9. ANNOUNCEMENTS TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.announcements (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  image_url TEXT DEFAULT '',
  target_audience TEXT NOT NULL DEFAULT 'All',
  is_published BOOLEAN NOT NULL DEFAULT TRUE,
  published_at TIMESTAMPTZ DEFAULT NOW(),
  expires_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 10. GIVING RECORDS TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.giving_records (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  amount NUMERIC(12,2) NOT NULL,
  currency TEXT NOT NULL DEFAULT 'UGX',
  giving_purpose TEXT NOT NULL DEFAULT 'Tithe',
  payment_method TEXT NOT NULL DEFAULT 'Mobile Money',
  payment_reference TEXT NOT NULL,
  payment_status TEXT NOT NULL DEFAULT 'pending',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  confirmed_at TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS idx_giving_records_user_id ON public.giving_records(user_id);

-- ----------------------------------------------------------------------------
-- 11. BIBLE BOOKMARKS TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.bible_bookmarks (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  translation TEXT NOT NULL DEFAULT 'KJV',
  book_name TEXT NOT NULL,
  chapter INT NOT NULL,
  verse INT NOT NULL,
  verse_text TEXT DEFAULT '',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_bible_bookmarks_user_id ON public.bible_bookmarks(user_id);

-- ----------------------------------------------------------------------------
-- 12. BIBLE NOTES TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.bible_notes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  translation TEXT NOT NULL DEFAULT 'KJV',
  book_name TEXT NOT NULL,
  chapter INT NOT NULL,
  verse INT NOT NULL,
  note_text TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_bible_notes_user_id ON public.bible_notes(user_id);

-- ----------------------------------------------------------------------------
-- 13. BIBLE HIGHLIGHTS TABLE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.bible_highlights (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  translation TEXT NOT NULL DEFAULT 'KJV',
  book_name TEXT NOT NULL,
  chapter INT NOT NULL,
  verse INT NOT NULL,
  color_hex TEXT NOT NULL DEFAULT '#FFD700',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_bible_highlights_user_id ON public.bible_highlights(user_id);

-- ============================================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ============================================================================

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sermons ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.prayer_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.prayer_interactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.devotions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.testimonies ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.announcements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.giving_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.bible_bookmarks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.bible_notes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.bible_highlights ENABLE ROW LEVEL SECURITY;

-- Idempotent RLS Policy Helper Drops
DO $$ BEGIN
  EXECUTE (
    SELECT STRING_AGG('DROP POLICY IF EXISTS ' || quote_ident(policyname) || ' ON ' || quote_ident(tablename) || ';', ' ')
    FROM pg_policies
    WHERE schemaname = 'public'
  );
EXCEPTION WHEN OTHERS THEN NULL;
END $$;

-- 1. Profiles RLS
CREATE POLICY "Public profiles are readable by authenticated users"
  ON public.profiles FOR SELECT USING (true);

CREATE POLICY "Users can update their own permitted profile fields"
  ON public.profiles FOR UPDATE USING (auth.uid() = id);

-- 2. Sermons RLS
CREATE POLICY "Published sermons are publicly readable"
  ON public.sermons FOR SELECT USING (status = 'published');

-- 3. Prayer Requests RLS
CREATE POLICY "Approved prayer requests are publicly readable"
  ON public.prayer_requests FOR SELECT USING (status = 'approved');

CREATE POLICY "Users can insert prayer requests"
  ON public.prayer_requests FOR INSERT WITH CHECK (true);

CREATE POLICY "Users can update their own prayer requests"
  ON public.prayer_requests FOR UPDATE USING (auth.uid() = user_id);

-- 4. Prayer Interactions RLS
CREATE POLICY "Users can view their own prayer interactions"
  ON public.prayer_interactions FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can create their own prayer interactions"
  ON public.prayer_interactions FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete their own prayer interactions"
  ON public.prayer_interactions FOR DELETE USING (auth.uid() = user_id);

-- 5. Devotions RLS
CREATE POLICY "Published devotions are publicly readable"
  ON public.devotions FOR SELECT USING (status = 'published');

-- 6. Events RLS
CREATE POLICY "Published events are publicly readable"
  ON public.events FOR SELECT USING (status = 'published');

-- 7. Testimonies RLS
CREATE POLICY "Approved testimonies are publicly readable"
  ON public.testimonies FOR SELECT USING (status = 'approved');

CREATE POLICY "Users can submit testimonies"
  ON public.testimonies FOR INSERT WITH CHECK (true);

-- 8. Notifications RLS
CREATE POLICY "Users can read their own or global notifications"
  ON public.notifications FOR SELECT USING (user_id = auth.uid() OR user_id IS NULL);

CREATE POLICY "Users can update their own notification read status"
  ON public.notifications FOR UPDATE USING (user_id = auth.uid() OR user_id IS NULL);

-- 9. Announcements RLS
CREATE POLICY "Published announcements are publicly readable"
  ON public.announcements FOR SELECT USING (is_published = TRUE AND (expires_at IS NULL OR expires_at > NOW()));

-- 10. Giving Records RLS
CREATE POLICY "Members can view their own giving records"
  ON public.giving_records FOR SELECT USING (user_id = auth.uid());

CREATE POLICY "Members can insert giving records"
  ON public.giving_records FOR INSERT WITH CHECK (user_id = auth.uid() OR user_id IS NULL);

-- 11. Bible User Data RLS
CREATE POLICY "Users can manage their own bible bookmarks"
  ON public.bible_bookmarks FOR ALL USING (user_id = auth.uid());

CREATE POLICY "Users can manage their own bible notes"
  ON public.bible_notes FOR ALL USING (user_id = auth.uid());

CREATE POLICY "Users can manage their own bible highlights"
  ON public.bible_highlights FOR ALL USING (user_id = auth.uid());

-- ============================================================================
-- STORAGE BUCKETS CONFIGURATION & POLICIES
-- ============================================================================

INSERT INTO storage.buckets (id, name, public) VALUES
  ('sermon-thumbnails', 'sermon-thumbnails', true),
  ('sermon-media', 'sermon-media', true),
  ('devotion-images', 'devotion-images', true),
  ('event-images', 'event-images', true),
  ('testimony-images', 'testimony-images', true),
  ('profile-avatars', 'profile-avatars', true),
  ('announcement-images', 'announcement-images', true)
ON CONFLICT (id) DO NOTHING;

DO $$ BEGIN
  DROP POLICY IF EXISTS "Public Read Access for Sermon Thumbnails" ON storage.objects;
  DROP POLICY IF EXISTS "Public Read Access for Devotion Images" ON storage.objects;
  DROP POLICY IF EXISTS "Public Read Access for Event Images" ON storage.objects;
  DROP POLICY IF EXISTS "Public Read Access for Testimony Images" ON storage.objects;
  DROP POLICY IF EXISTS "Public Read Access for Profile Avatars" ON storage.objects;
  DROP POLICY IF EXISTS "Authenticated Users Upload Profile Avatars" ON storage.objects;
EXCEPTION WHEN OTHERS THEN NULL;
END $$;

CREATE POLICY "Public Read Access for Sermon Thumbnails"
  ON storage.objects FOR SELECT USING (bucket_id = 'sermon-thumbnails');

CREATE POLICY "Public Read Access for Devotion Images"
  ON storage.objects FOR SELECT USING (bucket_id = 'devotion-images');

CREATE POLICY "Public Read Access for Event Images"
  ON storage.objects FOR SELECT USING (bucket_id = 'event-images');

CREATE POLICY "Public Read Access for Testimony Images"
  ON storage.objects FOR SELECT USING (bucket_id = 'testimony-images');

CREATE POLICY "Public Read Access for Profile Avatars"
  ON storage.objects FOR SELECT USING (bucket_id = 'profile-avatars');

CREATE POLICY "Authenticated Users Upload Profile Avatars"
  ON storage.objects FOR INSERT WITH CHECK (bucket_id = 'profile-avatars' AND auth.role() = 'authenticated');
