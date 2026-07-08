# قاعدة بيانات NIBLAN – جميع الجداول والمخططات

بناءً على وثيعة `02-Database-Architecture.md` (المصدر الأساسي)، هذه هي القائمة الكاملة لجميع المخططات والجداول التي يجب إنشاؤها.

---

## ملخص المخططات (Schemas)

| المخطط | الوحدة | الوصف |
|--------|--------|------|
| `shared` | المشترك | الجداول المشتركة بين جميع الوحدات |
| `auth` | المصادقة | الهوية، الجلسات، MFA، OAuth |
| `users` | المستخدمين | الملفات الشخصية، المتابعات، التفضيلات |
| `books` | الكتب | الكتب، الفصول، التقدم، التعليقات التوضيحية |
| `articles` | المقالات | المقالات، التعليقات، الوسوم |
| `podcasts` | البودكاست | الحلقات، النصوص، التقدم |
| `reading_rooms` | غرف القراءة | الغرف، الأعضاء، الرسائل، الجلسات |
| `ai` | الذكاء الاصطناعي | المحادثات، الرسائل، التضمينات |
| `forest` | غابة المعرفة | الأشجار، العقد، التقدم |
| `knowledge_forest` | سجل نقاط المعرفة | دفتر الأستاذ، الإسقاطات |
| `achievements` | الإنجازات | تعريفات الإنجازات، حالة الفتح |
| `leaderboards` | لوحات المتصدرين | تعريفات لوحات المتصدرين، الإدخالات |
| `tournaments` | المسابقات | البطولات، الجولات، المباريات، النتائج |
| `seasons` | المواسم | المواسم، البيانات، التقويم |
| `notifications` | الإشعارات | الإشعارات، القوالب، التفضيلات |
| `payments` | المدفوعات | الاشتراكات، الفواتير، المعاملات |
| `search` | البحث | وظائف الفهرسة، سجلات الاستعلام |
| `admin` | الإدارة | الأدوار، سجلات التدقيق، الإعدادات |
| `ei` | الذكاء التعليمي | المقاييس، الرؤى، الانعكاسات |
| `content_creation` | إنشاء المحتوى | الإبداعات، السجل، الأنواع |
| `voice_reading` | القراءة الصوتية | التسجيلات، موجات الصوت، المزامنة |
| `text_edit` | تحرير النص | التعديلات، المقاطع، التأثيرات |
| `advertisement` | الإعلانات | الحملات، مرات الظهور، المواضع |
| `content_storage` | تخزين المحتوى | الكائنات الثنائية، قواعد دورة الحياة |
| `creator_analytics` | تحليلات المنشئ | المقاييس اليومية، ملخصات المنشئين |
| `creator_achievements` | إنجازات المنشئ | إنجازات المنشئين، التقدم |
| `community_feed` | خلاصة المجتمع | عناصر الخلاصة، الاشتراكات |
| `synchronization_engine` | محرك المزامنة | جلسات المزامنة، التعارضات |
| `publisher_applications` | طلبات الناشر | طلبات الناشرين |

---

## 1. المخطط المشترك (`shared`)

| الجدول | الوصف | الأعمدة الرئيسية | الملاحظات |
|--------|------|------------------|-----------|
| `shared.files` | الملفات المخزنة في التخزين الكائنات | `id`, `bucket`, `object_key`, `mime_type`, `size_bytes`, `checksum_sha256`, `uploaded_by`, `status` | `status`: `pending`, `ready`, `quarantined`, `failed` |
| `shared.languages` | اللغات المدعومة | `code` (PK), `name_en`, `native_name`, `is_rtl`, `is_active` | مرجع للغات |
| `shared.countries` | الدول | `code` (PK), `name` | مرجع ISO |
| `shared.currencies` | العملات | `code` (PK), `name`, `symbol` | مرجع ISO |
| `shared.translations` | الترجمات متعددة الأشكال | `id`, `entity_type`, `entity_id`, `field_name`, `language_id`, `value` | للترجمات الديناميكية |
| `shared.audit_log` | سجل التدقيق | `id`, `actor_account_id`, `entity_type`, `entity_id`, `action`, `before_state`, `after_state`, `request_id`, `ip_address`, `created_at` | مقسم شهرياً |
| `shared.outbox_events` | أحداث صندوق البريد الصادر | `id`, `aggregate_type`, `aggregate_id`, `event_type`, `payload`, `status`, `attempts`, `available_at`, `published_at` | مقسم شهرياً |
| `shared.feature_flags` | علامات الميزات | `id`, `key`, `description`, `is_enabled`, `rollout_percentage`, `rules` | |

---

## 2. وحدة المصادقة (`auth`)

| الجدول | الوصف | الأعمدة الرئيسية | المفاتيح الخارجية |
|--------|------|------------------|-------------------|
| `auth.accounts` | حسابات المستخدمين | `id`, `email`, `phone`, `password_hash`, `status`, `email_verified_at`, `phone_verified_at`, `mfa_enabled`, `mfa_secret_encrypted`, `failed_login_attempts`, `locked_until` | |
| `auth.sessions` | جلسات المستخدمين | `id`, `account_id`, `refresh_token_hash`, `device_name`, `ip_address`, `user_agent`, `issued_at`, `expires_at`, `revoked_at` | FK → `auth.accounts.id` |
| `auth.oauth_identities` | هويات OAuth | `id`, `account_id`, `provider`, `provider_user_id`, `access_token_encrypted`, `refresh_token_encrypted`, `token_expires_at` | FK → `auth.accounts.id` |
| `auth.password_reset_tokens` | رموز إعادة تعيين كلمة المرور | `id`, `account_id`, `token_hash`, `expires_at`, `used_at` | FK → `auth.accounts.id` |
| `auth.email_verification_tokens` | رموز التحقق من البريد الإلكتروني | `id`, `account_id`, `token_hash`, `expires_at`, `used_at` | FK → `auth.accounts.id` |
| `auth.mfa_recovery_codes` | رموز استرداد MFA | `id`, `account_id`, `code_hash`, `used_at` | FK → `auth.accounts.id` |
| `auth.login_audit_log` | سجل محاولات تسجيل الدخول | `id`, `account_id`, `attempted_email`, `result`, `ip_address`, `user_agent`, `created_at` | مقسم شهرياً |

