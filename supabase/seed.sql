-- ============================================================================
-- PMCC 4TH WATCH OFFICIAL MOBILE APPLICATION - SEED DATA SCRIPT
-- Seed File: supabase/seed.sql
-- ============================================================================

-- 1. Seed Sermons
INSERT INTO public.sermons (id, title, pastor, category, duration, date, video_url, thumbnail_url, transcript, notes, view_count, is_featured, series, status)
VALUES
(
  '00000000-0000-0000-0000-000000000001',
  'Walking in End-Time Revival & Anointing',
  'Bishop Arsenio T. Ferriol',
  'Deliverance',
  '48:15',
  'May 12, 2024',
  'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
  'https://picsum.photos/400/225?random=101',
  '[00:00] Welcome to our Sunday International Service. Today we examine the apostolic mandate of the 4th Watch. [05:30] Joel 2:28 promises that in the last days, God will pour out His Spirit upon all flesh. [14:20] Spiritual readiness requires steadfastness in prayer, holiness of lifestyle, and continuous commitment to global evangelism.',
  'Key Points: 1. The 4th Watch signifies the final hour of darkness before the glorious dawn of Christ return. 2. End-time revival is accompanied by signs, wonders, and unshakeable truth.',
  18450,
  TRUE,
  'Apostolic End-Time Harvest',
  'published'
),
(
  '00000000-0000-0000-0000-000000000002',
  'Unshakeable Faith in Times of Trial',
  'Pastor Emmanuel Santos',
  'Faith',
  '35:40',
  'May 5, 2024',
  'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
  'https://picsum.photos/400/225?random=102',
  '[00:00] Faith is not the absence of doubt, but the victory over it through Christ. [10:15] Hebrews 11:1 defines faith as the substance of things hoped for, the evidence of things not seen.',
  'Key Takeaways: Trust God even when circumstances look bleak. Prayer anchors your soul in divine assurance.',
  9230,
  FALSE,
  'Victorious Living Series',
  'published'
),
(
  '00000000-0000-0000-0000-000000000003',
  'The Miracle Power of Divine Healing',
  'Evangelist Grace Reyes',
  'Healing',
  '42:10',
  'April 28, 2024',
  'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
  'https://picsum.photos/400/225?random=103',
  '[00:00] Jesus Christ is the same yesterday, today, and forever (Hebrews 13:8). [12:00] By His stripes we are healed (Isaiah 53:5).',
  'Healing Promises: Isaiah 53:5, Psalm 103:3, James 5:14-15.',
  14200,
  FALSE,
  'Signs and Wonders',
  'published'
)
ON CONFLICT (id) DO NOTHING;

-- 2. Seed Devotions
INSERT INTO public.devotions (id, title, scripture_reference, scripture_text, content, closing_prayer, author, devotion_date, image_url, status)
VALUES
(
  '00000000-0000-0000-0000-000000000101',
  'The Uncompromising Faith in the Last Days',
  'Jude 1:3',
  'Beloved, when I gave all diligence to write unto you of the common salvation, it was needful for me to write unto you, and exhort you that ye should earnestly contend for the faith which was once delivered unto the saints.',
  'In an age of compromise, moral relativism, and spiritual lukewarmness, God calls His remnant church to stand immovable on the eternal truth of His Holy Word. Contending for the faith requires unwavering conviction, daily immersion in scripture, and total surrender to the Holy Spirit.',
  'Heavenly Father, strengthen my spirit today to stand bold and uncompromising. Grant me wisdom, discernment, and holy courage to proclaim Your truth in love. In Jesus mighty name, Amen.',
  'Apostle Daniel Emaasit Osuret',
  CURRENT_DATE,
  'https://picsum.photos/600/350?random=201',
  'published'
)
ON CONFLICT (id) DO NOTHING;

-- 3. Seed Events
INSERT INTO public.events (id, title, description, event_date, start_time, end_time, location, category, image_url, status)
VALUES
(
  '00000000-0000-0000-0000-000000000201',
  'International Apostolic Leadership Summit 2024',
  'A global gathering of watchmen, pastors, and church leaders for spiritual empowerment and apostolic direction.',
  NOW() + INTERVAL '14 days',
  '8:00 AM',
  '5:00 PM',
  'PMCC International Cathedral & Online Stream',
  'Conference',
  'https://picsum.photos/600/350?random=301',
  'published'
)
ON CONFLICT (id) DO NOTHING;

-- 4. Seed Testimonies
INSERT INTO public.testimonies (id, author_name, location, title, story, category, image_url, is_featured, status)
VALUES
(
  '00000000-0000-0000-0000-000000000301',
  'Sister Rebecca K.',
  'Kampala, Uganda',
  'Miraculous Healing from Stage 3 Cancer',
  'During the 4th Watch midnight prayer broadcast, Pastor laid hands in prayer and I believed God for complete divine healing. The doctor confirmed total cancer-free clearance!',
  'Healing',
  'https://picsum.photos/600/350?random=401',
  TRUE,
  'approved'
)
ON CONFLICT (id) DO NOTHING;

-- 5. Seed Announcements
INSERT INTO public.announcements (id, title, description, image_url, target_audience, is_published)
VALUES
(
  '00000000-0000-0000-0000-000000000401',
  'Global 4th Watch Fasting & Prayer Week',
  'Join all branches across the globe as we observe 7 days of fasting, consecration, and midnight prayer.',
  'https://picsum.photos/600/350?random=501',
  'All',
  TRUE
)
ON CONFLICT (id) DO NOTHING;
