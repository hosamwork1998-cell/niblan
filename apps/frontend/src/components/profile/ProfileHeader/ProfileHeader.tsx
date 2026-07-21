import React, { useState, useRef, useEffect } from 'react';
import { getCurrentUser, type UserProfile } from '../../../services/auth.service';
import { uploadAvatar, uploadCover, updateProfile, type ProfileUpdatePayload } from '../../../services/users.service';
import { getMyCreations, createPost, type Creation } from '../../../services/content.service';

// ==================== TYPES ====================
type ProfileTab = 'posts' | 'books' | 'articles' | 'audio' | 'podcast' | 'edits';

interface PostItem {
  id: string;
  title: string;
  excerpt: string;
  likes: number;
  comments: number;
  date: string;
  image?: string;
  pinned?: boolean;
}

interface WorkItem {
  id: number;
  title: string;
  description: string;
  cover: string;
  category: string;
  date: string;
  reads?: number;
  listens?: number;
  duration?: string;
  episodes?: number;
}

// ==================== DATA ====================
const tabs: { id: ProfileTab; label: string; icon: React.ReactNode; count: number }[] = [
  {
    id: 'posts',
    label: 'المنشورات',
    count: 24,
    icon: <svg className="w-4 h-4" fill="none" stroke="currentColor" strokeWidth="1.5" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" d="M7.5 8.25h9m-9 3H12m-9.75 1.51c0 1.6 1.123 2.994 2.707 3.227 1.087.16 2.185.283 3.293.369V21l4.076-4.076a1.526 1.526 0 011.037-.443 48.282 48.282 0 005.68-.494c1.584-.233 2.707-1.626 2.707-3.228V6.741c0-1.602-1.123-2.995-2.707-3.228A48.394 48.394 0 0012 3c-2.392 0-4.744.175-7.043.513C3.373 3.746 2.25 5.14 2.25 6.741v6.018z" /></svg>,
  },
  {
    id: 'books',
    label: 'كتب',
    count: 6,
    icon: <svg className="w-4 h-4" fill="none" stroke="currentColor" strokeWidth="1.5" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" d="M12 6.042A8.967 8.967 0 006 3.75c-1.052 0-2.062.18-3 .512v14.25A8.987 8.987 0 016 18c2.305 0 4.408.867 6 2.292m0-14.25a8.966 8.966 0 016-2.292c1.052 0 2.062.18 3 .512v14.25A8.987 8.987 0 0018 18a8.967 8.967 0 00-6 2.292m0-14.25v14.25" /></svg>,
  },
  {
    id: 'articles',
    label: 'مقالات',
    count: 18,
    icon: <svg className="w-4 h-4" fill="none" stroke="currentColor" strokeWidth="1.5" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" d="M19.5 14.25v-2.625a3.375 3.375 0 00-3.375-3.375h-1.5A1.125 1.125 0 0113.5 7.125v-1.5a3.375 3.375 0 00-3.375-3.375H8.25m0 12.75h7.5m-7.5 3H12M10.5 2.25H5.625c-.621 0-1.125.504-1.125 1.125v17.25c0 .621.504 1.125 1.125 1.125h12.75c.621 0 1.125-.504 1.125-1.125V11.25a9 9 0 00-9-9z" /></svg>,
  },
  {
    id: 'audio',
    label: 'صوتيات',
    count: 12,
    icon: <svg className="w-4 h-4" fill="none" stroke="currentColor" strokeWidth="1.5" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" d="M19.114 5.636a9 9 0 010 12.728M16.463 8.288a5.25 5.25 0 010 7.424M6.75 8.25l4.72-4.72a.75.75 0 011.28.53v15.88a.75.75 0 01-1.28.53l-4.72-4.72H4.51c-.88 0-1.704-.507-1.938-1.354A9.01 9.01 0 012.25 12c0-.83.112-1.633.322-2.396C2.806 8.756 3.63 8.25 4.51 8.25H6.75z" /></svg>,
  },
  {
    id: 'podcast',
    label: 'بودكاست',
    count: 4,
    icon: <svg className="w-4 h-4" fill="none" stroke="currentColor" strokeWidth="1.5" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" d="M12 18.75a6 6 0 006-6v-1.5m-6 7.5a6 6 0 01-6-6v-1.5m6 7.5v3.75m-3.75 0h7.5M12 15.75a3 3 0 01-3-3V4.5a3 3 0 116 0v8.25a3 3 0 01-3 3z" /></svg>,
  },
  {
    id: 'edits',
    label: 'تعديلات',
    count: 9,
    icon: <svg className="w-4 h-4" fill="none" stroke="currentColor" strokeWidth="1.5" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" d="M16.862 4.487l1.687-1.688a1.875 1.875 0 112.652 2.652L10.582 16.07a4.5 4.5 0 01-1.897 1.13L6 18l.8-2.685a4.5 4.5 0 011.13-1.897l8.932-8.931zm0 0L19.5 7.125M18 14v4.75A2.25 2.25 0 0115.75 21H5.25A2.25 2.25 0 013 18.75V8.25A2.25 2.25 0 015.25 6H10" /></svg>,
  },
];

// NOTE: mock "posts" data removed — منشورات now comes from
// GET /api/v1/creations/mine (see the posts state + fetch effect in
// the component below). books/articles/audioItems/podcasts/edits below
// are still mock — not part of today's scope.

const books: WorkItem[] = [
  { id: 1, title: 'فن التفكير الواضح', description: 'دليل عملي لتحسين التفكير النقدي واتخاذ القرارات', cover: '📕', category: 'تطوير ذاتي', date: '2024', reads: 12400 },
  { id: 2, title: 'خريطة العقل', description: 'كيف يعمل الدماغ وكيف تستغل قدراته الكاملة', cover: '🧠', category: 'علوم', date: '2023', reads: 8900 },
  { id: 3, title: 'رحلة الألف ميل', description: 'قصص واقعية عن الأشخاص الذين غيّروا حياتهم', cover: '🗺️', category: 'إلهام', date: '2023', reads: 15200 },
  { id: 4, title: 'لغة الأرقام', description: 'فهم الإحصاءات والبيانات في حياتنا اليومية', cover: '📊', category: 'علوم', date: '2022', reads: 6700 },
];

const articles: WorkItem[] = [
  { id: 1, title: 'مستقبل الذكاء الاصطناعي في التعليم', description: 'تحليل شامل لتأثير AI على المنظومة التعليمية', cover: '🤖', category: 'تقنية', date: 'ديسمبر 2024', reads: 4500 },
  { id: 2, title: 'علم النفس المعرفي والقراءة', description: 'ماذا يحدث في دماغك وأنت تقرأ؟', cover: '🔬', category: 'علوم', date: 'نوفمبر 2024', reads: 3200 },
  { id: 3, title: 'اقتصاد الانتباه في عصر التشتت', description: 'كيف تسرق التطبيقات انتباهك وماذا تفعل', cover: '📱', category: 'مجتمع', date: 'أكتوبر 2024', reads: 6800 },
  { id: 4, title: 'فن الكتابة الإبداعية', description: 'تقنيات عملية لتطوير مهاراتك في الكتابة', cover: '✍️', category: 'أدب', date: 'سبتمبر 2024', reads: 2900 },
  { id: 5, title: 'التنوع البيولوجي وأهميته', description: 'لماذا يجب أن نهتم بتنوع الحياة على كوكبنا', cover: '🌿', category: 'بيئة', date: 'أغسطس 2024', reads: 4100 },
];

