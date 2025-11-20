# 🌾 AgriPulse - Agricultural Marketplace Platform

A comprehensive agricultural marketplace platform built with Flutter and Firebase, connecting farmers, sellers, researchers, and administrators in a unified ecosystem for agricultural trade, research, and support.

## 📋 Table of Contents
- [Overview](#overview)
- [Features](#features)
- [User Roles](#user-roles)
- [Architecture](#architecture)
- [Installation](#installation)
- [Configuration](#configuration)
- [Usage](#usage)
- [API & Backend](#api--backend)
- [Contributing](#contributing)
- [License](#license)

## 🌟 Overview

AgriPulse is a modern agricultural marketplace that digitizes the traditional agricultural supply chain. It provides a platform where farmers can sell their products, sellers can source quality agricultural goods, researchers can access market data, and administrators can manage the entire ecosystem.

### Key Objectives
- **Digitize Agricultural Trade** - Connect farmers directly with sellers
- **Ensure Fair Pricing** - Real-time market price tracking
- **Quality Assurance** - Product verification and rating system
- **Research Support** - Academic research data access
- **Streamlined Operations** - Automated order management and payments

## ✨ Features

### 🚀 Core Features
- **Multi-role Authentication System** (Farmers, Sellers, Researchers, Admins)
- **Real-time Product Marketplace** with advanced search and filtering
- **Order Management System** with payment integration
- **Tender/Bidding System** for bulk purchases
- **Research Paper Repository** for agricultural studies
- **Price Monitoring** with historical data
- **Complaint Management** with role-based routing
- **Multi-platform Support** (Web, Android, iOS, Desktop)

### 👥 Role-Specific Features

#### 🌱 Farmers
- **Product Management** - Add, edit, and manage agricultural products
- **Inventory Tracking** - Real-time stock management
- **Order Fulfillment** - Process and track orders
- **Earnings Dashboard** - Financial analytics and reports
- **Tender Participation** - Bid on bulk purchase requests
- **Support System** - Direct complaint resolution

#### 🛒 Sellers
- **Product Discovery** - Browse and search farmer products
- **Shopping Cart** - Multi-farmer order management
- **Payment Integration** - Secure online payments via Stripe
- **Order Tracking** - Real-time order status updates
- **Tender Creation** - Post bulk purchase requirements
- **Farmer Feedback** - Rate and review farmers
- **Targeted Support** - Send complaints to specific farmers

#### 🔬 Researchers
- **Research Repository** - Access to agricultural studies
- **Market Data Access** - Historical pricing and trend data
- **Paper Publication** - Share research findings
- **Data Analytics** - Market insights and analysis tools

#### 👨‍💼 Administrators
- **User Management** - User verification and role management
- **Content Moderation** - Review and approve listings
- **System Analytics** - Platform usage and performance metrics
- **Support Management** - Handle escalated complaints
- **Financial Oversight** - Transaction monitoring and reports

## 🏗️ Architecture

### Technology Stack
- **Frontend**: Flutter (Dart) - Cross-platform UI framework
- **Backend**: Firebase Suite
  - **Authentication**: Firebase Auth with email/password
  - **Database**: Cloud Firestore (NoSQL)
  - **Storage**: Firebase Storage for images
  - **Messaging**: Firebase Cloud Messaging
- **Payment**: Stripe Integration
- **State Management**: Provider Pattern
- **Styling**: Material Design 3 with Google Fonts

### Project Structure
```
lib/
├── main.dart                    # App entry point
├── firebase_options.dart        # Firebase configuration
├── models/                      # Data models
│   ├── user.dart               # User model with roles
│   ├── product.dart            # Product model
│   ├── order.dart              # Order management
│   ├── complaint.dart          # Support system
│   ├── tender.dart             # Bidding system
│   ├── research_paper.dart     # Research repository
│   └── payment.dart            # Payment processing
├── providers/                   # State management
│   ├── auth_provider.dart      # Authentication logic
│   ├── product_provider.dart   # Product management
│   ├── order_provider.dart     # Order processing
│   ├── complaint_provider.dart # Support system
│   ├── tender_provider.dart    # Tender management
│   ├── research_provider.dart  # Research papers
│   ├── price_provider.dart     # Price monitoring
│   ├── payment_provider.dart   # Payment processing
│   └── cart_provider.dart      # Shopping cart
├── screens/                     # UI screens
│   ├── auth/                   # Authentication screens
│   ├── dashboard/              # Role-based dashboards
│   ├── products/               # Product management
│   ├── cart/                   # Shopping cart
│   ├── complaint/              # Support system
│   ├── tender/                 # Bidding system
│   ├── research/               # Research repository
│   └── admin/                  # Admin panel
├── services/                    # Backend services
│   ├── firestore_service.dart  # Database operations
│   ├── firebase_auth_service.dart # Authentication
│   └── storage_service.dart    # File upload/download
├── utils/                       # Utilities
│   ├── constants.dart          # App constants
│   ├── formatters.dart         # Data formatting
│   └── validators.dart         # Input validation
└── widgets/                     # Reusable widgets
    ├── dashboard_widgets.dart   # Dashboard components
    └── common_widgets.dart      # Shared UI components
```

## 🚀 Installation

### Prerequisites
- Flutter SDK (3.8.1 or higher)
- Dart (3.8.1 or higher)
- Firebase CLI
- Android Studio / Xcode (for mobile development)
- VS Code (recommended IDE)

### Steps

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/agripulse.git
   cd agripulse
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Firebase Setup**
   - Create a new Firebase project at [Firebase Console](https://console.firebase.google.com/)
   - Enable Authentication (Email/Password)
   - Set up Cloud Firestore
   - Configure Firebase Storage
   - Download configuration files:
     - `google-services.json` for Android
     - `GoogleService-Info.plist` for iOS

4. **Configure Firebase**
   ```bash
   # Install Firebase CLI
   npm install -g firebase-tools
   
   # Login to Firebase
   firebase login
   
   # Configure Flutter Firebase
   flutter packages pub run build_runner build
   ```

5. **Set up Stripe (for payments)**
   - Create account at [Stripe Dashboard](https://dashboard.stripe.com/)
   - Get your publishable and secret keys
   - Configure in Firebase Functions or your backend

6. **Run the application**
   ```bash
   # Web
   flutter run -d chrome
   
   # Mobile (ensure device/emulator is connected)
   flutter run
   
   # Desktop
   flutter run -d windows  # or macos/linux
   ```

## ⚙️ Configuration

### Firebase Security Rules

**Firestore Rules** (`firestore.rules`)
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // User documents
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      allow read: if request.auth != null && 
        resource.data.role in ['farmer', 'seller'] && 
        request.auth.token.role in ['admin', 'researcher'];
    }
    
    // Product documents
    match /products/{productId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        (request.auth.uid == resource.data.farmerId || 
         request.auth.token.role == 'admin');
    }
    
    // Order documents
    match /orders/{orderId} {
      allow read, write: if request.auth != null && 
        (request.auth.uid == resource.data.farmerId || 
         request.auth.uid == resource.data.sellerId ||
         request.auth.token.role == 'admin');
    }
    
    // Complaint documents
    match /complaints/{complaintId} {
      allow read, write: if request.auth != null && 
        (request.auth.uid == resource.data.userId || 
         request.auth.uid == resource.data.targetUserId ||
         request.auth.token.role == 'admin');
    }
  }
}
```

### Environment Configuration

Create a `.env` file in the project root:
```env
# Stripe Configuration
STRIPE_PUBLISHABLE_KEY=pk_test_your_publishable_key
STRIPE_SECRET_KEY=sk_test_your_secret_key

# Firebase Configuration (automatically handled by firebase_options.dart)

# API Endpoints (if using custom backend)
API_BASE_URL=https://your-api-endpoint.com
```

## 📱 Usage

### Getting Started

1. **Registration**
   - Download and install the app
   - Choose your role (Farmer, Seller, Researcher)
   - Complete profile setup with required documents
   - Wait for admin verification (if required)

2. **For Farmers**
   ```
   Login → Dashboard → Add Products → Manage Inventory → Process Orders
   ```

3. **For Sellers**
   ```
   Login → Browse Products → Add to Cart → Checkout → Track Orders
   ```

4. **For Researchers**
   ```
   Login → Research Repository → Access Market Data → Publish Papers
   ```

### Key Workflows

#### Product Management (Farmers)
1. Navigate to Products section
2. Click "Add Product" 
3. Fill product details (name, category, price, quantity, images)
4. Set availability and delivery options
5. Publish product for sellers to discover

#### Order Processing (Sellers)
1. Browse products by category or search
2. Add items to cart from multiple farmers
3. Review cart and proceed to checkout
4. Complete payment via Stripe
5. Track order status in real-time

#### Complaint Resolution
1. **Sellers**: Submit targeted complaints to specific farmers
2. **Farmers**: View and respond to complaints in Support section
3. **Admins**: Monitor and mediate escalated issues

## 🔗 API & Backend

### Firebase Collections

#### Users Collection
```json
{
  "id": "user_id",
  "email": "user@example.com",
  "name": "User Name",
  "role": "farmer|seller|researcher|admin",
  "phoneNumber": "+1234567890",
  "address": "Full Address",
  "city": "City Name",
  "state": "State Name",
  "isVerified": true,
  "profileImageUrl": "https://storage.url",
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

#### Products Collection
```json
{
  "id": "product_id",
  "farmerId": "farmer_user_id",
  "farmerName": "Farmer Name",
  "name": "Product Name",
  "category": "Vegetables",
  "subcategory": "Leafy Greens",
  "description": "Product description",
  "price": 25.50,
  "unit": "kg",
  "quantity": 100,
  "minOrderQuantity": 5,
  "images": ["url1", "url2"],
  "isAvailable": true,
  "location": "Farm Location",
  "harvestDate": "timestamp",
  "createdAt": "timestamp"
}
```

#### Orders Collection
```json
{
  "id": "order_id",
  "sellerId": "seller_user_id",
  "sellerName": "Seller Name",
  "farmerId": "farmer_user_id",
  "farmerName": "Farmer Name",
  "items": [
    {
      "productId": "product_id",
      "productName": "Product Name",
      "quantity": 10,
      "price": 25.50,
      "totalPrice": 255.00
    }
  ],
  "totalAmount": 255.00,
  "status": "pending|paid|shipped|delivered|cancelled",
  "paymentIntentId": "stripe_payment_id",
  "deliveryAddress": "Full Address",
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

### State Management

The app uses Provider pattern for state management:

```dart
// Example usage in widgets
Consumer<ProductProvider>(
  builder: (context, productProvider, child) {
    if (productProvider.isLoading) {
      return CircularProgressIndicator();
    }
    return ListView.builder(
      itemCount: productProvider.products.length,
      itemBuilder: (context, index) {
        final product = productProvider.products[index];
        return ProductCard(product: product);
      },
    );
  },
)
```

## 🛠️ Development

### Code Structure Guidelines

1. **Models**: Define data structures with `fromJson` and `toJson` methods
2. **Providers**: Handle business logic and state management
3. **Services**: Manage external API calls and Firebase operations
4. **Screens**: UI components organized by feature
5. **Widgets**: Reusable UI components

### Adding New Features

1. **Create Model** (if needed)
   ```dart
   class NewFeature {
     final String id;
     final String name;
     // ... other properties
     
     NewFeature({required this.id, required this.name});
     
     factory NewFeature.fromJson(Map<String, dynamic> json) {
       // Implementation
     }
     
     Map<String, dynamic> toJson() {
       // Implementation
     }
   }
   ```

2. **Create Provider**
   ```dart
   class NewFeatureProvider with ChangeNotifier {
     List<NewFeature> _features = [];
     bool _isLoading = false;
     
     List<NewFeature> get features => _features;
     bool get isLoading => _isLoading;
     
     Future<void> loadFeatures() async {
       _isLoading = true;
       notifyListeners();
       
       // Load data from Firestore
       
       _isLoading = false;
       notifyListeners();
     }
   }
   ```

3. **Add to Provider List** in `main.dart`
4. **Create UI Screens** and **Wire with Provider**

### Testing

```bash
# Run unit tests
flutter test

# Run integration tests
flutter drive --target=test_driver/app.dart

# Run widget tests
flutter test test/widget_test.dart
```

## 🤝 Contributing

We welcome contributions to AgriPulse! Please follow these guidelines:





## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.


