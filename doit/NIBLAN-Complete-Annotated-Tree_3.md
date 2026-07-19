# شجرة ملفات مشروع NIBLAN الكاملة (مُدقّقة ومُوحّدة)

## المنهجية

هذه الشجرة مبنية بثلاث طبقات فقط، بدون أي اختراع غير مُعلَّم:

1. **استخراج آلي مباشر** من كتل الشجرة الموجودة فعليًا في الوثائق 20 (`Project-Source-Tree`) و21 (`Extensions`) و25 (`Content-Creation-Source-Tree`) — كل ملف وتعليقه منقول حرفيًا كما ورد، بدون تدخل يدوي في الأسماء.
2. **بناء مُقاس على نمط موثّق** لأجزاء ذُكرت بالاسم في الوثائق لكن بلا تفصيل داخلي (8 موديولات + `creator_achievements`)، وموديول **`ei` (Educational Intelligence)** المبني بالكامل من الكيانات والخدمات الحرفية في وثيقة 18 وقسم 32 من وثيقة 2 — كل هذه العناصر معلّمة صراحة برمز ⚠ في نفس السطر.
3. **قرارات صريحة اتخذتها معايا** في هذا الحوار (مُلخّصة تحت) لحسم التعارضات (Next.js/Vite، التكرارات، موديول ei).

كل عنصر غير مسنود مباشرة بنص من الوثائق الأصلية معلّم بـ ⚠ مع توضيح مصدر القرار. أي حاجة اتشالت (تكرارات) أو لسه مفتوحة (تحتاج قرارك) موضّحة في القسم الأخير.

## القرارات المطبّقة بناءً على ردودك

| القرار | التطبيق في الشجرة |
|---|---|
| **الفرونت إند** | اتقسم فعليًا لتطبيقين منفصلين داخل Monorepo واحد: `apps/web` (Next.js App Router — كل الصفحات العامة/SEO + تجربة القارئ الكاملة) و`apps/creator-studio` (Vite SPA — كل أدوات إنشاء/إدارة المحتوى: التسجيل الصوتي، محرر التايم لاين، لوحة تحكم الناشر، التحليلات، النشر). أُضيف `packages/ui` (نظام التصميم المشترك) و`packages/types` (أنواع TypeScript مشتركة) و`packages/config` ليستوردهم التطبيقان معًا، بالإضافة لملفات Monorepo جذرية جديدة (`package.json` بـ workspaces، `turbo.json`). **تقسيم الملفات بين التطبيقين قرار مني بالتحليل** (استهلاك/اكتشاف ← web، إنتاج/تحرير ← creator-studio) — مذكور بالتفصيل في القسم الأخير، راجعه لو حابب تعديل حدود التقسيم. |
| **موديول ei** | أُضيف بالكامل: `apps/backend/internal/modules/ei/` (62 ملف) — مبني حرفيًا من الكيانات العشرة والخدمات الـ13 الموصوفة في وثيقة 18 §16-18، معلّم في السطر الأول بأنه **غير منفّذ حاليًا في الشجرة الفعلية**. |
| **moderation/moderator و recommendation/recommendations** | اتحذفت النسخ المكرّرة، واعتُمدت الأسماء الرسمية فقط من وثيقة 25: `moderator/` و`recommendation/`. |

---

## دليل الرموز المستخدمة في الشجرة

- **بدون علامة** = مستخرج حرفيًا من كتل الشجرة في الوثائق 20/21/25 (اسم الملف + التعليق كما هو).
- **⚠** = مبني بالقياس على النمط المعياري لباقي الموديولات (لعدم وجود تفصيل داخلي موثّق)، أو ملف/مجلد جديد نتج عن قرارات هذا الحوار (تقسيم الفرونت إند، أدوات Monorepo). التفاصيل داخل التعليق نفسه.

---

