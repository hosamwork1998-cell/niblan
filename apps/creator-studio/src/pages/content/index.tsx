import React, { useState } from 'react';

export default function ContentManagement() {
  const [activeTab, setActiveTab] = useState('drafts');

  return (
    <div className="p-8">
      <h1 className="text-4xl font-bold mb-8">Content Management</h1>
      
      <div className="mb-6 flex gap-2">
        <button
          onClick={() => setActiveTab('drafts')}
          className={`px-4 py-2 rounded ${activeTab === 'drafts' ? 'bg-blue-600 text-white' : 'bg-gray-200'}`}
        >
          Drafts
        </button>
        <button
          onClick={() => setActiveTab('published')}
          className={`px-4 py-2 rounded ${activeTab === 'published' ? 'bg-blue-600 text-white' : 'bg-gray-200'}`}
        >
          Published
        </button>
        <button
          onClick={() => setActiveTab('scheduled')}
          className={`px-4 py-2 rounded ${activeTab === 'scheduled' ? 'bg-blue-600 text-white' : 'bg-gray-200'}`}
        >
          Scheduled
        </button>
      </div>
      
      <div className="bg-white p-6 rounded-lg shadow-md">
        <div className="flex justify-between items-center mb-6">
          <h2 className="text-2xl font-bold capitalize">{activeTab}</h2>
          <button className="px-6 py-2 bg-blue-600 text-white rounded hover:bg-blue-700">
            Create New
          </button>
        </div>
        
        <div className="space-y-4">
          {/* Content items */}
          <div className="border rounded-lg p-4 hover:bg-gray-50 cursor-pointer">
            <h3 className="font-semibold mb-2">Content Item Title</h3>
            <p className="text-gray-600 text-sm mb-3">Content preview or description</p>
            <div className="flex justify-between items-center text-sm text-gray-500">
              <span>Created: 2 hours ago</span>
              <div className="space-x-2">
                <button className="text-blue-600 hover:text-blue-800">Edit</button>
                <button className="text-red-600 hover:text-red-800">Delete</button>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