---

## 3. وحدة المستخدمين (`users`)

| الجدول | الوصف | الأعمدة الرئيسية | المفاتيح الخارجية |
|--------|------|------------------|-------------------|
| `users.profiles` | الملفات الشخصية | `id`, `account_id`, `username`, `display_name`, `bio`, `avatar_file_id`, `cover_file_id`, `country_code`, `locale`, `timezone`, `gender`, `birth_date`, `is_profile_public` | FK → `auth.accounts.id`, FK → `shared.files.id` |
| `users.preferences` | تفضيلات المستخدم | `id`, `account_id`, `theme`, `reading_font_scale`, `notification_preferences`, `ai_personalization_opt_in` | FK → `auth.accounts.id` |
| `users.follows` | المتابعات | `id`, `follower_account_id`, `followee_account_id`, `status` | FK → `auth.accounts.id` |
| `users.blocks` | الحظر | `id`, `blocker_account_id`, `blocked_account_id` | FK → `auth.accounts.id` |
| `users.roles` | الأدوار (المنتج) | `id`, `code`, `name`, `description` | |
| `users.account_roles` | أدوار الحساب | `account_id`, `role_id`, `granted_at`, `granted_by` | FK → `auth.accounts.id`, FK → `users.roles.id` |
| `users.devices` | الأجهزة المسجلة | `id`, `account_id`, `platform`, `push_token`, `last_seen_at` | FK → `auth.accounts.id` |
| `users.voice_verification` | التحقق الصوتي | `id`, `account_id`, `voiceprint`, `status`, `challenge_phrase`, `verified_at`, `last_verification_attempt`, `attempts` | FK → `auth.accounts.id` |

---

## 4. وحدة الكتب (`books`)

| الجدول | الوصف | الأعمدة الرئيسية | المفاتيح الخارجية |
|--------|------|------------------|-------------------|
| `books.books` | الكتب | `id`, `title`, `subtitle`, `slug`, `description`, `isbn`, `language_id`, `translation_group_id`, `cover_file_id`, `total_pages`, `publication_date`, `publisher`, `status`, `published_at`, `view_count`, `average_rating` | FK → `shared.languages.code`, FK → `shared.files.id` |
| `books.authors` | المؤلفون | `id`, `name`, `bio`, `photo_file_id`, `linked_account_id` | FK → `shared.files.id`, FK → `auth.accounts.id` |
| `books.book_authors` | ربط الكتاب بالمؤلفين | `book_id`, `author_id`, `role` | FK → `books.books.id`, FK → `books.authors.id` |
| `books.categories` | فئات الكتب | `id`, `parent_category_id`, `name`, `slug` | |
| `books.book_categories` | ربط الكتاب بالفئات | `book_id`, `category_id` | FK → `books.books.id`, FK → `books.categories.id` |
| `books.chapters` | فصول الكتاب | `id`, `book_id`, `chapter_number`, `title`, `content`, `word_count` | FK → `books.books.id` |
| `books.book_files` | ملفات الكتاب | `id`, `book_id`, `format`, `file_id` | FK → `books.books.id`, FK → `shared.files.id` |
| `books.reading_progress` | تقدم القراءة | `id`, `account_id`, `book_id`, `current_position`, `percent_complete`, `last_read_at`, `completed_at` | FK → `auth.accounts.id`, FK → `books.books.id` |
| `books.bookmarks` | الإشارات المرجعية | `id`, `account_id`, `book_id`, `chapter_id`, `position`, `label` | FK → `auth.accounts.id`, FK → `books.books.id`, FK → `books.chapters.id` |
| `books.highlights` | التحديدات | `id`, `account_id`, `book_id`, `chapter_id`, `position`, `selected_text`, `color` | FK → `auth.accounts.id`, FK → `books.books.id`, FK → `books.chapters.id` |
| `books.notes` | الملاحظات | `id`, `account_id`, `book_id`, `chapter_id`, `position`, `body` | FK → `auth.accounts.id`, FK → `books.books.id`, FK → `books.chapters.id` |
| `books.reviews` | المراجعات | `id`, `account_id`, `book_id`, `rating`, `body`, `status` | FK → `auth.accounts.id`, FK → `books.books.id` |
| `books.book_likes` | الإعجابات | `account_id`, `book_id` | FK → `auth.accounts.id`, FK → `books.books.id` |

---

## 5. وحدة المقالات (`articles`)

