# 🚀 Maintenance Portal - Flutter Frontend with Authentication

A complete Flutter mobile application with authentication system for the Maintenance Portal.

## ✅ What's Been Created

### 📱 **Authentication System**
- **Login Screen** with email/password validation
- **Registration Screen** with form validation
- **Secure Token Storage** using Flutter Secure Storage
- **Mock Authentication** with demo credentials
- **Auto-login** on app restart
- **State Management** using Provider pattern

### 🔐 **Demo Credentials**
```
Admin User:
Email: admin@maintenance.com
Password: admin123

Regular User:
Email: user@maintenance.com  
Password: user123
```

### 🏗️ **Project Structure**
```
lib/
├── main.dart                    # App entry point with authentication wrapper
├── models/
│   └── user.dart                # User data model
├── providers/
│   └── auth_provider.dart       # Authentication state management
├── services/
│   └── auth_service.dart        # API authentication service
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart    # Beautiful login interface
│   │   └── register_screen.dart # User registration form
│   └── home_screen.dart         # Main dashboard after login
└── widgets/
    └── custom_widgets.dart      # Reusable UI components
```

### 🎨 **Features Implemented**

#### **Login Screen:**
- ✅ Email validation
- ✅ Password strength requirements
- ✅ Beautiful Material Design UI
- ✅ Loading states and error handling
- ✅ Demo credentials display
- ✅ Forgot password placeholder
- ✅ Navigation to registration

#### **Registration Screen:**
- ✅ Full name, email, password fields
- ✅ Password confirmation
- ✅ Password strength indicators
- ✅ Form validation
- ✅ Terms and conditions
- ✅ Success feedback

#### **Home Screen:**
- ✅ Welcome message with user info
- ✅ User role display (Admin/User)
- ✅ Quick statistics cards
- ✅ Action buttons
- ✅ Logout functionality

#### **Security Features:**
- ✅ Secure token storage
- ✅ Auto-logout on token expiry
- ✅ Password encryption ready
- ✅ Role-based access control
- ✅ Session persistence

## 🚀 How to Run

### **Prerequisites:**
- Flutter SDK installed
- VS Code or Android Studio
- Windows/Android emulator or physical device

### **Commands:**
```bash
# Navigate to frontend directory
cd "c:\Users\samee\OneDrive\Desktop\MAINTENANCE PORTAL\frontend"

# Get dependencies
flutter pub get

# Run the app
flutter run
```

### **First Launch:**
1. App opens to login screen
2. Use demo credentials to test
3. Or create a new account via registration
4. Navigate between screens
5. Test logout functionality

## 🔄 Backend Integration

The authentication system is designed to work with your Node.js backend:

### **API Endpoints Expected:**
```
POST /api/auth/login     # User login
POST /api/auth/register  # User registration
POST /api/auth/logout    # User logout
POST /api/auth/refresh   # Token refresh
```

### **Offline Mode:**
- App works without backend using mock data
- Perfect for testing and development
- Shows connection status on home screen

## 🛠️ Customization

### **Change App Colors:**
Edit `main.dart` around line 25:
```dart
primaryColor: const Color(0xFF2196F3), // Change this color
```

### **Add New Routes:**
Add to the routes in `main.dart`:
```dart
routes: {
  '/login': (context) => const LoginScreen(),
  '/home': (context) => const HomeScreen(),
  '/new-screen': (context) => const NewScreen(), // Add here
},
```

### **Modify Demo Credentials:**
Edit `auth_service.dart` around line 45:
```dart
if (email == 'your@email.com' && password == 'yourpass') {
  // Mock login logic
}
```

## 📱 Current Status

✅ **Login System**: Fully functional  
✅ **User Registration**: Complete with validation  
✅ **Home Dashboard**: Basic layout implemented  
✅ **State Management**: Provider pattern setup  
✅ **Security**: Token-based auth ready  
✅ **UI/UX**: Material Design implementation  
✅ **Error Handling**: Comprehensive validation  

## 🚀 Next Steps

1. **Connect to Backend**: Update API endpoints in `auth_service.dart`
2. **Add More Screens**: Maintenance tasks, settings, profile
3. **Implement Features**: Task management, notifications
4. **Testing**: Add unit tests and widget tests
5. **Deployment**: Build for production

## 🎯 Demo Flow

1. **Start App** → Login screen appears
2. **Enter Credentials** → Use admin@maintenance.com / admin123
3. **Successful Login** → Navigate to home dashboard
4. **View Profile** → See user info and role
5. **Logout** → Return to login screen
6. **Register New User** → Test registration flow

## 🔧 Troubleshooting

**Common Issues:**

1. **Dependencies Error:**
   ```bash
   flutter clean
   flutter pub get
   ```

2. **Build Error:**
   - Check Flutter version: `flutter --version`
   - Update if needed: `flutter upgrade`

3. **Login Not Working:**
   - Use exact demo credentials (case sensitive)
   - Check network connection for backend API

Your Flutter frontend with authentication is now ready! 🎉

The app provides a complete login system that will integrate seamlessly with your Node.js backend once you add the authentication endpoints.
