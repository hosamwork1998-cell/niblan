import React from 'react';

export default function CreatorDashboard() {
  return (
    <div className="p-8">
      <h1 className="text-4xl font-bold mb-8">Creator Dashboard</h1>
      
      <div className="grid grid-cols-1 md:grid-cols-4 gap-6 mb-8">
        <div className="bg-white p-6 rounded-lg shadow-md">
          <h3 className="text-gray-600 text-sm mb-2">Total Views</h3>
          <p className="text-3xl font-bold">1,234,567</p>
          <p className="text-sm text-green-600 mt-2">+12% from last month</p>
        </div>
        <div className="bg-white p-6 rounded-lg shadow-md">
          <h3 className="text-gray-600 text-sm mb-2">Engagement</h3>
          <p className="text-3xl font-bold">8.5%</p>
          <p className="text-sm text-green-600 mt-2">+2.1% from last month</p>
        </div>
        <div className="bg-white p-6 rounded-lg shadow-md">
          <h3 className="text-gray-600 text-sm mb-2">Followers</h3>
          <p className="text-3xl font-bold">45,678</p>
          <p className="text-sm text-green-600 mt-2">+234 this week</p>
        </div>
        <div className="bg-white p-6 rounded-lg shadow-md">
          <h3 className="text-gray-600 text-sm mb-2">Revenue</h3>
          <p className="text-3xl font-bold">$12,345</p>
          <p className="text-sm text-green-600 mt-2">+8% from last month</p>
        </div>
      </div>
      
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <div className="bg-white p-6 rounded-lg shadow-md">
          <h2 className="text-2xl font-bold mb-4">Recent Content</h2>
          <div className="space-y-3">
            <div className="p-3 bg-gray-50 rounded border-l-4 border-blue-600">
              <p className="font-semibold">Recent Post Title</p>
              <p className="text-sm text-gray-600">2 hours ago</p>
            </div>
          </div>
        </div>
        
        <div className="bg-white p-6 rounded-lg shadow-md">
          <h2 className="text-2xl font-bold mb-4">Top Performing Content</h2>
          <div className="space-y-3">
            <div className="p-3 bg-gray-50 rounded">
              <p className="font-semibold">Top Post</p>
              <p className="text-sm text-gray-600">45,234 views</p>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