```text
NIBLAN/
├── apps/
│   ├── backend/
│   │   ├── internal/
│   │   │   ├── modules/
│   │   │   │   ├── auth/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── account.go  # Account aggregate root
│   │   │   │   │   │   ├── session.go  # Session entity
│   │   │   │   │   │   ├── oauth_identity.go  # OAuth identity value object
│   │   │   │   │   │   ├── mfa.go  # MFA value objects
│   │   │   │   │   │   ├── errors.go  # Auth-specific domain errors
│   │   │   │   │   │   └── events.go  # Domain events (user.registered, etc.)
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # AuthService interface
│   │   │   │   │   │   ├── service_impl.go  # AuthService implementation
│   │   │   │   │   │   ├── commands.go  # Command DTOs (Login, Register, etc.)
│   │   │   │   │   │   ├── queries.go  # Query DTOs (GetSession, etc.)
│   │   │   │   │   │   ├── repositories.go  # Repository interfaces
│   │   │   │   │   │   ├── token_service.go  # JWT token generation/validation
│   │   │   │   │   │   ├── session_service.go  # Session management
│   │   │   │   │   │   ├── mfa_service.go  # MFA verification
│   │   │   │   │   │   ├── oauth_service.go  # OAuth provider integration
│   │   │   │   │   │   ├── password_service.go  # Password hashing/verification
│   │   │   │   │   │   ├── rate_limit_service.go  # Login rate limiting
│   │   │   │   │   │   └── lockout_service.go  # Account lockout management
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── account_repo.go  # PostgreSQL implementation
│   │   │   │   │   │   │   ├── session_repo.go  # PostgreSQL + Redis implementation
│   │   │   │   │   │   │   └── oauth_repo.go  # OAuth identity repository
│   │   │   │   │   │   ├── cache/
│   │   │   │   │   │   │   ├── session_cache.go  # Redis session cache
│   │   │   │   │   │   │   └── token_cache.go  # Token blacklist cache
│   │   │   │   │   │   ├── hasher/
│   │   │   │   │   │   │   └── argon2id.go  # Password hashing
│   │   │   │   │   │   ├── jwt/
│   │   │   │   │   │   │   ├── signer.go  # JWT signing
│   │   │   │   │   │   │   └── verifier.go  # JWT verification
│   │   │   │   │   │   ├── oauth/
│   │   │   │   │   │   │   ├── google.go  # Google OAuth client
│   │   │   │   │   │   │   ├── apple.go  # Apple OAuth client
│   │   │   │   │   │   │   ├── facebook.go  # Facebook OAuth client
│   │   │   │   │   │   │   └── x.go  # X/Twitter OAuth client
│   │   │   │   │   │   ├── mfa/
│   │   │   │   │   │   │   ├── totp.go  # TOTP implementation
│   │   │   │   │   │   │   └── recovery.go  # Recovery codes
│   │   │   │   │   │   └── rate/
│   │   │   │   │   │       ├── limiter.go  # Rate limiting
│   │   │   │   │   │       └── lockout.go  # Account lockout
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── auth_handler.go  # HTTP handlers
│   │   │   │   │   │   │   ├── oauth_handler.go  # OAuth handlers
│   │   │   │   │   │   │   ├── mfa_handler.go  # MFA handlers
│   │   │   │   │   │   │   ├── session_handler.go  # Session management handlers
│   │   │   │   │   │   │   └── password_handler.go  # Password reset handlers
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── login_request.go
│   │   │   │   │   │   │   ├── login_response.go
│   │   │   │   │   │   │   ├── refresh_token_request.go
│   │   │   │   │   │   │   ├── register_request.go
│   │   │   │   │   │   │   ├── verify_email_request.go
│   │   │   │   │   │   │   ├── password_reset_request.go
│   │   │   │   │   │   │   ├── mfa_challenge_request.go
│   │   │   │   │   │   │   └── mfa_verify_request.go
│   │   │   │   │   │   ├── validators/
│   │   │   │   │   │   │   ├── login_validator.go
│   │   │   │   │   │   │   ├── register_validator.go
│   │   │   │   │   │   │   └── password_validator.go
│   │   │   │   │   │   └── routes.go  # Route registration
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   ├── account_suspended_consumer.go  # Consumes account.suspended event
│   │   │   │   │   │   └── subscription_consumer.go  # Consumes subscription.activated
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── session_cleanup_worker.go  # Session expiry sweep
│   │   │   │   │       ├── token_cleanup_worker.go  # Token cleanup
│   │   │   │   │       └── audit_worker.go  # Audit log processing
│   │   │   │   ├── users/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── profile.go  # Profile aggregate root
│   │   │   │   │   │   ├── follow.go  # Follow entity
│   │   │   │   │   │   ├── block.go  # Block entity
│   │   │   │   │   │   ├── device.go  # Device entity
│   │   │   │   │   │   ├── preference.go  # User preferences value object
│   │   │   │   │   │   ├── role.go  # Role entity (capability badges)
│   │   │   │   │   │   ├── account_role.go  # Account-role assignment
│   │   │   │   │   │   ├── errors.go  # User-specific errors
│   │   │   │   │   │   └── events.go  # Domain events
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # UserService interface
│   │   │   │   │   │   ├── service_impl.go  # UserService implementation
│   │   │   │   │   │   ├── profile_service.go  # Profile management
│   │   │   │   │   │   ├── social_service.go  # Follows/Blocks
│   │   │   │   │   │   ├── preference_service.go  # Preferences management
│   │   │   │   │   │   ├── device_service.go  # Device management
│   │   │   │   │   │   ├── role_service.go  # Role/capability management
│   │   │   │   │   │   ├── commands.go  # Command DTOs
│   │   │   │   │   │   ├── queries.go  # Query DTOs
│   │   │   │   │   │   └── repositories.go  # Repository interfaces
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── profile_repo.go  # PostgreSQL implementation
│   │   │   │   │   │   │   ├── follow_repo.go
│   │   │   │   │   │   │   ├── block_repo.go
│   │   │   │   │   │   │   ├── device_repo.go
│   │   │   │   │   │   │   ├── preference_repo.go
│   │   │   │   │   │   │   └── role_repo.go
│   │   │   │   │   │   ├── cache/
│   │   │   │   │   │   │   ├── profile_cache.go  # Redis profile cache
│   │   │   │   │   │   │   └── social_cache.go  # Social graph cache
│   │   │   │   │   │   └── search/
│   │   │   │   │   │       └── profile_index.go  # Profile search indexing
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── profile_handler.go
│   │   │   │   │   │   │   ├── social_handler.go
│   │   │   │   │   │   │   ├── preference_handler.go
│   │   │   │   │   │   │   └── device_handler.go
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── profile_request.go
│   │   │   │   │   │   │   ├── profile_response.go
│   │   │   │   │   │   │   ├── follow_request.go
│   │   │   │   │   │   │   ├── preference_request.go
│   │   │   │   │   │   │   └── device_request.go
│   │   │   │   │   │   ├── validators/
│   │   │   │   │   │   │   ├── profile_validator.go
│   │   │   │   │   │   │   └── username_validator.go
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   ├── user_registered_consumer.go  # Consumes user.registered
│   │   │   │   │   │   └── account_suspended_consumer.go  # Consumes account.suspended
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── device_cleanup_worker.go  # Clean stale devices
│   │   │   │   │       └── profile_sync_worker.go  # Sync profile changes to search
│   │   │   │   ├── posts/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── post.go  # Post aggregate root
│   │   │   │   │   │   ├── post_visibility.go  # Visibility (public/followers-only)
│   │   │   │   │   │   ├── post_media.go  # Media attachments
│   │   │   │   │   │   ├── post_comment.go  # Comments on posts
│   │   │   │   │   │   ├── post_like.go  # Likes on posts
│   │   │   │   │   │   ├── errors.go  # Post-specific errors
│   │   │   │   │   │   └── events.go  # Domain events (post.created, etc.)
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # PostService interface
│   │   │   │   │   │   ├── service_impl.go  # PostService implementation
│   │   │   │   │   │   ├── post_service.go  # Post CRUD
│   │   │   │   │   │   ├── visibility_service.go  # Visibility management
│   │   │   │   │   │   ├── comment_service.go  # Comments on posts
│   │   │   │   │   │   ├── like_service.go  # Likes on posts
│   │   │   │   │   │   ├── feed_service.go  # Profile feed generation
│   │   │   │   │   │   ├── commands.go  # Command DTOs
│   │   │   │   │   │   ├── queries.go  # Query DTOs
│   │   │   │   │   │   └── repositories.go  # Repository interfaces
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── post_repo.go
│   │   │   │   │   │   │   ├── comment_repo.go
│   │   │   │   │   │   │   ├── like_repo.go
│   │   │   │   │   │   │   └── media_repo.go
│   │   │   │   │   │   ├── cache/
│   │   │   │   │   │   │   └── feed_cache.go  # Profile feed cache
│   │   │   │   │   │   └── search/
│   │   │   │   │   │       └── post_index.go  # Post search indexing (profile-scoped)
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── post_handler.go
│   │   │   │   │   │   │   ├── comment_handler.go
│   │   │   │   │   │   │   ├── like_handler.go
│   │   │   │   │   │   │   └── feed_handler.go  # Profile feed endpoint
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── post_request.go
│   │   │   │   │   │   │   ├── post_response.go
│   │   │   │   │   │   │   ├── comment_request.go
│   │   │   │   │   │   │   └── feed_response.go
│   │   │   │   │   │   ├── validators/
│   │   │   │   │   │   │   ├── post_validator.go
│   │   │   │   │   │   │   └── comment_validator.go
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   ├── user_registered_consumer.go  # Create initial profile feed
│   │   │   │   │   │   └── account_suspended_consumer.go  # Hide posts on suspension
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── post_visibility_worker.go  # Update post visibility
│   │   │   │   │       └── post_cleanup_worker.go  # Clean deleted posts
│   │   │   │   ├── creator_profiles/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── publisher_profile.go  # Creator profile aggregate root
│   │   │   │   │   │   ├── publisher_analytics.go  # Creator analytics value object
│   │   │   │   │   │   ├── creator_tier.go  # Creator tier/status
│   │   │   │   │   │   ├── errors.go  # Creator-specific errors
│   │   │   │   │   │   └── events.go  # Domain events
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # CreatorProfileService interface
│   │   │   │   │   │   ├── service_impl.go  # Implementation
│   │   │   │   │   │   ├── analytics_service.go  # Creator analytics
│   │   │   │   │   │   ├── tier_service.go  # Creator tier management
│   │   │   │   │   │   ├── commands.go
│   │   │   │   │   │   ├── queries.go
│   │   │   │   │   │   └── repositories.go
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── creator_profile_repo.go
│   │   │   │   │   │   │   └── creator_analytics_repo.go
│   │   │   │   │   │   └── cache/
│   │   │   │   │   │       └── creator_cache.go
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── creator_handler.go
│   │   │   │   │   │   │   └── analytics_handler.go
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── creator_request.go
│   │   │   │   │   │   │   ├── creator_response.go
│   │   │   │   │   │   │   └── analytics_response.go
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   └── workers/
│   │   │   │   │       └── creator_analytics_worker.go  # Update creator analytics
│   │   │   │   ├── content_visibility/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── visibility.go  # Visibility aggregate root
│   │   │   │   │   │   ├── visibility_scope.go  # Scope (public/followers-only/private)
│   │   │   │   │   │   ├── errors.go
│   │   │   │   │   │   └── events.go
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # VisibilityService interface
│   │   │   │   │   │   ├── service_impl.go
│   │   │   │   │   │   ├── visibility_resolver.go  # Resolve visibility for requests
│   │   │   │   │   │   ├── commands.go
│   │   │   │   │   │   ├── queries.go
│   │   │   │   │   │   └── repositories.go
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   └── visibility_repo.go
│   │   │   │   │   │   └── cache/
│   │   │   │   │   │       └── visibility_cache.go
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   └── visibility_handler.go
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── visibility_request.go
│   │   │   │   │   │   │   └── visibility_response.go
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   └── consumers/
│   │   │   │   │       └── content_visibility_consumer.go
│   │   │   │   ├── content_permissions/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── permission.go  # Permission aggregate root
│   │   │   │   │   │   ├── permission_scope.go  # Scope definitions
│   │   │   │   │   │   ├── errors.go
│   │   │   │   │   │   └── events.go
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # PermissionService interface
│   │   │   │   │   │   ├── service_impl.go
│   │   │   │   │   │   ├── permission_evaluator.go  # Evaluate permissions
│   │   │   │   │   │   ├── commands.go
│   │   │   │   │   │   ├── queries.go
│   │   │   │   │   │   └── repositories.go
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   └── permission_repo.go
│   │   │   │   │   │   └── cache/
│   │   │   │   │   │       └── permission_cache.go
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   └── permission_handler.go
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── permission_request.go
│   │   │   │   │   │   │   └── permission_response.go
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   └── consumers/
│   │   │   │   │       └── permission_audit_consumer.go
│   │   │   │   ├── books/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── book.go  # Book aggregate root
│   │   │   │   │   │   ├── chapter.go  # Chapter entity
│   │   │   │   │   │   ├── author.go  # Author entity
│   │   │   │   │   │   ├── publisher.go  # Publisher entity (NEW)
│   │   │   │   │   │   ├── edition.go  # Edition entity (NEW)
│   │   │   │   │   │   ├── series.go  # Series/Collection entity (NEW)
│   │   │   │   │   │   ├── book_file.go  # Book file entity
│   │   │   │   │   │   ├── reading_progress.go  # ReadingProgress aggregate root
│   │   │   │   │   │   ├── reading_session.go  # Reading session entity (NEW)
│   │   │   │   │   │   ├── bookmark.go  # Bookmark entity
│   │   │   │   │   │   ├── highlight.go  # Highlight entity
│   │   │   │   │   │   ├── note.go  # Note entity
│   │   │   │   │   │   ├── review.go  # Review entity
│   │   │   │   │   │   ├── favorite.go  # Favorite entity (renamed from like)
│   │   │   │   │   │   ├── collection.go  # User collection entity (NEW)
│   │   │   │   │   │   ├── reading_list.go  # Reading list entity (NEW)
│   │   │   │   │   │   ├── reading_history.go  # Reading history entity (NEW)
│   │   │   │   │   │   ├── errors.go  # Book-specific errors
│   │   │   │   │   │   ├── events.go  # Domain events
│   │   │   │   │   │   ├── current_cursor.go  # موقع القراءة الحالي (Smart Reading، وثيقة 21 §5.2)
│   │   │   │   │   │   ├── sentence_state.go  # حالة الجملة (تأكيد/عدم تأكيد) - القراءة الصامتة
│   │   │   │   │   │   ├── timeline_trigger.go  # محفّز تشغيل التايم لاين أثناء القراءة
│   │   │   │   │   │   ├── voice_tracking.go  # تتبّع القراءة الصوتية
│   │   │   │   │   │   ├── speech_alignment.go  # محاذاة الكلام مع النص
│   │   │   │   │   │   ├── progress_engine.go  # محرك حساب تقدّم القراءة
│   │   │   │   │   │   └── reading_analytics.go  # تحليلات القراءة (على مستوى الجلسة)
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # BookService interface
│   │   │   │   │   │   ├── service_impl.go  # BookService implementation
│   │   │   │   │   │   ├── catalog_service.go  # Catalog management
│   │   │   │   │   │   ├── reading_service.go  # Reading progress
│   │   │   │   │   │   ├── reading_session_service.go  # Reading sessions (NEW)
│   │   │   │   │   │   ├── annotation_service.go  # Annotations
│   │   │   │   │   │   ├── review_service.go  # Reviews
│   │   │   │   │   │   ├── favorite_service.go  # Favorites (NEW)
│   │   │   │   │   │   ├── collection_service.go  # Collections (NEW)
│   │   │   │   │   │   ├── reading_list_service.go  # Reading lists (NEW)
│   │   │   │   │   │   ├── history_service.go  # Reading history (NEW)
│   │   │   │   │   │   ├── import_service.go  # Book imports (NEW)
│   │   │   │   │   │   ├── export_service.go  # Book exports (NEW)
│   │   │   │   │   │   ├── permission_service.go  # Permissions (NEW)
│   │   │   │   │   │   ├── moderation_service.go  # Moderation (NEW)
│   │   │   │   │   │   ├── analytics_service.go  # Analytics (NEW)
│   │   │   │   │   │   ├── commands.go
│   │   │   │   │   │   ├── queries.go
│   │   │   │   │   │   ├── repositories.go
│   │   │   │   │   │   ├── smart_reading_service.go  # الواجهة الرئيسية لتتبع القراءة الذكية (صوت + صامتة) - وثيقة 21
│   │   │   │   │   │   ├── voice_tracking_service.go  # إدارة وضع القراءة الصوتية - وثيقة 21
│   │   │   │   │   │   └── silent_reading_service.go  # إدارة وضع القراءة الصامتة - وثيقة 21
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── book_repo.go
│   │   │   │   │   │   │   ├── chapter_repo.go
│   │   │   │   │   │   │   ├── author_repo.go
│   │   │   │   │   │   │   ├── publisher_repo.go  # (NEW)
│   │   │   │   │   │   │   ├── edition_repo.go  # (NEW)
│   │   │   │   │   │   │   ├── series_repo.go  # (NEW)
│   │   │   │   │   │   │   ├── reading_progress_repo.go
│   │   │   │   │   │   │   ├── reading_session_repo.go  # (NEW)
│   │   │   │   │   │   │   ├── annotation_repo.go
│   │   │   │   │   │   │   ├── review_repo.go
│   │   │   │   │   │   │   ├── favorite_repo.go  # (NEW)
│   │   │   │   │   │   │   ├── collection_repo.go  # (NEW)
│   │   │   │   │   │   │   ├── reading_list_repo.go  # (NEW)
│   │   │   │   │   │   │   └── history_repo.go  # (NEW)
│   │   │   │   │   │   ├── cache/
│   │   │   │   │   │   │   ├── book_cache.go  # Redis cache for book metadata
│   │   │   │   │   │   │   ├── reading_cache.go  # Reading progress cache
│   │   │   │   │   │   │   └── catalog_cache.go  # Catalog cache
│   │   │   │   │   │   ├── parser/
│   │   │   │   │   │   │   ├── epub_parser.go  # EPUB ingestion
│   │   │   │   │   │   │   ├── pdf_parser.go  # PDF ingestion
│   │   │   │   │   │   │   └── mobi_parser.go  # MOBI ingestion
│   │   │   │   │   │   ├── storage/
│   │   │   │   │   │   │   └── book_storage.go  # Book file storage
│   │   │   │   │   │   └── search/
│   │   │   │   │   │       └── book_index.go  # Book search indexing
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── book_handler.go
│   │   │   │   │   │   │   ├── catalog_handler.go  # (NEW)
│   │   │   │   │   │   │   ├── reading_handler.go
│   │   │   │   │   │   │   ├── reading_session_handler.go  # (NEW)
│   │   │   │   │   │   │   ├── annotation_handler.go
│   │   │   │   │   │   │   ├── review_handler.go
│   │   │   │   │   │   │   ├── favorite_handler.go  # (NEW)
│   │   │   │   │   │   │   ├── collection_handler.go  # (NEW)
│   │   │   │   │   │   │   ├── reading_list_handler.go  # (NEW)
│   │   │   │   │   │   │   ├── import_handler.go  # (NEW)
│   │   │   │   │   │   │   └── history_handler.go  # (NEW)
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── book_request.go
│   │   │   │   │   │   │   ├── book_response.go
│   │   │   │   │   │   │   ├── reading_progress_request.go
│   │   │   │   │   │   │   ├── reading_session_request.go  # (NEW)
│   │   │   │   │   │   │   ├── highlight_request.go
│   │   │   │   │   │   │   ├── review_request.go
│   │   │   │   │   │   │   ├── favorite_request.go  # (NEW)
│   │   │   │   │   │   │   ├── collection_request.go  # (NEW)
│   │   │   │   │   │   │   └── history_response.go  # (NEW)
│   │   │   │   │   │   ├── validators/
│   │   │   │   │   │   │   ├── book_validator.go
│   │   │   │   │   │   │   └── reading_validator.go
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   ├── content_visibility_consumer.go  # Visibility changes
│   │   │   │   │   │   └── permission_consumer.go  # Permission changes
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── book_parser_worker.go  # Consumes upload-complete webhook
│   │   │   │   │       ├── trending_books_worker.go  # Updates mv_trending_books
│   │   │   │   │       ├── reading_analytics_worker.go  # Reading analytics
│   │   │   │   │       ├── reading_session_worker.go  # Session processing
│   │   │   │   │       └── history_compaction_worker.go  # History compaction
│   │   │   │   ├── articles/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── article.go  # Article aggregate root
│   │   │   │   │   │   ├── article_version.go  # Article version entity (NEW)
│   │   │   │   │   │   ├── comment.go  # Comment entity
│   │   │   │   │   │   ├── tag.go  # Tag entity
│   │   │   │   │   │   ├── category.go  # Category entity
│   │   │   │   │   │   ├── citation.go  # Citation entity (NEW)
│   │   │   │   │   │   ├── reference.go  # Reference entity (NEW)
│   │   │   │   │   │   ├── publication.go  # Publication entity (NEW)
│   │   │   │   │   │   ├── errors.go
│   │   │   │   │   │   └── events.go  # article.published, article.updated
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # ArticleService interface
│   │   │   │   │   │   ├── service_impl.go
│   │   │   │   │   │   ├── article_service.go  # Article CRUD
│   │   │   │   │   │   ├── version_service.go  # Version management (NEW)
│   │   │   │   │   │   ├── comment_service.go  # Comments
│   │   │   │   │   │   ├── tag_service.go  # Tags
│   │   │   │   │   │   ├── citation_service.go  # Citations (NEW)
│   │   │   │   │   │   ├── publication_service.go  # Publication management (NEW)
│   │   │   │   │   │   ├── moderation_service.go  # Moderation (NEW)
│   │   │   │   │   │   ├── analytics_service.go  # Analytics (NEW)
│   │   │   │   │   │   ├── commands.go
│   │   │   │   │   │   ├── queries.go
│   │   │   │   │   │   └── repositories.go
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── article_repo.go
│   │   │   │   │   │   │   ├── version_repo.go  # (NEW)
│   │   │   │   │   │   │   ├── comment_repo.go
│   │   │   │   │   │   │   ├── tag_repo.go
│   │   │   │   │   │   │   ├── category_repo.go
│   │   │   │   │   │   │   ├── citation_repo.go  # (NEW)
│   │   │   │   │   │   │   ├── reference_repo.go  # (NEW)
│   │   │   │   │   │   │   └── publication_repo.go  # (NEW)
│   │   │   │   │   │   ├── cache/
│   │   │   │   │   │   │   ├── article_cache.go
│   │   │   │   │   │   │   └── tag_cache.go
│   │   │   │   │   │   └── search/
│   │   │   │   │   │       └── article_index.go
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── article_handler.go
│   │   │   │   │   │   │   ├── version_handler.go  # (NEW)
│   │   │   │   │   │   │   ├── comment_handler.go
│   │   │   │   │   │   │   ├── tag_handler.go
│   │   │   │   │   │   │   ├── citation_handler.go  # (NEW)
│   │   │   │   │   │   │   └── publication_handler.go  # (NEW)
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── article_request.go
│   │   │   │   │   │   │   ├── article_response.go
│   │   │   │   │   │   │   ├── version_response.go  # (NEW)
│   │   │   │   │   │   │   ├── comment_request.go
│   │   │   │   │   │   │   ├── citation_request.go  # (NEW)
│   │   │   │   │   │   │   └── publication_request.go  # (NEW)
│   │   │   │   │   │   ├── validators
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   └── content_visibility_consumer.go
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── article_index_worker.go
│   │   │   │   │       ├── citation_index_worker.go  # (NEW)
│   │   │   │   │       └── article_analytics_worker.go  # (NEW)
│   │   │   │   ├── podcasts/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── podcast.go  # Podcast aggregate root
│   │   │   │   │   │   ├── series.go  # Series entity (NEW)
│   │   │   │   │   │   ├── season.go  # Season entity (NEW)
│   │   │   │   │   │   ├── episode.go  # Episode entity
│   │   │   │   │   │   ├── episode_relationship.go  # Episode relationships (NEW)
│   │   │   │   │   │   ├── transcript.go  # Transcript entity
│   │   │   │   │   │   ├── transcript_segment.go  # Transcript segment entity
│   │   │   │   │   │   ├── chapter.go  # Chapter entity (NEW)
│   │   │   │   │   │   ├── speaker.go  # Speaker entity (NEW)
│   │   │   │   │   │   ├── episode_speaker.go  # Episode-speaker relationship (NEW)
│   │   │   │   │   │   ├── listening_progress.go  # Listening progress aggregate root
│   │   │   │   │   │   ├── playback_session.go  # Playback session (NEW)
│   │   │   │   │   │   ├── bookmark.go  # Bookmark entity
│   │   │   │   │   │   ├── timestamp_note.go  # Timestamp note (NEW)
│   │   │   │   │   │   ├── favorite.go  # Favorite entity
│   │   │   │   │   │   ├── playlist.go  # Playlist entity (NEW)
│   │   │   │   │   │   ├── playlist_item.go  # Playlist item (NEW)
│   │   │   │   │   │   ├── listening_history.go  # Listening history (NEW)
│   │   │   │   │   │   ├── errors.go
│   │   │   │   │   │   └── events.go
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # PodcastService interface
│   │   │   │   │   │   ├── service_impl.go
│   │   │   │   │   │   ├── podcast_service.go  # Podcast CRUD
│   │   │   │   │   │   ├── series_service.go  # Series management (NEW)
│   │   │   │   │   │   ├── episode_service.go  # Episode management
│   │   │   │   │   │   ├── transcript_service.go  # Transcript management
│   │   │   │   │   │   ├── chapter_service.go  # Chapter management (NEW)
│   │   │   │   │   │   ├── speaker_service.go  # Speaker management (NEW)
│   │   │   │   │   │   ├── listening_service.go  # Listening progress
│   │   │   │   │   │   ├── playback_service.go  # Playback sessions (NEW)
│   │   │   │   │   │   ├── bookmark_service.go  # Bookmarks
│   │   │   │   │   │   ├── note_service.go  # Timestamp notes (NEW)
│   │   │   │   │   │   ├── favorite_service.go  # Favorites
│   │   │   │   │   │   ├── playlist_service.go  # Playlists (NEW)
│   │   │   │   │   │   ├── history_service.go  # Listening history (NEW)
│   │   │   │   │   │   ├── streaming_service.go  # Streaming URL generation
│   │   │   │   │   │   ├── offline_service.go  # Offline downloads (NEW)
│   │   │   │   │   │   ├── moderation_service.go  # Moderation (NEW)
│   │   │   │   │   │   ├── analytics_service.go  # Analytics (NEW)
│   │   │   │   │   │   ├── commands.go
│   │   │   │   │   │   ├── queries.go
│   │   │   │   │   │   └── repositories.go
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── podcast_repo.go
│   │   │   │   │   │   │   ├── series_repo.go  # (NEW)
│   │   │   │   │   │   │   ├── season_repo.go  # (NEW)
│   │   │   │   │   │   │   ├── episode_repo.go
│   │   │   │   │   │   │   ├── transcript_repo.go
│   │   │   │   │   │   │   ├── transcript_segment_repo.go
│   │   │   │   │   │   │   ├── chapter_repo.go  # (NEW)
│   │   │   │   │   │   │   ├── speaker_repo.go  # (NEW)
│   │   │   │   │   │   │   ├── episode_speaker_repo.go  # (NEW)
│   │   │   │   │   │   │   ├── listening_progress_repo.go
│   │   │   │   │   │   │   ├── playback_session_repo.go  # (NEW)
│   │   │   │   │   │   │   ├── bookmark_repo.go
│   │   │   │   │   │   │   ├── note_repo.go  # (NEW)
│   │   │   │   │   │   │   ├── favorite_repo.go
│   │   │   │   │   │   │   ├── playlist_repo.go  # (NEW)
│   │   │   │   │   │   │   ├── playlist_item_repo.go  # (NEW)
│   │   │   │   │   │   │   └── history_repo.go  # (NEW)
│   │   │   │   │   │   ├── cache/
│   │   │   │   │   │   │   ├── podcast_cache.go
│   │   │   │   │   │   │   ├── episode_cache.go
│   │   │   │   │   │   │   └── listening_cache.go
│   │   │   │   │   │   ├── storage/
│   │   │   │   │   │   │   ├── audio_storage.go  # S3 presigned URLs
│   │   │   │   │   │   │   └── offline_storage.go  # Offline downloads (NEW)
│   │   │   │   │   │   ├── streaming/
│   │   │   │   │   │   │   ├── hls.go  # HLS streaming (NEW)
│   │   │   │   │   │   │   └── dash.go  # DASH streaming (NEW)
│   │   │   │   │   │   ├── processor/
│   │   │   │   │   │   │   ├── audio_processor.go  # Audio transcoding
│   │   │   │   │   │   │   ├── waveform_generator.go  # Waveform generation (NEW)
│   │   │   │   │   │   │   └── transcript_generator.go  # AI transcript generation (NEW)
│   │   │   │   │   │   └── search/
│   │   │   │   │   │       └── podcast_index.go
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── podcast_handler.go
│   │   │   │   │   │   │   ├── series_handler.go  # (NEW)
│   │   │   │   │   │   │   ├── episode_handler.go
│   │   │   │   │   │   │   ├── transcript_handler.go
│   │   │   │   │   │   │   ├── chapter_handler.go  # (NEW)
│   │   │   │   │   │   │   ├── playback_handler.go
│   │   │   │   │   │   │   ├── bookmark_handler.go
│   │   │   │   │   │   │   ├── note_handler.go  # (NEW)
│   │   │   │   │   │   │   ├── favorite_handler.go
│   │   │   │   │   │   │   ├── playlist_handler.go  # (NEW)
│   │   │   │   │   │   │   ├── history_handler.go  # (NEW)
│   │   │   │   │   │   │   ├── streaming_handler.go
│   │   │   │   │   │   │   └── offline_handler.go  # (NEW)
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── podcast_request.go
│   │   │   │   │   │   │   ├── podcast_response.go
│   │   │   │   │   │   │   ├── episode_request.go
│   │   │   │   │   │   │   ├── episode_response.go
│   │   │   │   │   │   │   ├── listening_progress_request.go
│   │   │   │   │   │   │   ├── bookmark_request.go
│   │   │   │   │   │   │   ├── note_request.go  # (NEW)
│   │   │   │   │   │   │   ├── playlist_request.go  # (NEW)
│   │   │   │   │   │   │   └── history_response.go  # (NEW)
│   │   │   │   │   │   ├── validators
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   └── content_visibility_consumer.go
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── audio_processing_worker.go  # Transcoding, duration extraction
│   │   │   │   │       ├── transcript_index_worker.go  # Index transcripts in OpenSearch
│   │   │   │   │       ├── waveform_generator_worker.go  # (NEW)
│   │   │   │   │       ├── listening_analytics_worker.go  # (NEW)
│   │   │   │   │       └── offline_download_worker.go  # (NEW)
│   │   │   │   ├── reading_rooms/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── room.go  # Room aggregate root
│   │   │   │   │   │   ├── member.go  # Member entity
│   │   │   │   │   │   ├── message.go  # Message entity
│   │   │   │   │   │   ├── session.go  # Session entity
│   │   │   │   │   │   ├── invitation.go  # Invitation entity
│   │   │   │   │   │   ├── presence.go  # Presence value object
│   │   │   │   │   │   ├── voice_session.go  # Voice session (NEW)
│   │   │   │   │   │   ├── video_session.go  # Video session (NEW)
│   │   │   │   │   │   ├── shared_highlight.go  # Shared highlight (NEW)
│   │   │   │   │   │   ├── collaborative_note.go  # Collaborative note (NEW)
│   │   │   │   │   │   ├── poll.go  # Poll entity (NEW)
│   │   │   │   │   │   ├── poll_response.go  # Poll response (NEW)
│   │   │   │   │   │   ├── announcement.go  # Announcement entity (NEW)
│   │   │   │   │   │   ├── moderation.go  # Moderation (NEW)
│   │   │   │   │   │   ├── errors.go
│   │   │   │   │   │   └── events.go  # room.member_joined, etc.
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # RoomService interface
│   │   │   │   │   │   ├── service_impl.go
│   │   │   │   │   │   ├── room_service.go  # Room CRUD
│   │   │   │   │   │   ├── membership_service.go  # Membership management
│   │   │   │   │   │   ├── chat_service.go  # Chat messaging
│   │   │   │   │   │   ├── session_service.go  # Session management
│   │   │   │   │   │   ├── invitation_service.go  # Invitations
│   │   │   │   │   │   ├── presence_service.go  # Presence management
│   │   │   │   │   │   ├── voice_service.go  # Voice sessions (NEW)
│   │   │   │   │   │   ├── video_service.go  # Video sessions (NEW)
│   │   │   │   │   │   ├── collaboration_service.go  # Collaborative features (NEW)
│   │   │   │   │   │   ├── poll_service.go  # Polls (NEW)
│   │   │   │   │   │   ├── announcement_service.go  # Announcements (NEW)
│   │   │   │   │   │   ├── moderation_service.go  # Moderation (NEW)
│   │   │   │   │   │   ├── analytics_service.go  # Analytics (NEW)
│   │   │   │   │   │   ├── commands.go
│   │   │   │   │   │   ├── queries.go
│   │   │   │   │   │   └── repositories.go
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── room_repo.go
│   │   │   │   │   │   │   ├── member_repo.go
│   │   │   │   │   │   │   ├── message_repo.go
│   │   │   │   │   │   │   ├── session_repo.go
│   │   │   │   │   │   │   ├── invitation_repo.go
│   │   │   │   │   │   │   ├── presence_repo.go  # Redis-only
│   │   │   │   │   │   │   ├── voice_session_repo.go  # (NEW)
│   │   │   │   │   │   │   ├── video_session_repo.go  # (NEW)
│   │   │   │   │   │   │   ├── poll_repo.go  # (NEW)
│   │   │   │   │   │   │   ├── poll_response_repo.go  # (NEW)
│   │   │   │   │   │   │   └── announcement_repo.go  # (NEW)
│   │   │   │   │   │   ├── pubsub/
│   │   │   │   │   │   │   └── room_pubsub.go  # Redis Pub/Sub for real-time
│   │   │   │   │   │   ├── presence/
│   │   │   │   │   │   │   └── presence_manager.go  # Redis-based presence state
│   │   │   │   │   │   ├── voice/
│   │   │   │   │   │   │   ├── webrtc.go  # WebRTC integration (NEW)
│   │   │   │   │   │   │   └── rtc_provider.go  # RTC provider abstraction (NEW)
│   │   │   │   │   │   ├── video/
│   │   │   │   │   │   │   └── video_provider.go  # Video provider abstraction (NEW)
│   │   │   │   │   │   └── moderation/
│   │   │   │   │   │       └── moderation_queue.go  # Moderation queue (NEW)
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── room_handler.go  # REST endpoints
│   │   │   │   │   │   │   ├── ws_handler.go  # WebSocket handler
│   │   │   │   │   │   │   ├── voice_handler.go  # Voice endpoints (NEW)
│   │   │   │   │   │   │   ├── video_handler.go  # Video endpoints (NEW)
│   │   │   │   │   │   │   ├── collaboration_handler.go  # (NEW)
│   │   │   │   │   │   │   ├── poll_handler.go  # (NEW)
│   │   │   │   │   │   │   └── moderation_handler.go  # (NEW)
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── room_request.go
│   │   │   │   │   │   │   ├── room_response.go
│   │   │   │   │   │   │   ├── message_request.go
│   │   │   │   │   │   │   ├── invitation_request.go
│   │   │   │   │   │   │   ├── poll_request.go  # (NEW)
│   │   │   │   │   │   │   └── voice_request.go  # (NEW)
│   │   │   │   │   │   ├── validators
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   ├── book_consumer.go  # Consumes book updates
│   │   │   │   │   │   └── user_consumer.go  # Consumes user events
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── presence_cleanup_worker.go  # Clean stale presence data
│   │   │   │   │       ├── session_cleanup_worker.go  # Clean ended sessions
│   │   │   │   │       ├── moderation_queue_worker.go  # Process moderation queue (NEW)
│   │   │   │   │       └── analytics_worker.go  # Room analytics (NEW)
│   │   │   │   ├── ai/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── conversation.go  # Conversation aggregate root
│   │   │   │   │   │   ├── message.go  # Message entity
│   │   │   │   │   │   ├── assistant.go  # Assistant entity
│   │   │   │   │   │   ├── embedding.go  # Embedding value object
│   │   │   │   │   │   ├── generated_content.go  # Generated content entity
│   │   │   │   │   │   ├── usage_log.go  # Usage log entity
│   │   │   │   │   │   ├── feedback.go  # Feedback entity
│   │   │   │   │   │   ├── tool_invocation.go  # Tool invocation (NEW)
│   │   │   │   │   │   ├── memory.go  # Memory (NEW)
│   │   │   │   │   │   ├── prompt.go  # Prompt (NEW)
│   │   │   │   │   │   ├── errors.go
│   │   │   │   │   │   └── events.go  # ai.message_exchanged
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # AIService interface
│   │   │   │   │   │   ├── service_impl.go
│   │   │   │   │   │   ├── conversation_service.go  # Conversation management
│   │   │   │   │   │   ├── message_service.go  # Message handling
│   │   │   │   │   │   ├── assistant_service.go  # Assistant management
│   │   │   │   │   │   ├── embedding_service.go  # Embedding management
│   │   │   │   │   │   ├── generated_service.go  # Generated content caching
│   │   │   │   │   │   ├── usage_service.go  # Usage tracking
│   │   │   │   │   │   ├── quota_service.go  # Per-plan quota enforcement
│   │   │   │   │   │   ├── feedback_service.go  # Feedback handling
│   │   │   │   │   │   ├── memory_service.go  # Memory management (NEW)
│   │   │   │   │   │   ├── prompt_service.go  # Prompt management (NEW)
│   │   │   │   │   │   ├── tool_service.go  # Tool invocation (NEW)
│   │   │   │   │   │   ├── moderation_service.go  # Moderation (NEW)
│   │   │   │   │   │   ├── commands.go
│   │   │   │   │   │   ├── queries.go
│   │   │   │   │   │   └── repositories.go
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── conversation_repo.go
│   │   │   │   │   │   │   ├── message_repo.go
│   │   │   │   │   │   │   ├── assistant_repo.go
│   │   │   │   │   │   │   ├── embedding_repo.go
│   │   │   │   │   │   │   ├── generated_repo.go
│   │   │   │   │   │   │   ├── usage_repo.go
│   │   │   │   │   │   │   ├── feedback_repo.go
│   │   │   │   │   │   │   ├── memory_repo.go  # (NEW)
│   │   │   │   │   │   │   └── prompt_repo.go  # (NEW)
│   │   │   │   │   │   ├── client/
│   │   │   │   │   │   │   ├── ai_client.go  # HTTP client for Python FastAPI
│   │   │   │   │   │   │   ├── streaming_client.go  # SSE streaming client
│   │   │   │   │   │   │   └── websocket_client.go  # WebSocket client (NEW)
│   │   │   │   │   │   ├── cache/
│   │   │   │   │   │   │   ├── generated_cache.go  # ai.generated_content cache
│   │   │   │   │   │   │   └── embedding_cache.go  # Embedding cache (NEW)
│   │   │   │   │   │   ├── memory/
│   │   │   │   │   │   │   ├── short_term.go  # Short-term memory (NEW)
│   │   │   │   │   │   │   └── long_term.go  # Long-term memory (NEW)
│   │   │   │   │   │   └── moderation/
│   │   │   │   │   │       └── safety_filter.go  # Safety filtering (NEW)
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── conversation_handler.go
│   │   │   │   │   │   │   ├── assistant_handler.go
│   │   │   │   │   │   │   ├── chat_handler.go
│   │   │   │   │   │   │   ├── summary_handler.go
│   │   │   │   │   │   │   ├── quiz_handler.go
│   │   │   │   │   │   │   ├── embedding_handler.go
│   │   │   │   │   │   │   └── moderation_handler.go  # (NEW)
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── conversation_request.go
│   │   │   │   │   │   │   ├── conversation_response.go
│   │   │   │   │   │   │   ├── chat_request.go
│   │   │   │   │   │   │   ├── summary_request.go
│   │   │   │   │   │   │   ├── quiz_request.go
│   │   │   │   │   │   │   └── moderation_request.go  # (NEW)
│   │   │   │   │   │   ├── validators
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   ├── content_embedding_consumer.go  # Consumes content.published for embedding
│   │   │   │   │   │   ├── content_update_consumer.go  # Consumes content.updated (NEW)
│   │   │   │   │   │   └── moderation_consumer.go  # Consumes moderation events (NEW)
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── embedding_worker.go  # Process embeddings
│   │   │   │   │       ├── memory_worker.go  # Memory management (NEW)
│   │   │   │   │       ├── prompt_worker.go  # Prompt management (NEW)
│   │   │   │   │       └── usage_compaction_worker.go  # Usage log compaction
│   │   │   │   ├── forest/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── knowledge_score.go  # Knowledge Score aggregate root
│   │   │   │   │   │   ├── knowledge_category.go  # Knowledge Category entity (forest.nodes)
│   │   │   │   │   │   ├── knowledge_tree.go  # Knowledge Tree entity (forest.trees)
│   │   │   │   │   │   ├── node_progress.go  # Node Progress entity
│   │   │   │   │   │   ├── milestone.go  # Milestone entity
│   │   │   │   │   │   ├── ledger.go  # Ledger entry (knowledge_forest.ledger)
│   │   │   │   │   │   ├── knowledge_projection.go  # Projection cache
│   │   │   │   │   │   ├── errors.go  # Forest-specific errors
│   │   │   │   │   │   └── events.go  # knowledge_forest.milestone_reached
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── score_service.go  # Knowledge Score management
│   │   │   │   │   │   ├── forest_service.go  # Forest visualization data
│   │   │   │   │   │   ├── category_service.go  # Category/taxonomy management
│   │   │   │   │   │   ├── tree_service.go  # Tree growth management
│   │   │   │   │   │   ├── ledger_service.go  # Ledger operations
│   │   │   │   │   │   ├── projection_service.go  # Projection updates
│   │   │   │   │   │   ├── decay_service.go  # Knowledge Decay (NEW)
│   │   │   │   │   │   ├── validation_service.go  # Knowledge Validation (NEW)
│   │   │   │   │   │   ├── analytics_service.go  # Analytics (NEW)
│   │   │   │   │   │   ├── commands.go
│   │   │   │   │   │   ├── queries.go
│   │   │   │   │   │   └── repositories.go
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── score_repo.go
│   │   │   │   │   │   │   ├── category_repo.go
│   │   │   │   │   │   │   ├── tree_repo.go
│   │   │   │   │   │   │   ├── node_progress_repo.go
│   │   │   │   │   │   │   ├── ledger_repo.go
│   │   │   │   │   │   │   ├── projection_repo.go
│   │   │   │   │   │   │   └── milestone_repo.go
│   │   │   │   │   │   ├── cache/
│   │   │   │   │   │   │   ├── score_cache.go
│   │   │   │   │   │   │   └── forest_cache.go
│   │   │   │   │   │   └── search/
│   │   │   │   │   │       └── forest_index.go
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── forest_handler.go
│   │   │   │   │   │   │   ├── score_handler.go
│   │   │   │   │   │   │   ├── category_handler.go
│   │   │   │   │   │   │   └── analytics_handler.go  # (NEW)
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── forest_response.go
│   │   │   │   │   │   │   ├── score_response.go
│   │   │   │   │   │   │   ├── category_request.go
│   │   │   │   │   │   │   └── analytics_response.go  # (NEW)
│   │   │   │   │   │   ├── validators
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   ├── content_consumers.go  # content.chapter_read → award Knowledge Score
│   │   │   │   │   │   ├── competition_consumer.go  # competition.tournament_completed
│   │   │   │   │   │   ├── ai_consumer.go  # ai.message_exchanged
│   │   │   │   │   │   ├── reading_rooms_consumer.go  # reading_rooms.session_participated
│   │   │   │   │   │   └── achievement_consumer.go  # achievement.unlocked (for KS award)
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── score_award_worker.go  # Process score awards
│   │   │   │   │       ├── forest_growth_worker.go  # Update forest growth
│   │   │   │   │       ├── decay_evaluation_worker.go  # Knowledge Decay evaluation (NEW)
│   │   │   │   │       ├── validation_worker.go  # Knowledge Validation (NEW)
│   │   │   │   │       └── projection_refresh_worker.go  # Refresh projections
│   │   │   │   ├── achievements/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── achievement.go  # Achievement aggregate root
│   │   │   │   │   │   ├── account_achievement.go  # Account achievement entity
│   │   │   │   │   │   ├── achievement_criteria.go  # Criteria value object
│   │   │   │   │   │   ├── badge.go  # Badge presentation (NEW)
│   │   │   │   │   │   ├── category.go  # Achievement category (NEW)
│   │   │   │   │   │   ├── tier.go  # Achievement tier (NEW)
│   │   │   │   │   │   ├── errors.go
│   │   │   │   │   │   └── events.go  # achievement.unlocked
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # AchievementService interface
│   │   │   │   │   │   ├── service_impl.go
│   │   │   │   │   │   ├── achievement_service.go  # Achievement CRUD
│   │   │   │   │   │   ├── evaluation_service.go  # Evaluation logic
│   │   │   │   │   │   ├── unlock_service.go  # Unlock management
│   │   │   │   │   │   ├── criteria_evaluator.go  # Criteria evaluation
│   │   │   │   │   │   ├── badge_service.go  # Badge management (NEW)
│   │   │   │   │   │   ├── collection_service.go  # Collection management (NEW)
│   │   │   │   │   │   ├── visibility_service.go  # Visibility management (NEW)
│   │   │   │   │   │   ├── revocation_service.go  # Revocation (NEW)
│   │   │   │   │   │   ├── analytics_service.go  # Analytics (NEW)
│   │   │   │   │   │   ├── commands.go
│   │   │   │   │   │   ├── queries.go
│   │   │   │   │   │   └── repositories.go
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── achievement_repo.go
│   │   │   │   │   │   │   ├── account_achievement_repo.go
│   │   │   │   │   │   │   ├── badge_repo.go  # (NEW)
│   │   │   │   │   │   │   ├── category_repo.go  # (NEW)
│   │   │   │   │   │   │   └── tier_repo.go  # (NEW)
│   │   │   │   │   │   ├── cache/
│   │   │   │   │   │   │   ├── achievement_cache.go
│   │   │   │   │   │   │   └── unlock_cache.go
│   │   │   │   │   │   └── search/
│   │   │   │   │   │       └── achievement_index.go
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── achievement_handler.go
│   │   │   │   │   │   │   ├── unlock_handler.go
│   │   │   │   │   │   │   ├── badge_handler.go  # (NEW)
│   │   │   │   │   │   │   ├── collection_handler.go  # (NEW)
│   │   │   │   │   │   │   └── revocation_handler.go  # (NEW)
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── achievement_request.go
│   │   │   │   │   │   │   ├── achievement_response.go
│   │   │   │   │   │   │   ├── unlock_request.go
│   │   │   │   │   │   │   ├── badge_response.go  # (NEW)
│   │   │   │   │   │   │   └── revocation_request.go  # (NEW)
│   │   │   │   │   │   ├── validators
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   ├── content_consumers.go  # content.chapter_read → evaluate achievements
│   │   │   │   │   │   ├── competition_consumer.go  # competition.tournament_completed
│   │   │   │   │   │   ├── ai_consumer.go  # ai.message_exchanged
│   │   │   │   │   │   ├── reading_rooms_consumer.go  # reading_rooms.session_participated
│   │   │   │   │   │   └── season_consumer.go  # season.completed
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── evaluation_worker.go  # Evaluate achievements
│   │   │   │   │       ├── unlock_worker.go  # Process unlocks
│   │   │   │   │       ├── revocation_worker.go  # Process revocations (NEW)
│   │   │   │   │       └── notification_worker.go  # Achievement notifications
│   │   │   │   ├── leaderboards/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── leaderboard.go  # Leaderboard aggregate root
│   │   │   │   │   │   ├── entry.go  # Leaderboard entry entity
│   │   │   │   │   │   ├── scope.go  # Scope value object
│   │   │   │   │   │   ├── period.go  # Period value object
│   │   │   │   │   │   ├── ranking.go  # Ranking value object
│   │   │   │   │   │   ├── tie_breaker.go  # Tie-breaking (NEW)
│   │   │   │   │   │   ├── errors.go
│   │   │   │   │   │   └── events.go  # leaderboard.ranking_updated
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # LeaderboardService interface
│   │   │   │   │   │   ├── service_impl.go
│   │   │   │   │   │   ├── ranking_service.go  # Ranking calculation
│   │   │   │   │   │   ├── snapshot_service.go  # Snapshot generation
│   │   │   │   │   │   ├── query_service.go  # Leaderboard queries
│   │   │   │   │   │   ├── visibility_service.go  # Visibility control (NEW)
│   │   │   │   │   │   ├── tie_breaker_service.go  # Tie-breaking (NEW)
│   │   │   │   │   │   ├── historical_service.go  # Historical leaderboards (NEW)
│   │   │   │   │   │   ├── analytics_service.go  # Analytics (NEW)
│   │   │   │   │   │   ├── commands.go
│   │   │   │   │   │   ├── queries.go
│   │   │   │   │   │   └── repositories.go
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── leaderboard_repo.go
│   │   │   │   │   │   │   ├── entry_repo.go
│   │   │   │   │   │   │   └── historical_entry_repo.go  # (NEW)
│   │   │   │   │   │   ├── cache/
│   │   │   │   │   │   │   └── leaderboard_cache.go  # Redis ZSET for real-time rankings
│   │   │   │   │   │   └── search/
│   │   │   │   │   │       └── leaderboard_index.go
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── leaderboard_handler.go
│   │   │   │   │   │   │   ├── ranking_handler.go
│   │   │   │   │   │   │   ├── historical_handler.go  # (NEW)
│   │   │   │   │   │   │   └── visibility_handler.go  # (NEW)
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── leaderboard_request.go
│   │   │   │   │   │   │   ├── leaderboard_response.go
│   │   │   │   │   │   │   ├── ranking_response.go
│   │   │   │   │   │   │   └── historical_response.go  # (NEW)
│   │   │   │   │   │   ├── validators
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   ├── forest_consumer.go  # Consumes Knowledge Score updates
│   │   │   │   │   │   └── competition_consumer.go  # competition.tournament_completed
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── snapshot_worker.go  # Daily leaderboard snapshot
│   │   │   │   │       ├── ranking_worker.go  # Ranking updates
│   │   │   │   │       └── historical_compaction_worker.go  # Historical compaction (NEW)
│   │   │   │   ├── tournaments/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── tournament.go  # Tournament aggregate root
│   │   │   │   │   │   ├── round.go  # Round entity
│   │   │   │   │   │   ├── match.go  # Match entity
│   │   │   │   │   │   ├── participant.go  # Participant entity
│   │   │   │   │   │   ├── result.go  # Result entity
│   │   │   │   │   │   ├── bracket.go  # Bracket value object (NEW)
│   │   │   │   │   │   ├── division.go  # Division entity (NEW)
│   │   │   │   │   │   ├── title.go  # Title entity (NEW)
│   │   │   │   │   │   ├── question_bank.go  # Question bank reference (NEW)
│   │   │   │   │   │   ├── match_question.go  # Match question (NEW)
│   │   │   │   │   │   ├── match_answer.go  # Match answer (NEW)
│   │   │   │   │   │   ├── appeal.go  # Appeal entity (NEW)
│   │   │   │   │   │   ├── review.go  # Review entity (NEW)
│   │   │   │   │   │   ├── spectator.go  # Spectator mode (NEW)
│   │   │   │   │   │   ├── errors.go
│   │   │   │   │   │   └── events.go  # competition.tournament_completed
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # TournamentService interface
│   │   │   │   │   │   ├── service_impl.go
│   │   │   │   │   │   ├── tournament_service.go  # Tournament CRUD
│   │   │   │   │   │   ├── bracket_service.go  # Bracket generation
│   │   │   │   │   │   ├── matchmaking_service.go  # Matchmaking
│   │   │   │   │   │   ├── match_service.go  # Match management
│   │   │   │   │   │   ├── result_service.go  # Results
│   │   │   │   │   │   ├── participant_service.go  # Participant management
│   │   │   │   │   │   ├── division_service.go  # Division management (NEW)
│   │   │   │   │   │   ├── title_service.go  # Title management (NEW)
│   │   │   │   │   │   ├── question_service.go  # Question management (NEW)
│   │   │   │   │   │   ├── appeal_service.go  # Appeals (NEW)
│   │   │   │   │   │   ├── review_service.go  # Match review (NEW)
│   │   │   │   │   │   ├── spectator_service.go  # Spectator mode (NEW)
│   │   │   │   │   │   ├── moderation_service.go  # Moderation (NEW)
│   │   │   │   │   │   ├── analytics_service.go  # Analytics (NEW)
│   │   │   │   │   │   ├── commands.go
│   │   │   │   │   │   ├── queries.go
│   │   │   │   │   │   └── repositories.go
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── tournament_repo.go
│   │   │   │   │   │   │   ├── round_repo.go
│   │   │   │   │   │   │   ├── match_repo.go
│   │   │   │   │   │   │   ├── participant_repo.go
│   │   │   │   │   │   │   ├── result_repo.go
│   │   │   │   │   │   │   ├── division_repo.go  # (NEW)
│   │   │   │   │   │   │   ├── title_repo.go  # (NEW)
│   │   │   │   │   │   │   ├── question_repo.go  # (NEW)
│   │   │   │   │   │   │   ├── answer_repo.go  # (NEW)
│   │   │   │   │   │   │   ├── appeal_repo.go  # (NEW)
│   │   │   │   │   │   │   └── review_repo.go  # (NEW)
│   │   │   │   │   │   ├── cache/
│   │   │   │   │   │   │   ├── tournament_cache.go
│   │   │   │   │   │   │   ├── bracket_cache.go
│   │   │   │   │   │   │   └── matchmaking_cache.go
│   │   │   │   │   │   ├── matchmaking/
│   │   │   │   │   │   │   ├── elo.go  # ELO-based matching (NEW)
│   │   │   │   │   │   │   └── glicko.go  # Glicko-based matching (NEW)
│   │   │   │   │   │   └── search/
│   │   │   │   │   │       └── tournament_index.go
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── tournament_handler.go
│   │   │   │   │   │   │   ├── match_handler.go
│   │   │   │   │   │   │   ├── bracket_handler.go
│   │   │   │   │   │   │   ├── title_handler.go  # (NEW)
│   │   │   │   │   │   │   ├── appeal_handler.go  # (NEW)
│   │   │   │   │   │   │   └── spectator_handler.go  # (NEW)
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── tournament_request.go
│   │   │   │   │   │   │   ├── tournament_response.go
│   │   │   │   │   │   │   ├── match_request.go
│   │   │   │   │   │   │   ├── title_request.go  # (NEW)
│   │   │   │   │   │   │   ├── appeal_request.go  # (NEW)
│   │   │   │   │   │   │   └── spectator_request.go  # (NEW)
│   │   │   │   │   │   ├── validators
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   ├── season_consumer.go  # Season phase changes
│   │   │   │   │   │   └── question_bank_consumer.go  # Question bank updates (NEW)
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── tournament_reset_worker.go  # Daily tournament state transitions
│   │   │   │   │       ├── matchmaking_worker.go  # Process matchmaking
│   │   │   │   │       ├── bracket_generation_worker.go  # Generate brackets
│   │   │   │   │       ├── appeal_review_worker.go  # Appeal reviews (NEW)
│   │   │   │   │       └── result_publishing_worker.go  # Publish results (NEW)
│   │   │   │   ├── seasons/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── season.go  # Season aggregate root
│   │   │   │   │   │   ├── manifest.go  # Season manifest entity
│   │   │   │   │   │   ├── calendar.go  # Educational calendar entity
│   │   │   │   │   │   ├── continuity.go  # Learning continuity aggregate root
│   │   │   │   │   │   ├── freeze_token.go  # Freeze token entity
│   │   │   │   │   │   ├── reward.go  # Season reward entity (NEW)
│   │   │   │   │   │   ├── title.go  # Season title entity (NEW)
│   │   │   │   │   │   ├── phase.go  # Calendar phase value object
│   │   │   │   │   │   ├── status.go  # Season status value object
│   │   │   │   │   │   ├── errors.go
│   │   │   │   │   │   └── events.go  # season.activated, season.completed
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # SeasonService interface
│   │   │   │   │   │   ├── service_impl.go
│   │   │   │   │   │   ├── season_service.go  # Season management
│   │   │   │   │   │   ├── manifest_service.go  # Manifest management
│   │   │   │   │   │   ├── calendar_service.go  # Calendar orchestration
│   │   │   │   │   │   ├── continuity_service.go  # Learning continuity
│   │   │   │   │   │   ├── freeze_service.go  # Freeze token management
│   │   │   │   │   │   ├── reward_service.go  # Reward management (NEW)
│   │   │   │   │   │   ├── title_service.go  # Title management (NEW)
│   │   │   │   │   │   ├── phase_transition_service.go  # Phase transitions (NEW)
│   │   │   │   │   │   ├── archive_service.go  # Season archive (NEW)
│   │   │   │   │   │   ├── analytics_service.go  # Analytics (NEW)
│   │   │   │   │   │   ├── commands.go
│   │   │   │   │   │   ├── queries.go
│   │   │   │   │   │   └── repositories.go
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── season_repo.go
│   │   │   │   │   │   │   ├── manifest_repo.go
│   │   │   │   │   │   │   ├── calendar_repo.go
│   │   │   │   │   │   │   ├── continuity_repo.go
│   │   │   │   │   │   │   ├── freeze_token_repo.go
│   │   │   │   │   │   │   ├── reward_repo.go  # (NEW)
│   │   │   │   │   │   │   └── title_repo.go  # (NEW)
│   │   │   │   │   │   ├── cache/
│   │   │   │   │   │   │   ├── season_cache.go
│   │   │   │   │   │   │   └── continuity_cache.go
│   │   │   │   │   │   └── scheduler/
│   │   │   │   │   │       └── phase_scheduler.go  # Phase transition scheduling (NEW)
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── season_handler.go
│   │   │   │   │   │   │   ├── continuity_handler.go
│   │   │   │   │   │   │   ├── freeze_handler.go
│   │   │   │   │   │   │   ├── reward_handler.go  # (NEW)
│   │   │   │   │   │   │   ├── title_handler.go  # (NEW)
│   │   │   │   │   │   │   └── archive_handler.go  # (NEW)
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── season_request.go
│   │   │   │   │   │   │   ├── season_response.go
│   │   │   │   │   │   │   ├── continuity_request.go
│   │   │   │   │   │   │   ├── freeze_request.go
│   │   │   │   │   │   │   ├── reward_response.go  # (NEW)
│   │   │   │   │   │   │   └── archive_response.go  # (NEW)
│   │   │   │   │   │   ├── validators
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   ├── activity_consumer.go  # Consumes content events → advance continuity
│   │   │   │   │   │   ├── competition_consumer.go  # Competition events
│   │   │   │   │   │   └── content_consumer.go  # Content events
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── calendar_transition_worker.go  # Phase transitions
│   │   │   │   │       ├── freeze_expiry_worker.go  # Expire unused tokens
│   │   │   │   │       ├── continuity_evaluation_worker.go  # Continuity evaluation
│   │   │   │   │       ├── season_archive_worker.go  # Season archiving (NEW)
│   │   │   │   │       └── reward_distribution_worker.go  # Reward distribution (NEW)
│   │   │   │   ├── content_waves/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── content_season.go  # Content Season aggregate root
│   │   │   │   │   │   ├── content_season_item.go  # Content season item (NEW)
│   │   │   │   │   │   ├── content_season_theme.go  # Theme (NEW)
│   │   │   │   │   │   ├── content_season_campaign.go  # Campaign (NEW)
│   │   │   │   │   │   ├── errors.go
│   │   │   │   │   │   └── events.go  # content_season.created, etc.
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # ContentSeasonService interface
│   │   │   │   │   │   ├── service_impl.go
│   │   │   │   │   │   ├── season_service.go  # Content season CRUD
│   │   │   │   │   │   ├── item_service.go  # Item management (NEW)
│   │   │   │   │   │   ├── theme_service.go  # Theme management (NEW)
│   │   │   │   │   │   ├── campaign_service.go  # Campaign management (NEW)
│   │   │   │   │   │   ├── discovery_service.go  # Discovery integration (NEW)
│   │   │   │   │   │   ├── commands.go
│   │   │   │   │   │   ├── queries.go
│   │   │   │   │   │   └── repositories.go
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── season_repo.go
│   │   │   │   │   │   │   ├── item_repo.go  # (NEW)
│   │   │   │   │   │   │   ├── theme_repo.go  # (NEW)
│   │   │   │   │   │   │   └── campaign_repo.go  # (NEW)
│   │   │   │   │   │   └── cache/
│   │   │   │   │   │       └── season_cache.go
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── season_handler.go
│   │   │   │   │   │   │   ├── item_handler.go  # (NEW)
│   │   │   │   │   │   │   ├── theme_handler.go  # (NEW)
│   │   │   │   │   │   │   └── campaign_handler.go  # (NEW)
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── season_request.go
│   │   │   │   │   │   │   ├── season_response.go
│   │   │   │   │   │   │   ├── item_request.go  # (NEW)
│   │   │   │   │   │   │   └── campaign_request.go  # (NEW)
│   │   │   │   │   │   ├── validators
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   ├── content_consumer.go  # Content published events
│   │   │   │   │   │   └── discovery_consumer.go  # Discovery events
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── season_item_index_worker.go  # Index season items
│   │   │   │   │       └── campaign_worker.go  # Campaign processing (NEW)
│   │   │   │   ├── search/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── index.go  # Search index aggregate root
│   │   │   │   │   │   ├── query.go  # Search query value object
│   │   │   │   │   │   ├── result.go  # Search result value object
│   │   │   │   │   │   ├── facet.go  # Search facet (NEW)
│   │   │   │   │   │   ├── suggestion.go  # Search suggestion (NEW)
│   │   │   │   │   │   ├── autocomplete.go  # Autocomplete (NEW)
│   │   │   │   │   │   ├── saved_search.go  # Saved search (NEW)
│   │   │   │   │   │   ├── recent_search.go  # Recent search (NEW)
│   │   │   │   │   │   ├── trending_topic.go  # Trending topic (NEW)
│   │   │   │   │   │   ├── discovery_feed.go  # Discovery feed (NEW)
│   │   │   │   │   │   ├── recommendation.go  # Recommendation (NEW)
│   │   │   │   │   │   ├── filter.go  # Search filter (NEW)
│   │   │   │   │   │   ├── sort.go  # Sort option (NEW)
│   │   │   │   │   │   ├── errors.go
│   │   │   │   │   │   └── events.go  # search.query_submitted, etc.
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # SearchService interface
│   │   │   │   │   │   ├── service_impl.go
│   │   │   │   │   │   ├── index_service.go  # Index management
│   │   │   │   │   │   ├── query_service.go  # Query execution
│   │   │   │   │   │   ├── ranking_service.go  # Ranking (NEW)
│   │   │   │   │   │   ├── recommendation_service.go  # Recommendations (NEW)
│   │   │   │   │   │   ├── trending_service.go  # Trending topics (NEW)
│   │   │   │   │   │   ├── personalization_service.go  # Personalization (NEW)
│   │   │   │   │   │   ├── suggestion_service.go  # Suggestions (NEW)
│   │   │   │   │   │   ├── autocomplete_service.go  # Autocomplete (NEW)
│   │   │   │   │   │   ├── facet_service.go  # Facets (NEW)
│   │   │   │   │   │   ├── filter_service.go  # Filters (NEW)
│   │   │   │   │   │   ├── discovery_service.go  # Discovery (NEW)
│   │   │   │   │   │   ├── saved_search_service.go  # Saved searches (NEW)
│   │   │   │   │   │   ├── analytics_service.go  # Analytics (NEW)
│   │   │   │   │   │   ├── boosting_service.go  # Query boosting (NEW)
│   │   │   │   │   │   ├── semantic_service.go  # Semantic search (NEW)
│   │   │   │   │   │   ├── commands.go
│   │   │   │   │   │   ├── queries.go
│   │   │   │   │   │   └── repositories.go
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── client/
│   │   │   │   │   │   │   ├── opensearch_client.go
│   │   │   │   │   │   │   ├── search_client.go
│   │   │   │   │   │   │   └── index_manager.go  # Index management (NEW)
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── index_job_repo.go
│   │   │   │   │   │   │   ├── saved_search_repo.go  # (NEW)
│   │   │   │   │   │   │   ├── recent_search_repo.go  # (NEW)
│   │   │   │   │   │   │   ├── trending_repo.go  # (NEW)
│   │   │   │   │   │   │   └── query_log_repo.go
│   │   │   │   │   │   ├── cache/
│   │   │   │   │   │   │   ├── search_cache.go
│   │   │   │   │   │   │   ├── result_cache.go
│   │   │   │   │   │   │   └── trending_cache.go  # (NEW)
│   │   │   │   │   │   ├── ranking/
│   │   │   │   │   │   │   ├── ranker.go  # Ranking logic (NEW)
│   │   │   │   │   │   │   ├── personalizer.go  # Personalization (NEW)
│   │   │   │   │   │   │   └── booster.go  # Query boosting (NEW)
│   │   │   │   │   │   └── semantic/
│   │   │   │   │   │       └── semantic_search.go  # Semantic search (NEW)
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── search_handler.go
│   │   │   │   │   │   │   ├── discovery_handler.go
│   │   │   │   │   │   │   ├── trending_handler.go  # (NEW)
│   │   │   │   │   │   │   ├── suggestion_handler.go  # (NEW)
│   │   │   │   │   │   │   ├── autocomplete_handler.go  # (NEW)
│   │   │   │   │   │   │   ├── facet_handler.go  # (NEW)
│   │   │   │   │   │   │   ├── saved_search_handler.go  # (NEW)
│   │   │   │   │   │   │   └── recommendation_handler.go  # (NEW)
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── search_request.go
│   │   │   │   │   │   │   ├── search_response.go
│   │   │   │   │   │   │   ├── discovery_response.go
│   │   │   │   │   │   │   ├── trending_request.go  # (NEW)
│   │   │   │   │   │   │   ├── suggestion_response.go  # (NEW)
│   │   │   │   │   │   │   ├── autocomplete_response.go  # (NEW)
│   │   │   │   │   │   │   ├── facet_response.go  # (NEW)
│   │   │   │   │   │   │   └── saved_search_request.go  # (NEW)
│   │   │   │   │   │   ├── validators
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   ├── content_index_consumer.go  # Consumes content.published → index jobs
│   │   │   │   │   │   ├── content_update_consumer.go  # Consumes content.updated
│   │   │   │   │   │   └── forest_consumer.go  # Consumes Knowledge Score updates (NEW)
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── indexing_worker.go  # Process search.index_jobs → OpenSearch
│   │   │   │   │       ├── reindex_worker.go  # Full reindex
│   │   │   │   │       ├── trending_worker.go  # Update trending topics (NEW)
│   │   │   │   │       ├── recommendation_worker.go  # Generate recommendations (NEW)
│   │   │   │   │       ├── analytics_worker.go  # Search analytics (NEW)
│   │   │   │   │       ├── query_log_worker.go  # Query log processing (NEW)
│   │   │   │   │       └── personalization_worker.go  # Personalization updates (NEW)
│   │   │   │   ├── notifications/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── notification.go  # Notification aggregate root
│   │   │   │   │   │   ├── preference.go  # Notification preference aggregate root
│   │   │   │   │   │   ├── digest.go  # Digest aggregate root
│   │   │   │   │   │   ├── template.go  # Template entity
│   │   │   │   │   │   ├── delivery.go  # Delivery status entity
│   │   │   │   │   │   ├── nudge.go  # Nudge entity (NEW)
│   │   │   │   │   │   ├── rule.go  # Notification rule (NEW)
│   │   │   │   │   │   ├── policy.go  # Communication policy (NEW)
│   │   │   │   │   │   ├── category.go  # Category value object (NEW)
│   │   │   │   │   │   ├── priority.go  # Priority value object (NEW)
│   │   │   │   │   │   ├── quiet_hours.go  # Quiet hours value object (NEW)
│   │   │   │   │   │   ├── schedule.go  # Schedule value object (NEW)
│   │   │   │   │   │   ├── localization.go  # Localization value object (NEW)
│   │   │   │   │   │   ├── errors.go
│   │   │   │   │   │   └── events.go  # notification.created, etc.
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # NotificationService interface
│   │   │   │   │   │   ├── service_impl.go
│   │   │   │   │   │   ├── notification_service.go  # Notification CRUD
│   │   │   │   │   │   ├── delivery_service.go  # Delivery orchestration
│   │   │   │   │   │   ├── preference_service.go  # Preference management
│   │   │   │   │   │   ├── digest_service.go  # Digest generation
│   │   │   │   │   │   ├── template_service.go  # Template management
│   │   │   │   │   │   ├── nudge_service.go  # Nudge generation (NEW)
│   │   │   │   │   │   ├── rule_service.go  # Rule evaluation (NEW)
│   │   │   │   │   │   ├── policy_service.go  # Policy enforcement (NEW)
│   │   │   │   │   │   ├── scheduler_service.go  # Scheduling (NEW)
│   │   │   │   │   │   ├── localization_service.go  # Localization (NEW)
│   │   │   │   │   │   ├── fatigue_service.go  # Fatigue prevention (NEW)
│   │   │   │   │   │   ├── analytics_service.go  # Analytics (NEW)
│   │   │   │   │   │   ├── commands.go
│   │   │   │   │   │   ├── queries.go
│   │   │   │   │   │   └── repositories.go
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── notification_repo.go
│   │   │   │   │   │   │   ├── preference_repo.go
│   │   │   │   │   │   │   ├── digest_repo.go
│   │   │   │   │   │   │   ├── template_repo.go
│   │   │   │   │   │   │   ├── delivery_log_repo.go
│   │   │   │   │   │   │   ├── nudge_repo.go  # (NEW)
│   │   │   │   │   │   │   ├── rule_repo.go  # (NEW)
│   │   │   │   │   │   │   └── policy_repo.go  # (NEW)
│   │   │   │   │   │   ├── channels/
│   │   │   │   │   │   │   ├── inapp_channel.go  # WebSocket delivery
│   │   │   │   │   │   │   ├── push_channel.go  # FCM
│   │   │   │   │   │   │   ├── email_channel.go  # SendGrid
│   │   │   │   │   │   │   ├── web_channel.go  # Browser notifications
│   │   │   │   │   │   │   ├── sms_channel.go  # SMS (NEW)
│   │   │   │   │   │   │   └── digest_channel.go  # Digest delivery (NEW)
│   │   │   │   │   │   ├── templates/
│   │   │   │   │   │   │   ├── engine.go  # Template engine
│   │   │   │   │   │   │   ├── renderer.go  # Template renderer
│   │   │   │   │   │   │   └── localizer.go  # Localization (NEW)
│   │   │   │   │   │   ├── queue/
│   │   │   │   │   │   │   ├── delivery_queue.go  # Delivery queue
│   │   │   │   │   │   │   ├── retry_queue.go  # Retry queue (NEW)
│   │   │   │   │   │   │   └── dead_letter_queue.go  # Dead letter queue (NEW)
│   │   │   │   │   │   ├── scheduler/
│   │   │   │   │   │   │   └── notification_scheduler.go  # Notification scheduling (NEW)
│   │   │   │   │   │   └── fatigue/
│   │   │   │   │   │       └── fatigue_detector.go  # Fatigue detection (NEW)
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── notification_handler.go
│   │   │   │   │   │   │   ├── preference_handler.go
│   │   │   │   │   │   │   ├── digest_handler.go
│   │   │   │   │   │   │   ├── nudge_handler.go  # (NEW)
│   │   │   │   │   │   │   └── delivery_handler.go  # (NEW)
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── notification_request.go
│   │   │   │   │   │   │   ├── notification_response.go
│   │   │   │   │   │   │   ├── preference_request.go
│   │   │   │   │   │   │   ├── digest_response.go
│   │   │   │   │   │   │   ├── nudge_request.go  # (NEW)
│   │   │   │   │   │   │   └── delivery_request.go  # (NEW)
│   │   │   │   │   │   ├── validators
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   └── event_consumer.go  # Consumes all event types → create notifications
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── delivery_worker.go  # Process delivery queue
│   │   │   │   │       ├── retry_worker.go  # Retry failed deliveries (NEW)
│   │   │   │   │       ├── digest_worker.go  # Generate digests
│   │   │   │   │       ├── nudge_worker.go  # Generate nudges (NEW)
│   │   │   │   │       ├── fatigue_worker.go  # Detect fatigue (NEW)
│   │   │   │   │       ├── template_worker.go  # Template updates (NEW)
│   │   │   │   │       └── analytics_worker.go  # Notification analytics (NEW)
│   │   │   │   ├── payments/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── subscription.go  # Subscription aggregate root
│   │   │   │   │   │   ├── plan.go  # Plan entity
│   │   │   │   │   │   ├── invoice.go  # Invoice entity
│   │   │   │   │   │   ├── transaction.go  # Transaction entity
│   │   │   │   │   │   ├── refund.go  # Refund entity
│   │   │   │   │   │   ├── promo_code.go  # Promo code entity
│   │   │   │   │   │   ├── promo_redemption.go  # Promo redemption entity
│   │   │   │   │   │   ├── customer.go  # Customer entity
│   │   │   │   │   │   ├── payment_method.go  # Payment method entity
│   │   │   │   │   │   ├── errors.go
│   │   │   │   │   │   └── events.go  # subscription.activated, etc.
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # PaymentService interface
│   │   │   │   │   │   ├── service_impl.go
│   │   │   │   │   │   ├── subscription_service.go  # Subscription management
│   │   │   │   │   │   ├── invoice_service.go  # Invoicing
│   │   │   │   │   │   ├── transaction_service.go  # Transaction processing
│   │   │   │   │   │   ├── refund_service.go  # Refunds
│   │   │   │   │   │   ├── promo_service.go  # Promo codes
│   │   │   │   │   │   ├── customer_service.go  # Customer management
│   │   │   │   │   │   ├── webhook_service.go  # Webhook processing
│   │   │   │   │   │   ├── entitlement_service.go  # Entitlement management
│   │   │   │   │   │   ├── commands.go
│   │   │   │   │   │   ├── queries.go
│   │   │   │   │   │   └── repositories.go
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── subscription_repo.go
│   │   │   │   │   │   │   ├── plan_repo.go
│   │   │   │   │   │   │   ├── invoice_repo.go
│   │   │   │   │   │   │   ├── transaction_repo.go
│   │   │   │   │   │   │   ├── refund_repo.go
│   │   │   │   │   │   │   ├── promo_repo.go
│   │   │   │   │   │   │   ├── customer_repo.go
│   │   │   │   │   │   │   └── payment_method_repo.go
│   │   │   │   │   │   ├── client/
│   │   │   │   │   │   │   └── stripe_client.go  # Stripe SDK wrapper
│   │   │   │   │   │   ├── webhook/
│   │   │   │   │   │   │   └── webhook_handler.go  # Webhook processing
│   │   │   │   │   │   └── cache/
│   │   │   │   │   │       └── entitlement_cache.go  # Entitlement cache
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── payment_handler.go
│   │   │   │   │   │   │   ├── subscription_handler.go
│   │   │   │   │   │   │   ├── invoice_handler.go
│   │   │   │   │   │   │   └── webhook_handler.go  # Stripe webhook receiver
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── subscription_request.go
│   │   │   │   │   │   │   ├── subscription_response.go
│   │   │   │   │   │   │   ├── invoice_response.go
│   │   │   │   │   │   │   └── webhook_request.go
│   │   │   │   │   │   ├── validators
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   ├── account_consumer.go  # Consumes account events
│   │   │   │   │   │   └── user_consumer.go  # Consumes user events
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── subscription_renewal_worker.go
│   │   │   │   │       ├── invoice_generation_worker.go
│   │   │   │   │       ├── payment_reconciliation_worker.go
│   │   │   │   │       └── promo_expiry_worker.go
│   │   │   │   ├── analytics/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── metric.go  # Metric aggregate root
│   │   │   │   │   │   ├── kpi.go  # KPI entity
│   │   │   │   │   │   ├── report.go  # Report entity
│   │   │   │   │   │   ├── dashboard.go  # Dashboard entity
│   │   │   │   │   │   ├── trend.go  # Trend value object
│   │   │   │   │   │   ├── insight.go  # Insight value object
│   │   │   │   │   │   ├── reflection.go  # Reflection value object
│   │   │   │   │   │   ├── snapshot.go  # Snapshot entity
│   │   │   │   │   │   ├── query.go  # Analytics query value object
│   │   │   │   │   │   ├── errors.go
│   │   │   │   │   │   └── events.go  # analytics.report_generated
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # AnalyticsService interface
│   │   │   │   │   │   ├── service_impl.go
│   │   │   │   │   │   ├── metric_service.go  # Metric management
│   │   │   │   │   │   ├── kpi_service.go  # KPI calculation
│   │   │   │   │   │   ├── report_service.go  # Report generation
│   │   │   │   │   │   ├── dashboard_service.go  # Dashboard management
│   │   │   │   │   │   ├── trend_service.go  # Trend analysis
│   │   │   │   │   │   ├── insight_service.go  # Insight generation
│   │   │   │   │   │   ├── reflection_service.go  # Reflection generation
│   │   │   │   │   │   ├── snapshot_service.go  # Snapshot management
│   │   │   │   │   │   ├── query_service.go  # Analytics queries
│   │   │   │   │   │   ├── export_service.go  # Data export (NEW)
│   │   │   │   │   │   ├── visualization_service.go  # Visualization data (NEW)
│   │   │   │   │   │   ├── commands.go
│   │   │   │   │   │   ├── queries.go
│   │   │   │   │   │   └── repositories.go
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── metric_repo.go
│   │   │   │   │   │   │   ├── kpi_repo.go
│   │   │   │   │   │   │   ├── report_repo.go
│   │   │   │   │   │   │   ├── dashboard_repo.go
│   │   │   │   │   │   │   ├── trend_repo.go
│   │   │   │   │   │   │   ├── insight_repo.go
│   │   │   │   │   │   │   ├── reflection_repo.go
│   │   │   │   │   │   │   └── snapshot_repo.go
│   │   │   │   │   │   ├── processor/
│   │   │   │   │   │   │   ├── metric_processor.go  # Metric calculation
│   │   │   │   │   │   │   ├── kpi_processor.go  # KPI calculation
│   │   │   │   │   │   │   ├── trend_processor.go  # Trend analysis
│   │   │   │   │   │   │   ├── insight_processor.go  # Insight generation
│   │   │   │   │   │   │   └── reflection_processor.go  # Reflection generation
│   │   │   │   │   │   ├── exporter/
│   │   │   │   │   │   │   ├── pdf_exporter.go
│   │   │   │   │   │   │   ├── csv_exporter.go
│   │   │   │   │   │   │   └── json_exporter.go
│   │   │   │   │   │   └── cache/
│   │   │   │   │   │       └── analytics_cache.go
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── analytics_handler.go
│   │   │   │   │   │   │   ├── report_handler.go
│   │   │   │   │   │   │   ├── dashboard_handler.go
│   │   │   │   │   │   │   ├── insight_handler.go
│   │   │   │   │   │   │   └── export_handler.go  # (NEW)
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── metric_request.go
│   │   │   │   │   │   │   ├── metric_response.go
│   │   │   │   │   │   │   ├── report_request.go
│   │   │   │   │   │   │   ├── report_response.go
│   │   │   │   │   │   │   ├── dashboard_response.go
│   │   │   │   │   │   │   ├── insight_response.go
│   │   │   │   │   │   │   └── export_request.go  # (NEW)
│   │   │   │   │   │   ├── validators
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   ├── event_consumer.go  # Consumes all events → analytics
│   │   │   │   │   │   ├── content_consumer.go
│   │   │   │   │   │   ├── forest_consumer.go
│   │   │   │   │   │   ├── competition_consumer.go
│   │   │   │   │   │   └── season_consumer.go
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── metric_worker.go  # Process metrics
│   │   │   │   │       ├── kpi_worker.go  # Process KPIs
│   │   │   │   │       ├── trend_worker.go  # Process trends
│   │   │   │   │       ├── insight_worker.go  # Process insights
│   │   │   │   │       ├── reflection_worker.go  # Process reflections
│   │   │   │   │       ├── report_worker.go  # Generate reports
│   │   │   │   │       ├── snapshot_worker.go  # Generate snapshots
│   │   │   │   │       └── export_worker.go  # Process exports (NEW)
│   │   │   │   ├── moderator/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── report.go  # Report aggregate root
│   │   │   │   │   │   ├── moderation_queue.go  # Moderation queue entity
│   │   │   │   │   │   ├── moderation_decision.go  # Decision entity
│   │   │   │   │   │   ├── review.go  # Review entity
│   │   │   │   │   │   ├── ban.go  # Ban entity (NEW)
│   │   │   │   │   │   ├── mute.go  # Mute entity (NEW)
│   │   │   │   │   │   ├── appeal.go  # Appeal entity (NEW)
│   │   │   │   │   │   ├── flag.go  # Flag entity (NEW)
│   │   │   │   │   │   ├── rule.go  # Moderation rule (NEW)
│   │   │   │   │   │   ├── policy.go  # Moderation policy (NEW)
│   │   │   │   │   │   ├── errors.go
│   │   │   │   │   │   └── events.go  # moderation.report_created, etc.
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # ModerationService interface
│   │   │   │   │   │   ├── service_impl.go
│   │   │   │   │   │   ├── report_service.go  # Report management
│   │   │   │   │   │   ├── queue_service.go  # Queue management
│   │   │   │   │   │   ├── decision_service.go  # Decision processing
│   │   │   │   │   │   ├── review_service.go  # Review management
│   │   │   │   │   │   ├── ban_service.go  # Ban management (NEW)
│   │   │   │   │   │   ├── mute_service.go  # Mute management (NEW)
│   │   │   │   │   │   ├── appeal_service.go  # Appeals (NEW)
│   │   │   │   │   │   ├── rule_service.go  # Rule management (NEW)
│   │   │   │   │   │   ├── policy_service.go  # Policy management (NEW)
│   │   │   │   │   │   ├── automation_service.go  # Auto-moderation (NEW)
│   │   │   │   │   │   ├── safety_service.go  # Safety center (NEW)
│   │   │   │   │   │   ├── analytics_service.go  # Analytics (NEW)
│   │   │   │   │   │   ├── commands.go
│   │   │   │   │   │   ├── queries.go
│   │   │   │   │   │   └── repositories.go
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── report_repo.go
│   │   │   │   │   │   │   ├── queue_repo.go
│   │   │   │   │   │   │   ├── decision_repo.go
│   │   │   │   │   │   │   ├── review_repo.go
│   │   │   │   │   │   │   ├── ban_repo.go  # (NEW)
│   │   │   │   │   │   │   ├── mute_repo.go  # (NEW)
│   │   │   │   │   │   │   ├── appeal_repo.go  # (NEW)
│   │   │   │   │   │   │   ├── rule_repo.go  # (NEW)
│   │   │   │   │   │   │   └── policy_repo.go  # (NEW)
│   │   │   │   │   │   ├── automation/
│   │   │   │   │   │   │   ├── rule_engine.go  # Auto-moderation rules (NEW)
│   │   │   │   │   │   │   └── classifier.go  # Content classification (NEW)
│   │   │   │   │   │   ├── safety/
│   │   │   │   │   │   │   └── safety_center.go  # Safety center (NEW)
│   │   │   │   │   │   └── cache/
│   │   │   │   │   │       └── moderation_cache.go
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── report_handler.go
│   │   │   │   │   │   │   ├── queue_handler.go
│   │   │   │   │   │   │   ├── decision_handler.go
│   │   │   │   │   │   │   ├── ban_handler.go  # (NEW)
│   │   │   │   │   │   │   ├── appeal_handler.go  # (NEW)
│   │   │   │   │   │   │   └── safety_handler.go  # (NEW)
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── report_request.go
│   │   │   │   │   │   │   ├── report_response.go
│   │   │   │   │   │   │   ├── queue_request.go
│   │   │   │   │   │   │   ├── decision_request.go
│   │   │   │   │   │   │   ├── ban_request.go  # (NEW)
│   │   │   │   │   │   │   ├── appeal_request.go  # (NEW)
│   │   │   │   │   │   │   └── safety_response.go  # (NEW)
│   │   │   │   │   │   ├── validators
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   ├── content_consumer.go  # Content events
│   │   │   │   │   │   ├── post_consumer.go  # Post events
│   │   │   │   │   │   ├── comment_consumer.go  # Comment events
│   │   │   │   │   │   └── user_consumer.go  # User events
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── queue_processor_worker.go  # Process moderation queue
│   │   │   │   │       ├── automation_worker.go  # Auto-moderation (NEW)
│   │   │   │   │       ├── appeal_review_worker.go  # Appeal reviews (NEW)
│   │   │   │   │       └── safety_worker.go  # Safety monitoring (NEW)
│   │   │   │   ├── admin/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── role.go  # Admin role entity
│   │   │   │   │   │   ├── permission.go  # Admin permission entity
│   │   │   │   │   │   ├── admin_account.go  # Admin account entity
│   │   │   │   │   │   ├── audit_log.go  # Audit log entity
│   │   │   │   │   │   ├── feature_flag.go  # Feature flag entity
│   │   │   │   │   │   ├── system_setting.go  # System setting entity
│   │   │   │   │   │   ├── config_profile.go  # Configuration profile (NEW)
│   │   │   │   │   │   ├── deployment.go  # Deployment record (NEW)
│   │   │   │   │   │   ├── incident.go  # Incident record (NEW)
│   │   │   │   │   │   ├── errors.go
│   │   │   │   │   │   └── events.go  # admin.audit_log_created
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # AdminService interface
│   │   │   │   │   │   ├── service_impl.go
│   │   │   │   │   │   ├── role_service.go  # Role management
│   │   │   │   │   │   ├── permission_service.go  # Permission management
│   │   │   │   │   │   ├── admin_service.go  # Admin user management
│   │   │   │   │   │   ├── audit_service.go  # Audit logging
│   │   │   │   │   │   ├── feature_flag_service.go  # Feature flag management
│   │   │   │   │   │   ├── settings_service.go  # System settings
│   │   │   │   │   │   ├── config_service.go  # Configuration management (NEW)
│   │   │   │   │   │   ├── deployment_service.go  # Deployment management (NEW)
│   │   │   │   │   │   ├── incident_service.go  # Incident management (NEW)
│   │   │   │   │   │   ├── commands.go
│   │   │   │   │   │   ├── queries.go
│   │   │   │   │   │   └── repositories.go
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── role_repo.go
│   │   │   │   │   │   │   ├── permission_repo.go
│   │   │   │   │   │   │   ├── admin_account_repo.go
│   │   │   │   │   │   │   ├── audit_log_repo.go
│   │   │   │   │   │   │   ├── feature_flag_repo.go
│   │   │   │   │   │   │   ├── settings_repo.go
│   │   │   │   │   │   │   ├── config_repo.go  # (NEW)
│   │   │   │   │   │   │   ├── deployment_repo.go  # (NEW)
│   │   │   │   │   │   │   └── incident_repo.go  # (NEW)
│   │   │   │   │   │   ├── audit/
│   │   │   │   │   │   │   └── audit_logger.go  # Audit logging
│   │   │   │   │   │   └── cache/
│   │   │   │   │   │       └── flag_cache.go  # Feature flag cache
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── admin_handler.go
│   │   │   │   │   │   │   ├── role_handler.go
│   │   │   │   │   │   │   ├── audit_handler.go
│   │   │   │   │   │   │   ├── flags_handler.go
│   │   │   │   │   │   │   ├── settings_handler.go
│   │   │   │   │   │   │   ├── config_handler.go  # (NEW)
│   │   │   │   │   │   │   ├── deployment_handler.go  # (NEW)
│   │   │   │   │   │   │   └── incident_handler.go  # (NEW)
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── admin_request.go
│   │   │   │   │   │   │   ├── admin_response.go
│   │   │   │   │   │   │   ├── role_request.go
│   │   │   │   │   │   │   ├── flag_request.go
│   │   │   │   │   │   │   ├── settings_request.go
│   │   │   │   │   │   │   ├── config_request.go  # (NEW)
│   │   │   │   │   │   │   └── incident_request.go  # (NEW)
│   │   │   │   │   │   ├── validators
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   └── audit_consumer.go  # Consumes audit events
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── audit_log_worker.go  # Process audit logs
│   │   │   │   │       ├── flag_sync_worker.go  # Sync feature flags
│   │   │   │   │       └── config_reload_worker.go  # Reload configurations (NEW)
│   │   │   │   ├── taxonomy/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── category.go  # Category aggregate root
│   │   │   │   │   │   ├── term.go  # Term entity
│   │   │   │   │   │   ├── taxonomy.go  # Taxonomy value object
│   │   │   │   │   │   ├── relationship.go  # Relationship value object
│   │   │   │   │   │   ├── hierarchy.go  # Hierarchy value object
│   │   │   │   │   │   ├── errors.go
│   │   │   │   │   │   └── events.go
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # TaxonomyService interface
│   │   │   │   │   │   ├── service_impl.go
│   │   │   │   │   │   ├── category_service.go  # Category management
│   │   │   │   │   │   ├── term_service.go  # Term management
│   │   │   │   │   │   ├── hierarchy_service.go  # Hierarchy management
│   │   │   │   │   │   ├── relationship_service.go  # Relationship management
│   │   │   │   │   │   ├── import_service.go  # Taxonomy import
│   │   │   │   │   │   ├── export_service.go  # Taxonomy export
│   │   │   │   │   │   ├── commands.go
│   │   │   │   │   │   ├── queries.go
│   │   │   │   │   │   └── repositories.go
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── category_repo.go
│   │   │   │   │   │   │   ├── term_repo.go
│   │   │   │   │   │   │   ├── relationship_repo.go
│   │   │   │   │   │   │   └── hierarchy_repo.go
│   │   │   │   │   │   └── cache/
│   │   │   │   │   │       └── taxonomy_cache.go
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── taxonomy_handler.go
│   │   │   │   │   │   │   ├── category_handler.go
│   │   │   │   │   │   │   ├── term_handler.go
│   │   │   │   │   │   │   └── hierarchy_handler.go
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── category_request.go
│   │   │   │   │   │   │   ├── category_response.go
│   │   │   │   │   │   │   ├── term_request.go
│   │   │   │   │   │   │   └── hierarchy_response.go
│   │   │   │   │   │   ├── validators
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   ├── content_consumer.go
│   │   │   │   │   │   └── forest_consumer.go
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── taxonomy_index_worker.go
│   │   │   │   │       └── category_sync_worker.go
│   │   │   │   ├── localization/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── locale.go  # Locale entity
│   │   │   │   │   │   ├── translation.go  # Translation entity
│   │   │   │   │   │   ├── language.go  # Language entity
│   │   │   │   │   │   ├── localization_string.go  # Localization string entity
│   │   │   │   │   │   ├── errors.go
│   │   │   │   │   │   └── events.go
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # LocalizationService interface
│   │   │   │   │   │   ├── service_impl.go
│   │   │   │   │   │   ├── locale_service.go  # Locale management
│   │   │   │   │   │   ├── translation_service.go  # Translation management
│   │   │   │   │   │   ├── language_service.go  # Language management
│   │   │   │   │   │   ├── string_service.go  # Localization strings
│   │   │   │   │   │   ├── import_service.go  # Import translations
│   │   │   │   │   │   ├── export_service.go  # Export translations
│   │   │   │   │   │   ├── commands.go
│   │   │   │   │   │   ├── queries.go
│   │   │   │   │   │   └── repositories.go
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── locale_repo.go
│   │   │   │   │   │   │   ├── translation_repo.go
│   │   │   │   │   │   │   ├── language_repo.go
│   │   │   │   │   │   │   └── string_repo.go
│   │   │   │   │   │   └── cache/
│   │   │   │   │   │       └── localization_cache.go
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── localization_handler.go
│   │   │   │   │   │   │   ├── translation_handler.go
│   │   │   │   │   │   │   └── language_handler.go
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── locale_request.go
│   │   │   │   │   │   │   ├── locale_response.go
│   │   │   │   │   │   │   └── translation_request.go
│   │   │   │   │   │   ├── validators
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   └── content_consumer.go  # Consume content for localization
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── translation_worker.go  # Process translations
│   │   │   │   │       └── sync_worker.go  # Sync localization data
│   │   │   │   ├── media/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── media.go  # Media aggregate root
│   │   │   │   │   │   ├── image.go  # Image entity
│   │   │   │   │   │   ├── video.go  # Video entity
│   │   │   │   │   │   ├── audio.go  # Audio entity
│   │   │   │   │   │   ├── document.go  # Document entity
│   │   │   │   │   │   ├── media_collection.go  # Media collection entity
│   │   │   │   │   │   ├── errors.go
│   │   │   │   │   │   └── events.go
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # MediaService interface
│   │   │   │   │   │   ├── service_impl.go
│   │   │   │   │   │   ├── upload_service.go  # Upload management
│   │   │   │   │   │   ├── image_service.go  # Image processing
│   │   │   │   │   │   ├── video_service.go  # Video processing
│   │   │   │   │   │   ├── audio_service.go  # Audio processing
│   │   │   │   │   │   ├── document_service.go  # Document processing
│   │   │   │   │   │   ├── collection_service.go  # Collection management
│   │   │   │   │   │   ├── transformation_service.go  # Media transformation
│   │   │   │   │   │   ├── validation_service.go  # Media validation
│   │   │   │   │   │   ├── moderation_service.go  # Media moderation
│   │   │   │   │   │   ├── commands.go
│   │   │   │   │   │   ├── queries.go
│   │   │   │   │   │   └── repositories.go
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── media_repo.go
│   │   │   │   │   │   │   ├── image_repo.go
│   │   │   │   │   │   │   ├── video_repo.go
│   │   │   │   │   │   │   ├── audio_repo.go
│   │   │   │   │   │   │   ├── document_repo.go
│   │   │   │   │   │   │   └── collection_repo.go
│   │   │   │   │   │   ├── storage/
│   │   │   │   │   │   │   ├── s3_storage.go  # S3 storage
│   │   │   │   │   │   │   ├── local_storage.go  # Local storage (dev)
│   │   │   │   │   │   │   └── presigned_url.go  # Presigned URL generation
│   │   │   │   │   │   ├── processor/
│   │   │   │   │   │   │   ├── image_processor.go  # Image processing
│   │   │   │   │   │   │   ├── video_processor.go  # Video processing
│   │   │   │   │   │   │   ├── audio_processor.go  # Audio processing
│   │   │   │   │   │   │   └── document_processor.go  # Document processing
│   │   │   │   │   │   ├── transcoder/
│   │   │   │   │   │   │   ├── image_transcoder.go  # Image transcoding
│   │   │   │   │   │   │   ├── video_transcoder.go  # Video transcoding
│   │   │   │   │   │   │   └── audio_transcoder.go  # Audio transcoding
│   │   │   │   │   │   └── cache/
│   │   │   │   │   │       └── media_cache.go
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── media_handler.go
│   │   │   │   │   │   │   ├── upload_handler.go
│   │   │   │   │   │   │   ├── image_handler.go
│   │   │   │   │   │   │   ├── video_handler.go
│   │   │   │   │   │   │   ├── audio_handler.go
│   │   │   │   │   │   │   └── document_handler.go
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── upload_request.go
│   │   │   │   │   │   │   ├── upload_response.go
│   │   │   │   │   │   │   ├── media_response.go
│   │   │   │   │   │   │   └── transformation_request.go
│   │   │   │   │   │   ├── validators
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   ├── content_consumer.go  # Consume content for media
│   │   │   │   │   │   └── post_consumer.go  # Consume posts for media
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── media_processor_worker.go  # Process media
│   │   │   │   │       ├── image_processor_worker.go  # Process images
│   │   │   │   │       ├── video_processor_worker.go  # Process videos
│   │   │   │   │       ├── audio_processor_worker.go  # Process audio
│   │   │   │   │       ├── transcoding_worker.go  # Transcode media
│   │   │   │   │       └── moderation_worker.go  # Moderate media
│   │   │   │   ├── uploads/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── upload.go  # Upload aggregate root
│   │   │   │   │   │   ├── chunk.go  # Chunk entity
│   │   │   │   │   │   ├── session.go  # Upload session entity
│   │   │   │   │   │   ├── validation.go  # Validation value object
│   │   │   │   │   │   ├── errors.go
│   │   │   │   │   │   └── events.go
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # UploadService interface
│   │   │   │   │   │   ├── service_impl.go
│   │   │   │   │   │   ├── upload_service.go  # Upload management
│   │   │   │   │   │   ├── chunk_service.go  # Chunk management
│   │   │   │   │   │   ├── session_service.go  # Session management
│   │   │   │   │   │   ├── validation_service.go  # Validation
│   │   │   │   │   │   ├── presigned_service.go  # Presigned URL generation
│   │   │   │   │   │   ├── resume_service.go  # Resume uploads
│   │   │   │   │   │   ├── commands.go
│   │   │   │   │   │   ├── queries.go
│   │   │   │   │   │   └── repositories.go
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── upload_repo.go
│   │   │   │   │   │   │   ├── chunk_repo.go
│   │   │   │   │   │   │   └── session_repo.go
│   │   │   │   │   │   ├── storage/
│   │   │   │   │   │   │   ├── s3_storage.go  # S3 storage
│   │   │   │   │   │   │   └── local_storage.go  # Local storage (dev)
│   │   │   │   │   │   └── cache/
│   │   │   │   │   │       └── upload_cache.go
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── upload_handler.go
│   │   │   │   │   │   │   ├── chunk_handler.go
│   │   │   │   │   │   │   ├── resume_handler.go
│   │   │   │   │   │   │   └── presigned_handler.go
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── upload_request.go
│   │   │   │   │   │   │   ├── upload_response.go
│   │   │   │   │   │   │   ├── chunk_request.go
│   │   │   │   │   │   │   └── resume_request.go
│   │   │   │   │   │   ├── validators
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   └── upload_complete_consumer.go  # Consume upload completion
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── upload_cleanup_worker.go  # Clean stale uploads
│   │   │   │   │       └── virus_scan_worker.go  # Virus scan
│   │   │   │   ├── content_creation/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── creation.go  # Creation aggregate root
│   │   │   │   │   │   ├── creation_type.go  # Creation type value object
│   │   │   │   │   │   ├── creation_status.go  # Status enum
│   │   │   │   │   │   ├── content_reference.go  # Reference to book/article
│   │   │   │   │   │   ├── creation_metadata.go  # Metadata value object
│   │   │   │   │   │   ├── creation_analytics.go  # Analytics value object
│   │   │   │   │   │   ├── creation_revenue.go  # Revenue value object
│   │   │   │   │   │   ├── creation_engagement.go  # Engagement value object
│   │   │   │   │   │   ├── creation_moderation.go  # Moderation state value object
│   │   │   │   │   │   ├── creation_lifecycle.go  # Lifecycle value object
│   │   │   │   │   │   ├── creation_visibility.go  # Visibility value object
│   │   │   │   │   │   ├── errors.go  # Content creation errors
│   │   │   │   │   │   └── events.go  # creation.* events
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # ContentCreationService interface
│   │   │   │   │   │   ├── service_impl.go  # ContentCreationService implementation
│   │   │   │   │   │   ├── registry_service.go  # Content type registry
│   │   │   │   │   │   ├── lifecycle_service.go  # Lifecycle management
│   │   │   │   │   │   ├── routing_service.go  # Creation routing
│   │   │   │   │   │   ├── moderation_service.go  # Moderation coordination
│   │   │   │   │   │   ├── analytics_service.go  # Analytics coordination
│   │   │   │   │   │   ├── revenue_service.go  # Revenue coordination
│   │   │   │   │   │   ├── discovery_service.go  # Discovery coordination
│   │   │   │   │   │   ├── commands.go  # Command DTOs
│   │   │   │   │   │   ├── queries.go  # Query DTOs
│   │   │   │   │   │   └── repositories.go  # Repository interfaces
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── creation_repo.go
│   │   │   │   │   │   │   ├── creation_type_repo.go
│   │   │   │   │   │   │   ├── creation_metadata_repo.go
│   │   │   │   │   │   │   └── creation_lifecycle_repo.go
│   │   │   │   │   │   ├── cache/
│   │   │   │   │   │   │   ├── creation_cache.go
│   │   │   │   │   │   │   └── registry_cache.go
│   │   │   │   │   │   └── registry/
│   │   │   │   │   │       ├── type_registry.go
│   │   │   │   │   │       ├── type_loader.go
│   │   │   │   │   │       └── type_validator.go
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── creation_handler.go
│   │   │   │   │   │   │   ├── registry_handler.go
│   │   │   │   │   │   │   └── lifecycle_handler.go
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── creation_request.go
│   │   │   │   │   │   │   ├── creation_response.go
│   │   │   │   │   │   │   ├── registry_request.go
│   │   │   │   │   │   │   └── lifecycle_request.go
│   │   │   │   │   │   ├── validators/
│   │   │   │   │   │   │   ├── creation_validator.go
│   │   │   │   │   │   │   └── type_validator.go
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   ├── book_consumer.go  # Consumes book events
│   │   │   │   │   │   ├── article_consumer.go  # Consumes article events
│   │   │   │   │   │   ├── moderation_consumer.go  # Consumes moderation events
│   │   │   │   │   │   └── revenue_consumer.go  # Consumes revenue events
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── lifecycle_worker.go  # Lifecycle state transitions
│   │   │   │   │       ├── analytics_worker.go  # Analytics processing
│   │   │   │   │       ├── discovery_worker.go  # Discovery updates
│   │   │   │   │       └── cleanup_worker.go  # Stale creation cleanup
│   │   │   │   ├── voice_reading/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── voice_reading.go  # VoiceReading aggregate root
│   │   │   │   │   │   ├── recording.go  # Recording entity
│   │   │   │   │   │   ├── recording_session.go  # Recording session entity
│   │   │   │   │   │   ├── draft.go  # Draft entity
│   │   │   │   │   │   ├── playback_state.go  # Playback state value object
│   │   │   │   │   │   ├── audio_metadata.go  # Audio metadata value object
│   │   │   │   │   │   ├── audio_quality.go  # Audio quality value object
│   │   │   │   │   │   ├── waveform.go  # Waveform value object
│   │   │   │   │   │   ├── synchronization.go  # Sync data value object
│   │   │   │   │   │   ├── timing.go  # Timing value object
│   │   │   │   │   │   ├── reading_position.go  # Reading position value object
│   │   │   │   │   │   ├── moderation_state.go  # Moderation state value object
│   │   │   │   │   │   ├── publication_state.go  # Publication state value object
│   │   │   │   │   │   ├── revenue_state.go  # Revenue state value object
│   │   │   │   │   │   ├── analytics_state.go  # Analytics state value object
│   │   │   │   │   │   ├── version.go  # Version entity
│   │   │   │   │   │   ├── errors.go  # Voice reading errors
│   │   │   │   │   │   └── events.go  # voice.* events
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # VoiceReadingService interface
│   │   │   │   │   │   ├── service_impl.go  # VoiceReadingService implementation
│   │   │   │   │   │   ├── recording_service.go  # Recording management
│   │   │   │   │   │   ├── draft_service.go  # Draft management
│   │   │   │   │   │   ├── playback_service.go  # Playback management
│   │   │   │   │   │   ├── synchronization_service.go  # Sync management
│   │   │   │   │   │   ├── waveform_service.go  # Waveform generation
│   │   │   │   │   │   ├── quality_service.go  # Audio quality analysis
│   │   │   │   │   │   ├── moderation_service.go  # Moderation integration
│   │   │   │   │   │   ├── analytics_service.go  # Analytics integration
│   │   │   │   │   │   ├── revenue_service.go  # Revenue integration
│   │   │   │   │   │   ├── discovery_service.go  # Discovery integration
│   │   │   │   │   │   ├── version_service.go  # Version management
│   │   │   │   │   │   ├── publishing_service.go  # Publishing management
│   │   │   │   │   │   ├── compression_service.go  # Audio compression
│   │   │   │   │   │   ├── normalization_service.go  # Audio normalization
│   │   │   │   │   │   ├── validation_service.go  # Audio validation
│   │   │   │   │   │   ├── metadata_service.go  # Metadata extraction
│   │   │   │   │   │   ├── upload_service.go  # Upload processing
│   │   │   │   │   │   ├── streaming_service.go  # Streaming management
│   │   │   │   │   │   ├── reporting_service.go  # Reporting
│   │   │   │   │   │   ├── commands.go  # Command DTOs
│   │   │   │   │   │   ├── queries.go  # Query DTOs
│   │   │   │   │   │   └── repositories.go  # Repository interfaces
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── voice_reading_repo.go
│   │   │   │   │   │   │   ├── recording_repo.go
│   │   │   │   │   │   │   ├── draft_repo.go
│   │   │   │   │   │   │   ├── playback_repo.go
│   │   │   │   │   │   │   ├── sync_repo.go
│   │   │   │   │   │   │   ├── waveform_repo.go
│   │   │   │   │   │   │   ├── quality_repo.go
│   │   │   │   │   │   │   └── version_repo.go
│   │   │   │   │   │   ├── cache/
│   │   │   │   │   │   │   ├── voice_reading_cache.go
│   │   │   │   │   │   │   ├── playback_cache.go
│   │   │   │   │   │   │   └── waveform_cache.go
│   │   │   │   │   │   ├── processor/
│   │   │   │   │   │   │   ├── audio_processor.go  # Audio processing
│   │   │   │   │   │   │   ├── compression_processor.go  # Compression
│   │   │   │   │   │   │   ├── normalization_processor.go  # Normalization
│   │   │   │   │   │   │   ├── quality_analyzer.go  # Quality analysis
│   │   │   │   │   │   │   ├── waveform_generator.go  # Waveform generation
│   │   │   │   │   │   │   └── metadata_extractor.go  # Metadata extraction
│   │   │   │   │   │   ├── upload/
│   │   │   │   │   │   │   ├── upload_handler.go  # Upload handling
│   │   │   │   │   │   │   ├── chunk_handler.go  # Chunked upload
│   │   │   │   │   │   │   └── resume_handler.go  # Resume upload
│   │   │   │   │   │   ├── streaming/
│   │   │   │   │   │   │   ├── stream_manager.go  # Streaming management
│   │   │   │   │   │   │   └── stream_player.go  # Streaming player
│   │   │   │   │   │   └── storage/
│   │   │   │   │   │       ├── audio_storage.go  # Audio storage
│   │   │   │   │   │       └── waveform_storage.go  # Waveform storage
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── voice_reading_handler.go
│   │   │   │   │   │   │   ├── recording_handler.go
│   │   │   │   │   │   │   ├── draft_handler.go
│   │   │   │   │   │   │   ├── playback_handler.go
│   │   │   │   │   │   │   ├── sync_handler.go
│   │   │   │   │   │   │   ├── waveform_handler.go
│   │   │   │   │   │   │   ├── quality_handler.go
│   │   │   │   │   │   │   ├── streaming_handler.go
│   │   │   │   │   │   │   ├── upload_handler.go
│   │   │   │   │   │   │   └── publishing_handler.go
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── voice_reading_request.go
│   │   │   │   │   │   │   ├── voice_reading_response.go
│   │   │   │   │   │   │   ├── recording_request.go
│   │   │   │   │   │   │   ├── recording_response.go
│   │   │   │   │   │   │   ├── draft_request.go
│   │   │   │   │   │   │   ├── draft_response.go
│   │   │   │   │   │   │   ├── playback_request.go
│   │   │   │   │   │   │   ├── playback_response.go
│   │   │   │   │   │   │   ├── sync_request.go
│   │   │   │   │   │   │   ├── sync_response.go
│   │   │   │   │   │   │   ├── waveform_response.go
│   │   │   │   │   │   │   ├── quality_response.go
│   │   │   │   │   │   │   ├── streaming_request.go
│   │   │   │   │   │   │   ├── upload_request.go
│   │   │   │   │   │   │   ├── upload_response.go
│   │   │   │   │   │   │   └── publishing_request.go
│   │   │   │   │   │   ├── validators/
│   │   │   │   │   │   │   ├── recording_validator.go
│   │   │   │   │   │   │   ├── sync_validator.go
│   │   │   │   │   │   │   └── quality_validator.go
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   ├── book_consumer.go  # Consumes book events
│   │   │   │   │   │   ├── article_consumer.go  # Consumes article events
│   │   │   │   │   │   ├── moderation_consumer.go  # Consumes moderation events
│   │   │   │   │   │   ├── notification_consumer.go  # Consumes notification events
│   │   │   │   │   │   └── revenue_consumer.go  # Consumes revenue events
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── audio_processing_worker.go  # Audio processing
│   │   │   │   │       ├── waveform_generation_worker.go  # Waveform generation
│   │   │   │   │       ├── sync_generation_worker.go  # Sync generation
│   │   │   │   │       ├── quality_analysis_worker.go  # Quality analysis
│   │   │   │   │       ├── moderation_worker.go  # Moderation processing
│   │   │   │   │       ├── publishing_worker.go  # Publishing processing
│   │   │   │   │       ├── analytics_worker.go  # Analytics processing
│   │   │   │   │       ├── revenue_worker.go  # Revenue processing
│   │   │   │   │       ├── cleanup_worker.go  # Stale cleanup
│   │   │   │   │       ├── compression_worker.go  # Compression
│   │   │   │   │       ├── normalization_worker.go  # Normalization
│   │   │   │   │       ├── thumbnail_worker.go  # Thumbnail generation
│   │   │   │   │       └── versioning_worker.go  # Version management
│   │   │   │   ├── text_edit/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── text_edit.go  # TextEdit aggregate root
│   │   │   │   │   │   ├── edit_project.go  # Edit project entity
│   │   │   │   │   │   ├── timeline.go  # Timeline entity
│   │   │   │   │   │   ├── scene.go  # Scene entity
│   │   │   │   │   │   ├── effect.go  # Effect entity
│   │   │   │   │   │   ├── animation.go  # Animation entity
│   │   │   │   │   │   ├── transition.go  # Transition entity
│   │   │   │   │   │   ├── overlay.go  # Overlay entity
│   │   │   │   │   │   ├── audio_layer.go  # Audio layer entity
│   │   │   │   │   │   ├── visual_layer.go  # Visual layer entity
│   │   │   │   │   │   ├── emoji_layer.go  # Emoji layer entity
│   │   │   │   │   │   ├── typography_layer.go  # Typography layer entity
│   │   │   │   │   │   ├── mood_layer.go  # Mood layer entity
│   │   │   │   │   │   ├── interactive_layer.go  # Interactive layer entity
│   │   │   │   │   │   ├── reaction_layer.go  # Reaction layer entity
│   │   │   │   │   │   ├── background_layer.go  # Background layer entity
│   │   │   │   │   │   ├── draft.go  # Draft entity
│   │   │   │   │   │   ├── version.go  # Version entity
│   │   │   │   │   │   ├── preview.go  # Preview entity
│   │   │   │   │   │   ├── moderation_state.go  # Moderation state
│   │   │   │   │   │   ├── publication_state.go  # Publication state
│   │   │   │   │   │   ├── analytics_state.go  # Analytics state
│   │   │   │   │   │   ├── errors.go  # Text edit errors
│   │   │   │   │   │   └── events.go  # edit.* events
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # TextEditService interface
│   │   │   │   │   │   ├── service_impl.go  # TextEditService implementation
│   │   │   │   │   │   ├── project_service.go  # Project management
│   │   │   │   │   │   ├── timeline_service.go  # Timeline management
│   │   │   │   │   │   ├── scene_service.go  # Scene management
│   │   │   │   │   │   ├── effect_service.go  # Effect management
│   │   │   │   │   │   ├── animation_service.go  # Animation management
│   │   │   │   │   │   ├── transition_service.go  # Transition management
│   │   │   │   │   │   ├── overlay_service.go  # Overlay management
│   │   │   │   │   │   ├── layer_service.go  # Layer management
│   │   │   │   │   │   ├── draft_service.go  # Draft management
│   │   │   │   │   │   ├── preview_service.go  # Preview generation
│   │   │   │   │   │   ├── validation_service.go  # Auto-validation
│   │   │   │   │   │   ├── publishing_service.go  # Publishing management
│   │   │   │   │   │   ├── version_service.go  # Version management
│   │   │   │   │   │   ├── moderation_service.go  # Moderation integration
│   │   │   │   │   │   ├── analytics_service.go  # Analytics integration
│   │   │   │   │   │   ├── ranking_service.go  # Ranking integration
│   │   │   │   │   │   ├── discovery_service.go  # Discovery integration
│   │   │   │   │   │   ├── synchronization_service.go  # Sync management
│   │   │   │   │   │   ├── renderer_service.go  # Rendering management
│   │   │   │   │   │   ├── commands.go  # Command DTOs
│   │   │   │   │   │   ├── queries.go  # Query DTOs
│   │   │   │   │   │   └── repositories.go  # Repository interfaces
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── text_edit_repo.go
│   │   │   │   │   │   │   ├── project_repo.go
│   │   │   │   │   │   │   ├── timeline_repo.go
│   │   │   │   │   │   │   ├── scene_repo.go
│   │   │   │   │   │   │   ├── effect_repo.go
│   │   │   │   │   │   │   ├── animation_repo.go
│   │   │   │   │   │   │   ├── transition_repo.go
│   │   │   │   │   │   │   ├── overlay_repo.go
│   │   │   │   │   │   │   ├── layer_repo.go
│   │   │   │   │   │   │   ├── draft_repo.go
│   │   │   │   │   │   │   ├── preview_repo.go
│   │   │   │   │   │   │   └── version_repo.go
│   │   │   │   │   │   ├── cache/
│   │   │   │   │   │   │   ├── text_edit_cache.go
│   │   │   │   │   │   │   ├── timeline_cache.go
│   │   │   │   │   │   │   └── preview_cache.go
│   │   │   │   │   │   ├── renderer/
│   │   │   │   │   │   │   ├── timeline_renderer.go  # Timeline rendering
│   │   │   │   │   │   │   ├── scene_renderer.go  # Scene rendering
│   │   │   │   │   │   │   ├── effect_renderer.go  # Effect rendering
│   │   │   │   │   │   │   ├── animation_renderer.go  # Animation rendering
│   │   │   │   │   │   │   ├── transition_renderer.go  # Transition rendering
│   │   │   │   │   │   │   ├── overlay_renderer.go  # Overlay rendering
│   │   │   │   │   │   │   ├── layer_renderer.go  # Layer rendering
│   │   │   │   │   │   │   └── preview_generator.go  # Preview generation
│   │   │   │   │   │   ├── validator/
│   │   │   │   │   │   │   ├── timeline_validator.go  # Timeline validation
│   │   │   │   │   │   │   ├── effect_validator.go  # Effect validation
│   │   │   │   │   │   │   └── asset_validator.go  # Asset validation
│   │   │   │   │   │   └── storage/
│   │   │   │   │   │       ├── project_storage.go  # Project storage
│   │   │   │   │   │       └── asset_storage.go  # Asset storage
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── text_edit_handler.go
│   │   │   │   │   │   │   ├── project_handler.go
│   │   │   │   │   │   │   ├── timeline_handler.go
│   │   │   │   │   │   │   ├── scene_handler.go
│   │   │   │   │   │   │   ├── effect_handler.go
│   │   │   │   │   │   │   ├── animation_handler.go
│   │   │   │   │   │   │   ├── transition_handler.go
│   │   │   │   │   │   │   ├── overlay_handler.go
│   │   │   │   │   │   │   ├── layer_handler.go
│   │   │   │   │   │   │   ├── draft_handler.go
│   │   │   │   │   │   │   ├── preview_handler.go
│   │   │   │   │   │   │   ├── publishing_handler.go
│   │   │   │   │   │   │   └── version_handler.go
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── text_edit_request.go
│   │   │   │   │   │   │   ├── text_edit_response.go
│   │   │   │   │   │   │   ├── project_request.go
│   │   │   │   │   │   │   ├── project_response.go
│   │   │   │   │   │   │   ├── timeline_request.go
│   │   │   │   │   │   │   ├── timeline_response.go
│   │   │   │   │   │   │   ├── scene_request.go
│   │   │   │   │   │   │   ├── scene_response.go
│   │   │   │   │   │   │   ├── effect_request.go
│   │   │   │   │   │   │   ├── effect_response.go
│   │   │   │   │   │   │   ├── animation_request.go
│   │   │   │   │   │   │   ├── animation_response.go
│   │   │   │   │   │   │   ├── transition_request.go
│   │   │   │   │   │   │   ├── transition_response.go
│   │   │   │   │   │   │   ├── overlay_request.go
│   │   │   │   │   │   │   ├── overlay_response.go
│   │   │   │   │   │   │   ├── layer_request.go
│   │   │   │   │   │   │   ├── layer_response.go
│   │   │   │   │   │   │   ├── draft_request.go
│   │   │   │   │   │   │   ├── draft_response.go
│   │   │   │   │   │   │   ├── preview_request.go
│   │   │   │   │   │   │   ├── preview_response.go
│   │   │   │   │   │   │   ├── publishing_request.go
│   │   │   │   │   │   │   └── version_request.go
│   │   │   │   │   │   ├── validators/
│   │   │   │   │   │   │   ├── timeline_validator.go
│   │   │   │   │   │   │   ├── effect_validator.go
│   │   │   │   │   │   │   └── layer_validator.go
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   ├── book_consumer.go  # Consumes book events
│   │   │   │   │   │   ├── moderation_consumer.go  # Consumes moderation events
│   │   │   │   │   │   └── analytics_consumer.go  # Consumes analytics events
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── preview_generation_worker.go  # Preview generation
│   │   │   │   │       ├── validation_worker.go  # Auto-validation
│   │   │   │   │       ├── rendering_worker.go  # Rendering
│   │   │   │   │       ├── publishing_worker.go  # Publishing processing
│   │   │   │   │       ├── analytics_worker.go  # Analytics processing
│   │   │   │   │       ├── moderation_worker.go  # Moderation processing
│   │   │   │   │       ├── ranking_worker.go  # Ranking updates
│   │   │   │   │       ├── versioning_worker.go  # Version management
│   │   │   │   │       └── cleanup_worker.go  # Stale cleanup
│   │   │   │   ├── synchronization_engine/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── sync_data.go  # SyncData aggregate root
│   │   │   │   │   │   ├── sync_session.go  # Sync session entity
│   │   │   │   │   │   ├── sync_point.go  # Sync point entity
│   │   │   │   │   │   ├── sync_position.go  # Sync position value object
│   │   │   │   │   │   ├── sentence_sync.go  # Sentence sync value object
│   │   │   │   │   │   ├── paragraph_sync.go  # Paragraph sync value object
│   │   │   │   │   │   ├── page_sync.go  # Page sync value object
│   │   │   │   │   │   ├── word_sync.go  # Word sync value object
│   │   │   │   │   │   ├── timing_sync.go  # Timing sync value object
│   │   │   │   │   │   ├── progress_sync.go  # Progress sync value object
│   │   │   │   │   │   ├── resume_sync.go  # Resume sync value object
│   │   │   │   │   │   ├── device_sync.go  # Device sync value object
│   │   │   │   │   │   ├── offline_sync.go  # Offline sync value object
│   │   │   │   │   │   ├── sync_conflict.go  # Sync conflict value object
│   │   │   │   │   │   ├── errors.go  # Sync errors
│   │   │   │   │   │   └── events.go  # sync.* events
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # SyncService interface
│   │   │   │   │   │   ├── service_impl.go  # SyncService implementation
│   │   │   │   │   │   ├── session_service.go  # Session management
│   │   │   │   │   │   ├── position_service.go  # Position management
│   │   │   │   │   │   ├── sentence_service.go  # Sentence sync
│   │   │   │   │   │   ├── paragraph_service.go  # Paragraph sync
│   │   │   │   │   │   ├── page_service.go  # Page sync
│   │   │   │   │   │   ├── word_service.go  # Word sync
│   │   │   │   │   │   ├── timing_service.go  # Timing sync
│   │   │   │   │   │   ├── progress_service.go  # Progress sync
│   │   │   │   │   │   ├── resume_service.go  # Resume sync
│   │   │   │   │   │   ├── device_service.go  # Device sync
│   │   │   │   │   │   ├── offline_service.go  # Offline sync
│   │   │   │   │   │   ├── conflict_service.go  # Conflict resolution
│   │   │   │   │   │   ├── alignment_service.go  # Alignment
│   │   │   │   │   │   ├── manual_service.go  # Manual sync
│   │   │   │   │   │   ├── automatic_service.go  # Automatic sync
│   │   │   │   │   │   ├── commands.go  # Command DTOs
│   │   │   │   │   │   ├── queries.go  # Query DTOs
│   │   │   │   │   │   └── repositories.go  # Repository interfaces
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── sync_repo.go
│   │   │   │   │   │   │   ├── session_repo.go
│   │   │   │   │   │   │   ├── position_repo.go
│   │   │   │   │   │   │   ├── progress_repo.go
│   │   │   │   │   │   │   └── conflict_repo.go
│   │   │   │   │   │   ├── cache/
│   │   │   │   │   │   │   ├── sync_cache.go
│   │   │   │   │   │   │   ├── position_cache.go
│   │   │   │   │   │   │   └── session_cache.go
│   │   │   │   │   │   ├── aligner/
│   │   │   │   │   │   │   ├── sentence_aligner.go  # Sentence alignment
│   │   │   │   │   │   │   ├── paragraph_aligner.go  # Paragraph alignment
│   │   │   │   │   │   │   ├── page_aligner.go  # Page alignment
│   │   │   │   │   │   │   └── word_aligner.go  # Word alignment
│   │   │   │   │   │   ├── resolver/
│   │   │   │   │   │   │   ├── conflict_resolver.go  # Conflict resolution
│   │   │   │   │   │   │   └── merge_resolver.go  # Merge resolution
│   │   │   │   │   │   └── storage/
│   │   │   │   │   │       ├── sync_storage.go  # Sync storage
│   │   │   │   │   │       └── session_storage.go  # Session storage
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── sync_handler.go
│   │   │   │   │   │   │   ├── session_handler.go
│   │   │   │   │   │   │   ├── position_handler.go
│   │   │   │   │   │   │   ├── progress_handler.go
│   │   │   │   │   │   │   ├── resume_handler.go
│   │   │   │   │   │   │   ├── device_handler.go
│   │   │   │   │   │   │   ├── offline_handler.go
│   │   │   │   │   │   │   └── conflict_handler.go
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── sync_request.go
│   │   │   │   │   │   │   ├── sync_response.go
│   │   │   │   │   │   │   ├── session_request.go
│   │   │   │   │   │   │   ├── session_response.go
│   │   │   │   │   │   │   ├── position_request.go
│   │   │   │   │   │   │   ├── position_response.go
│   │   │   │   │   │   │   ├── progress_request.go
│   │   │   │   │   │   │   ├── progress_response.go
│   │   │   │   │   │   │   ├── resume_request.go
│   │   │   │   │   │   │   ├── resume_response.go
│   │   │   │   │   │   │   ├── device_request.go
│   │   │   │   │   │   │   ├── device_response.go
│   │   │   │   │   │   │   ├── offline_request.go
│   │   │   │   │   │   │   └── conflict_request.go
│   │   │   │   │   │   ├── validators/
│   │   │   │   │   │   │   ├── sync_validator.go
│   │   │   │   │   │   │   └── position_validator.go
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   ├── voice_reading_consumer.go  # Consumes voice reading events
│   │   │   │   │   │   ├── text_edit_consumer.go  # Consumes text edit events
│   │   │   │   │   │   ├── reading_progress_consumer.go  # Consumes reading progress events
│   │   │   │   │   │   └── playback_consumer.go  # Consumes playback events
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── sync_worker.go  # Synchronization processing
│   │   │   │   │       ├── alignment_worker.go  # Alignment processing
│   │   │   │   │       ├── conflict_worker.go  # Conflict resolution
│   │   │   │   │       ├── progress_worker.go  # Progress processing
│   │   │   │   │       ├── offline_worker.go  # Offline processing
│   │   │   │   │       ├── cleanup_worker.go  # Stale sync cleanup
│   │   │   │   │       └── cache_worker.go  # Cache management
│   │   │   │   ├── creator_dashboard/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── dashboard.go  # Dashboard aggregate root
│   │   │   │   │   │   ├── publisher_profile.go  # Creator profile entity
│   │   │   │   │   │   ├── publisher_statistics.go  # Creator statistics entity
│   │   │   │   │   │   ├── publisher_analytics.go  # Creator analytics entity
│   │   │   │   │   │   ├── publisher_revenue.go  # Creator revenue entity
│   │   │   │   │   │   ├── publisher_growth.go  # Creator growth entity
│   │   │   │   │   │   ├── publisher_achievements.go  # Creator achievements entity
│   │   │   │   │   │   ├── publisher_milestones.go  # Creator milestones entity
│   │   │   │   │   │   ├── publisher_insights.go  # Creator insights entity
│   │   │   │   │   │   ├── publisher_goals.go  # Creator goals entity
│   │   │   │   │   │   ├── errors.go  # Dashboard errors
│   │   │   │   │   │   └── events.go  # dashboard.* events
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # DashboardService interface
│   │   │   │   │   │   ├── service_impl.go  # DashboardService implementation
│   │   │   │   │   │   ├── analytics_service.go  # Analytics aggregation
│   │   │   │   │   │   ├── revenue_service.go  # Revenue aggregation
│   │   │   │   │   │   ├── statistics_service.go  # Statistics aggregation
│   │   │   │   │   │   ├── growth_service.go  # Growth tracking
│   │   │   │   │   │   ├── achievement_service.go  # Achievement tracking
│   │   │   │   │   │   ├── milestone_service.go  # Milestone tracking
│   │   │   │   │   │   ├── insight_service.go  # Insight generation
│   │   │   │   │   │   ├── goal_service.go  # Goal management
│   │   │   │   │   │   ├── notification_service.go  # Notification management
│   │   │   │   │   │   ├── draft_service.go  # Draft management
│   │   │   │   │   │   ├── publishing_service.go  # Publishing management
│   │   │   │   │   │   ├── commands.go  # Command DTOs
│   │   │   │   │   │   ├── queries.go  # Query DTOs
│   │   │   │   │   │   └── repositories.go  # Repository interfaces
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── dashboard_repo.go
│   │   │   │   │   │   │   ├── creator_statistics_repo.go
│   │   │   │   │   │   │   ├── creator_analytics_repo.go
│   │   │   │   │   │   │   ├── creator_revenue_repo.go
│   │   │   │   │   │   │   ├── creator_growth_repo.go
│   │   │   │   │   │   │   ├── creator_achievements_repo.go
│   │   │   │   │   │   │   └── creator_milestones_repo.go
│   │   │   │   │   │   ├── cache/
│   │   │   │   │   │   │   ├── dashboard_cache.go
│   │   │   │   │   │   │   └── statistics_cache.go
│   │   │   │   │   │   └── aggregator/
│   │   │   │   │   │       ├── analytics_aggregator.go  # Analytics aggregation
│   │   │   │   │   │       ├── revenue_aggregator.go  # Revenue aggregation
│   │   │   │   │   │       └── statistics_aggregator.go  # Statistics aggregation
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── dashboard_handler.go
│   │   │   │   │   │   │   ├── analytics_handler.go
│   │   │   │   │   │   │   ├── revenue_handler.go
│   │   │   │   │   │   │   ├── statistics_handler.go
│   │   │   │   │   │   │   ├── growth_handler.go
│   │   │   │   │   │   │   ├── achievements_handler.go
│   │   │   │   │   │   │   ├── milestones_handler.go
│   │   │   │   │   │   │   ├── insights_handler.go
│   │   │   │   │   │   │   └── goals_handler.go
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── dashboard_request.go
│   │   │   │   │   │   │   ├── dashboard_response.go
│   │   │   │   │   │   │   ├── analytics_request.go
│   │   │   │   │   │   │   ├── analytics_response.go
│   │   │   │   │   │   │   ├── revenue_request.go
│   │   │   │   │   │   │   ├── revenue_response.go
│   │   │   │   │   │   │   ├── statistics_response.go
│   │   │   │   │   │   │   ├── growth_response.go
│   │   │   │   │   │   │   ├── achievements_response.go
│   │   │   │   │   │   │   ├── milestones_response.go
│   │   │   │   │   │   │   ├── insights_response.go
│   │   │   │   │   │   │   └── goals_request.go
│   │   │   │   │   │   ├── validators/
│   │   │   │   │   │   │   └── dashboard_validator.go
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   ├── voice_reading_consumer.go  # Consumes voice reading events
│   │   │   │   │   │   ├── text_edit_consumer.go  # Consumes text edit events
│   │   │   │   │   │   ├── analytics_consumer.go  # Consumes analytics events
│   │   │   │   │   │   ├── revenue_consumer.go  # Consumes revenue events
│   │   │   │   │   │   └── notification_consumer.go  # Consumes notification events
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── analytics_aggregation_worker.go  # Analytics aggregation
│   │   │   │   │       ├── revenue_aggregation_worker.go  # Revenue aggregation
│   │   │   │   │       ├── statistics_worker.go  # Statistics processing
│   │   │   │   │       ├── growth_worker.go  # Growth tracking
│   │   │   │   │       ├── achievement_worker.go  # Achievement tracking
│   │   │   │   │       ├── milestone_worker.go  # Milestone tracking
│   │   │   │   │       ├── insight_worker.go  # Insight generation
│   │   │   │   │       └── notification_worker.go  # Notification processing
│   │   │   │   ├── community_creations/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── community_creation.go  # CommunityCreation aggregate root
│   │   │   │   │   │   ├── creation_card.go  # Creation card entity
│   │   │   │   │   │   ├── creation_feed.go  # Creation feed entity
│   │   │   │   │   │   ├── creation_tab.go  # Creation tab value object
│   │   │   │   │   │   ├── creation_filter.go  # Creation filter value object
│   │   │   │   │   │   ├── creation_sort.go  # Creation sort value object
│   │   │   │   │   │   ├── trending_score.go  # Trending score value object
│   │   │   │   │   │   ├── popularity_score.go  # Popularity score value object
│   │   │   │   │   │   ├── relevance_score.go  # Relevance score value object
│   │   │   │   │   │   ├── quality_score.go  # Quality score value object
│   │   │   │   │   │   ├── freshness_score.go  # Freshness score value object
│   │   │   │   │   │   ├── engagement_score.go  # Engagement score value object
│   │   │   │   │   │   ├── errors.go  # Community errors
│   │   │   │   │   │   └── events.go  # community.* events
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # CommunityService interface
│   │   │   │   │   │   ├── service_impl.go  # CommunityService implementation
│   │   │   │   │   │   ├── feed_service.go  # Feed generation
│   │   │   │   │   │   ├── tab_service.go  # Tab management
│   │   │   │   │   │   ├── filter_service.go  # Filtering
│   │   │   │   │   │   ├── sort_service.go  # Sorting
│   │   │   │   │   │   ├── ranking_service.go  # Ranking
│   │   │   │   │   │   ├── trending_service.go  # Trending calculation
│   │   │   │   │   │   ├── popularity_service.go  # Popularity calculation
│   │   │   │   │   │   ├── relevance_service.go  # Relevance calculation
│   │   │   │   │   │   ├── quality_service.go  # Quality scoring
│   │   │   │   │   │   ├── freshness_service.go  # Freshness scoring
│   │   │   │   │   │   ├── engagement_service.go  # Engagement scoring
│   │   │   │   │   │   ├── discovery_service.go  # Discovery
│   │   │   │   │   │   ├── recommendation_service.go  # Recommendations
│   │   │   │   │   │   ├── commands.go  # Command DTOs
│   │   │   │   │   │   ├── queries.go  # Query DTOs
│   │   │   │   │   │   └── repositories.go  # Repository interfaces
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── community_creation_repo.go
│   │   │   │   │   │   │   ├── feed_repo.go
│   │   │   │   │   │   │   └── card_repo.go
│   │   │   │   │   │   ├── cache/
│   │   │   │   │   │   │   ├── feed_cache.go
│   │   │   │   │   │   │   ├── ranking_cache.go
│   │   │   │   │   │   │   └── discovery_cache.go
│   │   │   │   │   │   ├── ranking/
│   │   │   │   │   │   │   ├── trending_ranker.go  # Trending ranking
│   │   │   │   │   │   │   ├── popularity_ranker.go  # Popularity ranking
│   │   │   │   │   │   │   ├── relevance_ranker.go  # Relevance ranking
│   │   │   │   │   │   │   ├── quality_ranker.go  # Quality ranking
│   │   │   │   │   │   │   └── freshness_ranker.go  # Freshness ranking
│   │   │   │   │   │   └── scorer/
│   │   │   │   │   │       ├── trending_scorer.go  # Trending scoring
│   │   │   │   │   │       ├── popularity_scorer.go  # Popularity scoring
│   │   │   │   │   │       ├── relevance_scorer.go  # Relevance scoring
│   │   │   │   │   │       ├── quality_scorer.go  # Quality scoring
│   │   │   │   │   │       └── freshness_scorer.go  # Freshness scoring
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── community_handler.go
│   │   │   │   │   │   │   ├── feed_handler.go
│   │   │   │   │   │   │   ├── tab_handler.go
│   │   │   │   │   │   │   ├── filter_handler.go
│   │   │   │   │   │   │   ├── sort_handler.go
│   │   │   │   │   │   │   ├── ranking_handler.go
│   │   │   │   │   │   │   ├── trending_handler.go
│   │   │   │   │   │   │   ├── discovery_handler.go
│   │   │   │   │   │   │   └── recommendation_handler.go
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── community_request.go
│   │   │   │   │   │   │   ├── community_response.go
│   │   │   │   │   │   │   ├── feed_request.go
│   │   │   │   │   │   │   ├── feed_response.go
│   │   │   │   │   │   │   ├── tab_response.go
│   │   │   │   │   │   │   ├── filter_request.go
│   │   │   │   │   │   │   ├── sort_request.go
│   │   │   │   │   │   │   ├── ranking_request.go
│   │   │   │   │   │   │   ├── ranking_response.go
│   │   │   │   │   │   │   ├── trending_response.go
│   │   │   │   │   │   │   ├── discovery_response.go
│   │   │   │   │   │   │   └── recommendation_response.go
│   │   │   │   │   │   ├── validators/
│   │   │   │   │   │   │   ├── filter_validator.go
│   │   │   │   │   │   │   └── sort_validator.go
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   ├── voice_reading_consumer.go  # Consumes voice reading events
│   │   │   │   │   │   ├── text_edit_consumer.go  # Consumes text edit events
│   │   │   │   │   │   ├── content_creation_consumer.go  # Consumes content creation events
│   │   │   │   │   │   ├── engagement_consumer.go  # Consumes engagement events
│   │   │   │   │   │   └── analytics_consumer.go  # Consumes analytics events
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── feed_generation_worker.go  # Feed generation
│   │   │   │   │       ├── ranking_worker.go  # Ranking updates
│   │   │   │   │       ├── trending_worker.go  # Trending updates
│   │   │   │   │       ├── popularity_worker.go  # Popularity updates
│   │   │   │   │       ├── discovery_worker.go  # Discovery updates
│   │   │   │   │       ├── recommendation_worker.go  # Recommendation updates
│   │   │   │   │       └── cache_worker.go  # Cache management
│   │   │   │   ├── advertisement/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── advertisement.go  # Advertisement aggregate root
│   │   │   │   │   │   ├── ad_playback.go  # Ad playback entity
│   │   │   │   │   │   ├── ad_impression.go  # Ad impression entity
│   │   │   │   │   │   ├── ad_revenue.go  # Ad revenue entity
│   │   │   │   │   │   ├── ad_policy.go  # Ad policy entity
│   │   │   │   │   │   ├── religious_policy.go  # Religious policy entity
│   │   │   │   │   │   ├── ad_skip_rule.go  # Skip rule value object
│   │   │   │   │   │   ├── ad_resume.go  # Resume state value object
│   │   │   │   │   │   ├── ad_priority.go  # Ad priority value object
│   │   │   │   │   │   ├── ad_duration.go  # Ad duration value object
│   │   │   │   │   │   ├── errors.go  # Ad errors
│   │   │   │   │   │   └── events.go  # ad.* events
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # AdvertisementService interface
│   │   │   │   │   │   ├── service_impl.go  # AdvertisementService implementation
│   │   │   │   │   │   ├── playback_service.go  # Playback management
│   │   │   │   │   │   ├── revenue_service.go  # Revenue tracking
│   │   │   │   │   │   ├── policy_service.go  # Policy enforcement
│   │   │   │   │   │   ├── religious_policy_service.go  # Religious policy enforcement
│   │   │   │   │   │   ├── resume_service.go  # Resume management
│   │   │   │   │   │   ├── impression_service.go  # Impression tracking
│   │   │   │   │   │   ├── skip_service.go  # Skip rule management
│   │   │   │   │   │   ├── priority_service.go  # Priority management
│   │   │   │   │   │   ├── commands.go  # Command DTOs
│   │   │   │   │   │   ├── queries.go  # Query DTOs
│   │   │   │   │   │   └── repositories.go  # Repository interfaces
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── ad_repo.go
│   │   │   │   │   │   │   ├── impression_repo.go
│   │   │   │   │   │   │   ├── revenue_repo.go
│   │   │   │   │   │   │   └── policy_repo.go
│   │   │   │   │   │   ├── cache/
│   │   │   │   │   │   │   ├── ad_cache.go
│   │   │   │   │   │   │   └── policy_cache.go
│   │   │   │   │   │   ├── policy/
│   │   │   │   │   │   │   ├── religious_policy.go  # Religious policy
│   │   │   │   │   │   │   ├── skip_policy.go  # Skip policy
│   │   │   │   │   │   │   └── priority_policy.go  # Priority policy
│   │   │   │   │   │   └── tracker/
│   │   │   │   │   │       ├── impression_tracker.go  # Impression tracking
│   │   │   │   │   │       └── revenue_tracker.go  # Revenue tracking
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── advertisement_handler.go
│   │   │   │   │   │   │   ├── playback_handler.go
│   │   │   │   │   │   │   ├── revenue_handler.go
│   │   │   │   │   │   │   ├── policy_handler.go
│   │   │   │   │   │   │   ├── religious_policy_handler.go
│   │   │   │   │   │   │   └── impression_handler.go
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── ad_request.go
│   │   │   │   │   │   │   ├── ad_response.go
│   │   │   │   │   │   │   ├── playback_request.go
│   │   │   │   │   │   │   ├── playback_response.go
│   │   │   │   │   │   │   ├── revenue_request.go
│   │   │   │   │   │   │   ├── revenue_response.go
│   │   │   │   │   │   │   ├── policy_request.go
│   │   │   │   │   │   │   ├── policy_response.go
│   │   │   │   │   │   │   ├── religious_policy_request.go
│   │   │   │   │   │   │   └── impression_request.go
│   │   │   │   │   │   ├── validators/
│   │   │   │   │   │   │   └── ad_validator.go
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   ├── voice_reading_consumer.go  # Consumes voice reading events
│   │   │   │   │   │   ├── playback_consumer.go  # Consumes playback events
│   │   │   │   │   │   └── revenue_consumer.go  # Consumes revenue events
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── revenue_tracking_worker.go  # Revenue tracking
│   │   │   │   │       ├── impression_worker.go  # Impression processing
│   │   │   │   │       ├── policy_worker.go  # Policy enforcement
│   │   │   │   │       └── cleanup_worker.go  # Stale ad cleanup
│   │   │   │   ├── community_feed/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── feed.go  # Feed aggregate root
│   │   │   │   │   │   ├── feed_item.go  # Feed item entity
│   │   │   │   │   │   ├── feed_entry.go  # Feed entry entity
│   │   │   │   │   │   ├── feed_type.go  # Feed type value object
│   │   │   │   │   │   ├── feed_filter.go  # Feed filter value object
│   │   │   │   │   │   ├── feed_sort.go  # Feed sort value object
│   │   │   │   │   │   ├── feed_personalization.go  # Personalization value object
│   │   │   │   │   │   ├── errors.go  # Feed errors
│   │   │   │   │   │   └── events.go  # feed.* events
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # FeedService interface
│   │   │   │   │   │   ├── service_impl.go  # FeedService implementation
│   │   │   │   │   │   ├── generation_service.go  # Feed generation
│   │   │   │   │   │   ├── personalization_service.go  # Personalization
│   │   │   │   │   │   ├── filtering_service.go  # Filtering
│   │   │   │   │   │   ├── sorting_service.go  # Sorting
│   │   │   │   │   │   ├── trending_service.go  # Trending feed
│   │   │   │   │   │   ├── following_service.go  # Following feed
│   │   │   │   │   │   ├── recommendation_service.go  # Recommendation feed
│   │   │   │   │   │   ├── for_you_service.go  # For You feed
│   │   │   │   │   │   ├── commands.go  # Command DTOs
│   │   │   │   │   │   ├── queries.go  # Query DTOs
│   │   │   │   │   │   └── repositories.go  # Repository interfaces
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── feed_repo.go
│   │   │   │   │   │   │   └── feed_item_repo.go
│   │   │   │   │   │   ├── cache/
│   │   │   │   │   │   │   ├── feed_cache.go
│   │   │   │   │   │   │   └── personalization_cache.go
│   │   │   │   │   │   └── generator/
│   │   │   │   │   │       ├── feed_generator.go  # Feed generation
│   │   │   │   │   │       ├── personalizer.go  # Personalization
│   │   │   │   │   │       └── ranker.go  # Ranking
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── feed_handler.go
│   │   │   │   │   │   │   ├── following_handler.go
│   │   │   │   │   │   │   ├── trending_handler.go
│   │   │   │   │   │   │   ├── recommendation_handler.go
│   │   │   │   │   │   │   └── for_you_handler.go
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── feed_request.go
│   │   │   │   │   │   │   ├── feed_response.go
│   │   │   │   │   │   │   ├── following_request.go
│   │   │   │   │   │   │   ├── trending_request.go
│   │   │   │   │   │   │   ├── recommendation_request.go
│   │   │   │   │   │   │   └── for_you_request.go
│   │   │   │   │   │   ├── validators/
│   │   │   │   │   │   │   └── feed_validator.go
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   ├── community_creations_consumer.go  # Consumes community creation events
│   │   │   │   │   │   ├── engagement_consumer.go  # Consumes engagement events
│   │   │   │   │   │   └── following_consumer.go  # Consumes following events
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── feed_generation_worker.go  # Feed generation
│   │   │   │   │       ├── personalization_worker.go  # Personalization
│   │   │   │   │       ├── trending_worker.go  # Trending updates
│   │   │   │   │       └── cache_worker.go  # Cache management
│   │   │   │   ├── creator_analytics/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── publisher_analytics.go  # CreatorAnalytics aggregate root
│   │   │   │   │   │   ├── listening_analytics.go  # Listening analytics entity
│   │   │   │   │   │   ├── reading_analytics.go  # Reading analytics entity
│   │   │   │   │   │   ├── retention_analytics.go  # Retention analytics entity
│   │   │   │   │   │   ├── audience_analytics.go  # Audience analytics entity
│   │   │   │   │   │   ├── content_analytics.go  # Content analytics entity
│   │   │   │   │   │   ├── revenue_analytics.go  # Revenue analytics entity
│   │   │   │   │   │   ├── engagement_analytics.go  # Engagement analytics entity
│   │   │   │   │   │   ├── growth_analytics.go  # Growth analytics entity
│   │   │   │   │   │   ├── analytics_period.go  # Period value object
│   │   │   │   │   │   ├── analytics_dimension.go  # Dimension value object
│   │   │   │   │   │   ├── analytics_metric.go  # Metric value object
│   │   │   │   │   │   ├── errors.go  # Analytics errors
│   │   │   │   │   │   └── events.go  # analytics.* events
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # AnalyticsService interface
│   │   │   │   │   │   ├── service_impl.go  # AnalyticsService implementation
│   │   │   │   │   │   ├── listening_service.go  # Listening analytics
│   │   │   │   │   │   ├── reading_service.go  # Reading analytics
│   │   │   │   │   │   ├── retention_service.go  # Retention analytics
│   │   │   │   │   │   ├── audience_service.go  # Audience analytics
│   │   │   │   │   │   ├── content_service.go  # Content analytics
│   │   │   │   │   │   ├── revenue_service.go  # Revenue analytics
│   │   │   │   │   │   ├── engagement_service.go  # Engagement analytics
│   │   │   │   │   │   ├── growth_service.go  # Growth analytics
│   │   │   │   │   │   ├── aggregation_service.go  # Aggregation
│   │   │   │   │   │   ├── visualization_service.go  # Visualization data
│   │   │   │   │   │   ├── commands.go  # Command DTOs
│   │   │   │   │   │   ├── queries.go  # Query DTOs
│   │   │   │   │   │   └── repositories.go  # Repository interfaces
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── creator_analytics_repo.go
│   │   │   │   │   │   │   ├── listening_analytics_repo.go
│   │   │   │   │   │   │   ├── reading_analytics_repo.go
│   │   │   │   │   │   │   ├── retention_analytics_repo.go
│   │   │   │   │   │   │   ├── audience_analytics_repo.go
│   │   │   │   │   │   │   ├── content_analytics_repo.go
│   │   │   │   │   │   │   ├── revenue_analytics_repo.go
│   │   │   │   │   │   │   ├── engagement_analytics_repo.go
│   │   │   │   │   │   │   └── growth_analytics_repo.go
│   │   │   │   │   │   ├── cache/
│   │   │   │   │   │   │   ├── analytics_cache.go
│   │   │   │   │   │   │   └── metric_cache.go
│   │   │   │   │   │   └── aggregator/
│   │   │   │   │   │       ├── metric_aggregator.go  # Metric aggregation
│   │   │   │   │   │       ├── period_aggregator.go  # Period aggregation
│   │   │   │   │   │       └── dimension_aggregator.go  # Dimension aggregation
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── analytics_handler.go
│   │   │   │   │   │   │   ├── listening_handler.go
│   │   │   │   │   │   │   ├── reading_handler.go
│   │   │   │   │   │   │   ├── retention_handler.go
│   │   │   │   │   │   │   ├── audience_handler.go
│   │   │   │   │   │   │   ├── content_handler.go
│   │   │   │   │   │   │   ├── revenue_handler.go
│   │   │   │   │   │   │   ├── engagement_handler.go
│   │   │   │   │   │   │   └── growth_handler.go
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── analytics_request.go
│   │   │   │   │   │   │   ├── analytics_response.go
│   │   │   │   │   │   │   ├── listening_request.go
│   │   │   │   │   │   │   ├── listening_response.go
│   │   │   │   │   │   │   ├── reading_request.go
│   │   │   │   │   │   │   ├── reading_response.go
│   │   │   │   │   │   │   ├── retention_request.go
│   │   │   │   │   │   │   ├── retention_response.go
│   │   │   │   │   │   │   ├── audience_request.go
│   │   │   │   │   │   │   ├── audience_response.go
│   │   │   │   │   │   │   ├── content_request.go
│   │   │   │   │   │   │   ├── content_response.go
│   │   │   │   │   │   │   ├── revenue_request.go
│   │   │   │   │   │   │   ├── revenue_response.go
│   │   │   │   │   │   │   ├── engagement_request.go
│   │   │   │   │   │   │   ├── engagement_response.go
│   │   │   │   │   │   │   ├── growth_request.go
│   │   │   │   │   │   │   └── growth_response.go
│   │   │   │   │   │   ├── validators/
│   │   │   │   │   │   │   └── analytics_validator.go
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   ├── voice_reading_consumer.go  # Consumes voice reading events
│   │   │   │   │   │   ├── text_edit_consumer.go  # Consumes text edit events
│   │   │   │   │   │   ├── engagement_consumer.go  # Consumes engagement events
│   │   │   │   │   │   └── revenue_consumer.go  # Consumes revenue events
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── analytics_aggregation_worker.go  # Analytics aggregation
│   │   │   │   │       ├── listening_worker.go  # Listening analytics
│   │   │   │   │       ├── reading_worker.go  # Reading analytics
│   │   │   │   │       ├── retention_worker.go  # Retention analytics
│   │   │   │   │       ├── audience_worker.go  # Audience analytics
│   │   │   │   │       ├── content_worker.go  # Content analytics
│   │   │   │   │       ├── revenue_worker.go  # Revenue analytics
│   │   │   │   │       ├── engagement_worker.go  # Engagement analytics
│   │   │   │   │       └── growth_worker.go  # Growth analytics
│   │   │   │   ├── creator_publishing/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── publishing.go  # Publishing aggregate root
│   │   │   │   │   │   ├── draft.go  # Draft entity
│   │   │   │   │   │   ├── version.go  # Version entity
│   │   │   │   │   │   ├── schedule.go  # Schedule entity
│   │   │   │   │   │   ├── distribution.go  # Distribution entity
│   │   │   │   │   │   ├── publication_state.go  # Publication state value object
│   │   │   │   │   │   ├── draft_state.go  # Draft state value object
│   │   │   │   │   │   ├── version_state.go  # Version state value object
│   │   │   │   │   │   ├── schedule_state.go  # Schedule state value object
│   │   │   │   │   │   ├── errors.go  # Publishing errors
│   │   │   │   │   │   └── events.go  # publishing.* events
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # PublishingService interface
│   │   │   │   │   │   ├── service_impl.go  # PublishingService implementation
│   │   │   │   │   │   ├── draft_service.go  # Draft management
│   │   │   │   │   │   ├── version_service.go  # Version management
│   │   │   │   │   │   ├── schedule_service.go  # Schedule management
│   │   │   │   │   │   ├── distribution_service.go  # Distribution management
│   │   │   │   │   │   ├── publishing_service.go  # Publishing
│   │   │   │   │   │   ├── validation_service.go  # Validation
│   │   │   │   │   │   ├── moderation_service.go  # Moderation integration
│   │   │   │   │   │   ├── commands.go  # Command DTOs
│   │   │   │   │   │   ├── queries.go  # Query DTOs
│   │   │   │   │   │   └── repositories.go  # Repository interfaces
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── publishing_repo.go
│   │   │   │   │   │   │   ├── draft_repo.go
│   │   │   │   │   │   │   ├── version_repo.go
│   │   │   │   │   │   │   └── schedule_repo.go
│   │   │   │   │   │   ├── cache/
│   │   │   │   │   │   │   ├── draft_cache.go
│   │   │   │   │   │   │   └── version_cache.go
│   │   │   │   │   │   └── validator/
│   │   │   │   │   │       ├── draft_validator.go  # Draft validation
│   │   │   │   │   │       └── version_validator.go  # Version validation
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── publishing_handler.go
│   │   │   │   │   │   │   ├── draft_handler.go
│   │   │   │   │   │   │   ├── version_handler.go
│   │   │   │   │   │   │   ├── schedule_handler.go
│   │   │   │   │   │   │   └── distribution_handler.go
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── publishing_request.go
│   │   │   │   │   │   │   ├── publishing_response.go
│   │   │   │   │   │   │   ├── draft_request.go
│   │   │   │   │   │   │   ├── draft_response.go
│   │   │   │   │   │   │   ├── version_request.go
│   │   │   │   │   │   │   ├── version_response.go
│   │   │   │   │   │   │   ├── schedule_request.go
│   │   │   │   │   │   │   └── schedule_response.go
│   │   │   │   │   │   ├── validators/
│   │   │   │   │   │   │   ├── draft_validator.go
│   │   │   │   │   │   │   └── version_validator.go
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   ├── voice_reading_consumer.go  # Consumes voice reading events
│   │   │   │   │   │   ├── text_edit_consumer.go  # Consumes text edit events
│   │   │   │   │   │   └── moderation_consumer.go  # Consumes moderation events
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── publishing_worker.go  # Publishing processing
│   │   │   │   │       ├── schedule_worker.go  # Schedule processing
│   │   │   │   │       ├── versioning_worker.go  # Version management
│   │   │   │   │       └── cleanup_worker.go  # Stale cleanup
│   │   │   │   ├── content_storage/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── content_storage.go  # ContentStorage aggregate root
│   │   │   │   │   │   ├── stored_content.go  # Stored content entity
│   │   │   │   │   │   ├── content_metadata.go  # Content metadata entity
│   │   │   │   │   │   ├── content_asset.go  # Content asset entity
│   │   │   │   │   │   ├── storage_lifecycle.go  # Storage lifecycle value object
│   │   │   │   │   │   ├── storage_policy.go  # Storage policy value object
│   │   │   │   │   │   ├── content_status.go  # Content status value object
│   │   │   │   │   │   ├── errors.go  # Storage errors
│   │   │   │   │   │   └── events.go  # storage.* events
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # StorageService interface
│   │   │   │   │   │   ├── service_impl.go  # StorageService implementation
│   │   │   │   │   │   ├── media_service.go  # Media management
│   │   │   │   │   │   ├── metadata_service.go  # Metadata management
│   │   │   │   │   │   ├── asset_service.go  # Asset management
│   │   │   │   │   │   ├── lifecycle_service.go  # Lifecycle management
│   │   │   │   │   │   ├── policy_service.go  # Policy management
│   │   │   │   │   │   ├── caching_service.go  # Caching management
│   │   │   │   │   │   ├── upload_service.go  # Upload management
│   │   │   │   │   │   ├── download_service.go  # Download management
│   │   │   │   │   │   ├── deletion_service.go  # Deletion management
│   │   │   │   │   │   ├── archival_service.go  # Archival management
│   │   │   │   │   │   ├── recovery_service.go  # Recovery management
│   │   │   │   │   │   ├── commands.go  # Command DTOs
│   │   │   │   │   │   ├── queries.go  # Query DTOs
│   │   │   │   │   │   └── repositories.go  # Repository interfaces
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── content_storage_repo.go
│   │   │   │   │   │   │   ├── metadata_repo.go
│   │   │   │   │   │   │   └── asset_repo.go
│   │   │   │   │   │   ├── cache/
│   │   │   │   │   │   │   ├── storage_cache.go
│   │   │   │   │   │   │   └── metadata_cache.go
│   │   │   │   │   │   ├── storage/
│   │   │   │   │   │   │   ├── media_storage.go  # Media storage
│   │   │   │   │   │   │   ├── metadata_storage.go  # Metadata storage
│   │   │   │   │   │   │   ├── asset_storage.go  # Asset storage
│   │   │   │   │   │   │   └── cache_storage.go  # Cache storage
│   │   │   │   │   │   └── lifecycle/
│   │   │   │   │   │       ├── lifecycle_manager.go  # Lifecycle management
│   │   │   │   │   │       ├── policy_manager.go  # Policy management
│   │   │   │   │   │       └── status_manager.go  # Status management
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── storage_handler.go
│   │   │   │   │   │   │   ├── media_handler.go
│   │   │   │   │   │   │   ├── metadata_handler.go
│   │   │   │   │   │   │   ├── asset_handler.go
│   │   │   │   │   │   │   ├── upload_handler.go
│   │   │   │   │   │   │   ├── download_handler.go
│   │   │   │   │   │   │   ├── deletion_handler.go
│   │   │   │   │   │   │   └── archival_handler.go
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── storage_request.go
│   │   │   │   │   │   │   ├── storage_response.go
│   │   │   │   │   │   │   ├── media_request.go
│   │   │   │   │   │   │   ├── media_response.go
│   │   │   │   │   │   │   ├── metadata_request.go
│   │   │   │   │   │   │   ├── metadata_response.go
│   │   │   │   │   │   │   ├── asset_request.go
│   │   │   │   │   │   │   ├── asset_response.go
│   │   │   │   │   │   │   ├── upload_request.go
│   │   │   │   │   │   │   ├── upload_response.go
│   │   │   │   │   │   │   ├── download_request.go
│   │   │   │   │   │   │   ├── deletion_request.go
│   │   │   │   │   │   │   └── archival_request.go
│   │   │   │   │   │   ├── validators/
│   │   │   │   │   │   │   └── storage_validator.go
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   ├── voice_reading_consumer.go  # Consumes voice reading events
│   │   │   │   │   │   ├── text_edit_consumer.go  # Consumes text edit events
│   │   │   │   │   │   └── deletion_consumer.go  # Consumes deletion events
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── storage_lifecycle_worker.go  # Storage lifecycle
│   │   │   │   │       ├── archival_worker.go  # Archival processing
│   │   │   │   │       ├── deletion_worker.go  # Deletion processing
│   │   │   │   │       ├── recovery_worker.go  # Recovery processing
│   │   │   │   │       └── cleanup_worker.go  # Stale cleanup
│   │   │   │   ├── creator_recommendation/
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── creator_recommendation.go  # CreatorRecommendation aggregate root
│   │   │   │   │   │   ├── recommendation.go  # Recommendation entity
│   │   │   │   │   │   ├── recommendation_score.go  # Recommendation score value object
│   │   │   │   │   │   ├── recommendation_type.go  # Recommendation type value object
│   │   │   │   │   │   ├── similar_creator.go  # Similar creator value object
│   │   │   │   │   │   ├── trending_creator.go  # Trending creator value object
│   │   │   │   │   │   ├── errors.go  # Recommendation errors
│   │   │   │   │   │   └── events.go  # recommendation.* events
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go  # RecommendationService interface
│   │   │   │   │   │   ├── service_impl.go  # RecommendationService implementation
│   │   │   │   │   │   ├── personalization_service.go  # Personalization
│   │   │   │   │   │   ├── similarity_service.go  # Similarity scoring
│   │   │   │   │   │   ├── trending_service.go  # Trending scoring
│   │   │   │   │   │   ├── discovery_service.go  # Discovery
│   │   │   │   │   │   ├── commands.go  # Command DTOs
│   │   │   │   │   │   ├── queries.go  # Query DTOs
│   │   │   │   │   │   └── repositories.go  # Repository interfaces
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   ├── recommendation_repo.go
│   │   │   │   │   │   │   └── score_repo.go
│   │   │   │   │   │   ├── cache/
│   │   │   │   │   │   │   ├── recommendation_cache.go
│   │   │   │   │   │   │   └── score_cache.go
│   │   │   │   │   │   └── scorer/
│   │   │   │   │   │       ├── similarity_scorer.go  # Similarity scoring
│   │   │   │   │   │       ├── trending_scorer.go  # Trending scoring
│   │   │   │   │   │       └── personalization_scorer.go  # Personalization scoring
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   ├── recommendation_handler.go
│   │   │   │   │   │   │   ├── similar_handler.go
│   │   │   │   │   │   │   ├── trending_handler.go
│   │   │   │   │   │   │   └── discovery_handler.go
│   │   │   │   │   │   ├── dto/
│   │   │   │   │   │   │   ├── recommendation_request.go
│   │   │   │   │   │   │   ├── recommendation_response.go
│   │   │   │   │   │   │   ├── similar_request.go
│   │   │   │   │   │   │   ├── similar_response.go
│   │   │   │   │   │   │   ├── trending_request.go
│   │   │   │   │   │   │   ├── trending_response.go
│   │   │   │   │   │   │   ├── discovery_request.go
│   │   │   │   │   │   │   └── discovery_response.go
│   │   │   │   │   │   ├── validators/
│   │   │   │   │   │   │   └── recommendation_validator.go
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   ├── creator_consumer.go  # Consumes creator events
│   │   │   │   │   │   ├── follow_consumer.go  # Consumes follow events
│   │   │   │   │   │   └── engagement_consumer.go  # Consumes engagement events
│   │   │   │   │   └── workers/
│   │   │   │   │       ├── recommendation_worker.go  # Recommendation generation
│   │   │   │   │       ├── similarity_worker.go  # Similarity scoring
│   │   │   │   │       ├── trending_worker.go  # Trending scoring
│   │   │   │   │       └── cleanup_worker.go  # Stale cleanup
│   │   │   │   ├── creator_tools/  # ⚠ بنية داخلية غير موثقة صراحة في المصادر - مبنية بالقياس على نمط باقي الموديولات — يتداخل على الأرجح مع creator_dashboard/creator_publishing/creator_analytics (وثيقة 25). يحتاج قرار: هل لسه لازم موديول مستقل؟
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── creator_toolkit.go  # تجميعة أدوات الناشر (概念 عام فقط، غير مفصّل في أي وثيقة)
│   │   │   │   │   │   ├── errors.go
│   │   │   │   │   │   └── events.go
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go
│   │   │   │   │   │   ├── service_impl.go
│   │   │   │   │   │   └── repositories.go
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   └── repository/
│   │   │   │   │   │       └── creator_toolkit_repo.go
│   │   │   │   │   └── interfaces/
│   │   │   │   │       ├── handler/
│   │   │   │   │       │   └── creator_tools_handler.go
│   │   │   │   │       └── routes.go
│   │   │   │   ├── drafts/  # ⚠ بنية داخلية غير موثقة صراحة في المصادر - مبنية بالقياس على نمط باقي الموديولات — يتداخل مع shared/drafts/draft.go (نظام مسودات عابر لكل الموديولات، وثيقة 21). يحتاج قرار: هل drafts موديول قائم بذاته أم واجهة رفيعة فوق shared/drafts؟
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── draft.go  # كيان المسودة (لو مطلوب تمثيل خاص بخلاف shared/drafts)
│   │   │   │   │   │   ├── errors.go
│   │   │   │   │   │   └── events.go
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go
│   │   │   │   │   │   ├── service_impl.go
│   │   │   │   │   │   ├── autosave_service.go
│   │   │   │   │   │   └── repositories.go
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   └── repository/
│   │   │   │   │   │       └── draft_repo.go
│   │   │   │   │   └── interfaces/
│   │   │   │   │       ├── handler/
│   │   │   │   │       │   └── draft_handler.go
│   │   │   │   │       ├── dto/
│   │   │   │   │       │   └── draft_request.go
│   │   │   │   │       └── routes.go
│   │   │   │   ├── publishing/  # ⚠ بنية داخلية غير موثقة صراحة في المصادر - مبنية بالقياس على نمط باقي الموديولات — يغطي خط نشر عام (كتب/مقالات/بودكاست) بعكس creator_publishing (خاص بالناشر، وثيقة 25)
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── publication.go  # دورة حياة النشر (مسودة → مراجعة → منشور)
│   │   │   │   │   │   ├── schedule.go  # جدولة النشر
│   │   │   │   │   │   ├── errors.go
│   │   │   │   │   │   └── events.go
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go
│   │   │   │   │   │   ├── service_impl.go
│   │   │   │   │   │   ├── scheduling_service.go
│   │   │   │   │   │   ├── review_service.go
│   │   │   │   │   │   └── repositories.go
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   └── repository/
│   │   │   │   │   │       ├── publication_repo.go
│   │   │   │   │   │       └── schedule_repo.go
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   └── publishing_handler.go
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   └── content_ready_consumer.go
│   │   │   │   │   └── workers/
│   │   │   │   │       └── scheduled_publish_worker.go
│   │   │   │   ├── recommendation/  # ⚠ بنية داخلية غير موثقة صراحة في المصادر - مبنية بالقياس على نمط باقي الموديولات
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── recommendation_set.go  # مجموعة توصيات لمستخدم
│   │   │   │   │   │   ├── errors.go
│   │   │   │   │   │   └── events.go
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go
│   │   │   │   │   │   ├── service_impl.go
│   │   │   │   │   │   ├── content_recommendation_service.go  # يستخدم shared/recommendation
│   │   │   │   │   │   ├── personalization_service.go
│   │   │   │   │   │   └── repositories.go
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   └── recommendation_repo.go
│   │   │   │   │   │   └── cache/
│   │   │   │   │   │       └── recommendation_cache.go
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   └── recommendation_handler.go
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   ├── consumers/
│   │   │   │   │   │   └── reading_activity_consumer.go  # لتحديث التوصيات بناء على النشاط
│   │   │   │   │   └── workers/
│   │   │   │   │       └── recommendation_refresh_worker.go
│   │   │   │   ├── discovery/  # ⚠ بنية داخلية غير موثقة صراحة في المصادر - مبنية بالقياس على نمط باقي الموديولات
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── discovery_feed.go
│   │   │   │   │   │   ├── errors.go
│   │   │   │   │   │   └── events.go
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go
│   │   │   │   │   │   ├── service_impl.go
│   │   │   │   │   │   ├── explore_service.go
│   │   │   │   │   │   ├── trending_service.go
│   │   │   │   │   │   └── repositories.go
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   └── discovery_repo.go
│   │   │   │   │   │   └── cache/
│   │   │   │   │   │       └── discovery_cache.go
│   │   │   │   │   └── interfaces/
│   │   │   │   │       ├── handler/
│   │   │   │   │       │   └── discovery_handler.go
│   │   │   │   │       └── routes.go
│   │   │   │   ├── reporting/  # ⚠ بنية داخلية غير موثقة صراحة في المصادر - مبنية بالقياس على نمط باقي الموديولات
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── report.go
│   │   │   │   │   │   ├── report_template.go
│   │   │   │   │   │   ├── errors.go
│   │   │   │   │   │   └── events.go
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go
│   │   │   │   │   │   ├── service_impl.go
│   │   │   │   │   │   ├── report_generation_service.go
│   │   │   │   │   │   ├── export_service.go  # PDF/CSV/JSON، وفق ReportFormat
│   │   │   │   │   │   └── repositories.go
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   ├── repository/
│   │   │   │   │   │   │   └── report_repo.go
│   │   │   │   │   │   └── storage/
│   │   │   │   │   │       └── report_storage.go
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   └── reporting_handler.go
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   └── workers/
│   │   │   │   │       └── scheduled_report_worker.go
│   │   │   │   ├── badges/  # ⚠ بنية داخلية غير موثقة صراحة في المصادر - مبنية بالقياس على نمط باقي الموديولات
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── badge.go
│   │   │   │   │   │   ├── badge_award.go
│   │   │   │   │   │   ├── errors.go
│   │   │   │   │   │   └── events.go
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go
│   │   │   │   │   │   ├── service_impl.go
│   │   │   │   │   │   ├── badge_engine_service.go  # محرك منح الشارات (مذكور في checklist وثيقة 21)
│   │   │   │   │   │   └── repositories.go
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   └── repository/
│   │   │   │   │   │       ├── badge_repo.go
│   │   │   │   │   │       └── badge_award_repo.go
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   └── badge_handler.go
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   └── consumers/
│   │   │   │   │       ├── achievement_earned_consumer.go
│   │   │   │   │       └── creator_milestone_consumer.go
│   │   │   │   ├── gamification/  # ⚠ بنية داخلية غير موثقة صراحة في المصادر - مبنية بالقياس على نمط باقي الموديولات — يطبق مبدأ "مكافحة الإدمان/التلاعب" الموصوف في doc00 (لا تصميم قهري)
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── engagement_guardrail.go  # حدود الاستخدام الصحي
│   │   │   │   │   │   ├── errors.go
│   │   │   │   │   │   └── events.go
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go
│   │   │   │   │   │   ├── service_impl.go
│   │   │   │   │   │   ├── healthy_usage_service.go  # كشف الاستخدام القهري وتنبيه المستخدم
│   │   │   │   │   │   ├── manipulation_detection_service.go  # كشف أنماط تصميم متلاعبة داخليًا
│   │   │   │   │   │   └── repositories.go
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   └── repository/
│   │   │   │   │   │       └── engagement_guardrail_repo.go
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   └── gamification_handler.go
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   └── consumers/
│   │   │   │   │       └── usage_activity_consumer.go
│   │   │   │   ├── calendar/  # ⚠ بنية داخلية غير موثقة صراحة في المصادر - مبنية بالقياس على نمط باقي الموديولات
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── calendar_event.go
│   │   │   │   │   │   ├── errors.go
│   │   │   │   │   │   └── events.go
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go
│   │   │   │   │   │   ├── service_impl.go
│   │   │   │   │   │   ├── scheduling_service.go
│   │   │   │   │   │   └── repositories.go
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   └── repository/
│   │   │   │   │   │       └── calendar_event_repo.go
│   │   │   │   │   └── interfaces/
│   │   │   │   │       ├── handler/
│   │   │   │   │       │   └── calendar_handler.go
│   │   │   │   │       └── routes.go
│   │   │   │   ├── creator_achievements/  # ⚠ Schema موثّق في وثيقة 25 (M-009، creator_achievements.*) لكن بدون قسم شجرة ملفات مخصص في أي وثيقة - مبني بالقياس على موديول achievements
│   │   │   │   │   ├── domain/
│   │   │   │   │   │   ├── creator_level.go
│   │   │   │   │   │   ├── creator_milestone.go
│   │   │   │   │   │   ├── creator_streak.go
│   │   │   │   │   │   ├── creator_quality_score.go
│   │   │   │   │   │   ├── creator_exclusive_badge.go
│   │   │   │   │   │   ├── errors.go
│   │   │   │   │   │   └── events.go
│   │   │   │   │   ├── application/
│   │   │   │   │   │   ├── service.go
│   │   │   │   │   │   ├── service_impl.go
│   │   │   │   │   │   ├── level_progression_service.go
│   │   │   │   │   │   ├── milestone_service.go
│   │   │   │   │   │   └── repositories.go
│   │   │   │   │   ├── infrastructure/
│   │   │   │   │   │   └── repository/
│   │   │   │   │   │       ├── creator_level_repo.go
│   │   │   │   │   │       ├── creator_milestone_repo.go
│   │   │   │   │   │       └── creator_streak_repo.go
│   │   │   │   │   ├── interfaces/
│   │   │   │   │   │   ├── handler/
│   │   │   │   │   │   │   └── creator_achievements_handler.go
│   │   │   │   │   │   └── routes.go
│   │   │   │   │   └── consumers/
│   │   │   │   │       ├── content_published_consumer.go
│   │   │   │   │       └── creator_analytics_consumer.go
│   │   │   │   └── ei/  # ⚠ موديول غير منفّذ إطلاقًا في الشجرة الحالية - موثّق بالكامل في doc18 + doc02§32 فقط — Read-Only Analytics فقط (doc18 §10.2): لا يعدّل بيانات أي موديول آخر، يشتق فقط من الأحداث.
│   │   │   │       ├── domain/
│   │   │   │       │   ├── educational_metric.go  # كيان EducationalMetric (قياس تعليمي كمي)
│   │   │   │       │   ├── educational_kpi.go  # كيان EducationalKPI (مؤشر أداء مُشتق من المقاييس)
│   │   │   │       │   ├── learning_insight.go  # كيان LearningInsight (ملاحظة مُستخلصة)
│   │   │   │       │   ├── learning_reflection.go  # كيان LearningReflection (ملخص نصي لرحلة المتعلم)
│   │   │   │       │   ├── educational_trend.go  # كيان EducationalTrend (اتجاه تغيّر مقياس عبر الزمن)
│   │   │   │       │   ├── learning_dashboard.go  # كيان LearningDashboard (عرض منسّق للمقاييس/المؤشرات)
│   │   │   │       │   ├── historical_snapshot.go  # كيان HistoricalSnapshot (لقطة زمنية لحالة المتعلم)
│   │   │   │       │   ├── learning_health.go  # كيان LearningHealth (مؤشر توازن تعليمي)
│   │   │   │       │   ├── knowledge_gap.go  # كيان KnowledgeGap (فجوة استكشاف معرفي)
│   │   │   │       │   ├── personal_learning_timeline.go  # كيان PersonalLearningTimeline (سجل زمني للأحداث التعليمية)
│   │   │   │       │   ├── learner_analytics.go  # Aggregate Root: LearnerAnalytics (doc18 §17)
│   │   │   │       │   ├── institutional_analytics.go  # Aggregate Root: InstitutionalAnalytics (بيانات مجمّعة/مجهولة، للمؤسسات، doc18 §17)
│   │   │   │       │   ├── value_objects.go  # MetricPeriod, InsightType, ReportFormat, AggregationLevel (doc18 §16.2)
│   │   │   │       │   ├── errors.go
│   │   │   │       │   └── events.go
│   │   │   │       ├── application/
│   │   │   │       │   ├── service.go  # واجهة EIService
│   │   │   │       │   ├── service_impl.go
│   │   │   │       │   ├── metric_calculation_service.go  # MetricCalculationService (doc18 §18)
│   │   │   │       │   ├── kpi_evaluation_service.go  # KPIEvaluationService (doc18 §18)
│   │   │   │       │   ├── insight_generation_service.go  # InsightGenerationService (doc18 §18)
│   │   │   │       │   ├── reflection_generation_service.go  # ReflectionGenerationService (doc18 §18)
│   │   │   │       │   ├── trend_analysis_service.go  # TrendAnalysisService (doc18 §18)
│   │   │   │       │   ├── historical_snapshot_service.go  # HistoricalSnapshotService (doc18 §18)
│   │   │   │       │   ├── learning_health_service.go  # LearningHealthService (doc18 §18)
│   │   │   │       │   ├── knowledge_gap_analysis_service.go  # KnowledgeGapAnalysisService (doc18 §18)
│   │   │   │       │   ├── timeline_service.go  # TimelineService (doc18 §18)
│   │   │   │       │   ├── aggregation_service.go  # AggregationService - تجميع مؤسسي (doc18 §18)
│   │   │   │       │   ├── dashboard_service.go  # DashboardService (doc18 §18)
│   │   │   │       │   ├── reporting_service.go  # ReportingService - json/pdf/csv (doc18 §18)
│   │   │   │       │   ├── explainability_service.go  # ExplainabilityService - تتبّع منشأ كل insight (doc18 §18)
│   │   │   │       │   ├── commands.go
│   │   │   │       │   ├── queries.go
│   │   │   │       │   └── repositories.go
│   │   │   │       ├── infrastructure/
│   │   │   │       │   ├── repository/
│   │   │   │       │   │   ├── educational_metric_repo.go
│   │   │   │       │   │   ├── educational_kpi_repo.go
│   │   │   │       │   │   ├── learning_insight_repo.go
│   │   │   │       │   │   ├── learning_reflection_repo.go
│   │   │   │       │   │   ├── educational_trend_repo.go
│   │   │   │       │   │   ├── historical_snapshot_repo.go
│   │   │   │       │   │   ├── learning_health_repo.go
│   │   │   │       │   │   ├── knowledge_gap_repo.go
│   │   │   │       │   │   └── timeline_repo.go
│   │   │   │       │   └── cache/
│   │   │   │       │       └── dashboard_cache.go
│   │   │   │       ├── interfaces/
│   │   │   │       │   ├── handler/
│   │   │   │       │   │   ├── dashboard_handler.go
│   │   │   │       │   │   ├── reflection_handler.go
│   │   │   │       │   │   ├── report_handler.go
│   │   │   │       │   │   └── insight_handler.go
│   │   │   │       │   ├── dto/
│   │   │   │       │   │   ├── metric_response.go
│   │   │   │       │   │   ├── kpi_response.go
│   │   │   │       │   │   ├── insight_response.go
│   │   │   │       │   │   ├── reflection_response.go
│   │   │   │       │   │   └── dashboard_response.go
│   │   │   │       │   └── routes.go
│   │   │   │       ├── consumers/
│   │   │   │       │   ├── reading_events_consumer.go  # من موديول books (doc18 §22)
│   │   │   │       │   ├── podcast_events_consumer.go  # من موديول podcasts (doc18 §23)
│   │   │   │       │   ├── forest_events_consumer.go  # من موديول forest (doc18 §24)
│   │   │   │       │   └── continuity_events_consumer.go  # من seasons/achievements (doc18 §25)
│   │   │   │       └── workers/
│   │   │   │           ├── metric_calculation_worker.go
│   │   │   │           ├── trend_analysis_worker.go
│   │   │   │           ├── snapshot_worker.go
│   │   │   │           └── reflection_generation_worker.go
│   │   │   ├── shared/
│   │   │   │   ├── middleware/
│   │   │   │   │   ├── auth.go  # JWT validation
│   │   │   │   │   ├── rbac.go  # RBAC enforcement
│   │   │   │   │   ├── cors.go  # CORS configuration
│   │   │   │   │   ├── rate_limit.go  # Rate limiting
│   │   │   │   │   ├── request_id.go  # Request ID injection
│   │   │   │   │   ├── logger.go  # Request logging
│   │   │   │   │   ├── recovery.go  # Panic recovery
│   │   │   │   │   ├── timeout.go  # Request timeout
│   │   │   │   │   └── metrics.go  # Request metrics
│   │   │   │   ├── errors/
│   │   │   │   │   ├── domain_error.go  # DomainError type
│   │   │   │   │   ├── http_mapper.go  # HTTP status mapping
│   │   │   │   │   ├── error_codes.go  # Error code constants
│   │   │   │   │   └── validation_errors.go  # Validation errors
│   │   │   │   ├── events/
│   │   │   │   │   ├── event.go  # Event interfaces
│   │   │   │   │   ├── event_types.go  # Event type constants
│   │   │   │   │   ├── outbox_publisher.go  # Outbox publisher
│   │   │   │   │   ├── outbox_relay.go  # Outbox relay worker
│   │   │   │   │   ├── consumer.go  # Event consumer interfaces
│   │   │   │   │   └── dispatcher.go  # Event dispatcher
│   │   │   │   ├── database/
│   │   │   │   │   ├── postgres.go  # pgxpool setup
│   │   │   │   │   ├── transaction.go  # Transaction manager
│   │   │   │   │   ├── migrations.go  # Migration runner
│   │   │   │   │   ├── queries.go  # Query utilities
│   │   │   │   │   ├── retry.go  # Database retry
│   │   │   │   │   └── errors.go  # Database errors
│   │   │   │   ├── cache/
│   │   │   │   │   ├── redis.go  # Redis client
│   │   │   │   │   ├── cache.go  # Cache interfaces
│   │   │   │   │   ├── cache_aside.go  # Cache-aside pattern
│   │   │   │   │   ├── write_through.go  # Write-through pattern
│   │   │   │   │   ├── cache_manager.go  # Cache manager
│   │   │   │   │   ├── cache_invalidation.go  # Cache invalidation
│   │   │   │   │   └── metrics.go  # Cache metrics
│   │   │   │   ├── logger/
│   │   │   │   │   ├── logger.go  # Logger interface
│   │   │   │   │   ├── zerolog.go  # Zerolog implementation
│   │   │   │   │   ├── redaction.go  # PII redaction
│   │   │   │   │   ├── fields.go  # Log fields
│   │   │   │   │   └── context.go  # Context logging
│   │   │   │   ├── tracing/
│   │   │   │   │   ├── otel.go  # OpenTelemetry setup
│   │   │   │   │   ├── spans.go  # Span utilities
│   │   │   │   │   ├── context.go  # Trace context
│   │   │   │   │   └── attributes.go  # Span attributes
│   │   │   │   ├── metrics/
│   │   │   │   │   ├── prometheus.go  # Prometheus registry
│   │   │   │   │   ├── http_metrics.go  # HTTP metrics
│   │   │   │   │   ├── db_metrics.go  # Database metrics
│   │   │   │   │   ├── cache_metrics.go  # Cache metrics
│   │   │   │   │   ├── event_metrics.go  # Event metrics
│   │   │   │   │   └── custom.go  # Custom metrics
│   │   │   │   ├── health/
│   │   │   │   │   ├── handler.go  # Health check handlers
│   │   │   │   │   ├── checks.go  # Health checks
│   │   │   │   │   └── status.go  # Health status
│   │   │   │   ├── pagination/
│   │   │   │   │   ├── pagination.go  # Pagination utilities
│   │   │   │   │   ├── cursor.go  # Cursor-based pagination
│   │   │   │   │   ├── offset.go  # Offset-based pagination
│   │   │   │   │   └── response.go  # Paginated response
│   │   │   │   ├── validation/
│   │   │   │   │   ├── validator.go  # Validation functions
│   │   │   │   │   ├── rules.go  # Validation rules
│   │   │   │   │   ├── custom.go  # Custom validators
│   │   │   │   │   └── errors.go  # Validation errors
│   │   │   │   ├── response/
│   │   │   │   │   ├── response.go  # API response envelope
│   │   │   │   │   ├── error_response.go  # Error response
│   │   │   │   │   ├── success_response.go  # Success response
│   │   │   │   │   └── paginated_response.go  # Paginated response
│   │   │   │   ├── feature_flags/
│   │   │   │   │   ├── manager.go  # Feature flag manager
│   │   │   │   │   ├── flags.go  # Flag definitions
│   │   │   │   │   ├── evaluator.go  # Flag evaluation
│   │   │   │   │   ├── cache.go  # Flag cache
│   │   │   │   │   └── default.go  # Default flags
│   │   │   │   ├── circuit_breaker/
│   │   │   │   │   ├── circuit_breaker.go  # Circuit breaker
│   │   │   │   │   ├── states.go  # Circuit states
│   │   │   │   │   ├── config.go  # Configuration
│   │   │   │   │   └── metrics.go  # Circuit metrics
│   │   │   │   ├── retry/
│   │   │   │   │   ├── retry.go  # Retry utilities
│   │   │   │   │   ├── backoff.go  # Backoff strategies
│   │   │   │   │   ├── retryable.go  # Retryable operations
│   │   │   │   │   └── config.go  # Retry configuration
│   │   │   │   ├── idempotency/
│   │   │   │   │   ├── idempotency.go  # Idempotency keys
│   │   │   │   │   ├── cache.go  # Idempotency cache
│   │   │   │   │   └── key_generator.go  # Key generation
│   │   │   │   ├── scheduler/
│   │   │   │   │   ├── scheduler.go  # Distributed scheduler
│   │   │   │   │   ├── jobs.go  # Job definitions
│   │   │   │   │   ├── lock.go  # Distributed lock
│   │   │   │   │   └── metrics.go  # Scheduler metrics
│   │   │   │   ├── clock/
│   │   │   │   │   ├── clock.go  # Time abstractions
│   │   │   │   │   ├── system.go  # System clock
│   │   │   │   │   └── mock.go  # Mock clock
│   │   │   │   ├── audit/
│   │   │   │   │   ├── audit.go  # Audit logging
│   │   │   │   │   ├── logger.go  # Audit logger
│   │   │   │   │   ├── events.go  # Audit events
│   │   │   │   │   └── store.go  # Audit store
│   │   │   │   ├── encryption/
│   │   │   │   │   ├── encryption.go  # Encryption utilities
│   │   │   │   │   ├── aes.go  # AES encryption
│   │   │   │   │   ├── key_manager.go  # Key management
│   │   │   │   │   └── hashing.go  # Hashing utilities
│   │   │   │   ├── secrets/
│   │   │   │   │   ├── secrets.go  # Secrets management
│   │   │   │   │   ├── vault.go  # Vault integration
│   │   │   │   │   ├── kms.go  # KMS integration
│   │   │   │   │   └── manager.go  # Secrets manager
│   │   │   │   ├── localization/
│   │   │   │   │   ├── localization.go  # Localization utilities
│   │   │   │   │   ├── i18n.go  # i18n utilities
│   │   │   │   │   ├── locale.go  # Locale management
│   │   │   │   │   └── translations.go  # Translation utilities
│   │   │   │   ├── permissions/
│   │   │   │   │   ├── permissions.go  # Permission engine
│   │   │   │   │   ├── evaluator.go  # Permission evaluator
│   │   │   │   │   ├── policies.go  # Permission policies
│   │   │   │   │   └── cache.go  # Permission cache
│   │   │   │   ├── storage/
│   │   │   │   │   ├── storage.go  # Storage abstraction
│   │   │   │   │   ├── s3.go  # S3 implementation
│   │   │   │   │   ├── local.go  # Local implementation
│   │   │   │   │   └── presigned.go  # Presigned URLs
│   │   │   │   ├── upload/
│   │   │   │   │   ├── upload.go  # Upload utilities
│   │   │   │   │   ├── presigned.go  # Presigned uploads
│   │   │   │   │   ├── chunked.go  # Chunked uploads
│   │   │   │   │   └── validation.go  # Upload validation
│   │   │   │   ├── images/
│   │   │   │   │   ├── image.go  # Image processing
│   │   │   │   │   ├── resize.go  # Image resize
│   │   │   │   │   ├── crop.go  # Image crop
│   │   │   │   │   ├── format.go  # Image format
│   │   │   │   │   └── metadata.go  # Image metadata
│   │   │   │   ├── email/
│   │   │   │   │   ├── email.go  # Email utilities
│   │   │   │   │   ├── templates.go  # Email templates
│   │   │   │   │   ├── sender.go  # Email sender
│   │   │   │   │   └── validation.go  # Email validation
│   │   │   │   ├── queue/
│   │   │   │   │   ├── queue.go  # Queue interfaces
│   │   │   │   │   ├── redis_queue.go  # Redis queue
│   │   │   │   │   ├── worker.go  # Queue worker
│   │   │   │   │   ├── jobs.go  # Job definitions
│   │   │   │   │   └── dlq.go  # Dead letter queue
│   │   │   │   ├── lock/
│   │   │   │   │   ├── lock.go  # Distributed lock
│   │   │   │   │   ├── redis_lock.go  # Redis implementation
│   │   │   │   │   ├── mutex.go  # Distributed mutex
│   │   │   │   │   └── semaphore.go  # Distributed semaphore
│   │   │   │   ├── testing/
│   │   │   │   │   ├── testing.go  # Test utilities
│   │   │   │   │   ├── mocks.go  # Mock generators
│   │   │   │   │   ├── fixtures.go  # Test fixtures
│   │   │   │   │   ├── factories.go  # Test factories
│   │   │   │   │   └── assertions.go  # Custom assertions
│   │   │   │   ├── timeline/
│   │   │   │   │   ├── timeline.go  # Timeline model
│   │   │   │   │   ├── playback.go  # Playback state
│   │   │   │   │   ├── sync.go  # Synchronization state
│   │   │   │   │   ├── events.go  # Timeline events
│   │   │   │   │   ├── validation.go  # Timeline validation
│   │   │   │   │   ├── serialization.go  # Timeline serialization
│   │   │   │   │   ├── rendering.go  # Timeline rendering
│   │   │   │   │   ├── caching.go  # Timeline caching
│   │   │   │   │   ├── export.go  # Timeline export
│   │   │   │   │   └── import.go  # Timeline import
│   │   │   │   ├── synchronization/
│   │   │   │   │   ├── sync_engine.go  # Synchronization engine
│   │   │   │   │   ├── aligner.go  # Text alignment
│   │   │   │   │   ├── progress.go  # Progress tracking
│   │   │   │   │   ├── position.go  # Position tracking
│   │   │   │   │   ├── resume.go  # Resume management
│   │   │   │   │   ├── device.go  # Device sync
│   │   │   │   │   ├── offline.go  # Offline sync
│   │   │   │   │   ├── conflict.go  # Conflict resolution
│   │   │   │   │   ├── sentence_sync.go  # Sentence sync
│   │   │   │   │   ├── paragraph_sync.go  # Paragraph sync
│   │   │   │   │   ├── page_sync.go  # Page sync
│   │   │   │   │   └── word_sync.go  # Word sync
│   │   │   │   ├── audio/
│   │   │   │   │   ├── audio_processor.go  # Audio processing
│   │   │   │   │   ├── waveform.go  # Waveform generation
│   │   │   │   │   ├── compression.go  # Audio compression
│   │   │   │   │   ├── normalization.go  # Audio normalization
│   │   │   │   │   ├── quality.go  # Audio quality analysis
│   │   │   │   │   ├── metadata.go  # Audio metadata
│   │   │   │   │   ├── validation.go  # Audio validation
│   │   │   │   │   ├── streaming.go  # Audio streaming
│   │   │   │   │   ├── playback.go  # Audio playback
│   │   │   │   │   └── storage.go  # Audio storage
│   │   │   │   ├── creator/
│   │   │   │   │   ├── publisher_profile.go  # Creator profile
│   │   │   │   │   ├── publisher_statistics.go  # Creator statistics
│   │   │   │   │   ├── publisher_analytics.go  # Creator analytics
│   │   │   │   │   ├── publisher_revenue.go  # Creator revenue
│   │   │   │   │   ├── publisher_growth.go  # Creator growth
│   │   │   │   │   ├── publisher_achievements.go  # Creator achievements
│   │   │   │   │   ├── publisher_milestones.go  # Creator milestones
│   │   │   │   │   ├── publisher_insights.go  # Creator insights
│   │   │   │   │   ├── publisher_goals.go  # Creator goals
│   │   │   │   │   └── publisher_badges.go  # Creator badges
│   │   │   │   ├── media/
│   │   │   │   │   ├── media_processor.go  # Media processing
│   │   │   │   │   ├── thumbnail.go  # Thumbnail generation
│   │   │   │   │   ├── waveform.go  # Waveform generation
│   │   │   │   │   ├── validation.go  # Media validation
│   │   │   │   │   ├── metadata.go  # Media metadata
│   │   │   │   │   ├── lifecycle.go  # Media lifecycle
│   │   │   │   │   ├── storage.go  # Media storage
│   │   │   │   │   ├── caching.go  # Media caching
│   │   │   │   │   ├── streaming.go  # Media streaming
│   │   │   │   │   └── deletion.go  # Media deletion
│   │   │   │   ├── community/
│   │   │   │   │   ├── community_creation.go  # Community creation
│   │   │   │   │   ├── creation_card.go  # Creation card
│   │   │   │   │   ├── creation_feed.go  # Creation feed
│   │   │   │   │   ├── trending.go  # Trending calculation
│   │   │   │   │   ├── popularity.go  # Popularity calculation
│   │   │   │   │   ├── relevance.go  # Relevance calculation
│   │   │   │   │   ├── quality.go  # Quality scoring
│   │   │   │   │   ├── freshness.go  # Freshness scoring
│   │   │   │   │   ├── engagement.go  # Engagement scoring
│   │   │   │   │   ├── ranking.go  # Ranking
│   │   │   │   │   ├── discovery.go  # Discovery
│   │   │   │   │   └── recommendation.go  # Recommendation
│   │   │   │   ├── analytics/
│   │   │   │   │   ├── metric.go  # Metric definition
│   │   │   │   │   ├── kpi.go  # KPI definition
│   │   │   │   │   ├── aggregation.go  # Aggregation
│   │   │   │   │   ├── period.go  # Period handling
│   │   │   │   │   ├── dimension.go  # Dimension handling
│   │   │   │   │   ├── visualization.go  # Visualization data
│   │   │   │   │   ├── reporting.go  # Reporting
│   │   │   │   │   └── export.go  # Export
│   │   │   │   ├── recommendation/
│   │   │   │   │   ├── recommender.go  # Recommendation engine
│   │   │   │   │   ├── personalizer.go  # Personalization
│   │   │   │   │   ├── scorer.go  # Scoring
│   │   │   │   │   ├── ranker.go  # Ranking
│   │   │   │   │   └── filter.go  # Filtering
│   │   │   │   ├── playback/
│   │   │   │   │   ├── player.go  # Player state
│   │   │   │   │   ├── queue.go  # Playback queue
│   │   │   │   │   ├── resume.go  # Resume management
│   │   │   │   │   ├── speed.go  # Playback speed
│   │   │   │   │   ├── sleep.go  # Sleep timer
│   │   │   │   │   ├── background.go  # Background playback
│   │   │   │   │   ├── offline.go  # Offline playback
│   │   │   │   │   ├── sync.go  # Playback sync
│   │   │   │   │   └── analytics.go  # Playback analytics
│   │   │   │   ├── utilities/
│   │   │   │   │   ├── timing.go  # Timing utilities
│   │   │   │   │   ├── alignment.go  # Alignment utilities
│   │   │   │   │   ├── synchronization.go  # Sync utilities
│   │   │   │   │   ├── audio.go  # Audio utilities
│   │   │   │   │   ├── waveform.go  # Waveform utilities
│   │   │   │   │   ├── media.go  # Media utilities
│   │   │   │   │   ├── creator.go  # Creator utilities
│   │   │   │   │   ├── community.go  # Community utilities
│   │   │   │   │   ├── analytics.go  # Analytics utilities
│   │   │   │   │   ├── recommendation.go  # Recommendation utilities
│   │   │   │   │   └── playback.go  # Playback utilities
│   │   │   │   ├── effects/
│   │   │   │   │   ├── effect_registry.go  # Effect registry
│   │   │   │   │   ├── visual_effect.go  # Visual effect
│   │   │   │   │   ├── audio_effect.go  # Audio effect
│   │   │   │   │   ├── animation_effect.go  # Animation effect
│   │   │   │   │   ├── transition_effect.go  # Transition effect
│   │   │   │   │   ├── overlay_effect.go  # Overlay effect
│   │   │   │   │   ├── emoji_effect.go  # Emoji effect
│   │   │   │   │   ├── typography_effect.go  # Typography effect
│   │   │   │   │   ├── mood_effect.go  # Mood effect
│   │   │   │   │   ├── reaction_effect.go  # Reaction effect
│   │   │   │   │   ├── interactive_effect.go  # Interactive effect
│   │   │   │   │   ├── background_effect.go  # Background effect
│   │   │   │   │   └── effect_validator.go  # Effect validation
│   │   │   │   ├── versioning/
│   │   │   │   │   └── version.go  # تحكم في إصدارات المحتوى عبر كل الموديولات (وثيقة 21)
│   │   │   │   ├── drafts/
│   │   │   │   │   └── draft.go  # إدارة المسودات + الحفظ التلقائي عبر كل أنواع المحتوى (وثيقة 21)
│   │   │   │   ├── undo/
│   │   │   │   │   └── undo.go  # تراجع/إعادة عبر كل موديولات التحرير (وثيقة 21)
│   │   │   │   ├── notification/
│   │   │   │   │   └── realtime_notifier.go  # إشعارات لحظية عابرة للموديولات، تعتمد على shared/websocket (وثيقة 21)
│   │   │   │   ├── privacy/
│   │   │   │   │   └── deletion_pipeline.go  # خط حذف البيانات المتوافق مع GDPR (وثيقة 21)
│   │   │   │   └── websocket/
│   │   │   │       ├── hub.go  # ⚠ مذكور كـ dependency لـ realtime_notifier في وثيقة 21 لكن غير مفصّل بالكامل - بُني بالقياس
│   │   │   │       └── connection.go  # ⚠ نفس الملاحظة أعلاه
│   │   │   ├── bootstrap/  # ربط الاعتماديات (DI)
│   │   │   │   ├── api.go
│   │   │   │   ├── worker.go
│   │   │   │   ├── migrate.go
│   │   │   │   └── test.go
│   │   │   └── config/  # تحميل الإعدادات
│   │   │       ├── config.go
│   │   │       ├── loader.go
│   │   │       └── profiles/
│   │   │           ├── development.yaml
│   │   │           ├── staging.yaml
│   │   │           └── production.yaml
│   │   ├── cmd/
│   │   │   ├── api/  # خادم REST & WebSocket
│   │   │   │   └── main.go
│   │   │   ├── worker/  # عامل المهام الخلفية
│   │   │   │   └── main.go
│   │   │   ├── migrate/  # مُشغّل ترحيل قاعدة البيانات
│   │   │   │   └── main.go
│   │   │   ├── seeder/  # تعبئة بيانات تجريبية (تطوير فقط)
│   │   │   │   └── main.go
│   │   │   └── tools/  # أدوات سطر أوامر
│   │   │       └── main.go
│   │   ├── pkg/
│   │   │   ├── api/
│   │   │   │   └── client.go
│   │   │   └── models/
│   │   │       └── common.go
│   │   ├── scripts  # سكربتات بناء ونشر
│   │   ├── Dockerfile
│   │   ├── Dockerfile.dev
│   │   ├── go.mod
│   │   ├── go.sum
│   │   ├── Makefile
│   │   └── migrations/  # ملفات SQL migration - فارغة حاليًا في الشجرة الفعلية (.gitkeep فقط لكل موديول)
│   │       ├── auth
│   │       ├── users
│   │       ├── posts
│   │       ├── creator_profiles
│   │       ├── creator_tools
│   │       ├── content_visibility
│   │       ├── content_permissions
│   │       ├── books
│   │       ├── articles
│   │       ├── podcasts
│   │       ├── reading_rooms
│   │       ├── media
│   │       ├── uploads
│   │       ├── drafts
│   │       ├── publishing
│   │       ├── ai
│   │       ├── forest
│   │       ├── achievements
│   │       ├── creator_achievements
│   │       ├── leaderboards
│   │       ├── tournaments
│   │       ├── seasons
│   │       ├── content_waves
│   │       ├── calendar
│   │       ├── taxonomy
│   │       ├── localization
│   │       ├── search
│   │       ├── recommendation
│   │       ├── discovery
│   │       ├── notifications
│   │       ├── payments
│   │       ├── analytics
│   │       ├── reporting
│   │       ├── badges
│   │       ├── gamification
│   │       ├── moderator
│   │       ├── admin
│   │       ├── ei
│   │       ├── content_creation
│   │       ├── voice_reading
│   │       ├── text_edit
│   │       ├── synchronization_engine
│   │       ├── creator_dashboard
│   │       ├── community_creations
│   │       ├── advertisement
│   │       ├── community_feed
│   │       ├── creator_analytics
│   │       ├── creator_publishing
│   │       ├── content_storage
│   │       └── creator_recommendation
│   ├── frontend/
│   │   ├── src/
│   │   │   ├── app/  # Next.js App Router
│   │   │   │   ├── [locale]/  # i18n routing segment
│   │   │   │   │   ├── (marketing)/  # Public, SEO-indexed routes
│   │   │   │   │   │   ├── page.tsx  # Homepage
│   │   │   │   │   │   ├── books/
│   │   │   │   │   │   │   └── page.tsx  # Public book catalog
│   │   │   │   │   │   ├── articles/
│   │   │   │   │   │   │   └── page.tsx
│   │   │   │   │   │   ├── podcasts/
│   │   │   │   │   │   │   └── page.tsx
│   │   │   │   │   │   ├── explore/  # Explore page (NEW)
│   │   │   │   │   │   │   └── page.tsx
│   │   │   │   │   │   ├── discover/  # Discovery page (NEW)
│   │   │   │   │   │   │   └── page.tsx
│   │   │   │   │   │   ├── seasonal/  # Seasonal content (NEW)
│   │   │   │   │   │   │   └── page.tsx
│   │   │   │   │   │   └── about/
│   │   │   │   │   │       └── page.tsx
│   │   │   │   │   ├── (app)/  # Authenticated app shell
│   │   │   │   │   │   ├── (dashboard)/  # Dashboard route group
│   │   │   │   │   │   │   └── page.tsx
│   │   │   │   │   │   ├── books/
│   │   │   │   │   │   │   ├── [id]/
│   │   │   │   │   │   │   │   ├── page.tsx  # Book reader
│   │   │   │   │   │   │   │   └── community/
│   │   │   │   │   │   │   │       └── page.tsx
│   │   │   │   │   │   │   ├── my-books/
│   │   │   │   │   │   │   │   └── page.tsx  # My books
│   │   │   │   │   │   │   ├── favorites/
│   │   │   │   │   │   │   │   └── page.tsx  # Favorites
│   │   │   │   │   │   │   └── collections/
│   │   │   │   │   │   │       └── page.tsx  # Collections
│   │   │   │   │   │   ├── articles/
│   │   │   │   │   │   │   ├── [id]/
│   │   │   │   │   │   │   │   └── page.tsx
│   │   │   │   │   │   │   ├── my-articles/
│   │   │   │   │   │   │   │   └── page.tsx
│   │   │   │   │   │   │   └── bookmarks/
│   │   │   │   │   │   │       └── page.tsx
│   │   │   │   │   │   ├── podcasts/
│   │   │   │   │   │   │   ├── [id]/
│   │   │   │   │   │   │   │   └── page.tsx
│   │   │   │   │   │   │   ├── my-podcasts/
│   │   │   │   │   │   │   │   └── page.tsx
│   │   │   │   │   │   │   ├── playlists/
│   │   │   │   │   │   │   │   └── page.tsx
│   │   │   │   │   │   │   └── downloads/
│   │   │   │   │   │   │       └── page.tsx  # Offline downloads
│   │   │   │   │   │   ├── reading-rooms/
│   │   │   │   │   │   │   ├── [id]/
│   │   │   │   │   │   │   │   └── page.tsx  # Reading Room
│   │   │   │   │   │   │   └── page.tsx
│   │   │   │   │   │   ├── ai/
│   │   │   │   │   │   │   ├── page.tsx  # AI Companion
│   │   │   │   │   │   │   └── [conversationId]/
│   │   │   │   │   │   │       └── page.tsx
│   │   │   │   │   │   ├── forest/
│   │   │   │   │   │   │   ├── page.tsx  # Knowledge Forest
│   │   │   │   │   │   │   ├── map/  # Forest map
│   │   │   │   │   │   │   │   └── page.tsx
│   │   │   │   │   │   │   └── categories/
│   │   │   │   │   │   │       └── page.tsx  # Knowledge categories
│   │   │   │   │   │   ├── tournaments/
│   │   │   │   │   │   │   ├── [id]/
│   │   │   │   │   │   │   │   └── page.tsx
│   │   │   │   │   │   │   ├── create/
│   │   │   │   │   │   │   │   └── page.tsx
│   │   │   │   │   │   │   └── page.tsx
│   │   │   │   │   │   ├── leaderboards/
│   │   │   │   │   │   │   ├── page.tsx
│   │   │   │   │   │   │   └── [scope]/
│   │   │   │   │   │   │       └── page.tsx
│   │   │   │   │   │   ├── achievements/
│   │   │   │   │   │   │   ├── page.tsx
│   │   │   │   │   │   │   └── [id]/
│   │   │   │   │   │   │       └── page.tsx
│   │   │   │   │   │   ├── seasons/
│   │   │   │   │   │   │   ├── page.tsx  # Current season
│   │   │   │   │   │   │   ├── [id]/
│   │   │   │   │   │   │   │   └── page.tsx
│   │   │   │   │   │   │   └── history/
│   │   │   │   │   │   │       └── page.tsx  # Season history
│   │   │   │   │   │   ├── posts/  # User posts (profile feed)
│   │   │   │   │   │   │   ├── page.tsx  # My posts
│   │   │   │   │   │   │   └── [id]/
│   │   │   │   │   │   │       └── page.tsx
│   │   │   │   │   │   ├── creator  # Creator routes
│   │   │   │   │   │   ├── notifications/  # Notification center
│   │   │   │   │   │   │   ├── page.tsx
│   │   │   │   │   │   │   └── settings/
│   │   │   │   │   │   │       └── page.tsx
│   │   │   │   │   │   ├── profile/
│   │   │   │   │   │   │   ├── [id]/
│   │   │   │   │   │   │   │   └── page.tsx  # Public profile
│   │   │   │   │   │   │   ├── page.tsx  # My profile
│   │   │   │   │   │   │   └── edit/
│   │   │   │   │   │   │       └── page.tsx
│   │   │   │   │   │   ├── search/  # Search page
│   │   │   │   │   │   │   ├── page.tsx
│   │   │   │   │   │   │   └── saved/
│   │   │   │   │   │   │       └── page.tsx  # Saved searches
│   │   │   │   │   │   ├── settings/
│   │   │   │   │   │   │   ├── page.tsx  # General settings
│   │   │   │   │   │   │   ├── notifications/
│   │   │   │   │   │   │   │   └── page.tsx
│   │   │   │   │   │   │   ├── security/
│   │   │   │   │   │   │   │   └── page.tsx
│   │   │   │   │   │   │   ├── privacy/
│   │   │   │   │   │   │   │   └── page.tsx
│   │   │   │   │   │   │   └── subscription/
│   │   │   │   │   │   │       └── page.tsx
│   │   │   │   │   │   ├── admin/  # Admin portal
│   │   │   │   │   │   │   ├── page.tsx  # Admin dashboard
│   │   │   │   │   │   │   ├── moderation/
│   │   │   │   │   │   │   │   └── page.tsx
│   │   │   │   │   │   │   ├── users/
│   │   │   │   │   │   │   │   └── page.tsx
│   │   │   │   │   │   │   ├── content/
│   │   │   │   │   │   │   │   └── page.tsx
│   │   │   │   │   │   │   ├── settings/
│   │   │   │   │   │   │   │   └── page.tsx
│   │   │   │   │   │   │   ├── analytics/
│   │   │   │   │   │   │   │   └── page.tsx
│   │   │   │   │   │   │   └── system/
│   │   │   │   │   │   │       └── page.tsx
│   │   │   │   │   │   ├── moderation/  # Moderation center (NEW)
│   │   │   │   │   │   │   ├── page.tsx
│   │   │   │   │   │   │   ├── reports/
│   │   │   │   │   │   │   │   └── page.tsx
│   │   │   │   │   │   │   ├── queue/
│   │   │   │   │   │   │   │   └── page.tsx
│   │   │   │   │   │   │   └── safety/
│   │   │   │   │   │   │       └── page.tsx
│   │   │   │   │   │   ├── creation
│   │   │   │   │   │   └── community/
│   │   │   │   │   │       ├── page.tsx
│   │   │   │   │   │       ├── trending/
│   │   │   │   │   │       │   └── page.tsx
│   │   │   │   │   │       ├── following/
│   │   │   │   │   │       │   └── page.tsx
│   │   │   │   │   │       ├── recommended/
│   │   │   │   │   │       │   └── page.tsx
│   │   │   │   │   │       └── search/
│   │   │   │   │   │           └── page.tsx
│   │   │   │   │   └── auth/  # Authentication routes
│   │   │   │   │       ├── login/
│   │   │   │   │       │   └── page.tsx
│   │   │   │   │       ├── register/
│   │   │   │   │       │   └── page.tsx
│   │   │   │   │       ├── verify-email/
│   │   │   │   │       │   └── page.tsx
│   │   │   │   │       ├── reset-password/
│   │   │   │   │       │   └── page.tsx
│   │   │   │   │       └── oauth/
│   │   │   │   │           └── [provider]/
│   │   │   │   │               └── callback/
│   │   │   │   │                   └── page.tsx
│   │   │   │   └── api/  # Next.js Route Handlers (BFF)
│   │   │   │       ├── auth  # Authentication proxy
│   │   │   │       ├── upload  # Upload proxy
│   │   │   │       ├── media  # Media proxy
│   │   │   │       └── [...path]/
│   │   │   │           └── route.ts  # Generic API proxy
│   │   │   ├── components/
│   │   │   │   ├── ui  # Design system primitives
│   │   │   │   ├── layout/  # Layout components
│   │   │   │   │   ├── Header/
│   │   │   │   │   │   ├── Header.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── Footer/
│   │   │   │   │   │   ├── Footer.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── Sidebar/
│   │   │   │   │   │   ├── Sidebar.tsx
│   │   │   │   │   │   ├── SidebarNav.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── Navigation/
│   │   │   │   │   │   ├── Navigation.tsx
│   │   │   │   │   │   ├── MobileNav.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── AppShell/
│   │   │   │   │   │   ├── AppShell.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   └── ErrorBoundary/
│   │   │   │   │       ├── ErrorBoundary.tsx
│   │   │   │   │       └── index.ts
│   │   │   │   ├── auth/  # Authentication components
│   │   │   │   │   ├── LoginForm/
│   │   │   │   │   │   ├── LoginForm.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── RegisterForm/
│   │   │   │   │   │   ├── RegisterForm.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── VerifyEmail/
│   │   │   │   │   │   ├── VerifyEmail.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── ResetPassword/
│   │   │   │   │   │   ├── ResetPassword.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── MFAChallenge/
│   │   │   │   │   │   ├── MFAChallenge.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── OAuthButton/
│   │   │   │   │   │   ├── OAuthButton.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   └── AuthGuard/
│   │   │   │   │       ├── AuthGuard.tsx
│   │   │   │   │       └── index.ts
│   │   │   │   ├── books/  # Feature-scoped: Books
│   │   │   │   │   ├── BookCard/
│   │   │   │   │   │   ├── BookCard.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── BookDetail/
│   │   │   │   │   │   ├── BookDetail.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── ReadingProgress/
│   │   │   │   │   │   ├── ReadingProgress.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── AnnotationToolbar/
│   │   │   │   │   │   ├── AnnotationToolbar.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── HighlightList/
│   │   │   │   │   │   ├── HighlightList.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── ReviewForm/
│   │   │   │   │   │   ├── ReviewForm.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── FavoriteButton/
│   │   │   │   │   │   ├── FavoriteButton.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── CollectionList/
│   │   │   │   │   │   ├── CollectionList.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── ReadingSession/
│   │   │   │   │   │   ├── ReadingSession.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── BookReader/
│   │   │   │   │   │   ├── BookReader.tsx
│   │   │   │   │   │   ├── ReaderControls.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   └── Catalog/
│   │   │   │   │       ├── Catalog.tsx
│   │   │   │   │       ├── CatalogFilters.tsx
│   │   │   │   │       └── index.ts
│   │   │   │   ├── articles/  # Feature-scoped: Articles
│   │   │   │   │   ├── ArticleCard/
│   │   │   │   │   │   ├── ArticleCard.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── ArticleDetail/
│   │   │   │   │   │   ├── ArticleDetail.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── CommentThread/
│   │   │   │   │   │   ├── CommentThread.tsx
│   │   │   │   │   │   ├── CommentItem.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── TagBrowser/
│   │   │   │   │   │   ├── TagBrowser.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── BookmarkButton/
│   │   │   │   │   │   ├── BookmarkButton.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   └── Citation/
│   │   │   │   │       ├── Citation.tsx
│   │   │   │   │       └── index.ts
│   │   │   │   ├── podcasts/  # Feature-scoped: Podcasts
│   │   │   │   │   ├── Player/
│   │   │   │   │   │   ├── Player.tsx
│   │   │   │   │   │   ├── PlayerControls.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── EpisodeList/
│   │   │   │   │   │   ├── EpisodeList.tsx
│   │   │   │   │   │   ├── EpisodeItem.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── TranscriptViewer/
│   │   │   │   │   │   ├── TranscriptViewer.tsx
│   │   │   │   │   │   ├── TranscriptSegment.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── ListeningProgress/
│   │   │   │   │   │   ├── ListeningProgress.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── BookmarkButton/
│   │   │   │   │   │   ├── BookmarkButton.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── NoteForm/
│   │   │   │   │   │   ├── NoteForm.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── Playlist/
│   │   │   │   │   │   ├── Playlist.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── SpeedControl/
│   │   │   │   │   │   ├── SpeedControl.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   └── OfflineToggle/
│   │   │   │   │       ├── OfflineToggle.tsx
│   │   │   │   │       └── index.ts
│   │   │   │   ├── reading-rooms/  # Feature-scoped: Reading Rooms
│   │   │   │   │   ├── RoomCard/
│   │   │   │   │   │   ├── RoomCard.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── RoomDetail/
│   │   │   │   │   │   ├── RoomDetail.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── ChatPanel/
│   │   │   │   │   │   ├── ChatPanel.tsx
│   │   │   │   │   │   ├── ChatMessage.tsx
│   │   │   │   │   │   ├── ChatInput.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── PresenceList/
│   │   │   │   │   │   ├── PresenceList.tsx
│   │   │   │   │   │   ├── PresenceItem.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── SessionScheduler/
│   │   │   │   │   │   ├── SessionScheduler.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── InvitationForm/
│   │   │   │   │   │   ├── InvitationForm.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── VoiceControls/
│   │   │   │   │   │   ├── VoiceControls.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── Poll/
│   │   │   │   │   │   ├── Poll.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   └── Announcement/
│   │   │   │   │       ├── Announcement.tsx
│   │   │   │   │       └── index.ts
│   │   │   │   ├── ai/  # Feature-scoped: AI
│   │   │   │   │   ├── ChatInterface/
│   │   │   │   │   │   ├── ChatInterface.tsx
│   │   │   │   │   │   ├── MessageBubble.tsx
│   │   │   │   │   │   ├── ChatInput.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── ConversationList/
│   │   │   │   │   │   ├── ConversationList.tsx
│   │   │   │   │   │   ├── ConversationItem.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── SummaryPanel/
│   │   │   │   │   │   ├── SummaryPanel.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── QuizGenerator/
│   │   │   │   │   │   ├── QuizGenerator.tsx
│   │   │   │   │   │   ├── QuizQuestion.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── FlashcardGenerator/
│   │   │   │   │   │   ├── FlashcardGenerator.tsx
│   │   │   │   │   │   ├── Flashcard.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── SourceAttribution/
│   │   │   │   │   │   ├── SourceAttribution.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   └── FeedbackButton/
│   │   │   │   │       ├── FeedbackButton.tsx
│   │   │   │   │       └── index.ts
│   │   │   │   ├── forest/  # Feature-scoped: Knowledge Forest
│   │   │   │   │   ├── ForestMap/
│   │   │   │   │   │   ├── ForestMap.tsx
│   │   │   │   │   │   ├── TreeNode.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── ScoreSummary/
│   │   │   │   │   │   ├── ScoreSummary.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── CategoryView/
│   │   │   │   │   │   ├── CategoryView.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── GrowthTimeline/
│   │   │   │   │   │   ├── GrowthTimeline.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── AchievementBadge/
│   │   │   │   │   │   ├── AchievementBadge.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   └── Leaderboard/
│   │   │   │   │       ├── Leaderboard.tsx
│   │   │   │   │       ├── LeaderboardEntry.tsx
│   │   │   │   │       └── index.ts
│   │   │   │   ├── tournaments/  # Feature-scoped: Competitions
│   │   │   │   │   ├── BracketView/
│   │   │   │   │   │   ├── BracketView.tsx
│   │   │   │   │   │   ├── MatchCard.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── MatchDetail/
│   │   │   │   │   │   ├── MatchDetail.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── LeaderboardDisplay/
│   │   │   │   │   │   ├── LeaderboardDisplay.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── RegistrationForm/
│   │   │   │   │   │   ├── RegistrationForm.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── AppealForm/
│   │   │   │   │   │   ├── AppealForm.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── SpectatorView/
│   │   │   │   │   │   ├── SpectatorView.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   └── TitleDisplay/
│   │   │   │   │       ├── TitleDisplay.tsx
│   │   │   │   │       └── index.ts
│   │   │   │   ├── seasons/  # Feature-scoped: Seasons
│   │   │   │   │   ├── SeasonProgress/
│   │   │   │   │   │   ├── SeasonProgress.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── ContinuityDisplay/
│   │   │   │   │   │   ├── ContinuityDisplay.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── FreezeToken/
│   │   │   │   │   │   ├── FreezeToken.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── SeasonRewards/
│   │   │   │   │   │   ├── SeasonRewards.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   └── SeasonHistory/
│   │   │   │   │       ├── SeasonHistory.tsx
│   │   │   │   │       └── index.ts
│   │   │   │   ├── posts/  # Feature-scoped: Posts
│   │   │   │   │   ├── PostList/
│   │   │   │   │   │   ├── PostList.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── PostItem/
│   │   │   │   │   │   ├── PostItem.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── PostForm/
│   │   │   │   │   │   ├── PostForm.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── CommentList/
│   │   │   │   │   │   ├── CommentList.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   └── VisibilityControl/
│   │   │   │   │       ├── VisibilityControl.tsx
│   │   │   │   │       └── index.ts
│   │   │   │   ├── creator  # Feature-scoped: Creator
│   │   │   │   ├── profile/  # Feature-scoped: Profile
│   │   │   │   │   ├── ProfileHeader/
│   │   │   │   │   │   ├── ProfileHeader.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── Timeline/
│   │   │   │   │   │   ├── Timeline.tsx
│   │   │   │   │   │   ├── TimelineEvent.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── ContributionStats/
│   │   │   │   │   │   ├── ContributionStats.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── EditProfile/
│   │   │   │   │   │   ├── EditProfile.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   └── FollowButton/
│   │   │   │   │       ├── FollowButton.tsx
│   │   │   │   │       └── index.ts
│   │   │   │   ├── notifications/  # Feature-scoped: Notifications
│   │   │   │   │   ├── NotificationCenter/
│   │   │   │   │   │   ├── NotificationCenter.tsx
│   │   │   │   │   │   ├── NotificationItem.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── NotificationSettings/
│   │   │   │   │   │   ├── NotificationSettings.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── Digest/
│   │   │   │   │   │   ├── Digest.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   └── Toast/
│   │   │   │   │       ├── Toast.tsx
│   │   │   │   │       └── index.ts
│   │   │   │   ├── search/  # Feature-scoped: Search
│   │   │   │   │   ├── SearchBar/
│   │   │   │   │   │   ├── SearchBar.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── SearchResults/
│   │   │   │   │   │   ├── SearchResults.tsx
│   │   │   │   │   │   ├── ResultItem.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── SearchFilters/
│   │   │   │   │   │   ├── SearchFilters.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── Autocomplete/
│   │   │   │   │   │   ├── Autocomplete.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── Facets/
│   │   │   │   │   │   ├── Facets.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── SavedSearches/
│   │   │   │   │   │   ├── SavedSearches.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   └── RecentSearches/
│   │   │   │   │       ├── RecentSearches.tsx
│   │   │   │   │       └── index.ts
│   │   │   │   ├── settings/  # Feature-scoped: Settings
│   │   │   │   │   ├── GeneralSettings/
│   │   │   │   │   │   ├── GeneralSettings.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── NotificationSettings/
│   │   │   │   │   │   ├── NotificationSettings.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── SecuritySettings/
│   │   │   │   │   │   ├── SecuritySettings.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── PrivacySettings/
│   │   │   │   │   │   ├── PrivacySettings.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── SubscriptionSettings/
│   │   │   │   │   │   ├── SubscriptionSettings.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   └── AppearanceSettings/
│   │   │   │   │       ├── AppearanceSettings.tsx
│   │   │   │   │       └── index.ts
│   │   │   │   ├── admin/  # Feature-scoped: Admin
│   │   │   │   │   ├── Dashboard/
│   │   │   │   │   │   ├── AdminDashboard.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── Moderation/
│   │   │   │   │   │   ├── ModerationQueue.tsx
│   │   │   │   │   │   ├── ReportItem.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── UserManagement/
│   │   │   │   │   │   ├── UserManagement.tsx
│   │   │   │   │   │   ├── UserRow.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── ContentManagement/
│   │   │   │   │   │   ├── ContentManagement.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── FeatureFlags/
│   │   │   │   │   │   ├── FeatureFlags.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── Analytics/
│   │   │   │   │   │   ├── AdminAnalytics.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── SystemSettings/
│   │   │   │   │   │   ├── SystemSettings.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   └── AuditLog/
│   │   │   │   │       ├── AuditLog.tsx
│   │   │   │   │       └── index.ts
│   │   │   │   ├── shared  # Shared components
│   │   │   │   ├── index.ts
│   │   │   │   ├── community/
│   │   │   │   │   ├── CommunityCreations/
│   │   │   │   │   │   ├── CommunityCreations.tsx
│   │   │   │   │   │   ├── CommunityCreationsTabs.tsx
│   │   │   │   │   │   ├── CommunityCreationsFilter.tsx
│   │   │   │   │   │   ├── CommunityCreationsSort.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── CreationCard/
│   │   │   │   │   │   ├── CreationCard.tsx
│   │   │   │   │   │   ├── CreationCardGrid.tsx
│   │   │   │   │   │   ├── CreationCardList.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── CreationFeed/
│   │   │   │   │   │   ├── CreationFeed.tsx
│   │   │   │   │   │   ├── CreationFeedItem.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── Trending/
│   │   │   │   │   │   ├── TrendingList.tsx
│   │   │   │   │   │   ├── TrendingItem.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── Discovery/
│   │   │   │   │   │   ├── DiscoveryPage.tsx
│   │   │   │   │   │   ├── DiscoveryFilters.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   └── Recommendations/
│   │   │   │   │       ├── Recommendations.tsx
│   │   │   │   │       ├── RecommendationItem.tsx
│   │   │   │   │       └── index.ts
│   │   │   │   ├── voice/
│   │   │   │   │   ├── VoicePlayer/
│   │   │   │   │   │   ├── VoicePlayer.tsx
│   │   │   │   │   │   ├── VoicePlayerControls.tsx
│   │   │   │   │   │   ├── VoicePlayerProgress.tsx
│   │   │   │   │   │   ├── VoicePlayerSpeed.tsx
│   │   │   │   │   │   ├── VoicePlayerSleep.tsx
│   │   │   │   │   │   ├── VoicePlayerMini.tsx
│   │   │   │   │   │   ├── VoicePlayerBackground.tsx
│   │   │   │   │   │   ├── VoicePlayerQueue.tsx
│   │   │   │   │   │   ├── VoicePlayerBookmarks.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   ├── VoiceReading/
│   │   │   │   │   │   ├── VoiceReadingDetail.tsx
│   │   │   │   │   │   ├── VoiceReadingMetadata.tsx
│   │   │   │   │   │   ├── VoiceReadingAnalytics.tsx
│   │   │   │   │   │   ├── VoiceReadingComments.tsx
│   │   │   │   │   │   ├── VoiceReadingBookmarks.tsx
│   │   │   │   │   │   ├── VoiceReadingHistory.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   └── VoiceSync/
│   │   │   │   │       ├── VoiceSyncSentence.tsx
│   │   │   │   │       ├── VoiceSyncParagraph.tsx
│   │   │   │   │       ├── VoiceSyncPage.tsx
│   │   │   │   │       └── index.ts
│   │   │   │   ├── text-edit/
│   │   │   │   │   ├── EditPlayer/
│   │   │   │   │   │   ├── EditPlayer.tsx
│   │   │   │   │   │   ├── EditPlayerControls.tsx
│   │   │   │   │   │   ├── EditPlayerTimeline.tsx
│   │   │   │   │   │   ├── EditPlayerAnimations.tsx
│   │   │   │   │   │   ├── EditPlayerTransitions.tsx
│   │   │   │   │   │   ├── EditPlayerSound.tsx
│   │   │   │   │   │   ├── EditPlayerVisual.tsx
│   │   │   │   │   │   ├── EditPlayerEmoji.tsx
│   │   │   │   │   │   ├── EditPlayerTypography.tsx
│   │   │   │   │   │   ├── EditPlayerMood.tsx
│   │   │   │   │   │   ├── EditPlayerInteractive.tsx
│   │   │   │   │   │   ├── EditPlayerPreview.tsx
│   │   │   │   │   │   ├── EditPlayerToggle.tsx
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   └── TextEdit/
│   │   │   │   │       ├── TextEditDetail.tsx
│   │   │   │   │       ├── TextEditMetadata.tsx
│   │   │   │   │       ├── TextEditAnalytics.tsx
│   │   │   │   │       ├── TextEditComments.tsx
│   │   │   │   │       ├── TextEditVersion.tsx
│   │   │   │   │       └── index.ts
│   │   │   │   └── playback/
│   │   │   │       ├── Player/
│   │   │   │       │   ├── Player.tsx
│   │   │   │       │   ├── PlayerControls.tsx
│   │   │   │       │   ├── PlayerProgress.tsx
│   │   │   │       │   ├── PlayerSpeed.tsx
│   │   │   │       │   ├── PlayerSleep.tsx
│   │   │   │       │   ├── PlayerMini.tsx
│   │   │   │       │   ├── PlayerBackground.tsx
│   │   │   │       │   ├── PlayerQueue.tsx
│   │   │   │       │   └── index.ts
│   │   │   │       └── Sync/
│   │   │   │           ├── SyncPlayer.tsx
│   │   │   │           ├── SyncSentence.tsx
│   │   │   │           ├── SyncParagraph.tsx
│   │   │   │           ├── SyncPage.tsx
│   │   │   │           └── index.ts
│   │   │   ├── hooks/  # Custom React hooks
│   │   │   │   ├── auth/
│   │   │   │   │   ├── useAuth.ts
│   │   │   │   │   ├── useSession.ts
│   │   │   │   │   ├── usePermissions.ts
│   │   │   │   │   └── useMFA.ts
│   │   │   │   ├── api/
│   │   │   │   │   ├── useApi.ts
│   │   │   │   │   ├── useMutation.ts
│   │   │   │   │   ├── useQuery.ts
│   │   │   │   │   └── useInfiniteQuery.ts
│   │   │   │   ├── websocket/
│   │   │   │   │   ├── useWebSocket.ts
│   │   │   │   │   └── usePresence.ts
│   │   │   │   ├── data/
│   │   │   │   │   ├── useBooks.ts
│   │   │   │   │   ├── useArticles.ts
│   │   │   │   │   ├── usePodcasts.ts
│   │   │   │   │   ├── useReadingRooms.ts
│   │   │   │   │   ├── useForest.ts
│   │   │   │   │   ├── useTournaments.ts
│   │   │   │   │   ├── useSeasons.ts
│   │   │   │   │   ├── useSearch.ts
│   │   │   │   │   └── useNotifications.ts
│   │   │   │   ├── ui/
│   │   │   │   │   ├── useTheme.ts
│   │   │   │   │   ├── useMediaQuery.ts
│   │   │   │   │   ├── useScroll.ts
│   │   │   │   │   ├── useClickOutside.ts
│   │   │   │   │   └── useDebounce.ts
│   │   │   │   ├── form/
│   │   │   │   │   ├── useForm.ts
│   │   │   │   │   ├── useField.ts
│   │   │   │   │   └── useValidation.ts
│   │   │   │   ├── index.ts
│   │   │   │   ├── useVoiceReading.ts
│   │   │   │   ├── useSync.ts
│   │   │   │   ├── usePlayback.ts
│   │   │   │   ├── useCommunityCreations.ts
│   │   │   │   ├── useDiscovery.ts
│   │   │   │   ├── useRecommendations.ts
│   │   │   │   ├── useFeed.ts
│   │   │   │   ├── useTrending.ts
│   │   │   │   ├── useFollowing.ts
│   │   │   │   └── useModeration.ts
│   │   │   ├── services/  # API services
│   │   │   │   ├── api-client.ts
│   │   │   │   ├── api-types.ts
│   │   │   │   ├── auth.service.ts
│   │   │   │   ├── users.service.ts
│   │   │   │   ├── posts.service.ts
│   │   │   │   ├── books.service.ts
│   │   │   │   ├── articles.service.ts
│   │   │   │   ├── podcasts.service.ts
│   │   │   │   ├── reading-rooms.service.ts
│   │   │   │   ├── ai.service.ts
│   │   │   │   ├── forest.service.ts
│   │   │   │   ├── achievements.service.ts
│   │   │   │   ├── leaderboards.service.ts
│   │   │   │   ├── tournaments.service.ts
│   │   │   │   ├── seasons.service.ts
│   │   │   │   ├── content-seasons.service.ts
│   │   │   │   ├── search.service.ts
│   │   │   │   ├── notifications.service.ts
│   │   │   │   ├── payments.service.ts
│   │   │   │   ├── analytics.service.ts
│   │   │   │   ├── moderation.service.ts
│   │   │   │   ├── admin.service.ts
│   │   │   │   ├── media.service.ts
│   │   │   │   ├── upload.service.ts
│   │   │   │   ├── creator.service.ts
│   │   │   │   ├── websocket-client.ts
│   │   │   │   ├── interceptor.ts
│   │   │   │   ├── index.ts
│   │   │   │   ├── voice-reading.service.ts
│   │   │   │   ├── sync.service.ts
│   │   │   │   ├── playback.service.ts
│   │   │   │   ├── content-moderation.service.ts
│   │   │   │   ├── user-follow.service.ts
│   │   │   │   ├── content-recommendation.service.ts
│   │   │   │   ├── community-creations.service.ts
│   │   │   │   ├── discovery.service.ts
│   │   │   │   ├── feed.service.ts
│   │   │   │   ├── trending.service.ts
│   │   │   │   └── recommendation.service.ts
│   │   │   ├── store/  # State management (Zustand)
│   │   │   │   ├── auth-store.ts
│   │   │   │   ├── user-store.ts
│   │   │   │   ├── notification-store.ts
│   │   │   │   ├── reading-store.ts
│   │   │   │   ├── player-store.ts
│   │   │   │   ├── ui-store.ts
│   │   │   │   ├── search-store.ts
│   │   │   │   ├── forest-store.ts
│   │   │   │   ├── tournament-store.ts
│   │   │   │   ├── season-store.ts
│   │   │   │   ├── index.ts
│   │   │   │   ├── voice-reading-store.ts
│   │   │   │   ├── text-edit-store.ts
│   │   │   │   ├── sync-store.ts
│   │   │   │   ├── playback-store.ts
│   │   │   │   ├── community-store.ts
│   │   │   │   ├── discovery-store.ts
│   │   │   │   ├── feed-store.ts
│   │   │   │   └── recommendation-store.ts
│   │   │   ├── lib/  # Libraries & utilities
│   │   │   │   ├── i18n/
│   │   │   │   │   ├── config.ts
│   │   │   │   │   ├── locale.ts
│   │   │   │   │   ├── translations/
│   │   │   │   │   │   ├── en.json
│   │   │   │   │   │   ├── ar.json
│   │   │   │   │   │   └── index.ts
│   │   │   │   │   └── index.ts
│   │   │   │   ├── validation/
│   │   │   │   │   ├── schemas.ts
│   │   │   │   │   ├── validators.ts
│   │   │   │   │   └── index.ts
│   │   │   │   ├── utils/
│   │   │   │   │   ├── date-formatter.ts
│   │   │   │   │   ├── text-truncate.ts
│   │   │   │   │   ├── slugify.ts
│   │   │   │   │   ├── error-handler.ts
│   │   │   │   │   ├── logger.ts
│   │   │   │   │   ├── performance.ts
│   │   │   │   │   └── index.ts
│   │   │   │   ├── constants/
│   │   │   │   │   ├── routes.ts
│   │   │   │   │   ├── api.ts
│   │   │   │   │   ├── config.ts
│   │   │   │   │   └── index.ts
│   │   │   │   ├── providers/
│   │   │   │   │   ├── ThemeProvider.tsx
│   │   │   │   │   ├── QueryProvider.tsx
│   │   │   │   │   ├── WebSocketProvider.tsx
│   │   │   │   │   ├── AuthProvider.tsx
│   │   │   │   │   └── index.ts
│   │   │   │   ├── timeline
│   │   │   │   ├── sync/
│   │   │   │   │   ├── sync-engine.ts
│   │   │   │   │   ├── sync-aligner.ts
│   │   │   │   │   ├── sync-resolver.ts
│   │   │   │   │   └── sync-validator.ts
│   │   │   │   ├── audio
│   │   │   │   └── effects
│   │   │   ├── types  # TypeScript types
│   │   │   ├── middleware.ts  # Next.js Middleware
│   │   │   ├── middleware/
│   │   │   │   ├── auth.ts
│   │   │   │   ├── locale.ts
│   │   │   │   ├── redirect.ts
│   │   │   │   └── index.ts
│   │   │   ├── styles/  # Global styles
│   │   │   │   ├── globals.css
│   │   │   │   ├── theme.css
│   │   │   │   ├── tailwind.css
│   │   │   │   └── fonts.css
│   │   │   └── config/  # Configuration
│   │   │       ├── app.config.ts
│   │   │       ├── env.config.ts
│   │   │       ├── feature-flags.ts
│   │   │       └── index.ts
│   │   ├── public/  # Static assets
│   │   │   ├── fonts
│   │   │   ├── images
│   │   │   ├── icons
│   │   │   ├── favicon.ico
│   │   │   └── robots.txt
│   │   ├── tests/  # Frontend tests
│   │   │   ├── unit
│   │   │   ├── integration
│   │   │   ├── e2e
│   │   │   ├── fixtures
│   │   │   ├── mocks
│   │   │   ├── setup.ts
│   │   │   └── jest.config.ts
│   │   ├── Dockerfile
│   │   ├── Dockerfile.dev
│   │   ├── next.config.js
│   │   ├── tailwind.config.js
│   │   ├── postcss.config.js
│   │   ├── tsconfig.json
│   │   ├── package.json
│   │   ├── yarn.lock
│   │   ├── .eslintrc.js
│   │   ├── .prettierrc
│   │   └── .env.example
│   ├── creator-studio/
│   │   ├── src/
│   │   │   ├── main.tsx  # نقطة الدخول
│   │   │   ├── App.tsx  # تعريف المسارات (React Router)
│   │   │   ├── vite-env.d.ts
│   │   │   ├── pages/
│   │   │   │   ├── Dashboard.tsx  # لوحة تحكم الناشر الرئيسية
│   │   │   │   ├── Analytics.tsx  # تحليلات المحتوى
│   │   │   │   ├── Revenue.tsx  # الإيرادات
│   │   │   │   ├── Creations.tsx  # قائمة الإبداعات المنشورة
│   │   │   │   ├── CreationDetail.tsx  # تفاصيل إبداع واحد
│   │   │   │   ├── Drafts.tsx  # المسودات
│   │   │   │   ├── Publishing.tsx  # أدوات النشر والجدولة
│   │   │   │   ├── Community.tsx  # إدارة تفاعل المجتمع مع محتوى الناشر
│   │   │   │   ├── Followers.tsx  # إدارة المتابعين
│   │   │   │   ├── StudioSettings.tsx  # إعدادات حساب الناشر
│   │   │   │   ├── VoiceRecordingNew.tsx  # تسجيل قراءة صوتية جديدة
│   │   │   │   ├── VoiceRecordingEdit.tsx  # تعديل تسجيل صوتي
│   │   │   │   ├── VoiceRecordingStudio.tsx  # استوديو التسجيل الصوتي الكامل
│   │   │   │   ├── TextEditNew.tsx  # إنشاء نص تفاعلي جديد (Text Edit)
│   │   │   │   ├── TextEditEdit.tsx  # تعديل نص تفاعلي
│   │   │   │   └── TextEditTimeline.tsx  # محرر التايم لاين للنص التفاعلي
│   │   │   ├── components/
│   │   │   │   ├── dashboard/
│   │   │   │   │   ├── CreatorDashboardOverview.tsx
│   │   │   │   │   ├── CreatorDashboardCreations.tsx
│   │   │   │   │   ├── CreatorDashboardDrafts.tsx
│   │   │   │   │   ├── CreatorDashboardAnalytics.tsx
│   │   │   │   │   ├── CreatorDashboardRevenue.tsx
│   │   │   │   │   ├── CreatorDashboardFollowers.tsx
│   │   │   │   │   ├── CreatorDashboardGrowth.tsx
│   │   │   │   │   ├── CreatorDashboardAchievements.tsx
│   │   │   │   │   ├── CreatorDashboardMilestones.tsx
│   │   │   │   │   ├── CreatorDashboardInsights.tsx
│   │   │   │   │   ├── CreatorDashboardGoals.tsx
│   │   │   │   │   └── index.ts
│   │   │   │   ├── analytics/
│   │   │   │   │   ├── CreatorAnalyticsListening.tsx
│   │   │   │   │   ├── CreatorAnalyticsReading.tsx
│   │   │   │   │   ├── CreatorAnalyticsRetention.tsx
│   │   │   │   │   ├── CreatorAnalyticsAudience.tsx
│   │   │   │   │   ├── CreatorAnalyticsContent.tsx
│   │   │   │   │   ├── CreatorAnalyticsRevenue.tsx
│   │   │   │   │   ├── CreatorAnalyticsEngagement.tsx
│   │   │   │   │   ├── CreatorAnalyticsGrowth.tsx
│   │   │   │   │   └── index.ts
│   │   │   │   ├── revenue/
│   │   │   │   │   ├── CreatorRevenueSummary.tsx
│   │   │   │   │   ├── CreatorRevenueBreakdown.tsx
│   │   │   │   │   ├── CreatorRevenueTrends.tsx
│   │   │   │   │   └── index.ts
│   │   │   │   ├── publishing/
│   │   │   │   │   ├── CreatorPublishingDraft.tsx
│   │   │   │   │   ├── CreatorPublishingVersion.tsx
│   │   │   │   │   ├── CreatorPublishingSchedule.tsx
│   │   │   │   │   ├── CreatorPublishingDistribution.tsx
│   │   │   │   │   └── index.ts
│   │   │   │   ├── moderation/
│   │   │   │   │   ├── CreatorModerationQueue.tsx
│   │   │   │   │   ├── CreatorModerationReport.tsx
│   │   │   │   │   ├── CreatorModerationAppeal.tsx
│   │   │   │   │   └── index.ts
│   │   │   │   ├── content-manager/
│   │   │   │   │   ├── ContentManager.tsx  # من doc20 §7 - إدارة عامة للمحتوى المنشور
│   │   │   │   │   ├── ContentItem.tsx
│   │   │   │   │   └── index.ts
│   │   │   │   ├── media-library/
│   │   │   │   │   ├── MediaLibrary.tsx  # من doc20 §7
│   │   │   │   │   └── index.ts
│   │   │   │   ├── followers/
│   │   │   │   │   ├── FollowerManagement.tsx  # من doc20 §7
│   │   │   │   │   └── index.ts
│   │   │   │   ├── voice-recording/
│   │   │   │   │   ├── VoiceRecordingStudio.tsx
│   │   │   │   │   ├── VoiceRecordingControls.tsx
│   │   │   │   │   ├── VoiceRecordingWaveform.tsx
│   │   │   │   │   ├── VoiceRecordingNoise.tsx
│   │   │   │   │   ├── VoiceRecordingMicrophone.tsx
│   │   │   │   │   ├── VoiceRecordingLevel.tsx
│   │   │   │   │   ├── VoiceRecordingTimer.tsx
│   │   │   │   │   ├── VoiceRecordingPause.tsx
│   │   │   │   │   ├── VoiceRecordingRetake.tsx
│   │   │   │   │   ├── VoiceRecordingDraft.tsx
│   │   │   │   │   ├── VoiceRecordingPublish.tsx
│   │   │   │   │   ├── VoiceRecordingPreview.tsx
│   │   │   │   │   ├── VoiceRecordingQuality.tsx
│   │   │   │   │   └── index.ts
│   │   │   │   ├── timeline-editor/
│   │   │   │   │   ├── TimelineEditor.tsx
│   │   │   │   │   ├── TimelineEditorParagraph.tsx
│   │   │   │   │   ├── TimelineEditorSentence.tsx
│   │   │   │   │   ├── TimelineEditorScene.tsx
│   │   │   │   │   ├── TimelineEditorAnimation.tsx
│   │   │   │   │   ├── TimelineEditorSound.tsx
│   │   │   │   │   ├── TimelineEditorVisual.tsx
│   │   │   │   │   ├── TimelineEditorReaction.tsx
│   │   │   │   │   ├── TimelineEditorTransition.tsx
│   │   │   │   │   ├── TimelineEditorBackground.tsx
│   │   │   │   │   ├── TimelineEditorLayer.tsx
│   │   │   │   │   ├── TimelineEditorEffect.tsx
│   │   │   │   │   └── index.ts
│   │   │   │   └── layout/
│   │   │   │       ├── StudioShell.tsx  # ⚠ مُنشأ جديد - غلاف واجهة استوديو المبدع (مطلوب لأن creator-studio تطبيق منفصل الآن)
│   │   │   │       ├── StudioSidebar.tsx  # ⚠ مُنشأ جديد
│   │   │   │       └── StudioHeader.tsx  # ⚠ مُنشأ جديد
│   │   │   ├── hooks/
│   │   │   │   ├── useCreatorDashboard.ts
│   │   │   │   ├── useCreatorAnalytics.ts
│   │   │   │   ├── useCreatorRevenue.ts
│   │   │   │   ├── useVoiceRecording.ts
│   │   │   │   ├── useTimeline.ts
│   │   │   │   ├── usePublishing.ts
│   │   │   │   ├── useCreatorFollow.ts
│   │   │   │   └── index.ts
│   │   │   ├── services/
│   │   │   │   ├── api-client.ts  # ⚠ عميل API منفصل - يتصل بالباك إند مباشرة (لا يوجد BFF من Next.js هنا)
│   │   │   │   ├── publishing-dashboard.service.ts
│   │   │   │   ├── publishing-analytics.service.ts
│   │   │   │   ├── publishing-revenue.service.ts
│   │   │   │   ├── publishing-management.service.ts
│   │   │   │   ├── timeline.service.ts
│   │   │   │   ├── voice-recording.service.ts
│   │   │   │   ├── text-edit.service.ts
│   │   │   │   ├── advertisement.service.ts  # إدارة حملات الناشر الإعلانية
│   │   │   │   ├── content-storage.service.ts
│   │   │   │   └── index.ts
│   │   │   ├── store/
│   │   │   │   ├── publishing-store.ts
│   │   │   │   ├── timeline-store.ts
│   │   │   │   ├── studio-ui-store.ts  # ⚠ مُنشأ جديد - حالة واجهة الاستوديو
│   │   │   │   └── index.ts
│   │   │   ├── lib/
│   │   │   │   ├── timeline/
│   │   │   │   │   ├── timeline-engine.ts
│   │   │   │   │   ├── timeline-player.ts
│   │   │   │   │   ├── timeline-renderer.ts
│   │   │   │   │   └── timeline-validator.ts
│   │   │   │   ├── audio/
│   │   │   │   │   ├── audio-processor.ts
│   │   │   │   │   ├── waveform-generator.ts
│   │   │   │   │   ├── audio-validator.ts
│   │   │   │   │   └── audio-player.ts
│   │   │   │   ├── effects/
│   │   │   │   │   ├── effect-registry.ts
│   │   │   │   │   ├── effect-applier.ts
│   │   │   │   │   ├── effect-validator.ts
│   │   │   │   │   └── effect-renderer.ts
│   │   │   │   ├── i18n/
│   │   │   │   │   └── config.ts  # ⚠ مُنشأ (نفس ملفات i18n للتطبيق الرئيسي لكن بدون SSR)
│   │   │   │   └── utils/
│   │   │   │       └── index.ts
│   │   │   └── config/
│   │   │       └── env.config.ts
│   │   ├── public/
│   │   │   └── favicon.ico
│   │   ├── tests/
│   │   │   ├── unit
│   │   │   └── integration
│   │   ├── index.html
│   │   ├── vite.config.ts
│   │   ├── tsconfig.json
│   │   ├── package.json
│   │   ├── Dockerfile
│   │   ├── Dockerfile.dev
│   │   └── .eslintrc.js
│   └── ai-service/
│       ├── app/
│       │   ├── api/
│       │   │   ├── v1/
│       │   │   │   ├── endpoints/
│       │   │   │   │   ├── chat.py
│       │   │   │   │   ├── summaries.py
│       │   │   │   │   ├── quizzes.py
│       │   │   │   │   ├── flashcards.py
│       │   │   │   │   ├── explanations.py
│       │   │   │   │   ├── embeddings.py
│       │   │   │   │   ├── search.py
│       │   │   │   │   ├── moderation.py
│       │   │   │   │   └── translations.py
│       │   │   │   └── __init__.py
│       │   │   └── __init__.py
│       │   ├── core/
│       │   │   ├── config.py
│       │   │   ├── logging.py
│       │   │   ├── security.py
│       │   │   ├── exceptions.py
│       │   │   ├── middleware.py
│       │   │   └── dependencies.py
│       │   ├── models/
│       │   │   ├── request_models.py
│       │   │   ├── response_models.py
│       │   │   ├── internal_models.py
│       │   │   └── schemas/
│       │   │       ├── chat.py
│       │   │       ├── summary.py
│       │   │       ├── quiz.py
│       │   │       ├── flashcard.py
│       │   │       ├── embedding.py
│       │   │       └── index.py
│       │   ├── services/
│       │   │   ├── __init__.py
│       │   │   ├── gateway.py
│       │   │   ├── orchestrator.py
│       │   │   ├── context_builder.py
│       │   │   ├── rag_pipeline.py
│       │   │   ├── embedding_service.py
│       │   │   ├── model_abstraction_layer.py
│       │   │   ├── moderation.py
│       │   │   ├── guardrails.py
│       │   │   ├── memory_service.py
│       │   │   ├── prompt_service.py
│       │   │   ├── tool_service.py
│       │   │   ├── agents/
│       │   │   │   ├── __init__.py
│       │   │   │   ├── base_agent.py
│       │   │   │   ├── reading_assistant.py
│       │   │   │   ├── quiz_generator.py
│       │   │   │   ├── summary_generator.py
│       │   │   │   └── concept_explainer.py
│       │   │   ├── providers/
│       │   │   │   ├── __init__.py
│       │   │   │   ├── base.py
│       │   │   │   ├── openai_provider.py
│       │   │   │   ├── anthropic_provider.py
│       │   │   │   ├── google_provider.py
│       │   │   │   ├── local_provider.py
│       │   │   │   ├── fallback_provider.py
│       │   │   │   └── factory.py
│       │   │   ├── caching/
│       │   │   │   ├── __init__.py
│       │   │   │   ├── cache_manager.py
│       │   │   │   ├── semantic_cache.py
│       │   │   │   └── ttl_cache.py
│       │   │   ├── streaming/
│       │   │   │   ├── __init__.py
│       │   │   │   ├── stream_manager.py
│       │   │   │   └── sse.py
│       │   │   ├── evaluation/
│       │   │   │   ├── __init__.py
│       │   │   │   ├── evaluator.py
│       │   │   │   ├── metrics.py
│       │   │   │   └── groundings.py
│       │   │   ├── telemetry/
│       │   │   │   ├── __init__.py
│       │   │   │   ├── metrics.py
│       │   │   │   ├── tracing.py
│       │   │   │   └── logging.py
│       │   │   ├── queue/
│       │   │   │   ├── __init__.py
│       │   │   │   ├── worker.py
│       │   │   │   ├── jobs.py
│       │   │   │   └── tasks.py
│       │   │   ├── sync/
│       │   │   │   ├── sync_agent.py  # Synchronization agent
│       │   │   │   ├── alignment_agent.py  # Alignment agent
│       │   │   │   ├── timing_agent.py  # Timing agent
│       │   │   │   └── suggestion_agent.py  # Timing suggestion agent
│       │   │   ├── effects/
│       │   │   │   ├── effect_suggester.py  # Effect suggestion agent
│       │   │   │   ├── scene_suggester.py  # Scene suggestion agent
│       │   │   │   └── mood_detector.py  # Mood detection agent
│       │   │   ├── moderation/
│       │   │   │   ├── content_moderator.py  # Content moderation agent
│       │   │   │   ├── audio_validator.py  # Audio validation agent
│       │   │   │   └── text_analyzer.py  # Text analysis agent
│       │   │   └── recommendation/
│       │   │       ├── publisher_recommender.py  # Creator recommendation agent
│       │   │       └── content_discovery.py  # Content discovery agent
│       │   ├── utils/
│       │   │   ├── token_counter.py
│       │   │   ├── validators.py
│       │   │   ├── text_utils.py
│       │   │   ├── json_utils.py
│       │   │   └── time_utils.py
│       │   ├── __init__.py
│       │   ├── agents/
│       │   │   ├── sync_agent.py
│       │   │   ├── alignment_agent.py
│       │   │   ├── timing_agent.py
│       │   │   ├── effect_suggester.py
│       │   │   ├── scene_suggester.py
│       │   │   ├── mood_detector.py
│       │   │   ├── content_moderator.py
│       │   │   ├── audio_validator.py
│       │   │   ├── text_analyzer.py
│       │   │   ├── publisher_recommender.py
│       │   │   └── content_discovery.py
│       │   └── prompts/
│       │       ├── sync/
│       │       │   ├── timing_generation.yaml
│       │       │   ├── alignment_generation.yaml
│       │       │   └── suggestion_generation.yaml
│       │       ├── effects/
│       │       │   ├── effect_suggestion.yaml
│       │       │   ├── scene_suggestion.yaml
│       │       │   └── mood_detection.yaml
│       │       └── moderation/
│       │           ├── content_moderation.yaml
│       │           ├── audio_validation.yaml
│       │           └── text_analysis.yaml
│       ├── prompts/
│       │   ├── summarization/
│       │   │   ├── v1.yaml
│       │   │   └── v2.yaml
│       │   ├── quiz_generation/
│       │   │   ├── v1.yaml
│       │   │   └── v2.yaml
│       │   ├── flashcard_generation/
│       │   │   ├── v1.yaml
│       │   │   └── v2.yaml
│       │   ├── explanation/
│       │   │   ├── v1.yaml
│       │   │   └── v2.yaml
│       │   ├── translation/
│       │   │   ├── v1.yaml
│       │   │   └── v2.yaml
│       │   ├── moderation/
│       │   │   └── v1.yaml
│       │   └── index.yaml
│       ├── tests/
│       │   ├── unit
│       │   ├── integration
│       │   ├── e2e
│       │   ├── fixtures
│       │   └── conftest.py
│       ├── scripts/
│       │   ├── start.sh
│       │   ├── test.sh
│       │   └── seed.sh
│       ├── Dockerfile
│       ├── Dockerfile.dev
│       ├── requirements.txt
│       ├── requirements-dev.txt
│       ├── pyproject.toml
│       ├── pytest.ini
│       ├── .env.example
│       └── README.md
├── packages/
│   ├── ui/
│   │   ├── src/
│   │   │   └── components/  # Component library
│   │   │       ├── ui/
│   │   │       │   ├── Button/
│   │   │       │   │   ├── Button.tsx
│   │   │       │   │   ├── Button.stories.tsx
│   │   │       │   │   ├── Button.test.tsx
│   │   │       │   │   └── index.ts
│   │   │       │   ├── Input/
│   │   │       │   │   ├── Input.tsx
│   │   │       │   │   ├── Input.stories.tsx
│   │   │       │   │   └── index.ts
│   │   │       │   ├── Card/
│   │   │       │   │   ├── Card.tsx
│   │   │       │   │   └── index.ts
│   │   │       │   ├── Dialog/
│   │   │       │   │   ├── Dialog.tsx
│   │   │       │   │   └── index.ts
│   │   │       │   ├── Badge/
│   │   │       │   │   ├── Badge.tsx
│   │   │       │   │   └── index.ts
│   │   │       │   ├── Progress/
│   │   │       │   │   ├── Progress.tsx
│   │   │       │   │   └── index.ts
│   │   │       │   ├── Skeleton/
│   │   │       │   │   ├── Skeleton.tsx
│   │   │       │   │   └── index.ts
│   │   │       │   ├── Toast/
│   │   │       │   │   ├── Toast.tsx
│   │   │       │   │   └── index.ts
│   │   │       │   ├── Dropdown/
│   │   │       │   │   ├── Dropdown.tsx
│   │   │       │   │   └── index.ts
│   │   │       │   ├── Modal/
│   │   │       │   │   ├── Modal.tsx
│   │   │       │   │   └── index.ts
│   │   │       │   ├── Tabs/
│   │   │       │   │   ├── Tabs.tsx
│   │   │       │   │   └── index.ts
│   │   │       │   ├── Table/
│   │   │       │   │   ├── Table.tsx
│   │   │       │   │   └── index.ts
│   │   │       │   ├── Form/
│   │   │       │   │   ├── Form.tsx
│   │   │       │   │   ├── FormField.tsx
│   │   │       │   │   └── index.ts
│   │   │       │   ├── Spinner/
│   │   │       │   │   ├── Spinner.tsx
│   │   │       │   │   └── index.ts
│   │   │       │   ├── Avatar/
│   │   │       │   │   ├── Avatar.tsx
│   │   │       │   │   └── index.ts
│   │   │       │   ├── Tooltip/
│   │   │       │   │   ├── Tooltip.tsx
│   │   │       │   │   └── index.ts
│   │   │       │   └── Theme/
│   │   │       │       ├── ThemeProvider.tsx
│   │   │       │       ├── useTheme.ts
│   │   │       │       └── index.ts
│   │   │       └── shared/
│   │   │           ├── EmptyState/
│   │   │           │   ├── EmptyState.tsx
│   │   │           │   └── index.ts
│   │   │           ├── LoadingSkeleton/
│   │   │           │   ├── LoadingSkeleton.tsx
│   │   │           │   └── index.ts
│   │   │           ├── ErrorBoundary/
│   │   │           │   ├── ErrorBoundary.tsx
│   │   │           │   └── index.ts
│   │   │           ├── InfiniteScroll/
│   │   │           │   ├── InfiniteScroll.tsx
│   │   │           │   └── index.ts
│   │   │           ├── Pagination/
│   │   │           │   ├── Pagination.tsx
│   │   │           │   └── index.ts
│   │   │           ├── ConfirmationDialog/
│   │   │           │   ├── ConfirmationDialog.tsx
│   │   │           │   └── index.ts
│   │   │           ├── CountdownTimer/
│   │   │           │   ├── CountdownTimer.tsx
│   │   │           │   └── index.ts
│   │   │           ├── CreationCard/
│   │   │           │   ├── CreationCard.tsx
│   │   │           │   ├── CreationCardHeader.tsx
│   │   │           │   ├── CreationCardBody.tsx
│   │   │           │   ├── CreationCardFooter.tsx
│   │   │           │   └── index.ts
│   │   │           ├── CreationBadge/
│   │   │           │   ├── CreationBadge.tsx
│   │   │           │   ├── TrendingBadge.tsx
│   │   │           │   ├── VerifiedBadge.tsx
│   │   │           │   └── index.ts
│   │   │           ├── CreationStats/
│   │   │           │   ├── CreationStats.tsx
│   │   │           │   ├── ViewStats.tsx
│   │   │           │   ├── LikeStats.tsx
│   │   │           │   ├── BookmarkStats.tsx
│   │   │           │   ├── ShareStats.tsx
│   │   │           │   ├── CommentStats.tsx
│   │   │           │   └── CompletionStats.tsx
│   │   │           └── CreatorAvatar/
│   │   │               ├── CreatorAvatar.tsx
│   │   │               ├── CreatorAvatarList.tsx
│   │   │               └── index.ts
│   │   └── design-system/
│   │       ├── tokens/
│   │       │   ├── colors/
│   │       │   │   ├── index.ts
│   │       │   │   ├── semantic.ts
│   │       │   │   ├── primitive.ts
│   │       │   │   └── contrast.ts
│   │       │   ├── typography/
│   │       │   │   ├── index.ts
│   │       │   │   ├── font-family.ts
│   │       │   │   ├── font-size.ts
│   │       │   │   ├── font-weight.ts
│   │       │   │   └── line-height.ts
│   │       │   ├── spacing/
│   │       │   │   ├── index.ts
│   │       │   │   └── scale.ts
│   │       │   ├── borders/
│   │       │   │   ├── index.ts
│   │       │   │   └── radius.ts
│   │       │   ├── shadows/
│   │       │   │   ├── index.ts
│   │       │   │   └── elevation.ts
│   │       │   ├── animation/
│   │       │   │   ├── index.ts
│   │       │   │   ├── duration.ts
│   │       │   │   └── easing.ts
│   │       │   ├── breakpoints/
│   │       │   │   ├── index.ts
│   │       │   │   └── queries.ts
│   │       │   └── z-index/
│   │       │       ├── index.ts
│   │       │       └── layers.ts
│   │       ├── themes/
│   │       │   ├── index.ts
│   │       │   ├── light/
│   │       │   │   ├── index.ts
│   │       │   │   ├── colors.ts
│   │       │   │   └── variables.ts
│   │       │   ├── dark/
│   │       │   │   ├── index.ts
│   │       │   │   ├── colors.ts
│   │       │   │   └── variables.ts
│   │       │   └── system/
│   │       │       └── index.ts
│   │       ├── icons/
│   │       │   ├── index.ts
│   │       │   ├── custom/
│   │       │   │   └── index.ts
│   │       │   └── lucide/
│   │       │       └── index.ts
│   │       ├── components/
│   │       │   ├── index.ts
│   │       │   ├── primitives/
│   │       │   │   ├── Box
│   │       │   │   ├── Flex
│   │       │   │   ├── Grid
│   │       │   │   ├── Container
│   │       │   │   └── Text
│   │       │   └── patterns/
│   │       │       ├── List
│   │       │       ├── Card
│   │       │       ├── Section
│   │       │       ├── Container
│   │       │       └── Grid
│   │       └── guidelines/
│   │           ├── colors.md
│   │           ├── typography.md
│   │           ├── spacing.md
│   │           ├── components.md
│   │           └── accessibility.md
│   ├── types/
│   │   └── src/
│   │       └── types/
│   │           ├── auth.ts
│   │           ├── user.ts
│   │           ├── post.ts
│   │           ├── book.ts
│   │           ├── article.ts
│   │           ├── podcast.ts
│   │           ├── reading-room.ts
│   │           ├── forest.ts
│   │           ├── achievement.ts
│   │           ├── leaderboard.ts
│   │           ├── tournament.ts
│   │           ├── season.ts
│   │           ├── content-season.ts
│   │           ├── search.ts
│   │           ├── notification.ts
│   │           ├── payment.ts
│   │           ├── analytics.ts
│   │           ├── media.ts
│   │           ├── api.ts
│   │           ├── common.ts
│   │           ├── index.ts
│   │           ├── creator.ts
│   │           ├── voice-reading.ts
│   │           ├── text-edit.ts
│   │           ├── timeline.ts
│   │           ├── sync.ts
│   │           ├── playback.ts
│   │           ├── community.ts
│   │           ├── discovery.ts
│   │           ├── feed.ts
│   │           ├── recommendation.ts
│   │           ├── advertisement.ts
│   │           └── content-storage.ts
│   └── config/
│       ├── eslint-preset.js  # ⚠ مُنشأ جديد - إعدادات ESLint موحّدة بين web و creator-studio
│       ├── tsconfig.base.json  # ⚠ مُنشأ جديد
│       ├── tailwind-preset.js  # ⚠ مُنشأ جديد - توكنز التصميم من design-system
│       └── package.json
├── infrastructure/
│   ├── kubernetes/
│   │   ├── base/
│   │   │   ├── namespace.yaml
│   │   │   ├── ingress.yaml
│   │   │   ├── secrets.yaml
│   │   │   ├── configmap.yaml
│   │   │   ├── backend/
│   │   │   │   ├── deployment.yaml
│   │   │   │   ├── service.yaml
│   │   │   │   ├── hpa.yaml
│   │   │   │   └── pdb.yaml
│   │   │   ├── frontend/
│   │   │   │   ├── deployment.yaml
│   │   │   │   ├── service.yaml
│   │   │   │   └── hpa.yaml
│   │   │   ├── ai-service/
│   │   │   │   ├── deployment.yaml
│   │   │   │   ├── service.yaml
│   │   │   │   └── hpa.yaml
│   │   │   ├── postgres/
│   │   │   │   ├── statefulset.yaml
│   │   │   │   ├── service.yaml
│   │   │   │   ├── backup.yaml
│   │   │   │   └── restore.yaml
│   │   │   ├── redis/
│   │   │   │   ├── deployment.yaml
│   │   │   │   └── service.yaml
│   │   │   ├── opensearch/
│   │   │   │   ├── statefulset.yaml
│   │   │   │   └── service.yaml
│   │   │   ├── monitoring/
│   │   │   │   ├── prometheus.yaml
│   │   │   │   ├── grafana.yaml
│   │   │   │   └── opentelemetry.yaml
│   │   │   ├── cert-manager/
│   │   │   │   ├── issuer.yaml
│   │   │   │   └── certificate.yaml
│   │   │   ├── content-creation/
│   │   │   │   ├── deployment.yaml
│   │   │   │   ├── service.yaml
│   │   │   │   └── hpa.yaml
│   │   │   ├── voice-reading/
│   │   │   │   ├── deployment.yaml
│   │   │   │   ├── service.yaml
│   │   │   │   └── hpa.yaml
│   │   │   ├── text-edit/
│   │   │   │   ├── deployment.yaml
│   │   │   │   ├── service.yaml
│   │   │   │   └── hpa.yaml
│   │   │   ├── timeline-engine/
│   │   │   │   ├── deployment.yaml
│   │   │   │   ├── service.yaml
│   │   │   │   └── hpa.yaml
│   │   │   ├── sync-engine/
│   │   │   │   ├── deployment.yaml
│   │   │   │   ├── service.yaml
│   │   │   │   └── hpa.yaml
│   │   │   ├── publishing-dashboard/
│   │   │   │   ├── deployment.yaml
│   │   │   │   ├── service.yaml
│   │   │   │   └── hpa.yaml
│   │   │   ├── community-creations/
│   │   │   │   ├── deployment.yaml
│   │   │   │   ├── service.yaml
│   │   │   │   └── hpa.yaml
│   │   │   ├── advertisement/
│   │   │   │   ├── deployment.yaml
│   │   │   │   ├── service.yaml
│   │   │   │   └── hpa.yaml
│   │   │   ├── content-storage/
│   │   │   │   ├── deployment.yaml
│   │   │   │   ├── service.yaml
│   │   │   │   └── hpa.yaml
│   │   │   └── content-moderation/
│   │   │       ├── deployment.yaml
│   │   │       ├── service.yaml
│   │   │       └── hpa.yaml
│   │   ├── overlays/
│   │   │   ├── dev/
│   │   │   │   ├── kustomization.yaml
│   │   │   │   ├── patches.yaml
│   │   │   │   ├── replicas.yaml
│   │   │   │   └── content-creation/
│   │   │   │       ├── patches.yaml
│   │   │   │       └── replicas.yaml
│   │   │   ├── staging/
│   │   │   │   ├── kustomization.yaml
│   │   │   │   ├── patches.yaml
│   │   │   │   ├── replicas.yaml
│   │   │   │   └── content-creation/
│   │   │   │       ├── patches.yaml
│   │   │   │       └── replicas.yaml
│   │   │   └── production/
│   │   │       ├── kustomization.yaml
│   │   │       ├── patches.yaml
│   │   │       ├── replicas.yaml
│   │   │       └── content-creation/
│   │   │           ├── patches.yaml
│   │   │           └── replicas.yaml
│   │   └── helm/
│   │       ├── backend/
│   │       │   ├── Chart.yaml
│   │       │   ├── values.yaml
│   │       │   └── templates
│   │       ├── frontend/
│   │       │   ├── Chart.yaml
│   │       │   ├── values.yaml
│   │       │   └── templates
│   │       └── ai-service/
│   │           ├── Chart.yaml
│   │           ├── values.yaml
│   │           └── templates
│   ├── monitoring/
│   │   ├── prometheus/
│   │   │   ├── prometheus.yml
│   │   │   ├── rules/
│   │   │   │   ├── alert.rules.yml
│   │   │   │   └── recording.rules.yml
│   │   │   └── targets/
│   │   │       ├── backend.yml
│   │   │       ├── frontend.yml
│   │   │       └── ai-service.yml
│   │   ├── grafana/
│   │   │   ├── dashboards/
│   │   │   │   ├── backend.json
│   │   │   │   ├── frontend.json
│   │   │   │   ├── ai-service.json
│   │   │   │   ├── database.json
│   │   │   │   ├── redis.json
│   │   │   │   ├── opensearch.json
│   │   │   │   └── platform.json
│   │   │   ├── datasources/
│   │   │   │   ├── prometheus.yml
│   │   │   │   └── opensearch.yml
│   │   │   └── provisioning
│   │   ├── opentelemetry/
│   │   │   ├── collector.yml
│   │   │   └── agents.yml
│   │   └── alerts/
│   │       ├── backend.yml
│   │       ├── database.yml
│   │       └── platform.yml
│   ├── terraform/
│   │   ├── modules/
│   │   │   ├── networking/
│   │   │   │   ├── vpc.tf
│   │   │   │   ├── subnets.tf
│   │   │   │   ├── security_groups.tf
│   │   │   │   └── outputs.tf
│   │   │   ├── database/
│   │   │   │   ├── postgres.tf
│   │   │   │   ├── backups.tf
│   │   │   │   └── outputs.tf
│   │   │   ├── redis/
│   │   │   │   ├── redis.tf
│   │   │   │   └── outputs.tf
│   │   │   ├── opensearch/
│   │   │   │   ├── opensearch.tf
│   │   │   │   └── outputs.tf
│   │   │   ├── kubernetes/
│   │   │   │   ├── cluster.tf
│   │   │   │   ├── node_pools.tf
│   │   │   │   └── outputs.tf
│   │   │   ├── monitoring/
│   │   │   │   ├── prometheus.tf
│   │   │   │   ├── grafana.tf
│   │   │   │   └── outputs.tf
│   │   │   ├── content-creation/
│   │   │   │   ├── main.tf
│   │   │   │   ├── variables.tf
│   │   │   │   └── outputs.tf
│   │   │   ├── voice-reading/
│   │   │   │   ├── main.tf
│   │   │   │   ├── variables.tf
│   │   │   │   └── outputs.tf
│   │   │   ├── text-edit/
│   │   │   │   ├── main.tf
│   │   │   │   ├── variables.tf
│   │   │   │   └── outputs.tf
│   │   │   ├── sync-engine/
│   │   │   │   ├── main.tf
│   │   │   │   ├── variables.tf
│   │   │   │   └── outputs.tf
│   │   │   └── publishing-dashboard/
│   │   │       ├── main.tf
│   │   │       ├── variables.tf
│   │   │       └── outputs.tf
│   │   ├── environments/
│   │   │   ├── dev/
│   │   │   │   ├── main.tf
│   │   │   │   ├── variables.tf
│   │   │   │   ├── terraform.tfvars
│   │   │   │   └── content-creation/
│   │   │   │       ├── main.tf
│   │   │   │       ├── variables.tf
│   │   │   │       └── terraform.tfvars
│   │   │   ├── staging/
│   │   │   │   ├── main.tf
│   │   │   │   ├── variables.tf
│   │   │   │   ├── terraform.tfvars
│   │   │   │   └── content-creation/
│   │   │   │       ├── main.tf
│   │   │   │       ├── variables.tf
│   │   │   │       └── terraform.tfvars
│   │   │   └── production/
│   │   │       ├── main.tf
│   │   │       ├── variables.tf
│   │   │       ├── terraform.tfvars
│   │   │       └── content-creation/
│   │   │           ├── main.tf
│   │   │           ├── variables.tf
│   │   │           └── terraform.tfvars
│   │   └── global/
│   │       ├── variables.tf
│   │       └── outputs.tf
│   ├── docker/
│   │   ├── docker-compose.yaml
│   │   ├── docker-compose.dev.yaml
│   │   └── docker-compose.test.yaml
│   └── scripts/
│       ├── deploy.sh
│       ├── backup.sh
│       ├── restore.sh
│       └── healthcheck.sh
├── tests/
│   ├── unit/
│   │   ├── backend/
│   │   │   ├── auth
│   │   │   ├── users
│   │   │   ├── books
│   │   │   ├── articles
│   │   │   ├── podcasts
│   │   │   ├── reading_rooms
│   │   │   ├── ai
│   │   │   ├── forest
│   │   │   ├── tournaments
│   │   │   ├── seasons
│   │   │   ├── search
│   │   │   ├── notifications
│   │   │   ├── payments
│   │   │   ├── analytics
│   │   │   ├── moderation
│   │   │   ├── admin
│   │   │   ├── content_creation
│   │   │   ├── voice_reading
│   │   │   ├── text_edit
│   │   │   ├── timeline_engine
│   │   │   ├── synchronization_engine
│   │   │   ├── publishing_dashboard
│   │   │   ├── community_creations
│   │   │   ├── advertisement
│   │   │   ├── content_storage
│   │   │   ├── content_moderation
│   │   │   └── creator_recommendation
│   │   └── frontend/
│   │       ├── components
│   │       ├── hooks
│   │       ├── services
│   │       ├── store
│   │       ├── utils
│   │       ├── community
│   │       ├── voice
│   │       ├── text-edit
│   │       ├── creator
│   │       ├── playback
│   │       └── shared
│   ├── integration/
│   │   ├── backend/
│   │   │   ├── api
│   │   │   ├── database
│   │   │   ├── events
│   │   │   ├── workflows
│   │   │   ├── content_creation
│   │   │   ├── voice_reading
│   │   │   ├── text_edit
│   │   │   ├── timeline_engine
│   │   │   ├── synchronization_engine
│   │   │   ├── creator_dashboard
│   │   │   ├── community_creations
│   │   │   └── advertisement
│   │   └── frontend/
│   │       ├── api
│   │       ├── workflows
│   │       ├── community
│   │       ├── voice
│   │       ├── text-edit
│   │       └── creator
│   ├── e2e/
│   │   ├── specs/
│   │   │   ├── auth.spec.ts
│   │   │   ├── reading.spec.ts
│   │   │   ├── competition.spec.ts
│   │   │   ├── search.spec.ts
│   │   │   ├── voice-recording.spec.ts
│   │   │   ├── text-edit.spec.ts
│   │   │   ├── publishing-dashboard.spec.ts
│   │   │   ├── community-creations.spec.ts
│   │   │   └── discovery.spec.ts
│   │   ├── fixtures/
│   │   │   ├── voice-fixtures.ts
│   │   │   ├── text-edit-fixtures.ts
│   │   │   └── publisher-fixtures.ts
│   │   └── playwright.config.ts
│   ├── load/
│   │   ├── scripts/
│   │   │   ├── auth.js
│   │   │   ├── reading.js
│   │   │   ├── search.js
│   │   │   ├── competitions.js
│   │   │   ├── voice-upload.js
│   │   │   ├── text-edit.js
│   │   │   ├── playback.js
│   │   │   ├── discovery.js
│   │   │   └── feed.js
│   │   └── reports
│   ├── performance/
│   │   ├── scripts/
│   │   │   ├── sync.js
│   │   │   └── timeline.js
│   │   └── reports
│   ├── contract/
│   │   ├── backend/
│   │   │   ├── content_creation
│   │   │   ├── voice_reading
│   │   │   └── text_edit
│   │   └── frontend/
│   │       ├── community
│   │       ├── voice
│   │       └── text-edit
│   ├── mocks/
│   │   ├── backend/
│   │   │   ├── content_creation
│   │   │   ├── voice_reading
│   │   │   └── text_edit
│   │   └── frontend/
│   │       ├── community
│   │       ├── voice
│   │       └── text-edit
│   ├── factories/
│   │   ├── backend/
│   │   │   ├── content_creation
│   │   │   ├── voice_reading
│   │   │   └── text_edit
│   │   └── frontend/
│   │       ├── community
│   │       ├── voice
│   │       └── text-edit
│   └── fixtures/
│       ├── backend/
│       │   ├── content_creation
│       │   ├── voice_reading
│       │   └── text_edit
│       └── frontend/
│           ├── community
│           ├── voice
│           └── text-edit
├── configs/
│   ├── content-creation/
│   │   ├── types.yaml  # Content type registry
│   │   ├── policies.yaml  # Content policies
│   │   ├── moderation.yaml  # Moderation rules
│   │   ├── revenue.yaml  # Revenue rules
│   │   └── discovery.yaml  # Discovery rules
│   ├── voice-reading/
│   │   ├── quality.yaml  # Quality thresholds
│   │   ├── compression.yaml  # Compression settings
│   │   ├── sync.yaml  # Sync settings
│   │   └── moderation.yaml  # Moderation rules
│   ├── text-edit/
│   │   ├── effects.yaml  # Effect registry
│   │   ├── validation.yaml  # Validation rules
│   │   ├── timeline.yaml  # Timeline settings
│   │   └── moderation.yaml  # Moderation rules
│   ├── sync-engine/
│   │   ├── alignment.yaml  # Alignment settings
│   │   ├── timing.yaml  # Timing settings
│   │   └── resolution.yaml  # Conflict resolution rules
│   ├── publishing-dashboard/
│   │   ├── analytics.yaml  # Analytics configuration
│   │   ├── achievements.yaml  # Achievement rules
│   │   └── milestones.yaml  # Milestone rules
│   ├── advertisement/
│   │   ├── policies.yaml  # Ad policies
│   │   ├── religious.yaml  # Religious content policy
│   │   └── revenue.yaml  # Revenue sharing rules
│   ├── development/
│   │   ├── backend.yaml
│   │   ├── frontend.yaml  # ⚠ يحتاج تقسيم إلى web.yaml + creator-studio.yaml بعد فصل الفرونت إند
│   │   └── ai-service.yaml
│   ├── staging/
│   │   ├── backend.yaml
│   │   ├── frontend.yaml  # ⚠ نفس الملاحظة أعلاه
│   │   └── ai-service.yaml
│   ├── production/
│   │   ├── backend.yaml
│   │   ├── frontend.yaml  # ⚠ نفس الملاحظة أعلاه
│   │   └── ai-service.yaml
│   ├── .env.example
│   ├── feature_flags.yaml
│   └── secrets.yaml.example
├── docs/
│   ├── 24-Content-Creation-System.md  # Referenced by implementation
│   ├── 25-Content-Creation-Source-Tree.md  # This document
│   ├── content-creation/
│   │   ├── voice-reading.md
│   │   ├── text-edit.md
│   │   ├── timeline.md
│   │   ├── synchronization.md
│   │   ├── publishing-dashboard.md
│   │   ├── community-creations.md
│   │   └── monetization.md
│   ├── architecture/  # وثائق المعمار (00-25 + هذه الشجرة)
│   │   └── report.md  # ⚠ مُشار إليه في Revision History بكل الوثائق تقريبًا كـ "NIBLAN Architecture Final Independent Audit" لكن لم يُرفع لي - غير موجود أيضًا في الشجرة الفعلية
│   ├── api
│   ├── guides
│   ├── deployment
│   ├── operations
│   └── runbooks
├── scripts/
│   ├── setup/
│   │   ├── dev-environment.sh
│   │   └── pre-commit.sh
│   ├── codegen/
│   │   ├── generate-handlers.sh
│   │   ├── generate-mocks.sh
│   │   └── generate-types.sh
│   ├── lint/
│   │   ├── golangci-lint.sh
│   │   ├── eslint.sh
│   │   └── prettier.sh
│   └── tools/
│       ├── seed-database.sh
│       ├── reset-database.sh
│       └── run-migrations.sh
├── .github/
│   ├── workflows/
│   │   ├── ci.yaml
│   │   ├── cd.yaml
│   │   ├── security.yaml
│   │   ├── performance.yaml
│   │   └── docs.yaml
│   ├── CODEOWNERS
│   ├── dependabot.yaml
│   └── PULL_REQUEST_TEMPLATE.md
├── .golangci.yaml
├── .eslintrc.js  # ⚠ يفضّل نقلها الآن إلى packages/config/eslint-preset.js ومشاركتها
├── .prettierrc
├── .gitignore
├── .gitattributes
├── taskfile.yaml
├── Makefile
├── README.md
├── package.json  # ⚠ جديد - جذر Monorepo (workspaces: apps/web, apps/creator-studio, packages/*)
├── pnpm-workspace.yaml  # ⚠ جديد - أو turbo.json لو تم اختيار Turborepo
└── turbo.json  # ⚠ جديد - إعداد Turborepo لتشغيل/بناء web + creator-studio + packages معًا```