| الجدول | الوصف | الأعمدة الرئيسية | المفاتيح الخارجية |
|--------|------|------------------|-------------------|
| `articles.articles` | المقالات | `id`, `author_account_id`, `title`, `slug`, `body`, `excerpt`, `cover_file_id`, `language_id`, `translation_group_id`, `status`, `published_at`, `view_count`, `reading_time_minutes` | FK → `auth.accounts.id`, FK → `shared.files.id` |
| `articles.categories` | فئات المقالات | `id`, `parent_category_id`, `name`, `slug` | |
| `articles.tags` | وسوم المقالات | `id`, `name`, `slug` | |
| `articles.article_tags` | ربط المقالات بالوسوم | `article_id`, `tag_id` | FK → `articles.articles.id`, FK → `articles.tags.id` |
| `articles.comments` (في `shared.comments`) | التعليقات | `id`, `article_id`, `account_id`, `parent_comment_id`, `body`, `status` | FK → `articles.articles.id`, FK → `auth.accounts.id` |
| `articles.likes` | الإعجابات | `account_id`, `article_id` | FK → `auth.accounts.id`, FK → `articles.articles.id` |
| `articles.bookmarks` | الإشارات المرجعية | `account_id`, `article_id`, `deleted_at` | FK → `auth.accounts.id`, FK → `articles.articles.id` |

---

## 6. وحدة البودكاست (`podcasts`)

| الجدول | الوصف | الأعمدة الرئيسية | المفاتيح الخارجية |
|--------|------|------------------|-------------------|
| `podcasts.shows` | البرامج | `id`, `title`, `description`, `cover_file_id`, `host_account_id`, `language_id`, `status` | FK → `shared.files.id`, FK → `auth.accounts.id` |
| `podcasts.episodes` | الحلقات | `id`, `show_id`, `episode_number`, `title`, `audio_file_id`, `duration_seconds`, `transcript`, `publish_at` | FK → `podcasts.shows.id`, FK → `shared.files.id` |
| `podcasts.subscriptions` | الاشتراكات في البرامج | `account_id`, `show_id` | FK → `auth.accounts.id`, FK → `podcasts.shows.id` |
| `podcasts.play_progress` | تقدم الاستماع | `id`, `account_id`, `episode_id`, `position_seconds`, `completed` | FK → `auth.accounts.id`, FK → `podcasts.episodes.id` |
| `podcasts.comments` | التعليقات (في `shared.comments`) | `id`, `episode_id`, `account_id`, `parent_comment_id`, `body`, `status` | FK → `podcasts.episodes.id`, FK → `auth.accounts.id` |

---

## 7. وحدة غرف القراءة (`reading_rooms`)

| الجدول | الوصف | الأعمدة الرئيسية | المفاتيح الخارجية |
|--------|------|------------------|-------------------|
| `reading_rooms.rooms` | الغرف | `id`, `title`, `description`, `owner_account_id`, `book_id`, `article_id`, `visibility`, `status`, `max_members`, `starts_at`, `ends_at` | FK → `auth.accounts.id`, FK → `books.books.id`, FK → `articles.articles.id` |
| `reading_rooms.members` | الأعضاء | `id`, `room_id`, `account_id`, `role`, `status`, `joined_at` | FK → `reading_rooms.rooms.id`, FK → `auth.accounts.id` |
| `reading_rooms.messages` | الرسائل | `id`, `room_id`, `account_id`, `content`, `message_type`, `created_at` | FK → `reading_rooms.rooms.id`, FK → `auth.accounts.id` |
| `reading_rooms.sessions` | الجلسات المجدولة | `id`, `room_id`, `scheduled_start_at`, `scheduled_end_at`, `timezone_at_creation`, `status` | FK → `reading_rooms.rooms.id` |
| `reading_rooms.invitations` | الدعوات | `id`, `room_id`, `inviter_account_id`, `invitee_account_id`, `status`, `expires_at` | FK → `reading_rooms.rooms.id`, FK → `auth.accounts.id` |

---

## 8. وحدة الذكاء الاصطناعي (`ai`)

| الجدول | الوصف | الأعمدة الرئيسية | المفاتيح الخارجية |
|--------|------|------------------|-------------------|
| `ai.assistants` | المساعدون | `id`, `name`, `description`, `model_name`, `system_prompt`, `config`, `is_active` | |
| `ai.conversations` | المحادثات | `id`, `account_id`, `assistant_id`, `title`, `context`, `status`, `last_message_at` | FK → `auth.accounts.id`, FK → `ai.assistants.id` |
| `ai.messages` | الرسائل | `id`, `conversation_id`, `role`, `content`, `tokens_used`, `model_used`, `created_at` | FK → `ai.conversations.id` |
| `ai.embeddings` | التضمينات | `id`, `source_type`, `source_id`, `embedding` (vector(1536)), `model` | |
| `ai.generated_content` | المحتوى المُنشأ | `id`, `source_type`, `source_id`, `kind`, `target_language_id`, `content`, `source_version_hash` | |
| `ai.usage_logs` | سجلات الاستخدام | `id`, `account_id`, `conversation_id`, `tokens_used`, `cost_amount`, `cost_currency`, `request_type`, `created_at` | FK → `auth.accounts.id` |
| `ai.feedback` | التقييمات | `id`, `message_id`, `account_id`, `rating`, `comment`, `created_at` | FK → `ai.messages.id`, FK → `auth.accounts.id` |

---

## 9. وحدة غابة المعرفة (`forest` و `knowledge_forest` و `achievements` و `leaderboards`)

