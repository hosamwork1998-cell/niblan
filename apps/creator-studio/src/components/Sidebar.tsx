import React from 'react';

export default function Sidebar() {
  return (
    <aside className="w-64 bg-gray-900 text-white h-screen p-6 fixed left-0 top-0">
      <div className="mb-8">
        <h1 className="text-2xl font-bold">Creator Studio</h1>
      </div>
      
      <nav className="space-y-4">
        <a href="/dashboard" className="flex items-center gap-3 px-4 py-2 rounded hover:bg-gray-800">
          <span>📊</span>
          <span>Dashboard</span>
        </a>
        <a href="/content" className="flex items-center gap-3 px-4 py-2 rounded hover:bg-gray-800">
          <span>📝</span>
          <span>Content</span>
        </a>
        <a href="/analytics" className="flex items-center gap-3 px-4 py-2 rounded hover:bg-gray-800">
          <span>📈</span>
          <span>Analytics</span>
        </a>
        <a href="/settings" className="flex items-center gap-3 px-4 py-2 rounded hover:bg-gray-800">
          <span>⚙️</span>
          <span>Settings</span>
        </a>
      </nav>
    </aside>
  );
}
