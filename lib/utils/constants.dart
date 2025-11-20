class AppConstants {
  // User Roles
  static const String roleFarmer = 'farmer';
  static const String roleSeller = 'seller';
  static const String roleResearcher = 'researcher';
  static const String roleAdmin = 'admin';

  // Bangladesh Divisions
  static const List<String> divisions = [
    'Dhaka',
    'Chittagong',
    'Rajshahi',
    'Sylhet',
    'Barisal',
    'Khulna',
    'Rangpur',
    'Mymensingh',
  ];

  // Product Categories
  static const List<String> productCategories = [
    'Grains & Cereals',
    'Vegetables',
    'Fruits',
    'Legumes & Pulses',
    'Spices & Herbs',
    'Other',
  ];

  // Product subcategories for reference
  static const Map<String, List<String>> productSubcategories = {
    'Grains & Cereals': ['Rice', 'Wheat', 'Corn', 'Barley', 'Oats'],
    'Vegetables': ['Potato', 'Onion', 'Tomato', 'Cucumber', 'Eggplant', 'Cauliflower', 'Cabbage', 'Carrot', 'Radish', 'Spinach'],
    'Fruits': ['Apple', 'Banana', 'Orange', 'Mango', 'Grapes'],
    'Legumes & Pulses': ['Lentils', 'Chickpeas', 'Black Beans', 'Green Peas'],
    'Spices & Herbs': ['Garlic', 'Ginger', 'Turmeric', 'Coriander', 'Cumin'],
    'Other': ['Other crops'],
  };

  // Legacy crop types for backward compatibility
  static const List<String> cropTypes = [
    'Rice',
    'Wheat',
    'Corn',
    'Potato',
    'Onion',
    'Garlic',
    'Tomato',
    'Cucumber',
    'Eggplant',
    'Cauliflower',
    'Cabbage',
    'Carrot',
    'Radish',
    'Spinach',
    'Other',
  ];

  // Order Status
  static const String orderStatusPending = 'pending';
  static const String orderStatusPaid = 'paid';
  static const String orderStatusShipped = 'shipped';
  static const String orderStatusDelivered = 'delivered';
  static const String orderStatusCancelled = 'cancelled';

  // Complaint Status
  static const String complaintStatusPending = 'pending';
  static const String complaintStatusInProgress = 'in_progress';
  static const String complaintStatusResolved = 'resolved';
  static const String complaintStatusClosed = 'closed';

  // Research Paper Status
  static const String paperStatusUnderReview = 'under_review';
  static const String paperStatusApproved = 'approved';
  static const String paperStatusRejected = 'rejected';
  static const String paperStatusNeedsRevision = 'needs_revision';

  // Firestore Collections
  static const String usersCollection = 'users';
  static const String tendersCollection = 'tenders';
  static const String ordersCollection = 'orders';
  static const String complaintsCollection = 'complaints';
  static const String researchPapersCollection = 'research_papers';
  static const String cropPricesCollection = 'crop_prices';

  // Currency
  static const String currency = 'BDT';
  static const String currencySymbol = '৳';

  // Default Admin Credentials
  static const String defaultAdminEmail = 'ug2102006@cse.pstu.ac.bd';
  static const String defaultAdminPassword = '2102006';
}