| الجدول | الوصف | الأعمدة الرئيسية | المفاتيح الخارجية |
|--------|------|------------------|-------------------|
| `forest.trees` | الأشجار | `id`, `account_id`, `topic_node_id`, `growth_stage`, `knowledge_invested`, `planted_at` | FK → `auth.accounts.id`, FK → `forest.nodes.id` |
| `forest.nodes` | العقد (الموضوعات) | `id`, `parent_node_id`, `name`, `slug`, `description` | |
| `forest.node_progress` | تقدم العقدة | `id`, `account_id`, `node_id`, `mastery_level`, `knowledge_score_earned` | FK → `auth.accounts.id`, FK → `forest.nodes.id` |
| `knowledge_forest.ledger` | دفتر أستاذ نقاط المعرفة | `id`, `account_id`, `amount`, `source_type`, `source_id`, `reason`, `created_at` | FK → `auth.accounts.id` |
| `knowledge_forest.milestones` | المعالم | `level_number`, `knowledge_score_required`, `title` | |
| `achievements.achievements` | تعريفات الإنجازات | `id`, `code`, `name`, `description`, `icon_file_id`, `criteria_type`, `criteria_config`, `knowledge_score_reward` | FK → `shared.files.id` |
| `achievements.account_achievements` | إنجازات الحساب | `account_id`, `achievement_id`, `earned_at`, `progress`, `deleted_at` | FK → `auth.accounts.id`, FK → `achievements.achievements.id` |
| `leaderboards.leaderboards` | تعريفات لوحات المتصدرين | `id`, `type`, `period`, `scope` | |
| `leaderboards.entries` | إدخالات لوحة المتصدرين | `id`, `leaderboard_id`, `account_id`, `rank`, `score`, `period_start`, `period_end` | FK → `leaderboards.leaderboards.id`, FK → `auth.accounts.id` |

---

## 10. وحدة المسابقات (`tournaments`)

| الجدول | الوصف | الأعمدة الرئيسية | المفاتيح الخارجية |
|--------|------|------------------|-------------------|
| `tournaments.tournaments` | البطولات | `id`, `title`, `description`, `type`, `status`, `rules`, `prize_pool_amount`, `prize_pool_currency`, `registration_starts_at`, `registration_ends_at`, `starts_at`, `ends_at` | |
| `tournaments.rounds` | الجولات | `id`, `tournament_id`, `round_number`, `name`, `starts_at`, `ends_at` | FK → `tournaments.tournaments.id` |
| `tournaments.participants` | المشاركون | `id`, `tournament_id`, `account_id`, `seed`, `status` | FK → `tournaments.tournaments.id`, FK → `auth.accounts.id` |
| `tournaments.matches` | المباريات | `id`, `round_id`, `participant_a_id`, `participant_b_id`, `score_a`, `score_b`, `status`, `started_at`, `ended_at` | FK → `tournaments.rounds.id`, FK → `tournaments.participants.id` |
| `tournaments.results` | النتائج النهائية | `id`, `tournament_id`, `account_id`, `final_rank`, `final_score`, `xp_awarded`, `deleted_at` | FK → `tournaments.tournaments.id`, FK → `auth.accounts.id` |

---

## 11. وحدة المواسم (`seasons`)

| الجدول | الوصف | الأعمدة الرئيسية | المفاتيح الخارجية |
|--------|------|------------------|-------------------|
| `seasons.seasons` | المواسم | `id`, `name`, `description`, `start_date`, `end_date`, `status`, `theme_config` | |
| `seasons.manifests` | بيانات الموسم | `id`, `season_id`, `content_id`, `content_type`, `ordering_index`, `is_featured` | FK → `seasons.seasons.id` |
| `seasons.learning_continuity` | استمرارية التعلم | `id`, `account_id`, `season_id`, `current_streak`, `longest_streak`, `last_activity_at`, `total_activities` | FK → `auth.accounts.id`, FK → `seasons.seasons.id` |
| `seasons.freeze_tokens` | رموز التجميد | `id`, `account_id`, `season_id`, `used_at`, `reason`, `days_covered` | FK → `auth.accounts.id`, FK → `seasons.seasons.id` |

---

## 12. وحدة الإشعارات (`notifications`)

| الجدول | الوصف | الأعمدة الرئيسية | المفاتيح الخارجية |
|--------|------|------------------|-------------------|
| `notifications.templates` | قوالب الإشعارات | `id`, `code`, `channel`, `subject_template`, `body_template`, `language_id` | FK → `shared.languages.code` |
| `notifications.notifications` | الإشعارات | `id`, `account_id`, `type`, `payload`, `channel`, `status`, `sent_at`, `read_at` | FK → `auth.accounts.id` |
| `notifications.preferences` | تفضيلات الإشعارات | `account_id`, `channel`, `type`, `enabled` | FK → `auth.accounts.id` |
| `notifications.delivery_logs` | سجلات التسليم | `id`, `notification_id`, `channel`, `provider`, `status`, `error`, `attempted_at` | FK → `notifications.notifications.id` |
| `notifications.device_tokens` | رموز الأجهزة | `id`, `account_id`, `platform`, `token` | FK → `auth.accounts.id` |

---

## 13. وحدة المدفوعات (`payments`)

| الجدول | الوصف | الأعمدة الرئيسية | المفاتيح الخارجية |
|--------|------|------------------|-------------------|
| `payments.customers` | العملاء | `id`, `account_id`, `provider`, `provider_customer_id` | FK → `auth.accounts.id` |
| `payments.payment_methods` | طرق الدفع | `id`, `customer_id`, `provider_payment_method_id`, `type`, `last4`, `brand`, `expiry_month`, `expiry_year`, `is_default` | FK → `payments.customers.id` |
| `payments.plans` | خطط الاشتراك | `id`, `code`, `name`, `price_amount`, `price_currency`, `billing_interval`, `features` | |
| `payments.subscriptions` | الاشتراكات | `id`, `account_id`, `plan_id`, `status`, `current_period_start`, `current_period_end`, `cancel_at`, `cancelled_at` | FK → `auth.accounts.id`, FK → `payments.plans.id` |
| `payments.invoices` | الفواتير | `id`, `subscription_id`, `amount`, `currency`, `status`, `due_date`, `paid_at` | FK → `payments.subscriptions.id` |
| `payments.transactions` | المعاملات | `id`, `invoice_id`, `provider_transaction_id`, `amount`, `currency`, `type`, `status` | FK → `payments.invoices.id` |
| `payments.refunds` | المبالغ المستردة | `id`, `transaction_id`, `amount`, `reason`, `status` | FK → `payments.transactions.id` |
| `payments.promo_codes` | رموز الخصم | `id`, `code`, `discount_type`, `discount_value`, `max_redemptions`, `expires_at` | |
| `payments.promo_redemptions` | استخدامات الخصم | `id`, `promo_code_id`, `account_id`, `subscription_id` | FK → `payments.promo_codes.id`, FK → `auth.accounts.id`, FK → `payments.subscriptions.id` |
| `payments.creator_payouts` | مدفوعات المنشئين | `id`, `creator_account_id`, `content_type`, `content_id`, `amount`, `platform_fee_amount`, `net_amount`, `currency`, `source`, `status`, `paid_at` | FK → `auth.accounts.id` |