---

## إحصائيات الشجرة

| الجزء | عدد الملفات (تقريبي) |
|---|---|
| Backend (Go) — 50 موديول + shared kernel + cmd/bootstrap/config/pkg/migrations | ~2,950 |
| `apps/web` (Next.js) | ~570 |
| `apps/creator-studio` (Vite) | ~138 |
| `packages/ui` + `packages/types` + `packages/config` | ~125 |
| `apps/ai-service` (Python/FastAPI) | ~137 |
| البنية التحتية + الاختبارات + الإعدادات + التوثيق + السكربتات + جذر المشروع | ~300 |
| **الإجمالي** | **~4,220 ملف** |

هذا الرقم متوافق مع تقدير doc00 (5,000+ ملف مصدري) إذا أُضيفت ملفات الترحيل الفعلية (migrations) التي لسه فاضية.

---

## نقاط لسه محتاجة قرارك (متعمّد إني ماحسمهاش لوحدي)

هذه عناصر لقيتها أثناء البناء ومحتاجة توضيح منك قبل أي تنفيذ فعلي:

1. **تداخل محتمل بين 3 موديولات قديمة وموديولات أحدث**: `creator_tools` (وثيقة 20) يتداخل غالبًا مع `creator_dashboard`/`creator_publishing`/`creator_analytics` (وثيقة 25)، و`drafts` (وثيقة 20) يتداخل مع `shared/drafts/draft.go` العابر للموديولات (وثيقة 21). هل نلغي `creator_tools` و`drafts` كموديولات مستقلة، أم لسه لهم غرض مختلف؟
2. **7 ملفات توثيق ناقصة**: `docs/content-creation/*.md` (voice-reading, text-edit, timeline, synchronization, publishing-dashboard, community-creations, monetization) مذكورة صراحة في وثيقة 25 §12 وموجودة في الشجرة الفعلية، لكن لم تُرفع لي — ممكن تأثر على دقة تفاصيل هذه الموديولات لو حبيت تبعتهالي.
3. **تقسيم حدود web/creator-studio**: القسمة اللي عملتها (مين يروح فين من المكونات/الـ hooks/الخدمات) قرار تحليلي مني — تفاصيله مكتوبة كتعليقات ⚠ جنب كل عنصر منقول. لو في جزئية عايز تنقلها من تطبيق للتاني، قولي.
4. **ملف `report.md`** ("NIBLAN Architecture Final Independent Audit") مُشار إليه في Revision History لمعظم الوثائق كأساس مراجعات v1.0.1، لكنه مش موجود عندي ولا في الشجرة الفعلية.
5. **migrations/** فاضية حاليًا (.gitkeep فقط) لكل الـ50 موديول — مش هعمل تخمين لأسماء ملفات SQL غير موجودة فعليًا.

---

*هذه الشجرة تمثّل التصميم المستهدف الكامل بناءً على كل الوثائق الـ26 + قراراتك في هذا الحوار. الأجزاء المعلّمة ⚠ تحتاج مراجعتك النهائية قبل اعتمادها للتنفيذ.*
