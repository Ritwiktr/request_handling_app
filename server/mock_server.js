const express = require('express');
const cors = require('cors');
const app = express();
const PORT = 3000;

// Middleware
app.use(cors());
app.use(express.json());


let requests = [];


app.get('/api/requests', (req, res) => {
  const { role, userId } = req.query;
  
  let filteredRequests = [...requests];
  
  if (role === 'endUser') {
    filteredRequests = requests.filter(req => req.userId === userId);
  } else if (role === 'receiver') {
    filteredRequests = requests.filter(req => req.status === 'pending');
  }
  
  res.json(filteredRequests);
});

// Create new request
app.post('/api/requests', (req, res) => {
  const { userId, userName, items } = req.body;
  
  const newRequest = {
    id: Date.now().toString(),
    userId,
    userName,
    items: items.map(item => ({
      ...item,
      id: `item_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`,
      isAvailable: null
    })),
    status: 'pending',
    createdAt: new Date().toISOString(),
    updatedAt: null,
    lastReminderAt: null
  };
  
  requests.push(newRequest);
  
  res.status(201).json(newRequest);
});

// Update request status
app.put('/api/requests/:id', (req, res) => {
  const { id } = req.params;
  const { items } = req.body;
  
  const requestIndex = requests.findIndex(req => req.id === id);
  
  if (requestIndex === -1) {
    return res.status(404).json({ error: 'Request not found' });
  }
  
  const request = requests[requestIndex];
  const confirmedItems = items.filter(item => item.isAvailable === true).length;
  const totalItems = items.length;
  
  let newStatus;
  if (confirmedItems === totalItems) {
    newStatus = 'confirmed';
  } else if (confirmedItems > 0) {
    newStatus = 'partiallyFulfilled';
  } else {
    newStatus = 'pending';
  }
  
  const updatedRequest = {
    ...request,
    items,
    status: newStatus,
    updatedAt: new Date().toISOString()
  };
  
  requests[requestIndex] = updatedRequest;
  
  res.json(updatedRequest);
});

// Send reminder for a request
app.post('/api/requests/:id/remind', (req, res) => {
  const { id } = req.params;
  
  const requestIndex = requests.findIndex(req => req.id === id);
  
  if (requestIndex === -1) {
    return res.status(404).json({ error: 'Request not found' });
  }
  
  const request = requests[requestIndex];
  
  // For partially fulfilled requests, reset all item confirmations
  let resetItems = request.items;
  if (request.status === 'partiallyFulfilled') {
    resetItems = request.items.map(item => ({
      ...item,
      isAvailable: null
    }));
  }
  
  const updatedRequest = {
    ...request,
    status: 'pending',
    updatedAt: new Date().toISOString(),
    lastReminderAt: new Date().toISOString(),
    items: resetItems
  };
  
  requests[requestIndex] = updatedRequest;
  
  res.json(updatedRequest);
});

// Authentication endpoints
app.post('/api/auth/login', (req, res) => {
  const { email, password } = req.body;
  
  // Mock authentication
  if (email === 'user@example.com' && password === 'password') {
    res.json({
      id: '1',
      name: 'End User',
      email: email,
      role: 'endUser'
    });
  } else if (email === 'receiver@example.com' && password === 'password') {
    res.json({
      id: '2',
      name: 'Receiver',
      email: email,
      role: 'receiver'
    });
  } else {
    res.status(401).json({ error: 'Invalid credentials' });
  }
});

// Start server
app.listen(PORT, () => {
  console.log(`Mock server running on http://localhost:${PORT}`);
  console.log('Available endpoints:');
  console.log('  GET  /api/requests - Get requests (with role query param)');
  console.log('  POST /api/requests - Create new request');
  console.log('  PUT  /api/requests/:id - Update request status');
  console.log('  POST /api/requests/:id/remind - Send reminder for request');
  console.log('  POST /api/auth/login - Login');
});