---

## 14. وحدة البحث (`search`)

| الجدول | الوصف | الأعمدة الرئيسية | المفاتيح الخارجية |
|--------|------|------------------|-------------------|
| `search.index_jobs` | وظائف الفهرسة | `id`, `entity_type`, `entity_id`, `action`, `status`, `attempted_at` | |
| `search.query_logs` | سجلات الاستعلام | `id`, `account_id`, `query_text`, `filters`, `result_count`, `created_at` | FK → `auth.accounts.id` |
| `search.saved_searches` | عمليات بحث محفوظة | `id`, `account_id`, `query`, `filters`, `notify_on_new_results` | FK → `auth.accounts.id` |
| `search.synonyms` | المرادفات | `id`, `term`, `synonym`, `language_id` | FK → `shared.languages.code` |

---

## 15. وحدة الإدارة (`admin`)

| الجدول | الوصف | الأعمدة الرئيسية | المفاتيح الخارجية |
|--------|------|------------------|-------------------|
| `admin.roles` | أدوار الإدارة | `id`, `code`, `name` | |
| `admin.permissions` | أذونات الإدارة | `id`, `code`, `description` | |
| `admin.role_permissions` | أذونات الأدوار | `role_id`, `permission_id` | FK → `admin.roles.id`, FK → `admin.permissions.id` |
| `admin.admin_account_roles` | أدوار حسابات الإدارة | `account_id`, `role_id`, `granted_by`, `granted_at` | FK → `auth.accounts.id`, FK → `admin.roles.id` |
| `admin.audit_log` | سجل تدقيق الإدارة | `id`, `admin_account_id`, `action`, `target_entity_type`, `target_entity_id`, `metadata`, `created_at` | FK → `auth.accounts.id` |
| `admin.feature_flags` | علامات الميزات | `id`, `key`, `description`, `is_enabled`, `rollout_percentage`, `rules` | |
| `admin.system_settings` | إعدادات النظام | `key`, `value`, `description` | |
| `admin.moderation_queue` | قائمة انتظار الإشراف | `id`, `entity_type`, `entity_id`, `reason`, `status`, `reviewed_by`, `reviewed_at` | FK → `auth.accounts.id` |
| `admin.reports` | التقارير | `id`, `entity_type`, `entity_id`, `reporter_account_id`, `reason`, `details`, `status` | FK → `auth.accounts.id` |

---

## 16. وحدة الذكاء التعليمي (`ei`)

| الجدول | الوصف | الأعمدة الرئيسية | المفاتيح الخارجية |
|--------|------|------------------|-------------------|
| `ei.metrics` | المقاييس التعليمية | `id`, `account_id`, `metric_type`, `value`, `unit`, `period_start`, `period_end`, `data_source` | FK → `auth.accounts.id` |
| `ei.kpis` | مؤشرات الأداء الرئيسية | `id`, `kpi_type`, `value`, `dimension`, `period_start`, `period_end` | |
| `ei.insights` | الرؤى التعليمية | `id`, `account_id`, `insight_type`, `title`, `description`, `confidence`, `supporting_metrics`, `generated_at`, `dismissed_at` | FK → `auth.accounts.id` |
| `ei.reflections` | التأملات التعليمية | `id`, `account_id`, `period_start`, `period_end`, `reflection_text`, `ai_summary`, `prompts` | FK → `auth.accounts.id` |
| `ei.historical_snapshots` | اللقطات التاريخية | `id`, `snapshot_type`, `snapshot_date`, `account_id`, `data` | FK → `auth.accounts.id` |

---

## 17. وحدة إنشاء المحتوى (`content_creation`)

| الجدول | الوصف | الأعمدة الرئيسية | المفاتيح الخارجية |
|--------|------|------------------|-------------------|
| `content_creation.creations` | الإبداعات | `id`, `account_id`, `content_type_id`, `title`, `description`, `status`, `source_book_id`, `source_article_id`, `published_at`, `version`, `metadata` | FK → `auth.accounts.id`, FK → `content_creation.types.id`, FK → `books.books.id`, FK → `articles.articles.id` |
| `content_creation.registry` | سجل أنواع المحتوى | `id`, `type_code`, `type_name`, `handler_module`, `is_enabled`, `config_schema` | |
| `content_creation.types` | أنواع المحتوى | `id`, `type_code`, `display_name`, `description`, `allowed_effects`, `max_effects_per_segment`, `is_searchable` | FK → `content_creation.registry.type_code` |

---

## 18. وحدة القراءة الصوتية (`voice_reading`)

