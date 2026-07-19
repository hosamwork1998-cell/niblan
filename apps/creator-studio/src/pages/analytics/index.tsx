import React from 'react';

export default function Analytics() {
  return (
    <div className="p-8">
      <h1 className="text-4xl font-bold mb-8">Analytics</h1>
      
      <div className="mb-6 flex gap-4">
        <select className="px-4 py-2 border rounded">
          <option>Last 7 days</option>
          <option>Last 30 days</option>
          <option>Last 90 days</option>
          <option>Last year</option>
        </select>
      </div>
      
      <div className="grid grid-cols-1 md:grid-cols-2 gap-6 mb-6">
        <div className="bg-white p-6 rounded-lg shadow-md">
          <h2 className="text-2xl font-bold mb-4">Views Over Time</h2>
          <div className="h-64 bg-gray-100 rounded flex items-center justify-center">
            Chart placeholder
          </div>
        </div>
        
        <div className="bg-white p-6 rounded-lg shadow-md">
          <h2 className="text-2xl font-bold mb-4">Engagement Rate</h2>
          <div className="h-64 bg-gray-100 rounded flex items-center justify-center">
            Chart placeholder
          </div>
        </div>
      </div>
      
      <div className="bg-white p-6 rounded-lg shadow-md">
        <h2 className="text-2xl font-bold mb-4">Top Performing Content</h2>
        <div className="space-y-3">
          {[1, 2, 3, 4, 5].map((rank) => (
            <div key={rank} className="flex items-center justify-between p-4 bg-gray-50 rounded">
              <div className="flex-1">
                <p className="font-semibold">Content Item {rank}</p>
                <p className="text-sm text-gray-600">Category • Published 2 weeks ago</p>
              </div>
              <div className="text-right">
                <p className="font-bold text-lg">{12000 - rank * 1000} views</p>
                <p className="text-sm text-gray-600">8.5% engagement</p>
              </div>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}