const audioItems: WorkItem[] = [
  { id: 1, title: 'مدخل إلى الفلسفة الإسلامية', description: 'سلسلة محاضرات تمهيدية', cover: '🎙️', category: 'فلسفة', date: '2024', listens: 3200, duration: '2س 15د' },
  { id: 2, title: 'قراءة حية: العادات الذرية', description: 'قراءة مختارة من فصول الكتاب', cover: '📖', category: 'كتب صوتية', date: '2024', listens: 5100, duration: '1س 45د' },
  { id: 3, title: 'تأملات صباحية', description: 'تأملات قصيرة لبدء اليوم بإيجابية', cover: '🌅', category: 'تأمل', date: '2024', listens: 8400, duration: '15د' },
  { id: 4, title: 'شرح كتاب "أThink Fast"', description: 'ملخص وشرح مفصل للكتاب', cover: '💭', category: 'ملخصات', date: '2023', listens: 2800, duration: '3س 20د' },
];

const podcastItems: WorkItem[] = [
  { id: 1, title: 'حوارات عميقة', description: 'حوار مع د. سارة عن علم النفس الإيجابي', cover: '🎙️', category: 'حوار', date: '2024', listens: 12000, episodes: 24, duration: '45د' },
  { id: 2, title: 'قصص من الواقع', description: 'حكايات أشخاص عاديين صنعوا فرقاً', cover: '🎤', category: 'قصص', date: '2024', listens: 8700, episodes: 18, duration: '30د' },
  { id: 3, title: 'عالم التقنية', description: 'آخر أخبار التكنولوجيا بشكل مبسط', cover: '💻', category: 'تقنية', date: '2023', listens: 15400, episodes: 42, duration: '25د' },
];

const editItems: WorkItem[] = [
  { id: 1, title: 'تحرير: دليل الكتابة العلمية', description: 'مراجعة وتحرير علمي لـ 12 فصل', cover: '📝', category: 'تحرير علمي', date: '2024', reads: 3400 },
  { id: 2, title: 'إعادة صياغة: مقالات مجلة المعرفة', description: 'إعادة صياغة وتحسين 8 مقالات', cover: '✏️', category: 'إعادة صياغة', date: '2024', reads: 2100 },
  { id: 3, title: 'مراجعة: رواية "ظلال المدينة"', description: 'مراجعة نقدية وتحرير أدبي', cover: '📕', category: 'تحرير أدبي', date: '2023', reads: 1800 },
  { id: 4, title: 'تصحيح: سلسلة كتب الأطفال', description: 'تصحيح لغوي وإملائي لـ 6 كتب', cover: '🎨', category: 'تصحيح', date: '2023', reads: 4200 },
];

const qualifications = [
  { title: 'ماجستير في الفلسفة', institution: 'جامعة الملك سعود', year: '2020' },
  { title: 'بكالوريوس في الأدب العربي', institution: 'جامعة الإمام', year: '2016' },
  { title: 'دورة احتراف الكتابة الإبداعية', institution: 'منصة إدراك', year: '2021' },
  { title: 'شهادة التحرير والنشر الرقمي', institution: 'معهد الصحافة', year: '2022' },
];

// ==================== COMPONENTS ====================

function CoverPlaceholder({ emoji, size = 'md' }: { emoji: string; size?: 'sm' | 'md' | 'lg' }) {
  const sizes = { sm: 'w-12 h-16', md: 'w-28 h-40', lg: 'w-36 h-52' };
  return (
    <div className={`${sizes[size]} rounded-xl bg-gradient-to-br from-white/[0.06] to-white/[0.02] border border-white/[0.08] flex items-center justify-center text-4xl select-none`}>
      {emoji}
    </div>
  );
}

function formatJoinDate(dateStr?: string | null) {
  if (!dateStr) return null;
  const d = new Date(dateStr);
  if (isNaN(d.getTime())) return null;
  return new Intl.DateTimeFormat('ar', { year: 'numeric', month: 'long' }).format(d);
}

function getInitial(name?: string | null) {
  const trimmed = (name ?? '').trim();
  return trimmed ? trimmed[0] : '؟';
}

function AudioWaveform() {
  const bars = [40, 70, 55, 85, 45, 90, 60, 75, 50, 80, 65, 95, 40, 70, 55, 85, 45, 90, 60, 75, 50, 80, 65, 95];
  return (
    <div className="flex items-center gap-[2px] h-8">
      {bars.map((h, i) => (
        <div
          key={i}
          className="w-[3px] rounded-full bg-gradient-to-t from-[#f43f5e]/60 to-[#f43f5e] transition-all duration-300"
          style={{ height: `${h}%` }}
        />
      ))}
    </div>
  );
}