| الجدول | الوصف | الأعمدة الرئيسية | المفاتيح الخارجية |
|--------|------|------------------|-------------------|
| `voice_reading.recordings` | التسجيلات | `id`, `creation_id`, `account_id`, `audio_file_id`, `duration_seconds`, `status`, `transcript_text`, `processing_metadata` | FK → `content_creation.creations.id`, FK → `auth.accounts.id`, FK → `shared.files.id` |
| `voice_reading.processing_jobs` | وظائف المعالجة | `id`, `recording_id`, `job_type`, `status`, `attempt_count`, `result` | FK → `voice_reading.recordings.id` |
| `voice_reading.waveforms` | موجات الصوت | `id`, `recording_id`, `waveform_data`, `sample_rate` | FK → `voice_reading.recordings.id` |
| `voice_reading.sync_data` | بيانات المزامنة | `id`, `recording_id`, `segment_index`, `start_ms`, `end_ms`, `text_start_char`, `text_end_char` | FK → `voice_reading.recordings.id` |

---

## 19. وحدة تحرير النص (`text_edit`)

| الجدول | الوصف | الأعمدة الرئيسية | المفاتيح الخارجية |
|--------|------|------------------|-------------------|
| `text_edit.edits` | التعديلات | `id`, `creation_id`, `account_id`, `status`, `version`, `validated_at` | FK → `content_creation.creations.id`, FK → `auth.accounts.id` |
| `text_edit.segments` | مقاطع النص | `id`, `edit_id`, `segment_index`, `start_ms`, `end_ms`, `text_start_char`, `text_end_char` | FK → `text_edit.edits.id` |
| `text_edit.effects` | التأثيرات | `id`, `segment_id`, `effect_type`, `start_ms`, `duration_ms`, `target`, `config` | FK → `text_edit.segments.id` |

---

## 20. وحدة الإعلانات (`advertisement`)

| الجدول | الوصف | الأعمدة الرئيسية | المفاتيح الخارجية |
|--------|------|------------------|-------------------|
| `advertisement.campaigns` | الحملات الإعلانية | `id`, `account_id`, `name`, `status`, `budget_amount`, `budget_currency`, `start_date`, `end_date`, `targeting_config`, `is_religious` | FK → `auth.accounts.id` |
| `advertisement.impressions` | مرات الظهور | `id`, `campaign_id`, `creation_id`, `account_id`, `completed`, `skipped_at_ms`, `ad_type`, `resumed_at` | FK → `advertisement.campaigns.id`, FK → `content_creation.creations.id`, FK → `auth.accounts.id` |
| `advertisement.placements` | المواضع | `id`, `campaign_id`, `placement_type`, `config` | FK → `advertisement.campaigns.id` |

---

## 21. وحدة تخزين المحتوى (`content_storage`)

| الجدول | الوصف | الأعمدة الرئيسية | المفاتيح الخارجية |
|--------|------|------------------|-------------------|
| `content_storage.blobs` | الكائنات الثنائية | `id`, `creation_id`, `storage_path`, `storage_class`, `size_bytes`, `checksum`, `lifecycle_stage` | FK → `content_creation.creations.id` |
| `content_storage.lifecycle_rules` | قواعد دورة الحياة | `id`, `stage_name`, `duration_days`, `transition_action`, `target_storage_class` | |

---

## 22. وحدة تحليلات المنشئ (`creator_analytics`)

| الجدول | الوصف | الأعمدة الرئيسية | المفاتيح الخارجية |
|--------|------|------------------|-------------------|
| `creator_analytics.daily_metrics` | المقاييس اليومية | `id`, `creation_id`, `account_id`, `metric_date`, `views`, `likes`, `shares`, `comments`, `revenue_amount`, `revenue_currency` | FK → `content_creation.creations.id`, FK → `auth.accounts.id` |
| `creator_analytics.creator_summaries` | ملخصات المنشئين | `id`, `account_id`, `period_start`, `period_end`, `total_creations`, `total_views`, `total_revenue`, `follower_count` | FK → `auth.accounts.id` |
| `creator_analytics.engagement_events` | أحداث التفاعل | `id`, `creation_id`, `account_id`, `event_type`, `event_timestamp`, `metadata` | FK → `content_creation.creations.id`, FK → `auth.accounts.id` |

---

## 23. وحدة إنجازات المنشئ (`creator_achievements`)

| الجدول | الوصف | الأعمدة الرئيسية | المفاتيح الخارجية |
|--------|------|------------------|-------------------|
| `creator_achievements.achievements` | إنجازات المنشئ | `id`, `code`, `name`, `description`, `criteria_type`, `criteria_config`, `icon_url` | |
| `creator_achievements.account_achievements` | إنجازات حساب المنشئ | `id`, `account_id`, `achievement_id`, `earned_at`, `progress_snapshot` | FK → `auth.accounts.id`, FK → `creator_achievements.achievements.id` |
| `creator_achievements.progress` | تقدم الإنجازات | `id`, `account_id`, `achievement_id`, `current_value`, `target_value`, `updated_at` | FK → `auth.accounts.id`, FK → `creator_achievements.achievements.id` |

---

## 24. وحدة خلاصة المجتمع (`community_feed`)

| الجدول | الوصف | الأعمدة الرئيسية | المفاتيح الخارجية |
|--------|------|------------------|-------------------|
| `community_feed.items` | عناصر الخلاصة | `id`, `creation_id`, `account_id`, `feed_type`, `score`, `published_at` | FK → `content_creation.creations.id`, FK → `auth.accounts.id` |
| `community_feed.subscriptions` | الاشتراكات | `id`, `account_id`, `feed_type`, `last_seen_at`, `cursor` | FK → `auth.accounts.id` |

---

## 25. وحدة محرك المزامنة (`synchronization_engine`)

