/**
 * NIBLAN Shared Types Package
 * Contains TypeScript types shared across frontend and backend
 */

// User Types
export interface User {
  id: string;
  email: string;
  username: string;
  displayName?: string;
  avatar?: string;
  role: UserRole;
  createdAt: Date;
  updatedAt: Date;
}

export enum UserRole {
  ADMIN = 'admin',
  MODERATOR = 'moderator',
  CREATOR = 'creator',
  USER = 'user'
}

// Content Types
export interface Book {
  id: string;
  title: string;
  author: string;
  description?: string;
  cover?: string;
  isbn?: string;
  publishedAt?: Date;
}

export interface Article {
  id: string;
  title: string;
  content: string;
  author: string;
  published: boolean;
  createdAt: Date;
  updatedAt: Date;
}

export interface Podcast {
  id: string;
  title: string;
  description?: string;
  episodeCount: number;
  createdAt: Date;
}

// Achievement Types
export interface Achievement {
  id: string;
  userId: string;
  type: AchievementType;
  earnedAt: Date;
}

export enum AchievementType {
  FIRST_READ = 'first_read',
  BOOKWORM = 'bookworm',
  COMMUNITY_CONTRIBUTOR = 'community_contributor',
  CONSISTENCY = 'consistency'
}

// Notification Types
export interface Notification {
  id: string;
  userId: string;
  type: NotificationType;
  title: string;
  message: string;
  read: boolean;
  createdAt: Date;
}

export enum NotificationType {
  ACHIEVEMENT = 'achievement',
  FOLLOW = 'follow',
  COMMENT = 'comment',
  LIKE = 'like',
  SYSTEM = 'system'
}

// API Response Types
export interface ApiResponse<T> {
  success: boolean;
  data?: T;
  error?: string;
  message?: string;
}

export interface PaginationMeta {
  total: number;
  page: number;
  limit: number;
  pages: number;
}

export interface PaginatedResponse<T> extends ApiResponse<T[]> {
  meta: PaginationMeta;
}