// ==================== MAIN ====================
export default function ProfileHeader() {
  const [activeTab, setActiveTab] = useState<ProfileTab>('posts');
  const [isFollowing, setIsFollowing] = useState(false);
  const [avatarHover, setAvatarHover] = useState(false);
  const [isUploading, setIsUploading] = useState(false);
  const fileInputRef = useRef<HTMLInputElement>(null);
  const coverInputRef = useRef<HTMLInputElement>(null);

  // ---- Real user data from the database (via /api/v1/users/me) ----
  const [user, setUser] = useState<UserProfile | null>(null);
  const [profileLoading, setProfileLoading] = useState(true);
  const [profileError, setProfileError] = useState<string | null>(null);

  useEffect(() => {
    const token = localStorage.getItem('niblan_token');
    if (!token) {
      setProfileLoading(false);
      setProfileError('لا يوجد تسجيل دخول');
      return;
    }

    let cancelled = false;
    setProfileLoading(true);
    getCurrentUser(token)
      .then((data) => {
        if (!cancelled) {
          setUser(data);
          setProfileError(null);
        }
      })
      .catch((err) => {
        if (!cancelled) {
          setProfileError(err instanceof Error ? err.message : 'تعذر تحميل بيانات الملف الشخصي');
        }
      })
      .finally(() => {
        if (!cancelled) setProfileLoading(false);
      });

    return () => {
      cancelled = true;
    };
  }, []);

  // ---- منشورات (real data from content_creation.creations) ----
  const [posts, setPosts] = useState<PostItem[]>([]);
  const [postsLoading, setPostsLoading] = useState(true);
  const [postsError, setPostsError] = useState<string | null>(null);

  const formatRelativeDate = (iso: string) => {
    const d = new Date(iso);
    if (isNaN(d.getTime())) return '';
    return new Intl.DateTimeFormat('ar', { year: 'numeric', month: 'long', day: 'numeric' }).format(d);
  };

  useEffect(() => {
    const token = localStorage.getItem('niblan_token');
    if (!token) {
      setPostsLoading(false);
      return;
    }

    let cancelled = false;
    setPostsLoading(true);
    getMyCreations(token)
      .then((creations: Creation[]) => {
        if (cancelled) return;
        setPosts(
          creations.map((c) => ({
            id: c.id,
            title: c.title,
            excerpt: c.description ?? '',
            // No likes/comments/reactions system wired up yet — showing
            // 0 (real, if unbuilt) rather than a fabricated number.
            likes: 0,
            comments: 0,
            date: formatRelativeDate(c.published_at ?? c.created_at),
          }))
        );
        setPostsError(null);
      })
      .catch((err) => {
        if (!cancelled) setPostsError(err instanceof Error ? err.message : 'تعذر تحميل المنشورات');
      })
      .finally(() => {
        if (!cancelled) setPostsLoading(false);
      });

    return () => {
      cancelled = true;
    };
  }, []);

  // ---- إنشاء منشور جديد ----
  const [newPostTitle, setNewPostTitle] = useState('');
  const [newPostBody, setNewPostBody] = useState('');
  const [postSubmitting, setPostSubmitting] = useState(false);
  const [postSubmitError, setPostSubmitError] = useState<string | null>(null);

  const handleCreatePost = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!newPostTitle.trim()) return;

    const token = localStorage.getItem('niblan_token');
    if (!token) return;

    setPostSubmitting(true);
    setPostSubmitError(null);
    try {
      const created = await createPost(token, newPostTitle.trim(), newPostBody.trim() || undefined);
      setPosts((prev) => [
        {
          id: created.id,
          title: created.title,
          excerpt: created.description ?? '',
          likes: 0,
          comments: 0,
          date: formatRelativeDate(created.published_at ?? created.created_at),
        },
        ...prev,
      ]);
      setNewPostTitle('');
      setNewPostBody('');
    } catch (err) {
      setPostSubmitError(err instanceof Error ? err.message : 'فشل نشر المنشور');
    } finally {
      setPostSubmitting(false);
    }
  };

  const handleAvatarClick = () => fileInputRef.current?.click();

  const [avatarError, setAvatarError] = useState<string | null>(null);

  const MAX_AVATAR_BYTES = 5 * 1024 * 1024; // 5MB — must match the backend's business rule
  const ALLOWED_AVATAR_TYPES = ['image/png', 'image/jpeg', 'image/webp', 'image/gif'];

  const handleFileChange = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;

    // Validate on the client BEFORE sending anything — catches oversized/
    // wrong-type files instantly instead of relying on the network
    // request to fail (a large enough file can abort the connection
    // rather than return a clean error).
    if (!ALLOWED_AVATAR_TYPES.includes(file.type)) {
      setAvatarError('نوع الملف غير مدعوم — استخدم PNG, JPEG, WEBP أو GIF');
      e.target.value = '';
      return;
    }
    if (file.size > MAX_AVATAR_BYTES) {
      setAvatarError('حجم الصورة أكبر من 5 ميجابايت');
      e.target.value = '';
      return;
    }

    const token = localStorage.getItem('niblan_token');
    if (!token) return;

    setAvatarError(null);
    setIsUploading(true);
    try {
      const updated = await uploadAvatar(token, file);
      setUser(updated);
    } catch (err) {
      setAvatarError(err instanceof Error ? err.message : 'فشل رفع الصورة');
    } finally {
      setIsUploading(false);
      e.target.value = ''; // allow re-selecting the same file next time
    }
  };

  const [isCoverUploading, setIsCoverUploading] = useState(false);
  const [coverError, setCoverError] = useState<string | null>(null);

  // ---- Edit profile modal ----
  const [isEditing, setIsEditing] = useState(false);
  const [editForm, setEditForm] = useState<ProfileUpdatePayload>({});
  const [editSubmitting, setEditSubmitting] = useState(false);
  const [editError, setEditError] = useState<string | null>(null);

  const openEditModal = () => {
    setEditForm({
      username: user?.username ?? '',
      display_name: user?.display_name ?? '',
      bio: user?.bio ?? '',
      country_code: user?.country_code ?? '',
      timezone: user?.timezone ?? '',
      gender: user?.gender ?? 'unspecified',
      birth_date: user?.birth_date ?? '',
      is_profile_public: user?.is_profile_public ?? true,
    });
    setEditError(null);
    setIsEditing(true);
  };

  const handleEditSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    const token = localStorage.getItem('niblan_token');
    if (!token) return;

    setEditSubmitting(true);
    setEditError(null);
    try {
      // country_code/timezone/birth_date are optional — an empty string
      // means "the user didn't touch this", so drop it rather than send
      // "" (which the backend now also tolerates, but no need to rely on
      // that). bio stays even when empty — an empty bio is a real value
      // (clears it), not an absent one.
      const payload: ProfileUpdatePayload = { ...editForm };
      if (!payload.country_code) delete payload.country_code;
      if (!payload.timezone) delete payload.timezone;
      if (!payload.birth_date) delete payload.birth_date;

      const updated = await updateProfile(token, payload);
      setUser(updated);
      setIsEditing(false);
    } catch (err) {
      setEditError(err instanceof Error ? err.message : 'فشل حفظ التعديلات');
    } finally {
      setEditSubmitting(false);
    }
  };

  const handleCoverFileChange = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;

    if (!ALLOWED_AVATAR_TYPES.includes(file.type)) {
      setCoverError('نوع الملف غير مدعوم — استخدم PNG, JPEG, WEBP أو GIF');
      e.target.value = '';
      return;
    }
    if (file.size > MAX_AVATAR_BYTES) {
      setCoverError('حجم الصورة أكبر من 5 ميجابايت');
      e.target.value = '';
      return;
    }

    const token = localStorage.getItem('niblan_token');
    if (!token) return;

    setCoverError(null);
    setIsCoverUploading(true);
    try {
      const updated = await uploadCover(token, file);
      setUser(updated);
    } catch (err) {
      setCoverError(err instanceof Error ? err.message : 'فشل رفع صورة الغلاف');
    } finally {
      setIsCoverUploading(false);
      e.target.value = '';
    }
  };

  const getActiveData = (): { type: 'posts' | 'works'; items: (PostItem | WorkItem)[] } => {
    switch (activeTab) {
      case 'posts': return { type: 'posts', items: posts };
      case 'books': return { type: 'works', items: books };
      case 'articles': return { type: 'works', items: articles };
      case 'audio': return { type: 'works', items: audioItems };
      case 'podcast': return { type: 'works', items: podcastItems };
      case 'edits': return { type: 'works', items: editItems };
    }
  };

  const activeData = getActiveData();

  if (profileLoading) {
    return (
      <div className="min-h-screen bg-[#0f172a] flex items-center justify-center">
        <div className="relative w-8 h-8">
          <div className="absolute inset-0 rounded-full border-2 border-white/[0.08]" />
          <div className="absolute inset-0 rounded-full border-2 border-transparent border-t-[#f43f5e] animate-spin" />
        </div>
      </div>
    );
  }

  if (profileError || !user) {
    return (
      <div className="min-h-screen bg-[#0f172a] flex items-center justify-center text-center px-6">
        <p className="text-slate-400 text-sm">{profileError ?? 'تعذر تحميل بيانات الملف الشخصي'}</p>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-[#0f172a] text-white" dir="rtl">

      {/* ===== COVER PHOTO ===== */}
      <div className="relative h-48 sm:h-64 lg:h-72 overflow-hidden">
        {/* Cover Background */}
        {user.cover_url ? (
          <img src={user.cover_url} alt="" className="absolute inset-0 w-full h-full object-cover" />
        ) : (
          <div className="absolute inset-0 bg-gradient-to-br from-[#f43f5e]/20 via-[#0f172a] to-[#0ea5e9]/10" />
        )}
        <div className="absolute inset-0 bg-[url('data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iNjAiIGhlaWdodD0iNjAiIHZpZXdCb3g9IjAgMCA2MCA2MCIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIj48ZyBmaWxsPSJub25lIiBmaWxsLXJ1bGU9ImV2ZW5vZGQiPjxnIGZpbGw9IiNmZmZmZmYiIGZpbGwtb3BhY2l0eT0iMC4wMyI+PGNpcmNsZSBjeD0iMzAiIGN5PSIzMCIgcj0iMS41Ii8+PC9nPjwvZz48L3N2Zz4=')] opacity-50" />
        {!user.cover_url && (
          <>
            <div className="absolute -bottom-20 -left-20 w-80 h-80 bg-[#f43f5e]/10 rounded-full blur-[100px]" />
            <div className="absolute -top-20 -right-20 w-60 h-60 bg-[#0ea5e9]/10 rounded-full blur-[80px]" />
          </>
        )}

        {/* Cover Edit */}
        <button
          type="button"
          onClick={() => coverInputRef.current?.click()}
          disabled={isCoverUploading}
          className="absolute top-4 left-4 flex items-center gap-2 px-3 py-1.5 rounded-lg bg-black/40 backdrop-blur-sm border border-white/10 text-xs text-white/80 hover:text-white hover:bg-black/60 transition-all duration-200 disabled:opacity-60"
        >
          {isCoverUploading ? (
            <svg className="animate-spin w-3.5 h-3.5" fill="none" viewBox="0 0 24 24">
              <circle className="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" strokeWidth="4" />
              <path className="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z" />
            </svg>
          ) : (
            <svg className="w-3.5 h-3.5" fill="none" stroke="currentColor" strokeWidth="1.5" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" d="M6.827 6.175A2.31 2.31 0 015.186 7.23c-.38.054-.757.112-1.134.175C2.999 7.58 2.25 8.507 2.25 9.574V18a2.25 2.25 0 002.25 2.25h15A2.25 2.25 0 0021.75 18V9.574c0-1.067-.75-1.994-1.802-2.169a47.865 47.865 0 00-1.134-.175 2.31 2.31 0 01-1.64-1.055l-.822-1.316a2.192 2.192 0 00-1.736-1.039 48.774 48.774 0 00-5.232 0 2.192 2.192 0 00-1.736 1.039l-.821 1.316z" /><path strokeLinecap="round" strokeLinejoin="round" d="M16.5 12.75a4.5 4.5 0 11-9 0 4.5 4.5 0 019 0z" /></svg>
          )}
          تغيير الغلاف
        </button>
        <input ref={coverInputRef} type="file" accept="image/*" className="hidden" onChange={handleCoverFileChange} />
        {coverError && (
          <p className="absolute top-14 left-4 text-xs text-red-300 bg-black/40 backdrop-blur-sm rounded-lg px-3 py-1.5">{coverError}</p>
        )}
      </div>

      {/* ===== PROFILE INFO SECTION ===== */}
      <div className="max-w-5xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="relative -mt-20 sm:-mt-24">

          {/* Avatar + Basic Info Row */}
          <div className="flex flex-col sm:flex-row items-center sm:items-end gap-5 sm:gap-6 mb-6">
            {/* Avatar */}
            <div className="relative group" onClick={handleAvatarClick}>
              <div className={`w-32 h-32 sm:w-40 sm:h-40 rounded-2xl bg-gradient-to-br from-[#f43f5e]/30 to-[#e11d48]/20 border-4 border-[#0f172a] flex items-center justify-center text-5xl sm:text-6xl cursor-pointer transition-all duration-300 ${avatarHover ? 'scale-105 border-[#f43f5e]/30' : ''} ${isUploading ? 'animate-pulse' : ''}`}
                onMouseEnter={() => setAvatarHover(true)}
                onMouseLeave={() => setAvatarHover(false)}
              >
                {isUploading ? (
                  <svg className="w-10 h-10 text-[#f43f5e] animate-spin" fill="none" viewBox="0 0 24 24">
                    <circle className="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" strokeWidth="4" />
                    <path className="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z" />
                  </svg>
                ) : user.avatar_url ? (
                  <img src={user.avatar_url} alt={user.display_name} className="w-full h-full object-cover rounded-2xl" />
                ) : (
                  <span className="font-bold">{getInitial(user.display_name)}</span>
                )}
              </div>

              {/* Upload Overlay */}
              <div className={`absolute inset-0 rounded-2xl bg-black/50 backdrop-blur-sm flex flex-col items-center justify-center gap-2 transition-opacity duration-300 cursor-pointer ${avatarHover || isUploading ? 'opacity-100' : 'opacity-0'}`}>
                <svg className="w-8 h-8 text-white" fill="none" stroke="currentColor" strokeWidth="1.5" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" d="M6.827 6.175A2.31 2.31 0 015.186 7.23c-.38.054-.757.112-1.134.175C2.999 7.58 2.25 8.507 2.25 9.574V18a2.25 2.25 0 002.25 2.25h15A2.25 2.25 0 0021.75 18V9.574c0-1.067-.75-1.994-1.802-2.169a47.865 47.865 0 00-1.134-.175 2.31 2.31 0 01-1.64-1.055l-.822-1.316a2.192 2.192 0 00-1.736-1.039 48.774 48.774 0 00-5.232 0 2.192 2.192 0 00-1.736 1.039l-.821 1.316z" /><path strokeLinecap="round" strokeLinejoin="round" d="M16.5 12.75a4.5 4.5 0 11-9 0 4.5 4.5 0 019 0z" /></svg>
                <span className="text-xs text-white font-medium">{isUploading ? 'جاري الرفع...' : 'تغيير الصورة'}</span>
              </div>

              {/* Online indicator */}
              <span className="absolute bottom-2 left-2 w-5 h-5 bg-emerald-400 rounded-full border-4 border-[#0f172a]" />
            </div>

            <input ref={fileInputRef} type="file" accept="image/*" className="hidden" onChange={handleFileChange} />
            {avatarError && (
              <p className="text-xs text-red-400 mt-2 text-center">{avatarError}</p>
            )}

            {/* Name + Actions */}
            <div className="flex-1 text-center sm:text-right sm:pb-2">
              <div className="flex flex-col sm:flex-row sm:items-center gap-3 sm:gap-4">
                <div className="flex-1">
                  <h1 className="text-2xl sm:text-3xl font-bold tracking-tight">{user.display_name}</h1>
                  <p className="text-sm text-slate-400 mt-1" dir="ltr">@{user.username}</p>
                </div>
                <div className="flex items-center gap-2.5 justify-center sm:justify-end">
                  <button
                    onClick={() => setIsFollowing(!isFollowing)}
                    className={`px-6 py-2.5 rounded-xl text-sm font-semibold transition-all duration-300 ${
                      isFollowing
                        ? 'bg-white/[0.06] border border-white/[0.1] text-slate-300 hover:bg-red-500/10 hover:border-red-500/20 hover:text-red-400'
                        : 'bg-gradient-to-r from-[#f43f5e] to-[#e11d48] text-white hover:shadow-[0_8px_30px_-8px_rgba(244,63,94,0.4)] hover:scale-[1.02]'
                    }`}
                  >
                    {isFollowing ? (
                      <span className="flex items-center gap-2">
                        <svg className="w-4 h-4" fill="none" stroke="currentColor" strokeWidth="2" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" d="M4.5 12.75l6 6 9-13.5" /></svg>
                        متابع
                      </span>
                    ) : 'متابعة'}
                  </button>
                  <button className="w-10 h-10 rounded-xl bg-white/[0.04] border border-white/[0.08] flex items-center justify-center text-slate-400 hover:text-white hover:bg-white/[0.08] transition-all duration-200">
                    <svg className="w-5 h-5" fill="none" stroke="currentColor" strokeWidth="1.5" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" d="M8.625 12a.375.375 0 11-.75 0 .375.375 0 01.75 0zm0 0H8.25m4.125 0a.375.375 0 11-.75 0 .375.375 0 01.75 0zm0 0H12m4.125 0a.375.375 0 11-.75 0 .375.375 0 01.75 0zm0 0h-.375M21 12c0 4.556-4.03 8.25-9 8.25a9.764 9.764 0 01-2.555-.337A5.972 5.972 0 015.41 20.97a5.969 5.969 0 01-.474-.065 4.48 4.48 0 00.978-2.025c.09-.457-.133-.901-.467-1.226C3.93 16.178 3 14.189 3 12c0-4.556 4.03-8.25 9-8.25s9 3.694 9 8.25z" /></svg>
                  </button>
                  <button
                    onClick={openEditModal}
                    className="w-10 h-10 rounded-xl bg-white/[0.04] border border-white/[0.08] flex items-center justify-center text-slate-400 hover:text-white hover:bg-white/[0.08] transition-all duration-200"
                    title="تعديل البروفايل"
                  >
                    <svg className="w-5 h-5" fill="none" stroke="currentColor" strokeWidth="1.5" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" d="M9.594 3.94c.09-.542.56-.94 1.11-.94h2.593c.55 0 1.02.398 1.11.94l.213 1.281c.063.374.313.686.645.87.074.04.147.083.22.127.324.196.72.257 1.075.124l1.217-.456a1.125 1.125 0 011.37.49l1.296 2.247a1.125 1.125 0 01-.26 1.431l-1.003.827c-.293.24-.438.613-.431.992a6.759 6.759 0 010 .255c-.007.378.138.75.43.99l1.005.828c.424.35.534.954.26 1.43l-1.298 2.247a1.125 1.125 0 01-1.369.491l-1.217-.456c-.355-.133-.75-.072-1.076.124a6.57 6.57 0 01-.22.128c-.331.183-.581.495-.644.869l-.213 1.28c-.09.543-.56.941-1.11.941h-2.594c-.55 0-1.02-.398-1.11-.94l-.213-1.281c-.062-.374-.312-.686-.644-.87a6.52 6.52 0 01-.22-.127c-.325-.196-.72-.257-1.076-.124l-1.217.456a1.125 1.125 0 01-1.369-.49l-1.297-2.247a1.125 1.125 0 01.26-1.431l1.004-.827c.292-.24.437-.613.43-.992a6.932 6.932 0 010-.255c.007-.378-.138-.75-.43-.99l-1.004-.828a1.125 1.125 0 01-.26-1.43l1.297-2.247a1.125 1.125 0 011.37-.491l1.216.456c.356.133.751.072 1.076-.124.072-.044.146-.087.22-.128.332-.183.582-.495.644-.869l.214-1.281z" /><path strokeLinecap="round" strokeLinejoin="round" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z" /></svg>
                  </button>
                </div>
              </div>
            </div>
          </div>

          {/* Bio */}
          <p className="text-sm sm:text-base text-slate-300 leading-relaxed max-w-2xl mb-6">
            {user.bio || 'لا يوجد نبذة تعريفية بعد.'}
          </p>

          {/* Stats Row */}
          {/* ملاحظة: المتابعين/يتابع/عدد المؤلفات/الموقع مش موجودين في جدول users حالياً في main.go،
              فتم حذفهم مؤقتاً بدل ما نعرض أرقام وهمية. لو عايز تفعيلهم لازم أعمدة/جداول إضافية في الـ DB. */}
          <div className="flex flex-wrap items-center gap-x-6 gap-y-3 mb-6 pb-6 border-b border-white/[0.06]">
            {formatJoinDate(user.created_at) && (
              <div className="flex items-center gap-2">
                <svg className="w-4 h-4 text-slate-500" fill="none" stroke="currentColor" strokeWidth="1.5" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" d="M6.75 3v2.25M17.25 3v2.25M3 18.75V7.5a2.25 2.25 0 012.25-2.25h13.5A2.25 2.25 0 0121 7.5v11.25m-18 0A2.25 2.25 0 005.25 21h13.5A2.25 2.25 0 0021 18.75m-18 0v-7.5A2.25 2.25 0 015.25 9h13.5A2.25 2.25 0 0121 11.25v7.5" /></svg>
                <span className="text-sm text-slate-500">انضم في {formatJoinDate(user.created_at)}</span>
              </div>
            )}
          </div>

          {/* User Details Grid */}
          <div className="grid grid-cols-1 md:grid-cols-2 gap-5 mb-8">
            {/* Type & Category */}
            <div className="p-4 rounded-xl bg-white/[0.03] border border-white/[0.06] space-y-3">
              <p className="text-[10px] text-slate-600 uppercase tracking-wider font-semibold">معلومات أساسية</p>
              <div className="space-y-2.5">
                <div className="flex items-center justify-between">
                  <span className="text-xs text-slate-500">نوع الحساب</span>
                  <span className="text-xs font-medium px-2.5 py-1 rounded-lg bg-[#f43f5e]/10 text-[#f43f5e] border border-[#f43f5e]/20">كاتب وباحث</span>
                </div>
                <div className="flex items-center justify-between">
                  <span className="text-xs text-slate-500">التخصص</span>
                  <span className="text-xs font-medium text-slate-300">الفلسفة وعلم النفس</span>
                </div>
                <div className="flex items-center justify-between">
                  <span className="text-xs text-slate-500">البلد</span>
                  <span className="text-xs font-medium text-slate-300">المملكة العربية السعودية 🇸🇦</span>
                </div>
                <div className="flex items-center justify-between">
                  <span className="text-xs text-slate-500">اللغة</span>
                  <span className="text-xs font-medium text-slate-300">العربية، الإنجليزية</span>
                </div>
              </div>
            </div>

            {/* Qualifications */}
            <div className="p-4 rounded-xl bg-white/[0.03] border border-white/[0.06] space-y-3">
              <p className="text-[10px] text-slate-600 uppercase tracking-wider font-semibold">المؤهلات والشهادات</p>
              <div className="space-y-2.5">
                {qualifications.slice(0, 3).map((q, i) => (
                  <div key={i}>
                    <p className="text-xs font-medium text-slate-300">{q.title}</p>
                    <p className="text-[11px] text-slate-600">{q.institution} • {q.year}</p>
                  </div>
                ))}
                <button className="text-[11px] text-[#f43f5e] hover:text-[#fb7185] transition-colors font-medium">
                  عرض الكل ({qualifications.length})
                </button>
              </div>
            </div>
          </div>

          {/* ===== TABS ===== */}
          <div className="border-b border-white/[0.06] -mx-4 sm:-mx-6 lg:-mx-8 px-4 sm:px-6 lg:px-8 overflow-x-auto scrollbar-none">
            <div className="flex items-center gap-1 min-w-max">
              {tabs.map((tab) => (
                <button
                  key={tab.id}
                  onClick={() => setActiveTab(tab.id)}
                  className={`flex items-center gap-2 px-4 py-3.5 text-sm font-medium transition-all duration-200 border-b-2 -mb-px ${
                    activeTab === tab.id
                      ? 'text-[#f43f5e] border-[#f43f5e]'
                      : 'text-slate-500 border-transparent hover:text-slate-300 hover:border-white/[0.1]'
                  }`}
                >
                  {tab.icon}
                  <span>{tab.label}</span>
                  <span className={`text-[10px] px-1.5 py-0.5 rounded-md ${
                    activeTab === tab.id ? 'bg-[#f43f5e]/10 text-[#f43f5e]' : 'bg-white/[0.04] text-slate-600'
                  }`}>
                    {tab.count}
                  </span>
                </button>
              ))}
            </div>
          </div>

          {/* ===== TAB CONTENT ===== */}
          <div className="py-8">

            {/* ===== POSTS TAB ===== */}
            {activeData.type === 'posts' && (
              <form onSubmit={handleCreatePost} className="mb-6 bg-white/[0.03] border border-white/[0.06] rounded-2xl p-5">
                {postSubmitError && (
                  <div className="mb-3 rounded-xl border border-red-500/30 bg-red-500/10 p-3 text-sm text-red-100">
                    {postSubmitError}
                  </div>
                )}
                <input
                  type="text"
                  placeholder="عنوان المنشور"
                  value={newPostTitle}
                  onChange={(e) => setNewPostTitle(e.target.value)}
                  maxLength={300}
                  className="w-full bg-white/[0.04] border border-white/[0.08] rounded-xl py-3 px-4 text-sm text-white placeholder-slate-500 outline-none focus:border-[#f43f5e]/50 transition-colors mb-3"
                />
                <textarea
                  placeholder="اكتب حاجة... (اختياري)"
                  value={newPostBody}
                  onChange={(e) => setNewPostBody(e.target.value)}
                  rows={3}
                  className="w-full bg-white/[0.04] border border-white/[0.08] rounded-xl py-3 px-4 text-sm text-white placeholder-slate-500 outline-none focus:border-[#f43f5e]/50 transition-colors resize-none mb-3"
                />
                <div className="flex justify-end">
                  <button
                    type="submit"
                    disabled={postSubmitting || !newPostTitle.trim()}
                    className="px-5 py-2.5 rounded-xl bg-gradient-to-r from-[#f43f5e] to-[#e11d48] text-white text-sm font-semibold disabled:opacity-50 disabled:cursor-not-allowed transition-all"
                  >
                    {postSubmitting ? 'جاري النشر...' : 'نشر'}
                  </button>
                </div>
              </form>
            )}

            {activeData.type === 'posts' && postsLoading && (
              <div className="flex items-center justify-center py-16">
                <div className="relative w-6 h-6">
                  <div className="absolute inset-0 rounded-full border-2 border-white/[0.08]" />
                  <div className="absolute inset-0 rounded-full border-2 border-transparent border-t-[#f43f5e] animate-spin" />
                </div>
              </div>
            )}

            {activeData.type === 'posts' && !postsLoading && postsError && (
              <p className="text-center text-sm text-red-400 py-16">{postsError}</p>
            )}

            {activeData.type === 'posts' && !postsLoading && !postsError && (activeData.items as PostItem[]).length === 0 && (
              <p className="text-center text-sm text-slate-500 py-16">لا يوجد منشورات بعد</p>
            )}

            {activeData.type === 'posts' && !postsLoading && !postsError && (activeData.items as PostItem[]).length > 0 && (
              <div className="space-y-5">
                {(activeData.items as PostItem[]).map((post) => (
                  <article key={post.id} className="group bg-white/[0.03] border border-white/[0.06] rounded-2xl p-5 sm:p-6 hover:bg-white/[0.05] hover:border-white/[0.1] transition-all duration-300">
                    <div className="flex items-start gap-4">
                      {post.image && (
                        <div className="w-16 h-16 sm:w-20 sm:h-20 rounded-xl bg-white/[0.04] border border-white/[0.06] flex items-center justify-center text-3xl flex-shrink-0 group-hover:scale-105 transition-transform duration-300">
                          {post.image}
                        </div>
                      )}
                      <div className="flex-1 min-w-0">
                        <div className="flex items-center gap-2 mb-2">
                          {post.pinned && (
                            <span className="flex items-center gap-1 text-[10px] font-bold text-amber-400 bg-amber-500/10 border border-amber-500/20 px-2 py-0.5 rounded-md">
                              <svg className="w-3 h-3" fill="currentColor" viewBox="0 0 20 20"><path d="M9.828 3.003a.75.75 0 01.272.927l-4.5 10.5a.75.75 0 01-1.398-.559l4.5-10.5a.75.75 0 01.927-.272zM10.75 6.75a.75.75 0 000 1.5h4.5a.75.75 0 000-1.5h-4.5z" /><path fillRule="evenodd" d="M14.637 2.403a2.25 2.25 0 013.06 3.06l-9 9a2.25 2.25 0 01-1.06.54l-2.79.653a.75.75 0 01-.9-.9l.653-2.79a2.25 2.25 0 01.54-1.06l9-9zm2.349 1.011a.75.75 0 00-1.06 0l-9 9a.75.75 0 00-.198.328l-.447 1.916 1.916-.447a.75.75 0 00.328-.198l9-9a.75.75 0 000-1.06z" clipRule="evenodd" /></svg>
                              مثبّت
                            </span>
                          )}
                          <span className="text-[11px] text-slate-600">{post.date}</span>
                        </div>
                        <h3 className="text-base sm:text-lg font-semibold group-hover:text-[#f43f5e] transition-colors duration-200 mb-2">{post.title}</h3>
                        <p className="text-sm text-slate-400 leading-relaxed line-clamp-2">{post.excerpt}</p>
                        <div className="flex items-center gap-5 mt-4">
                          <button className="flex items-center gap-1.5 text-xs text-slate-500 hover:text-[#f43f5e] transition-colors group/like">
                            <svg className="w-4 h-4 group-hover/like:scale-110 transition-transform" fill="none" stroke="currentColor" strokeWidth="1.5" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" d="M21 8.25c0-2.485-2.099-4.5-4.688-4.5-1.935 0-3.597 1.126-4.312 2.733-.715-1.607-2.377-2.733-4.313-2.733C5.1 3.75 3 5.765 3 8.25c0 7.22 9 12 9 12s9-4.78 9-12z" /></svg>
                            <span>{post.likes}</span>
                          </button>
                          <button className="flex items-center gap-1.5 text-xs text-slate-500 hover:text-blue-400 transition-colors">
                            <svg className="w-4 h-4" fill="none" stroke="currentColor" strokeWidth="1.5" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" d="M12 20.25c4.97 0 9-3.694 9-8.25s-4.03-8.25-9-8.25S3 7.444 3 12c0 2.104.859 4.023 2.273 5.48.432.447.74 1.04.586 1.641a4.483 4.483 0 01-.923 1.785A5.969 5.969 0 006 21c1.282 0 2.47-.402 3.445-1.087.81.22 1.668.337 2.555.337z" /></svg>
                            <span>{post.comments}</span>
                          </button>
                          <button className="flex items-center gap-1.5 text-xs text-slate-500 hover:text-emerald-400 transition-colors">
                            <svg className="w-4 h-4" fill="none" stroke="currentColor" strokeWidth="1.5" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" d="M7.217 10.907a2.25 2.25 0 100 2.186m0-2.186c.18.324.283.696.283 1.093s-.103.77-.283 1.093m0-2.186l9.566-5.314m-9.566 7.5l9.566 5.314m0 0a2.25 2.25 0 103.935 2.186 2.25 2.25 0 00-3.935-2.186zm0-12.814a2.25 2.25 0 103.933-2.185 2.25 2.25 0 00-3.933 2.185z" /></svg>
                            <span>مشاركة</span>
                          </button>
                          <button className="flex items-center gap-1.5 text-xs text-slate-500 hover:text-amber-400 transition-colors mr-auto">
                            <svg className="w-4 h-4" fill="none" stroke="currentColor" strokeWidth="1.5" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" d="M17.593 3.322c1.1.128 1.907 1.077 1.907 2.185V21L12 17.25 4.5 21V5.507c0-1.108.806-2.057 1.907-2.185a48.507 48.507 0 0111.186 0z" /></svg>
                            <span>حفظ</span>
                          </button>
                        </div>
                      </div>
                    </div>
                  </article>
                ))}
              </div>
            )}

            {/* ===== WORKS TABS (Books, Articles, Audio, Podcast, Edits) ===== */}
            {activeData.type === 'works' && (
              <div>
                {(activeTab === 'audio' || activeTab === 'podcast') ? (
                  /* Audio/Podcast Grid */
                  <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
                    {(activeData.items as WorkItem[]).map((item) => (
                      <div key={item.id} className="group bg-white/[0.03] border border-white/[0.06] rounded-2xl p-5 hover:bg-white/[0.05] hover:border-white/[0.1] transition-all duration-300">
                        <div className="flex items-start gap-4 mb-4">
                          <div className="w-14 h-14 rounded-xl bg-gradient-to-br from-[#f43f5e]/20 to-[#e11d48]/10 border border-[#f43f5e]/10 flex items-center justify-center text-2xl flex-shrink-0">
                            {item.cover}
                          </div>
                          <div className="flex-1 min-w-0">
                            <h4 className="text-sm font-semibold group-hover:text-[#f43f5e] transition-colors truncate">{item.title}</h4>
                            <p className="text-xs text-slate-500 mt-0.5">{item.description}</p>
                          </div>
                        </div>

                        {/* Waveform */}
                        <div className="mb-4">
                          <AudioWaveform />
                        </div>

                        {/* Meta */}
                        <div className="flex items-center justify-between mb-4">
                          <div className="flex items-center gap-3">
                            {item.duration && (
                              <span className="flex items-center gap-1 text-[11px] text-slate-500">
                                <svg className="w-3 h-3" fill="none" stroke="currentColor" strokeWidth="1.5" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" d="M12 6v6h4.5m4.5 0a9 9 0 11-18 0 9 9 0 0118 0z" /></svg>
                                {item.duration}
                              </span>
                            )}
                            {item.episodes && (
                              <span className="flex items-center gap-1 text-[11px] text-slate-500">
                                <svg className="w-3 h-3" fill="none" stroke="currentColor" strokeWidth="1.5" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" d="M3.375 19.5h17.25m-17.25 0a1.125 1.125 0 01-1.125-1.125M3.375 19.5h1.5C5.496 19.5 6 18.996 6 18.375m-3.75 0V5.625m0 12.75v-1.5c0-.621.504-1.125 1.125-1.125m18.375 2.625V5.625m0 12.75c0 .621-.504 1.125-1.125 1.125m1.125-1.125v-1.5c0-.621-.504-1.125-1.125-1.125m0 3.75h-1.5A1.125 1.125 0 0118 18.375M20.625 4.5H3.375m17.25 0c.621 0 1.125.504 1.125 1.125M20.625 4.5h-1.5C18.504 4.5 18 5.004 18 5.625m3.75 0v1.5c0 .621-.504 1.125-1.125 1.125M3.375 4.5c-.621 0-1.125.504-1.125 1.125M3.375 4.5h1.5C5.496 4.5 6 5.004 6 5.625m-3.75 0v1.5c0 .621.504 1.125 1.125 1.125m0 0h1.5m-1.5 0c-.621 0-1.125.504-1.125 1.125v1.5c0 .621.504 1.125 1.125 1.125m1.5-3.75C5.496 8.25 6 7.746 6 7.125v-1.5M4.875 8.25C5.496 8.25 6 8.754 6 9.375v1.5m0-5.25v5.25m0-5.25C6 5.004 6.504 4.5 7.125 4.5h9.75c.621 0 1.125.504 1.125 1.125m1.125 2.625h1.5m-1.5 0A1.125 1.125 0 0118 7.125v-1.5m1.125 2.625c-.621 0-1.125.504-1.125 1.125v1.5m2.625-2.625c.621 0 1.125.504 1.125 1.125v1.5c0 .621-.504 1.125-1.125 1.125M18 5.625v5.25M7.125 12h9.75m-9.75 0A1.125 1.125 0 016 10.875M7.125 12C6.504 12 6 12.504 6 13.125m0-2.25C6 11.496 5.496 12 4.875 12M18 10.875c0 .621-.504 1.125-1.125 1.125M18 10.875c0 .621.504 1.125 1.125 1.125m-2.25 0c.621 0 1.125.504 1.125 1.125m-12 5.25v-5.25m0 5.25c0 .621.504 1.125 1.125 1.125h9.75c.621 0 1.125-.504 1.125-1.125m-12 0v-1.5c0-.621-.504-1.125-1.125-1.125M18 18.375v-5.25m0 5.25v-1.5c0-.621.504-1.125 1.125-1.125M18 13.125v1.5c0 .621.504 1.125 1.125 1.125M18 13.125c0-.621.504-1.125 1.125-1.125M6 13.125v1.5c0 .621-.504 1.125-1.125 1.125M6 13.125C6 12.504 5.496 12 4.875 12m-1.5 0h1.5m-1.5 0c-.621 0-1.125.504-1.125 1.125v1.5c0 .621.504 1.125 1.125 1.125m1.5-3.75c-.621 0-1.125.504-1.125 1.125v1.5c0 .621.504 1.125 1.125 1.125m0 0h1.5" /></svg>
                                {item.episodes} حلقة
                              </span>
                            )}
                          </div>
                          <span className="text-[10px] text-slate-600 font-mono">{item.date}</span>
                        </div>

                        {/* Play button + Listens */}
                        <div className="flex items-center justify-between">
                          <button className="flex items-center gap-2 px-4 py-2 rounded-xl bg-[#f43f5e]/10 border border-[#f43f5e]/20 text-[#f43f5e] text-xs font-medium hover:bg-[#f43f5e]/20 transition-all">
                            <svg className="w-3.5 h-3.5" fill="currentColor" viewBox="0 0 20 20"><path d="M6.3 2.841A1.5 1.5 0 004 4.11V15.89a1.5 1.5 0 002.3 1.269l9.344-5.89a1.5 1.5 0 000-2.538L6.3 2.84z" /></svg>
                            استمع
                          </button>
                          {item.listens && (
                            <span className="flex items-center gap-1 text-[11px] text-slate-500">
                              <svg className="w-3 h-3" fill="none" stroke="currentColor" strokeWidth="1.5" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" d="M19.114 5.636a9 9 0 010 12.728M16.463 8.288a5.25 5.25 0 010 7.424M6.75 8.25l4.72-4.72a.75.75 0 011.28.53v15.88a.75.75 0 01-1.28.53l-4.72-4.72H4.51c-.88 0-1.704-.507-1.938-1.354A9.01 9.01 0 012.25 12c0-.83.112-1.633.322-2.396C2.806 8.756 3.63 8.25 4.51 8.25H6.75z" /></svg>
                              {(item.listens / 1000).toFixed(1)}K
                            </span>
                          )}
                        </div>
                      </div>
                    ))}
                  </div>
                ) : (
                  /* Books, Articles, Edits Grid */
                  <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-5">
                    {(activeData.items as WorkItem[]).map((item) => (
                      <div key={item.id} className="group bg-white/[0.03] border border-white/[0.06] rounded-2xl overflow-hidden hover:bg-white/[0.05] hover:border-white/[0.1] transition-all duration-300 hover:-translate-y-1">
                        {/* Cover */}
                        <div className="relative p-6 pb-4 flex justify-center bg-gradient-to-b from-white/[0.02] to-transparent">
                          <div className="group-hover:scale-105 transition-transform duration-500">
                            <CoverPlaceholder emoji={item.cover} size={activeTab === 'books' ? 'lg' : 'md'} />
                          </div>
                          {/* Category badge */}
                          <span className="absolute top-4 right-4 text-[9px] font-bold uppercase tracking-wider px-2 py-1 rounded-md bg-white/[0.06] border border-white/[0.08] text-slate-400">
                            {item.category}
                          </span>
                        </div>

                        {/* Info */}
                        <div className="p-5 pt-2">
                          <h4 className="text-sm font-semibold group-hover:text-[#f43f5e] transition-colors duration-200 mb-1.5 line-clamp-1">{item.title}</h4>
                          <p className="text-xs text-slate-500 leading-relaxed line-clamp-2 mb-4">{item.description}</p>

                          <div className="flex items-center justify-between pt-3 border-t border-white/[0.04]">
                            <div className="flex items-center gap-3">
                              {item.reads && (
                                <span className="flex items-center gap-1 text-[11px] text-slate-500">
                                  <svg className="w-3 h-3" fill="none" stroke="currentColor" strokeWidth="1.5" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" d="M2.036 12.322a1.012 1.012 0 010-.639C3.423 7.51 7.36 4.5 12 4.5c4.638 0 8.573 3.007 9.963 7.178.07.207.07.431 0 .639C20.577 16.49 16.64 19.5 12 19.5c-4.638 0-8.573-3.007-9.963-7.178z" /><path strokeLinecap="round" strokeLinejoin="round" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z" /></svg>
                                  {(item.reads / 1000).toFixed(1)}K
                                </span>
                              )}
                            </div>
                            <span className="text-[10px] text-slate-600">{item.date}</span>
                          </div>
                        </div>
                      </div>
                    ))}
                  </div>
                )}
              </div>
            )}

          </div>
        </div>
      </div>

      {/* ===== EDIT PROFILE MODAL ===== */}
      {isEditing && (
        <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/60 backdrop-blur-sm" onClick={() => setIsEditing(false)}>
          <div
            className="w-full max-w-lg max-h-[85vh] overflow-y-auto rounded-2xl bg-[#0f172a] border border-white/[0.08] p-6"
            onClick={(e) => e.stopPropagation()}
          >
            <div className="flex items-center justify-between mb-6">
              <h2 className="text-lg font-semibold">تعديل البروفايل</h2>
              <button onClick={() => setIsEditing(false)} className="text-slate-500 hover:text-white transition-colors">
                <svg className="w-5 h-5" fill="none" stroke="currentColor" strokeWidth="1.5" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" d="M6 18L18 6M6 6l12 12" /></svg>
              </button>
            </div>

            {editError && (
              <div className="mb-4 rounded-xl border border-red-500/30 bg-red-500/10 p-3 text-sm text-red-100">
                {editError}
              </div>
            )}

            <form onSubmit={handleEditSubmit} className="space-y-4">
              <div>
                <label className="block text-xs text-slate-500 mb-1.5">اسم المستخدم</label>
                <input
                  type="text"
                  dir="ltr"
                  value={editForm.username ?? ''}
                  onChange={(e) => setEditForm({ ...editForm, username: e.target.value })}
                  className="w-full bg-white/[0.04] border border-white/[0.08] rounded-xl py-3 px-4 text-sm text-white outline-none focus:border-[#f43f5e]/50 transition-colors"
                />
              </div>

              <div>
                <label className="block text-xs text-slate-500 mb-1.5">الاسم الكامل</label>
                <input
                  type="text"
                  value={editForm.display_name ?? ''}
                  onChange={(e) => setEditForm({ ...editForm, display_name: e.target.value })}
                  className="w-full bg-white/[0.04] border border-white/[0.08] rounded-xl py-3 px-4 text-sm text-white outline-none focus:border-[#f43f5e]/50 transition-colors"
                />
              </div>

              <div>
                <label className="block text-xs text-slate-500 mb-1.5">نبذة تعريفية</label>
                <textarea
                  value={editForm.bio ?? ''}
                  onChange={(e) => setEditForm({ ...editForm, bio: e.target.value })}
                  rows={3}
                  maxLength={500}
                  className="w-full bg-white/[0.04] border border-white/[0.08] rounded-xl py-3 px-4 text-sm text-white outline-none focus:border-[#f43f5e]/50 transition-colors resize-none"
                />
              </div>

              <div className="grid grid-cols-2 gap-4">
                <div>
                  <label className="block text-xs text-slate-500 mb-1.5">كود البلد (مثال: EG)</label>
                  <input
                    type="text"
                    dir="ltr"
                    maxLength={2}
                    value={editForm.country_code ?? ''}
                    onChange={(e) => setEditForm({ ...editForm, country_code: e.target.value.toUpperCase() })}
                    className="w-full bg-white/[0.04] border border-white/[0.08] rounded-xl py-3 px-4 text-sm text-white outline-none focus:border-[#f43f5e]/50 transition-colors"
                  />
                </div>
                <div>
                  <label className="block text-xs text-slate-500 mb-1.5">الجنس</label>
                  <select
                    value={editForm.gender ?? 'unspecified'}
                    onChange={(e) => setEditForm({ ...editForm, gender: e.target.value as ProfileUpdatePayload['gender'] })}
                    className="w-full bg-white/[0.04] border border-white/[0.08] rounded-xl py-3 px-4 text-sm text-white outline-none focus:border-[#f43f5e]/50 transition-colors"
                  >
                    <option value="unspecified" className="bg-[#0f172a]">غير محدد</option>
                    <option value="male" className="bg-[#0f172a]">ذكر</option>
                    <option value="female" className="bg-[#0f172a]">أنثى</option>
                  </select>
                </div>
              </div>

              <div className="grid grid-cols-2 gap-4">
                <div>
                  <label className="block text-xs text-slate-500 mb-1.5">تاريخ الميلاد</label>
                  <input
                    type="date"
                    dir="ltr"
                    value={editForm.birth_date ?? ''}
                    onChange={(e) => setEditForm({ ...editForm, birth_date: e.target.value })}
                    className="w-full bg-white/[0.04] border border-white/[0.08] rounded-xl py-3 px-4 text-sm text-white outline-none focus:border-[#f43f5e]/50 transition-colors"
                  />
                </div>
                <div>
                  <label className="block text-xs text-slate-500 mb-1.5">المنطقة الزمنية</label>
                  <input
                    type="text"
                    dir="ltr"
                    placeholder="Africa/Cairo"
                    value={editForm.timezone ?? ''}
                    onChange={(e) => setEditForm({ ...editForm, timezone: e.target.value })}
                    className="w-full bg-white/[0.04] border border-white/[0.08] rounded-xl py-3 px-4 text-sm text-white outline-none focus:border-[#f43f5e]/50 transition-colors"
                  />
                </div>
              </div>

              <label className="flex items-center gap-2.5 cursor-pointer">
                <input
                  type="checkbox"
                  checked={editForm.is_profile_public ?? true}
                  onChange={(e) => setEditForm({ ...editForm, is_profile_public: e.target.checked })}
                  className="w-4 h-4 rounded accent-[#f43f5e]"
                />
                <span className="text-sm text-slate-400">البروفايل عام (يظهر لباقي المستخدمين)</span>
              </label>

              <div className="flex gap-3 pt-2">
                <button
                  type="button"
                  onClick={() => setIsEditing(false)}
                  className="flex-1 py-3 rounded-xl bg-white/[0.04] border border-white/[0.08] text-sm text-slate-300 hover:bg-white/[0.08] transition-colors"
                >
                  إلغاء
                </button>
                <button
                  type="submit"
                  disabled={editSubmitting}
                  className="flex-1 py-3 rounded-xl bg-gradient-to-r from-[#f43f5e] to-[#e11d48] text-white text-sm font-semibold disabled:opacity-60 transition-all"
                >
                  {editSubmitting ? 'جاري الحفظ...' : 'حفظ التعديلات'}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}