'use client';
import React, { useState } from 'react';
import { likePost, unlikePost, deletePost, type Post } from '../../../services/posts.service';
import CommentList from '../CommentList';

interface PostItemProps {
  post: Post;
  currentAccountId?: string;
  onUpdated?: (post: Post) => void;
  onDeleted?: (id: string) => void;
}

function formatDate(iso: string) {
  const d = new Date(iso);
  if (isNaN(d.getTime())) return '';
  return new Intl.DateTimeFormat('ar', { year: 'numeric', month: 'long', day: 'numeric' }).format(d);
}

export default function PostItem({ post, currentAccountId, onUpdated, onDeleted }: PostItemProps) {
  const [showComments, setShowComments] = useState(false);
  const [likeBusy, setLikeBusy] = useState(false);

  const isOwner = post.author?.account_id === currentAccountId;

  const toggleLike = async () => {
    const token = localStorage.getItem('niblan_token');
    if (!token || likeBusy) return;
    setLikeBusy(true);
    try {
      const updated = post.liked_by_viewer ? await unlikePost(token, post.id) : await likePost(token, post.id);
      onUpdated?.(updated);
    } catch {
      // silent — like state just doesn't change
    } finally {
      setLikeBusy(false);
    }
  };

  const handleDelete = async () => {
    const token = localStorage.getItem('niblan_token');
    if (!token) return;
    try {
      await deletePost(token, post.id);
      onDeleted?.(post.id);
    } catch {
      // silent
    }
  };

  return (
    <div className="bg-white/[0.03] border border-white/[0.06] rounded-2xl p-5">
      {/* Author row */}
      <div className="flex items-center justify-between mb-3">
        <div className="flex items-center gap-2.5">
          <div className="w-9 h-9 rounded-full bg-gradient-to-br from-slate-600 to-slate-700 flex items-center justify-center text-sm font-semibold text-white overflow-hidden">
            {post.author?.avatar_url ? (
              <img src={post.author.avatar_url} alt={post.author.display_name} className="w-full h-full object-cover" />
            ) : (
              (post.author?.display_name ?? '؟')[0]
            )}
          </div>
          <div>
            <p className="text-sm font-semibold text-white">{post.author?.display_name}</p>
            <p className="text-xs text-slate-500">{formatDate(post.published_at ?? post.created_at)}</p>
          </div>
        </div>
        {isOwner && (
          <button onClick={handleDelete} className="text-slate-600 hover:text-red-400 transition-colors" title="حذف المنشور">
            <svg className="w-4 h-4" fill="none" stroke="currentColor" strokeWidth="1.5" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" d="M14.74 9l-.346 9m-4.788 0L9.26 9m9.968-3.21c.342.052.682.107 1.022.166m-1.022-.165L18.16 19.673a2.25 2.25 0 01-2.244 2.077H8.084a2.25 2.25 0 01-2.244-2.077L4.772 5.79m14.456 0a48.108 48.108 0 00-3.478-.397m-12 .562c.34-.059.68-.114 1.022-.165m0 0a48.11 48.11 0 013.478-.397m7.5 0v-.916c0-1.18-.91-2.164-2.09-2.201a51.964 51.964 0 00-3.32 0c-1.18.037-2.09 1.022-2.09 2.201v.916m7.5 0a48.667 48.667 0 00-7.5 0" /></svg>
          </button>
        )}
      </div>

      {/* Title / body */}
      {post.title && <h3 className="text-base font-semibold text-white mb-1.5">{post.title}</h3>}
      {post.body && <p className="text-sm text-slate-300 leading-relaxed whitespace-pre-wrap">{post.body}</p>}

      {/* Quotes */}
      {post.quotes.length > 0 && (
        <div className="mt-3 space-y-2">
          {post.quotes.map((q) => (
            <div key={q.id} className="border-r-2 border-[#f43f5e]/40 pr-3">
              <p className="text-sm text-slate-300 italic">"{q.quote_text}"</p>
              {q.attribution && <p className="text-xs text-slate-500 mt-1">— {q.attribution}</p>}
            </div>
          ))}
        </div>
      )}

      {/* Media */}
      {post.media.length > 0 && (
        <div className="mt-3 space-y-2">
          <div className="grid grid-cols-2 gap-2">
            {post.media.filter((m) => m.type === 'image' || m.type === 'gif').map((m) => (
              <img key={m.id} src={m.url} alt={m.caption ?? ''} className="w-full h-40 object-cover rounded-xl border border-white/[0.08]" />
            ))}
          </div>
          {post.media.filter((m) => m.type === 'audio').map((m) => (
            <audio key={m.id} controls src={m.url} className="w-full" />
          ))}
        </div>
      )}

      {/* Actions */}
      <div className="flex items-center gap-5 mt-4 pt-3 border-t border-white/[0.06]">
        <button onClick={toggleLike} disabled={likeBusy} className="flex items-center gap-1.5 text-sm transition-colors disabled:opacity-60" style={{ color: post.liked_by_viewer ? '#f43f5e' : '#94a3b8' }}>
          <svg className="w-4 h-4" fill={post.liked_by_viewer ? 'currentColor' : 'none'} stroke="currentColor" strokeWidth="1.5" viewBox="0 0 24 24">
            <path strokeLinecap="round" strokeLinejoin="round" d="M21 8.25c0-2.485-2.099-4.5-4.688-4.5-1.935 0-3.597 1.126-4.312 2.733-.715-1.607-2.377-2.733-4.313-2.733C5.1 3.75 3 5.765 3 8.25c0 7.22 9 12 9 12s9-4.78 9-12z" />
          </svg>
          <span>{post.like_count}</span>
        </button>
        <button onClick={() => setShowComments(!showComments)} className="flex items-center gap-1.5 text-sm text-slate-400 hover:text-white transition-colors">
          <svg className="w-4 h-4" fill="none" stroke="currentColor" strokeWidth="1.5" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" d="M8.625 12a.375.375 0 11-.75 0 .375.375 0 01.75 0zm0 0H8.25m4.125 0a.375.375 0 11-.75 0 .375.375 0 01.75 0zm0 0H12m4.125 0a.375.375 0 11-.75 0 .375.375 0 01.75 0zm0 0h-.375M21 12c0 4.556-4.03 8.25-9 8.25a9.764 9.764 0 01-2.555-.337A5.972 5.972 0 015.41 20.97a5.969 5.969 0 01-.474-.065 4.48 4.48 0 00.978-2.025c.09-.457-.133-.901-.467-1.226C3.93 16.178 3 14.189 3 12c0-4.556 4.03-8.25 9-8.25s9 3.694 9 8.25z" /></svg>
          <span>{post.comment_count}</span>
        </button>
        <span className="text-xs text-slate-600 mr-auto">
          {post.visibility === 'public' ? 'عام' : post.visibility === 'followers' ? 'المتابعين فقط' : 'خاص'}
        </span>
      </div>

      {showComments && <CommentList postId={post.id} currentAccountId={currentAccountId} />}
    </div>
  );
}