| الجدول | الوصف | الأعمدة الرئيسية | المفاتيح الخارجية |
|--------|------|------------------|-------------------|
| `synchronization_engine.sync_sessions` | جلسات المزامنة | `id`, `account_id`, `device_id`, `started_at`, `completed_at`, `status`, `changes_count` | FK → `auth.accounts.id` |
| `synchronization_engine.conflicts` | التعارضات | `id`, `session_id`, `creation_id`, `field_path`, `server_value`, `client_value`, `resolution`, `resolved_at` | FK → `synchronization_engine.sync_sessions.id`, FK → `content_creation.creations.id` |
| `synchronization_engine.device_states` | حالات الأجهزة | `id`, `account_id`, `device_id`, `last_sync_at`, `client_version` | FK → `auth.accounts.id` |

---

## 26. وحدة طلبات الناشر (`publisher_applications`)

| الجدول | الوصف | الأعمدة الرئيسية | المفاتيح الخارجية |
|--------|------|------------------|-------------------|
| `publisher_applications.applications` | طلبات الناشرين | `id`, `account_id`, `status`, `credentials`, `reviewed_by`, `reviewed_at`, `decision_reason`, `submitted_at` | FK → `auth.accounts.id`, FK → `auth.accounts.id` (reviewed_by) |

---

## أنواع البيانات المعدودة (Enums)

يتم تعريفها في قاعدة البيانات باستخدام `CREATE TYPE ... AS ENUM`:

```sql
-- من auth
CREATE TYPE auth_account_status AS ENUM ('pending_verification','active','suspended','banned','deactivated');
CREATE TYPE auth_oauth_provider AS ENUM ('google','apple','facebook','x');
CREATE TYPE auth_login_result AS ENUM ('success','bad_password','account_locked','mfa_required','mfa_failed','account_suspended');

-- من users
CREATE TYPE users_gender AS ENUM ('male','female','unspecified');
CREATE TYPE users_follow_status AS ENUM ('active','pending');
CREATE TYPE users_device_platform AS ENUM ('ios','android','web');
CREATE TYPE users_voice_verification_status AS ENUM ('unverified','pending','verified','failed');

-- من books
CREATE TYPE books_status AS ENUM ('draft','in_review','published','unpublished','archived');
CREATE TYPE books_file_format AS ENUM ('epub','pdf','audio');
CREATE TYPE books_review_status AS ENUM ('visible','flagged','removed');

-- من articles
CREATE TYPE articles_status AS ENUM ('draft','in_review','published','unpublished','archived');
CREATE TYPE articles_comment_status AS ENUM ('visible','flagged','removed');

-- من podcasts
CREATE TYPE podcasts_show_status AS ENUM ('draft','published','unpublished','archived');

-- من reading_rooms
CREATE TYPE reading_rooms_visibility AS ENUM ('public','private','invite_only');
CREATE TYPE reading_rooms_status AS ENUM ('scheduled','active','ended','cancelled');
CREATE TYPE reading_rooms_member_role AS ENUM ('owner','moderator','member');
CREATE TYPE reading_rooms_member_status AS ENUM ('active','removed','left');

-- من ai
CREATE TYPE ai_conversation_status AS ENUM ('active','archived');
CREATE TYPE ai_message_role AS ENUM ('user','assistant','system','tool');
CREATE TYPE ai_embedding_source_type AS ENUM ('book_chapter','article','podcast_transcript','forest_node');

-- من forest
CREATE TYPE forest_growth_stage AS ENUM ('seed','sprout','sapling','tree','ancient_tree');
CREATE TYPE knowledge_score_source_type AS ENUM ('book_progress','article_read','podcast_listen','reading_room','ai_session','tournament','achievement','manual_admin_grant');
CREATE TYPE achievements_criteria_type AS ENUM ('xp_threshold','count_threshold','streak','manual');
CREATE TYPE leaderboards_period AS ENUM ('daily','weekly','monthly','all_time');
CREATE TYPE leaderboards_scope AS ENUM ('global','country','friends');

-- من tournaments
CREATE TYPE tournaments_status AS ENUM ('draft','registration_open','in_progress','completed','cancelled');
CREATE TYPE tournaments_type AS ENUM ('knockout','round_robin','leaderboard_based');
CREATE TYPE tournaments_participant_status AS ENUM ('registered','active','eliminated','withdrawn');
CREATE TYPE tournaments_match_status AS ENUM ('scheduled','in_progress','completed','cancelled','forfeited');

-- من notifications
CREATE TYPE notifications_channel AS ENUM ('push','email','in_app','sms');
CREATE TYPE notifications_status AS ENUM ('pending','sent','delivered','failed','read');

-- من payments
CREATE TYPE payments_subscription_status AS ENUM ('trialing','active','past_due','cancelled','expired');
CREATE TYPE payments_invoice_status AS ENUM ('draft','open','paid','void','uncollectible');
CREATE TYPE payments_transaction_status AS ENUM ('pending','succeeded','failed','refunded');
CREATE TYPE payments_transaction_type AS ENUM ('charge','refund','adjustment');

-- من admin
CREATE TYPE admin_moderation_status AS ENUM ('pending','approved','rejected','escalated');
CREATE TYPE admin_report_reason AS ENUM ('spam','harassment','copyright','inappropriate_content','other');

-- من ei
CREATE TYPE ei_metric_type AS ENUM ('knowledge_growth','reading_diversity','learning_consistency','engagement_depth','completion_rate');
CREATE TYPE ei_kpi_type AS ENUM ('weekly_active_learners','monthly_knowledge_growth','average_completion_rate','retention_rate');
CREATE TYPE ei_insight_type AS ENUM ('strength_area','growth_opportunity','learning_pattern','recommendation');
CREATE TYPE ei_snapshot_type AS ENUM ('daily','weekly','monthly');

-- من content_creation
CREATE TYPE content_creation_status AS ENUM ('draft','processing','moderation','published','updated','archived');

-- من voice_reading
CREATE TYPE voice_reading_recording_status AS ENUM ('pending','processing','ready','failed','archived');
CREATE TYPE voice_reading_job_type AS ENUM ('transcription','noise_reduction','format_conversion');
CREATE TYPE voice_reading_job_status AS ENUM ('queued','processing','completed','failed');

-- من text_edit
CREATE TYPE text_edit_status AS ENUM ('draft','in_review','approved','rejected');
CREATE TYPE text_edit_effect_type AS ENUM ('highlight','bold','italic','underline','color_change','font_change');

-- من advertisement
CREATE TYPE advertisement_campaign_status AS ENUM ('draft','active','paused','completed','cancelled');
CREATE TYPE advertisement_ad_type AS ENUM ('preroll','midroll','postroll','banner','sponsored_content');
CREATE TYPE advertisement_placement_type AS ENUM ('in_content','sidebar','feed','overlay');

-- من content_storage
CREATE TYPE content_storage_class AS ENUM ('hot','warm','cold','archive');
CREATE TYPE content_storage_lifecycle_stage AS ENUM ('uploading','active','pending_transition','transferred','deleted');

-- من creator_analytics
CREATE TYPE creator_analytics_event_type AS ENUM ('view','like','share','comment','follow','unfollow','revenue');

-- من creator_achievements
CREATE TYPE creator_achievements_criteria_type AS ENUM ('creation_count','follower_milestone','engagement_threshold','quality_streak','revenue_milestone','community_contribution');

-- من community_feed
CREATE TYPE community_feed_feed_type AS ENUM ('following','trending','recommended','newest');

-- من synchronization_engine
CREATE TYPE synchronization_engine_sync_status AS ENUM ('pending','in_progress','completed','failed');
CREATE TYPE synchronization_engine_conflict_resolution AS ENUM ('client_wins','server_wins','merge');

-- من seasons
CREATE TYPE seasons_status AS ENUM ('upcoming','active','completed');

-- من publisher_applications
CREATE TYPE publisher_applications_status AS ENUM ('not_applied','submitted','under_review','approved','suspended','revoked');
```

