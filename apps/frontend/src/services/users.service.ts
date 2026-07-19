import type { UserProfile } from './auth.service';

const API_BASE = process.env.NEXT_PUBLIC_API_BASE_URL ?? process.env.NEXT_PUBLIC_API_URL ?? process.env.NEXT_PUBLIC_BACKEND_URL ?? 'http://localhost:8080/api/v1';

// Uploads a new profile picture and returns the updated profile
// (including the freshly-resolved avatar_url) so the caller can just
// setUser(result) without a second round trip to GET /users/me.
export async function uploadAvatar(token: string, file: File): Promise<UserProfile> {
  const formData = new FormData();
  formData.append('avatar', file);

  const response = await fetch(`${API_BASE}/users/me/avatar`, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${token}`,
      // No Content-Type here on purpose: the browser sets the multipart
      // boundary itself when the body is a FormData instance. Setting
      // it manually breaks the upload.
    },
    body: formData,
  });

  const payload = await response.json();
  if (!response.ok) {
    throw new Error(payload?.error || response.statusText || 'Upload failed');
  }

  return payload as UserProfile;
}
