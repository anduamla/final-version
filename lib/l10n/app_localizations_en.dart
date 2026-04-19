// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'AgriMarket';

  @override
  String get welcomeMessage => 'Welcome to the System';

  @override
  String get welcomeSubMessage =>
      'Connecting farmers, traders, and consumers in one seamless digital platform.';

  @override
  String get chooseRole => 'Choose Your Role';

  @override
  String get chooseRoleSub => 'Select how you want to use the marketplace';

  @override
  String get farmerRole => 'Farmer';

  @override
  String get farmerDesc =>
      'List your crops, manage harvests, and reach buyers directly.';

  @override
  String get registerFarmer => 'Register as Farmer';

  @override
  String get traderRole => 'Trader';

  @override
  String get traderDesc =>
      'Source bulk products, manage inventory, and expand your network.';

  @override
  String get registerTrader => 'Register as Trader';

  @override
  String get consumerRole => 'Consumer';

  @override
  String get consumerDesc =>
      'Buy fresh produce directly from sources at the best prices.';

  @override
  String get registerConsumer => 'Register as Consumer';

  @override
  String get transporterRole => 'Transporter';

  @override
  String get transporterDesc =>
      'Provide delivery services and manage your fleet efficiently.';

  @override
  String get registerTransporter => 'Register as Transporter';

  @override
  String get login => 'Login';

  @override
  String get loginFailed =>
      'Login failed. Please check your credentials or network.';

  @override
  String get pleaseLogin => 'Please login';

  @override
  String get ok => 'OK';

  @override
  String get noOrdersReceived => 'No orders received yet.';

  @override
  String get noOrdersPlaced => 'You haven\'t placed any orders yet.';

  @override
  String buyerLabel(Object name) {
    return 'Buyer: $name';
  }

  @override
  String sellerLabel(Object name) {
    return 'Seller: $name';
  }

  @override
  String quantityLabel(Object qty, Object unit) {
    return 'Quantity: $qty $unit';
  }

  @override
  String totalPriceLabel(Object price) {
    return 'Total Price: $price Birr';
  }

  @override
  String get orderConfirmedTitle => 'Order Confirmed!';

  @override
  String orderConfirmedMessage(Object product) {
    return 'Your order for $product has been placed successfully.';
  }

  @override
  String get invalidQuantity => 'Invalid quantity';

  @override
  String transactionFailed(Object error) {
    return 'Transaction failed: $error';
  }

  @override
  String get negotiateChat => 'Negotiate (Chat)';

  @override
  String get confirmOrder => 'Confirm Order';

  @override
  String get agreedPrice => 'Agreed Price';

  @override
  String get amountToBuy => 'Amount to Buy';

  @override
  String get negotiateAndBuy => 'Negotiate & Buy';

  @override
  String get description => 'Description';

  @override
  String pricePerUnit(Object price, Object unit) {
    return '$price Birr / $unit';
  }

  @override
  String get welcomeBack => 'Welcome Back';

  @override
  String get enterDetailsAccess => 'Enter your details to access your account';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get password => 'Password';

  @override
  String get dontHaveAccount => 'Don\'t have an account? ';

  @override
  String get register => 'Register';

  @override
  String registerAs(String roleTitle) {
    return 'Register as $roleTitle';
  }

  @override
  String get personalInfo => 'Personal Information';

  @override
  String get fullName => 'Full Name';

  @override
  String get emailOptional => 'Email (Optional)';

  @override
  String get locationDetails => 'Location Details';

  @override
  String get region => 'Region';

  @override
  String get zone => 'Zone';

  @override
  String get vehicleDetails => 'Vehicle Details';

  @override
  String get carPlateNumber => 'Car Plate Number';

  @override
  String get verificationDocs => 'Verification Documents';

  @override
  String get docsRequiredText =>
      'These documents are required for admin approval.';

  @override
  String get digitalId => 'Digital ID';

  @override
  String get landLicense => 'Land License';

  @override
  String get tradeLicense => 'Trade License';

  @override
  String get tapToUpload => 'Tap to upload';

  @override
  String get submitRegistration => 'Submit Registration';

  @override
  String get fieldRequired => 'Required';

  @override
  String get pleaseEnterPassword => 'Please enter a password';

  @override
  String get pleaseUploadDigitalId => 'Please upload your Digital ID';

  @override
  String pleaseUploadLicense(String licenseType) {
    return 'Please upload your $licenseType License';
  }

  @override
  String get dashboard => 'Dashboard';

  @override
  String get adminDashboard => 'Admin Dashboard';

  @override
  String get approvalPending => 'Approval Pending';

  @override
  String get approvalPendingMessage =>
      'Your account has been registered successfully. You will be able to access the marketplace once an administrator verifies your documents and approves your account.';

  @override
  String get refreshStatus => 'Refresh Status';

  @override
  String get statusStillPending => 'Status still pending. Please wait.';

  @override
  String get home => 'Home';

  @override
  String get myProducts => 'My Products';

  @override
  String get messages => 'Messages';

  @override
  String get settings => 'Settings';

  @override
  String get aboutUs => 'About Us';

  @override
  String get contact => 'Contact';

  @override
  String get logout => 'Logout';

  @override
  String get searchProducts => 'Search products...';

  @override
  String get availableProducts => 'Available Products';

  @override
  String get buy => 'BUY';

  @override
  String get perQuintal => 'PER QUINTAL';

  @override
  String get myStock => 'My Stock';

  @override
  String get orderedProducts => 'Ordered Products';

  @override
  String get adminControlPanel => 'Admin Control Panel';

  @override
  String get userVerification => 'User Verification';

  @override
  String get postMarketPrice => 'Post Market Price';

  @override
  String get systemSettings => 'System Settings';

  @override
  String get activityLogs => 'Activity Logs';

  @override
  String get productName => 'Product Name';

  @override
  String get post => 'Post';

  @override
  String get dateLabel => 'Date';

  @override
  String get recentDayMarketPriceList => 'Recent Day Market Price List';

  @override
  String get noProductsFound => 'No products found';

  @override
  String noResultsFoundFor(String query) {
    return 'No results for \"$query\"';
  }

  @override
  String get currentMarketPrices => 'Current Market Prices';

  @override
  String get noMarketDataAvailable => 'No market data available right now.';

  @override
  String get productNameHeader => 'PRODUCT NAME';

  @override
  String get regionHeader => 'REGION';

  @override
  String get zoneHeader => 'ZONE';

  @override
  String get priceHeader => 'PRICE';

  @override
  String get viewDigitalId => 'View Digital ID';

  @override
  String get viewLicense => 'View License';

  @override
  String get reject => 'Reject';

  @override
  String get approve => 'Approve';

  @override
  String get addRow => 'Add Row';

  @override
  String get noDataPosted => 'No data posted yet.';

  @override
  String get errorPrefix => 'Error';

  @override
  String get pleaseFillFields => 'Please fill in all required fields';

  @override
  String get addNewProduct => 'Add New Product';

  @override
  String get category => 'Category';

  @override
  String get price => 'Price';

  @override
  String get quantity => 'Quantity';

  @override
  String get unit => 'Unit';

  @override
  String get addProductButton => 'Add Product';

  @override
  String get productAddedSuccess => 'Product added successfully!';

  @override
  String get pleaseEnterName => 'Please enter name';

  @override
  String get addProductPhoto => 'Add Product Photo';

  @override
  String get noMessagesYet => 'No messages yet. Start negotiating!';

  @override
  String get completeDeal => 'Complete Deal';

  @override
  String get confirmFinalDeal => 'Confirm Final Deal';

  @override
  String get finalAgreedPrice => 'Final Agreed Price (Birr)';

  @override
  String get totalLabel => 'Total';

  @override
  String dealConfirmed(Object product, Object qty, Object total, Object unit) {
    return 'DEAL CONFIRMED: $product ($qty $unit) for $total Birr';
  }

  @override
  String get typeMessage => 'Type a message...';

  @override
  String get orderConfirmedStock => 'Order confirmed and stock updated!';

  @override
  String get pleaseEnterPrice => 'Please enter price';

  @override
  String get pleaseEnterQuantity => 'Please enter quantity';

  @override
  String get cancel => 'Cancel';

  @override
  String get products => 'Products';

  @override
  String get orders => 'Orders';

  @override
  String get transport => 'Transport';

  @override
  String get transportRequests => 'Transport Requests';

  @override
  String get myOrders => 'My Orders';

  @override
  String get requestedTransport => 'Requested Transport';

  @override
  String get online => 'Online';

  @override
  String failedToSend(String error) {
    return 'Failed to send: $error';
  }

  @override
  String get noDescription => 'No description provided.';

  @override
  String get seller => 'Seller';

  @override
  String get birr => 'Birr';

  @override
  String get grain => 'Grain';

  @override
  String get vegetable => 'Vegetable';

  @override
  String get fruit => 'Fruit';

  @override
  String get legume => 'Legume';

  @override
  String get otherCategory => 'Other';

  @override
  String get kg => 'kg';

  @override
  String get quintal => 'Quintal';

  @override
  String get liter => 'Liter';

  @override
  String get piece => 'Piece';

  @override
  String requestTransporter(String name) {
    return 'Request $name';
  }

  @override
  String get startLocation => 'Start Location';

  @override
  String get startLocationHint => 'e.g. My Farm, Gondar';

  @override
  String get destination => 'Destination';

  @override
  String get destinationHint => 'e.g. Addis Ababa Market';

  @override
  String get pleaseFillAllFields => 'Please fill all fields';

  @override
  String get sendRequest => 'Send Request';

  @override
  String transportRequestMessage(
    String start,
    String dest,
    String amount,
    String unit,
  ) {
    return '🚛 *TRANSPORT REQUEST*\n📍 From: $start\n🏁 To: $dest\n📦 Amount: $amount $unit\n\nPlease reply with your price and agreement.';
  }

  @override
  String get transactionHistory => 'Transaction History';

  @override
  String get noTransactionsFound => 'No transactions found.';

  @override
  String get totalBought => 'Total Bought';

  @override
  String get totalSold => 'Total Sold';
}