---

## ملخص المفاتيح الخارجية الرئيسية

| الجدول | العمود | يشير إلى |
|--------|--------|----------|
| جميع الجداول | `account_id` | `auth.accounts.id` |
| جميع الجداول | `file_id` | `shared.files.id` |
| جميع الجداول | `language_id` | `shared.languages.code` |
| `books.books` | `translation_group_id` | `books.books.id` |
| `books.chapters` | `book_id` | `books.books.id` |
| `books.reading_progress` | `book_id` | `books.books.id` |
| `articles.articles` | `author_account_id` | `auth.accounts.id` |
| `articles.comments` | `article_id` | `articles.articles.id` |
| `podcasts.episodes` | `show_id` | `podcasts.shows.id` |
| `reading_rooms.members` | `room_id` | `reading_rooms.rooms.id` |
| `ai.conversations` | `assistant_id` | `ai.assistants.id` |
| `tournaments.participants` | `tournament_id` | `tournaments.tournaments.id` |
| `payments.subscriptions` | `plan_id` | `payments.plans.id` |

---

## ملخص الفهارس الهامة

| الجدول | الفهرس | النوع |
|--------|--------|-------|
| `auth.accounts` | `uq_accounts_email_active` | فهرس فريد جزئي (WHERE deleted_at IS NULL) |
| `users.profiles` | `uq_profiles_username_active` | فهرس فريد جزئي |
| `books.books` | `uq_books_slug_active` | فهرس فريد جزئي |
| `books.reading_progress` | `uq_reading_progress_account_book` | فهرس فريد |
| `knowledge_forest.ledger` | `idx_ledger_account_id_created_at` | فهرس مركب |
| `notifications.notifications` | `idx_notifications_account_unread_partial` | فهرس جزئي |
| `ai.embeddings` | `idx_embeddings_vector` | فهرس HNSW (pgvector) |
| `articles.comments` | `idx_comments_article_id_created_at` | فهرس مركب |
| `reading_rooms.messages` | `idx_messages_room_id_created_at` | فهرس مركب |

---

## ملخص التقسيم (Partitioning)

| الجدول | طريقة التقسيم | الملاحظات |
|--------|---------------|-----------|
| `auth.login_audit_log` | شهرياً | |
| `shared.audit_log` | شهرياً | |
| `shared.outbox_events` | شهرياً | |
| `ai.messages` | شهرياً | |
| `ai.usage_logs` | شهرياً | |
| `knowledge_forest.ledger` | شهرياً | |
| `notifications.notifications` | شهرياً | |
| `reading_rooms.messages` | ربع سنوي | |
| `search.index_jobs` | أسبوعياً | |
| `admin.audit_log` | شهرياً | |

---

## ملخص أنواع البيانات المخصصة

| النوع | الأعمدة المستخدمة |
|-------|-------------------|
| `vector(1536)` | `ai.embeddings.embedding` |
| `citext` | `auth.accounts.email`, `users.profiles.username`, `books.books.slug`, `articles.articles.slug` |
| `jsonb` | `ai.assistants.config`, `ai.conversations.context`, `tournaments.tournaments.rules`, `payments.plans.features`, `admin.feature_flags.rules` |
| `timestamptz` | جميع أعمدة الوقت |
| `uuid` | جميع المفاتيح الأساسية |