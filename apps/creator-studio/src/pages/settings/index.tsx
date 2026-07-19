import React from 'react';

export default function CreatorSettings() {
  return (
    <div className="p-8">
      <h1 className="text-4xl font-bold mb-8">Settings</h1>
      
      <div className="grid grid-cols-1 lg:grid-cols-4 gap-6">
        {/* Settings Menu */}
        <div className="lg:col-span-1">
          <div className="bg-white rounded-lg shadow-md p-4">
            <nav className="space-y-2">
              <button className="w-full text-left px-4 py-2 bg-blue-100 text-blue-600 rounded hover:bg-blue-200">
                Profile Settings
              </button>
              <button className="w-full text-left px-4 py-2 hover:bg-gray-100 rounded">
                Content Settings
              </button>
              <button className="w-full text-left px-4 py-2 hover:bg-gray-100 rounded">
                Monetization
              </button>
              <button className="w-full text-left px-4 py-2 hover:bg-gray-100 rounded">
                Integrations
              </button>
              <button className="w-full text-left px-4 py-2 hover:bg-gray-100 rounded">
                Security
              </button>
              <button className="w-full text-left px-4 py-2 hover:bg-gray-100 rounded">
                Notifications
              </button>
            </nav>
          </div>
        </div>
        
        {/* Settings Content */}
        <div className="lg:col-span-3">
          <div className="bg-white rounded-lg shadow-md p-6">
            <h2 className="text-2xl font-bold mb-6">Profile Settings</h2>
            
            <form className="space-y-6">
              <div>
                <label className="block text-sm font-semibold mb-2">Display Name</label>
                <input
                  type="text"
                  className="w-full px-4 py-2 border rounded-lg"
                  defaultValue="Your Name"
                />
              </div>
              
              <div>
                <label className="block text-sm font-semibold mb-2">Bio</label>
                <textarea
                  className="w-full px-4 py-2 border rounded-lg"
                  rows={4}
                  defaultValue="Your bio here"
                ></textarea>
              </div>
              
              <div>
                <label className="block text-sm font-semibold mb-2">Contact Email</label>
                <input
                  type="email"
                  className="w-full px-4 py-2 border rounded-lg"
                  defaultValue="contact@example.com"
                />
              </div>
              
              <div>
                <label className="block text-sm font-semibold mb-2">Website</label>
                <input
                  type="url"
                  className="w-full px-4 py-2 border rounded-lg"
                  placeholder="https://example.com"
                />
              </div>
              
              <button type="submit" className="px-6 py-2 bg-blue-600 text-white rounded hover:bg-blue-700">
                Save Changes
              </button>
            </form>
          </div>
        </div>
      </div>
    </div>
  );
}
