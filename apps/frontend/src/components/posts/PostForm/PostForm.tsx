'use client';
import React, { useState } from 'react';
import { createPost, uploadPostMedia, type Post, type MediaAttachmentInput, type QuoteInput } from '../../../services/posts.service';

interface PostFormProps {
  onCreated?: (post: Post) => void;
}

interface PendingAttachment {
  fileId: string;
  url: string;
  type: 'image' | 'gif' | 'audio';
  name: string;
}

function mimeToType(mime: string): 'image' | 'gif' | 'audio' | null {
  if (mime === 'image/gif') return 'gif';
  if (mime.startsWith('image/')) return 'image';
  if (mime.startsWith('audio/')) return 'audio';
  return null;
}

export default function PostForm({ onCreated }: PostFormProps) {
  const [title, setTitle] = useState('');
  const [body, setBody] = useState('');
  const [visibility, setVisibility] = useState<'public' | 'followers' | 'private'>('public');
  const [attachments, setAttachments] = useState<PendingAttachment[]>([]);
  const [uploading, setUploading] = useState(false);

  const [quoteText, setQuoteText] = useState('');
  const [quoteAttribution, setQuoteAttribution] = useState('');
  const [quotes, setQuotes] = useState<QuoteInput[]>([]);

  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const handleFilesSelected = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const files = Array.from(e.target.files ?? []);
    e.target.value = '';
    if (files.length === 0) return;

    const token = localStorage.getItem('niblan_token');
    if (!token) return;

    setError(null);
    setUploading(true);
    try {
      for (const file of files) {
        const type = mimeToType(file.type);
        if (!type) {
          setError('نوع الملف غير مدعوم — صور، GIF، أو صوت بس');
          continue;
        }
        const { file_id, url } = await uploadPostMedia(token, file);
        setAttachments((prev) => [...prev, { fileId: file_id, url, type, name: file.name }]);
      }
    } catch (err) {
      setError(err instanceof Error ? err.message : 'فشل رفع الملف');
    } finally {
      setUploading(false);
    }
  };

  const removeAttachment = (fileId: string) => {
    setAttachments((prev) => prev.filter((a) => a.fileId !== fileId));
  };

  const addQuote = () => {
    if (!quoteText.trim()) return;
    setQuotes((prev) => [...prev, { quote_text: quoteText.trim(), attribution: quoteAttribution.trim() || undefined, position: prev.length }]);
    setQuoteText('');
    setQuoteAttribution('');
  };

  const removeQuote = (index: number) => {
    setQuotes((prev) => prev.filter((_, i) => i !== index));
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    const token = localStorage.getItem('niblan_token');
    if (!token) return;

    if (!title.trim() && !body.trim() && attachments.length === 0 && quotes.length === 0) {
      setError('اكتب حاجة أو ضيف صورة/اقتباس الأول');
      return;
    }

    setSubmitting(true);
    setError(null);
    try {
      const media: MediaAttachmentInput[] = attachments.map((a, i) => ({
        file_id: a.fileId,
        type: a.type,
        position: i,
      }));

      const created = await createPost(token, {
        title: title.trim() || undefined,
        body: body.trim() || undefined,
        visibility,
        media,
        quotes,
      });

      onCreated?.(created);
      setTitle('');
      setBody('');
      setAttachments([]);
      setQuotes([]);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'فشل نشر المنشور');
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <form onSubmit={handleSubmit} className="bg-white/[0.03] border border-white/[0.06] rounded-2xl p-5">
      {error && (
        <div className="mb-3 rounded-xl border border-red-500/30 bg-red-500/10 p-3 text-sm text-red-100">{error}</div>
      )}

      <input
        type="text"
        placeholder="عنوان المنشور (اختياري)"
        value={title}
        onChange={(e) => setTitle(e.target.value)}
        maxLength={300}
        className="w-full bg-white/[0.04] border border-white/[0.08] rounded-xl py-3 px-4 text-sm text-white placeholder-slate-500 outline-none focus:border-[#f43f5e]/50 transition-colors mb-3"
      />
      <textarea
        placeholder="اكتب حاجة..."
        value={body}
        onChange={(e) => setBody(e.target.value)}
        rows={3}
        className="w-full bg-white/[0.04] border border-white/[0.08] rounded-xl py-3 px-4 text-sm text-white placeholder-slate-500 outline-none focus:border-[#f43f5e]/50 transition-colors resize-none mb-3"
      />

      {/* Quote composer */}
      <div className="mb-3 space-y-2">
        {quotes.map((q, i) => (
          <div key={i} className="flex items-start gap-2 bg-white/[0.03] border border-white/[0.06] rounded-xl p-3">
            <div className="flex-1">
              <p className="text-sm text-slate-300 italic">"{q.quote_text}"</p>
              {q.attribution && <p className="text-xs text-slate-500 mt-1">— {q.attribution}</p>}
            </div>
            <button type="button" onClick={() => removeQuote(i)} className="text-slate-500 hover:text-red-400 transition-colors">
              <svg className="w-4 h-4" fill="none" stroke="currentColor" strokeWidth="2" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" d="M6 18L18 6M6 6l12 12" /></svg>
            </button>
          </div>
        ))}
        <div className="flex gap-2">
          <input
            type="text"
            placeholder="أضف اقتباس"
            value={quoteText}
            onChange={(e) => setQuoteText(e.target.value)}
            className="flex-1 bg-white/[0.04] border border-white/[0.08] rounded-xl py-2 px-3 text-xs text-white placeholder-slate-500 outline-none focus:border-[#f43f5e]/50 transition-colors"
          />
          <input
            type="text"
            placeholder="القائل (اختياري)"
            value={quoteAttribution}
            onChange={(e) => setQuoteAttribution(e.target.value)}
            className="w-32 bg-white/[0.04] border border-white/[0.08] rounded-xl py-2 px-3 text-xs text-white placeholder-slate-500 outline-none focus:border-[#f43f5e]/50 transition-colors"
          />
          <button type="button" onClick={addQuote} className="px-3 rounded-xl bg-white/[0.06] text-xs text-slate-300 hover:bg-white/[0.1] transition-colors">
            إضافة
          </button>
        </div>
      </div>

      {/* Attachments preview */}
      {attachments.length > 0 && (
        <div className="flex flex-wrap gap-2 mb-3">
          {attachments.map((a) => (
            <div key={a.fileId} className="relative">
              {a.type === 'audio' ? (
                <div className="w-40 bg-white/[0.04] border border-white/[0.08] rounded-xl p-2 text-xs text-slate-400 truncate">🎵 {a.name}</div>
              ) : (
                <img src={a.url} alt={a.name} className="w-20 h-20 object-cover rounded-xl border border-white/[0.08]" />
              )}
              <button
                type="button"
                onClick={() => removeAttachment(a.fileId)}
                className="absolute -top-1.5 -left-1.5 w-5 h-5 rounded-full bg-black/70 text-white flex items-center justify-center text-xs hover:bg-red-500 transition-colors"
              >
                ×
              </button>
            </div>
          ))}
        </div>
      )}

      <div className="flex items-center justify-between">
        <div className="flex items-center gap-2">
          <label className="cursor-pointer text-slate-400 hover:text-white transition-colors" title="أضف صورة أو GIF أو صوت">
            <input type="file" accept="image/*,audio/*" multiple className="hidden" onChange={handleFilesSelected} disabled={uploading} />
            <svg className="w-5 h-5" fill="none" stroke="currentColor" strokeWidth="1.5" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" d="M18.375 12.739l-7.693 7.693a4.5 4.5 0 01-6.364-6.364l10.94-10.94A3 3 0 1119.5 7.372L8.552 18.32m.009-.01l-.01.01m5.699-9.941l-7.81 7.81a1.5 1.5 0 002.112 2.13" /></svg>
          </label>
          <select
            value={visibility}
            onChange={(e) => setVisibility(e.target.value as 'public' | 'followers' | 'private')}
            className="bg-white/[0.04] border border-white/[0.08] rounded-lg py-1.5 px-2 text-xs text-slate-300 outline-none"
          >
            <option value="public" className="bg-[#0f172a]">عام</option>
            <option value="followers" className="bg-[#0f172a]">المتابعين فقط</option>
            <option value="private" className="bg-[#0f172a]">خاص</option>
          </select>
          {uploading && <span className="text-xs text-slate-500">جاري رفع الملف...</span>}
        </div>

        <button
          type="submit"
          disabled={submitting || uploading}
          className="px-5 py-2.5 rounded-xl bg-gradient-to-r from-[#f43f5e] to-[#e11d48] text-white text-sm font-semibold disabled:opacity-50 disabled:cursor-not-allowed transition-all"
        >
          {submitting ? 'جاري النشر...' : 'نشر'}
        </button>
      </div>
    </form>
  );
}
