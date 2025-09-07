# Request Handling App

A modern Flutter application that simulates a real-world request and confirmation workflow with role-based access control, real-time updates, and responsive design.

## 🎯 Features

### End User Features
- ✅ Create new requests with multiple items
- ✅ Submit requests to the system
- ✅ View request statuses (Pending, Confirmed, Partially Fulfilled)
- ✅ Real-time status updates
- ✅ Track confirmation progress
- ✅ Send reminders for pending and partially fulfilled requests

### Receiver Features
- ✅ View all pending requests assigned to them
- ✅ Review requests item by item
- ✅ Confirm availability of items individually
- ✅ Submit confirmation results
- ✅ Handle partial confirmations

### System Features
- ✅ Role-based authentication (End User vs Receiver)
- ✅ Real-time updates via polling
- ✅ Modern, responsive UI with Material Design 3
- ✅ Dark/Light theme support
- ✅ Error handling and validation
- ✅ State management with Riverpod

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.6.1 or higher)
- Dart SDK
- Android Studio / VS Code
- Android Emulator or iOS Simulator

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd request_handling_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the application**
   ```bash
   flutter run
   ```

### Backend Server (Required)

The app now connects to a Node.js backend server. You need to start it before running the Flutter app:

1. **Navigate to server directory**
   ```bash
   cd server
   ```

2. **Install dependencies**
   ```bash
   npm install
   ```

3. **Start the server**
   ```bash
   node mock_server.js
   ```

The server will run on `http://localhost:3000` and provide the following endpoints:
- `GET /api/requests` - Get requests (with role query param)
- `POST /api/requests` - Create new request
- `PUT /api/requests/:id` - Update request status
- `POST /api/requests/:id/remind` - Send reminder for request
- `POST /api/auth/login` - Login

**Note**: The Flutter app will not work without the backend server running.

## 👤 Demo Credentials

### End User
- **Email:** `user@example.com`
- **Password:** `password`

### Receiver
- **Email:** `receiver@example.com`
- **Password:** `password`

## 📱 Usage Guide

### For End Users
1. **Login** with end user credentials
2. **Create Request**: Tap "New Request" button
3. **Add Items**: Fill in item details (name, description, quantity)
4. **Submit**: Review and submit your request
5. **Track Progress**: View real-time status updates
6. **Send Reminders**: For pending and partially fulfilled requests, use the "Remind Receiver" button to notify the receiver again

### For Receivers
1. **Login** with receiver credentials
2. **View Requests**: See all pending requests
3. **Review Items**: Tap on a request to review items
4. **Confirm Availability**: Mark each item as available or not available
5. **Submit Confirmation**: Complete the review process

## 🏗️ Architecture

### Backend
- **Node.js/Express**: RESTful API server
- **In-memory storage**: Mock data storage for demo purposes
- **Real-time updates**: Via polling mechanism

### Frontend
- **Flutter**: Cross-platform mobile framework
- **Riverpod**: State management and dependency injection
- **HTTP Client**: For API communication

### Project Structure
```
request_handling_app/
├── lib/              # Flutter app
│   ├── models/       # Data models
│   ├── providers/    # Riverpod providers
│   ├── screens/      # UI screens
│   ├── services/     # API services
│   ├── utils/        # Utility functions
│   └── widgets/      # Reusable components
├── server/           # Node.js backend
│   ├── mock_server.js # Express.js API server
│   └── package.json  # Node.js dependencies
└── README.md
```

### Key Components

#### Models
- `User`: User model with role-based access
- `Request`: Request model with items and status
- `RequestItem`: Individual item within a request

#### Services
- `AuthService`: Handles authentication and user management
- `RequestService`: Manages request operations and real-time updates

#### Providers
- `authProvider`: Manages user authentication state
- `requestProvider`: Handles request data and operations
- `themeProvider`: Manages dark/light theme state

## 🎨 UI/UX Features

### Responsive Design
- **Mobile-first** approach
- **Adaptive layouts** for different screen sizes
- **Touch-friendly** interface

### Theme Support
- **Material Design 3** implementation
- **Dark/Light mode** toggle
- **Consistent color scheme** across the app

### Modern Components
- **Cards** for content organization
- **Bottom sheets** for detailed views
- **Progress indicators** for status tracking
- **Form validation** with error handling

## 🔄 Real-time Updates

The app implements real-time updates using:
- **Polling mechanism** (every 5 seconds)
- **Stream-based updates** for immediate UI refresh
- **Optimistic updates** for better user experience

## 🛠️ Technical Stack

- **Framework**: Flutter 3.6.1+
- **Language**: Dart
- **State Management**: Riverpod
- **HTTP Client**: http package
- **Local Storage**: SharedPreferences
- **Date Formatting**: intl package
- **UUID Generation**: uuid package

## 📋 Request Status Flow

1. **Pending**: Request submitted, awaiting receiver review
2. **Confirmed**: All items confirmed by receiver
3. **Partially Fulfilled**: Some items confirmed, others reassigned

## 🔐 Authentication

- **Role-based access** control
- **Session management** with SharedPreferences
- **Mock authentication** for demo purposes
- **Secure credential handling**

## 🎯 Key Features Implementation

### ✅ Complete Workflow
- End User creates request → Receiver reviews → Status updates
- Full request lifecycle management

### ✅ Partial Confirmations
- Receivers can confirm items individually
- System automatically updates status based on confirmation ratio
- Unconfirmed items are marked for reassignment
- End users can send reminders for pending and partially fulfilled requests

### ✅ Real-time Updates
- Polling every 5 seconds for status changes
- Immediate UI updates when data changes
- No Firebase dependency

### ✅ Error Handling
- Network failure handling
- Request submission error handling
- Incomplete confirmation validation
- User-friendly error messages

### ✅ Modern UI
- Material Design 3 components
- Responsive design for all screen sizes
- Dark/Light theme support
- Intuitive navigation and interactions

## 🚀 Future Enhancements

- [ ] Backend API integration
- [ ] Push notifications
- [ ] Offline support
- [ ] Advanced filtering and search
- [ ] Request templates
- [ ] User management dashboard
- [ ] Analytics and reporting

## 📄 License

This project is created for educational and demonstration purposes.

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## 📞 Support

For questions or issues, please create an issue in the repository.

---

**Note**: This is a prototype application with mock data. For production use, integrate with a real backend API and implement proper security measures.
