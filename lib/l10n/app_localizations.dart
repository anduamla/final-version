import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_am.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('am'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'AgriMarket'**
  String get appName;

  /// No description provided for @welcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Welcome to the System'**
  String get welcomeMessage;

  /// No description provided for @welcomeSubMessage.
  ///
  /// In en, this message translates to:
  /// **'Connecting farmers, traders, and consumers in one seamless digital platform.'**
  String get welcomeSubMessage;

  /// No description provided for @chooseRole.
  ///
  /// In en, this message translates to:
  /// **'Choose Your Role'**
  String get chooseRole;

  /// No description provided for @chooseRoleSub.
  ///
  /// In en, this message translates to:
  /// **'Select how you want to use the marketplace'**
  String get chooseRoleSub;

  /// No description provided for @farmerRole.
  ///
  /// In en, this message translates to:
  /// **'Farmer'**
  String get farmerRole;

  /// No description provided for @farmerDesc.
  ///
  /// In en, this message translates to:
  /// **'List your crops, manage harvests, and reach buyers directly.'**
  String get farmerDesc;

  /// No description provided for @registerFarmer.
  ///
  /// In en, this message translates to:
  /// **'Register as Farmer'**
  String get registerFarmer;

  /// No description provided for @traderRole.
  ///
  /// In en, this message translates to:
  /// **'Trader'**
  String get traderRole;

  /// No description provided for @traderDesc.
  ///
  /// In en, this message translates to:
  /// **'Source bulk products, manage inventory, and expand your network.'**
  String get traderDesc;

  /// No description provided for @registerTrader.
  ///
  /// In en, this message translates to:
  /// **'Register as Trader'**
  String get registerTrader;

  /// No description provided for @consumerRole.
  ///
  /// In en, this message translates to:
  /// **'Consumer'**
  String get consumerRole;

  /// No description provided for @consumerDesc.
  ///
  /// In en, this message translates to:
  /// **'Buy fresh produce directly from sources at the best prices.'**
  String get consumerDesc;

  /// No description provided for @registerConsumer.
  ///
  /// In en, this message translates to:
  /// **'Register as Consumer'**
  String get registerConsumer;

  /// No description provided for @transporterRole.
  ///
  /// In en, this message translates to:
  /// **'Transporter'**
  String get transporterRole;

  /// No description provided for @transporterDesc.
  ///
  /// In en, this message translates to:
  /// **'Provide delivery services and manage your fleet efficiently.'**
  String get transporterDesc;

  /// No description provided for @registerTransporter.
  ///
  /// In en, this message translates to:
  /// **'Register as Transporter'**
  String get registerTransporter;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login failed. Please check your credentials or network.'**
  String get loginFailed;

  /// No description provided for @pleaseLogin.
  ///
  /// In en, this message translates to:
  /// **'Please login'**
  String get pleaseLogin;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @noOrdersReceived.
  ///
  /// In en, this message translates to:
  /// **'No orders received yet.'**
  String get noOrdersReceived;

  /// No description provided for @noOrdersPlaced.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t placed any orders yet.'**
  String get noOrdersPlaced;

  /// No description provided for @buyerLabel.
  ///
  /// In en, this message translates to:
  /// **'Buyer: {name}'**
  String buyerLabel(Object name);

  /// No description provided for @sellerLabel.
  ///
  /// In en, this message translates to:
  /// **'Seller: {name}'**
  String sellerLabel(Object name);

  /// No description provided for @quantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity: {qty} {unit}'**
  String quantityLabel(Object qty, Object unit);

  /// No description provided for @totalPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Price: {price} Birr'**
  String totalPriceLabel(Object price);

  /// No description provided for @orderConfirmedTitle.
  ///
  /// In en, this message translates to:
  /// **'Order Confirmed!'**
  String get orderConfirmedTitle;

  /// No description provided for @orderConfirmedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your order for {product} has been placed successfully.'**
  String orderConfirmedMessage(Object product);

  /// No description provided for @invalidQuantity.
  ///
  /// In en, this message translates to:
  /// **'Invalid quantity'**
  String get invalidQuantity;

  /// No description provided for @transactionFailed.
  ///
  /// In en, this message translates to:
  /// **'Transaction failed: {error}'**
  String transactionFailed(Object error);

  /// No description provided for @negotiateChat.
  ///
  /// In en, this message translates to:
  /// **'Negotiate (Chat)'**
  String get negotiateChat;

  /// No description provided for @confirmOrder.
  ///
  /// In en, this message translates to:
  /// **'Confirm Order'**
  String get confirmOrder;

  /// No description provided for @agreedPrice.
  ///
  /// In en, this message translates to:
  /// **'Agreed Price'**
  String get agreedPrice;

  /// No description provided for @amountToBuy.
  ///
  /// In en, this message translates to:
  /// **'Amount to Buy'**
  String get amountToBuy;

  /// No description provided for @negotiateAndBuy.
  ///
  /// In en, this message translates to:
  /// **'Negotiate & Buy'**
  String get negotiateAndBuy;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @pricePerUnit.
  ///
  /// In en, this message translates to:
  /// **'{price} Birr / {unit}'**
  String pricePerUnit(Object price, Object unit);

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// No description provided for @enterDetailsAccess.
  ///
  /// In en, this message translates to:
  /// **'Enter your details to access your account'**
  String get enterDetailsAccess;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? '**
  String get dontHaveAccount;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @registerAs.
  ///
  /// In en, this message translates to:
  /// **'Register as {roleTitle}'**
  String registerAs(String roleTitle);

  /// No description provided for @personalInfo.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get personalInfo;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @emailOptional.
  ///
  /// In en, this message translates to:
  /// **'Email (Optional)'**
  String get emailOptional;

  /// No description provided for @locationDetails.
  ///
  /// In en, this message translates to:
  /// **'Location Details'**
  String get locationDetails;

  /// No description provided for @region.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get region;

  /// No description provided for @zone.
  ///
  /// In en, this message translates to:
  /// **'Zone'**
  String get zone;

  /// No description provided for @vehicleDetails.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Details'**
  String get vehicleDetails;

  /// No description provided for @carPlateNumber.
  ///
  /// In en, this message translates to:
  /// **'Car Plate Number'**
  String get carPlateNumber;

  /// No description provided for @verificationDocs.
  ///
  /// In en, this message translates to:
  /// **'Verification Documents'**
  String get verificationDocs;

  /// No description provided for @docsRequiredText.
  ///
  /// In en, this message translates to:
  /// **'These documents are required for admin approval.'**
  String get docsRequiredText;

  /// No description provided for @digitalId.
  ///
  /// In en, this message translates to:
  /// **'Digital ID'**
  String get digitalId;

  /// No description provided for @landLicense.
  ///
  /// In en, this message translates to:
  /// **'Land License'**
  String get landLicense;

  /// No description provided for @tradeLicense.
  ///
  /// In en, this message translates to:
  /// **'Trade License'**
  String get tradeLicense;

  /// No description provided for @tapToUpload.
  ///
  /// In en, this message translates to:
  /// **'Tap to upload'**
  String get tapToUpload;

  /// No description provided for @submitRegistration.
  ///
  /// In en, this message translates to:
  /// **'Submit Registration'**
  String get submitRegistration;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get fieldRequired;

  /// No description provided for @pleaseEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter a password'**
  String get pleaseEnterPassword;

  /// No description provided for @pleaseUploadDigitalId.
  ///
  /// In en, this message translates to:
  /// **'Please upload your Digital ID'**
  String get pleaseUploadDigitalId;

  /// No description provided for @pleaseUploadLicense.
  ///
  /// In en, this message translates to:
  /// **'Please upload your {licenseType} License'**
  String pleaseUploadLicense(String licenseType);

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @adminDashboard.
  ///
  /// In en, this message translates to:
  /// **'Admin Dashboard'**
  String get adminDashboard;

  /// No description provided for @approvalPending.
  ///
  /// In en, this message translates to:
  /// **'Approval Pending'**
  String get approvalPending;

  /// No description provided for @approvalPendingMessage.
  ///
  /// In en, this message translates to:
  /// **'Your account has been registered successfully. You will be able to access the marketplace once an administrator verifies your documents and approves your account.'**
  String get approvalPendingMessage;

  /// No description provided for @refreshStatus.
  ///
  /// In en, this message translates to:
  /// **'Refresh Status'**
  String get refreshStatus;

  /// No description provided for @statusStillPending.
  ///
  /// In en, this message translates to:
  /// **'Status still pending. Please wait.'**
  String get statusStillPending;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @myProducts.
  ///
  /// In en, this message translates to:
  /// **'My Products'**
  String get myProducts;

  /// No description provided for @messages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messages;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @aboutUs.
  ///
  /// In en, this message translates to:
  /// **'About Us'**
  String get aboutUs;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @searchProducts.
  ///
  /// In en, this message translates to:
  /// **'Search products...'**
  String get searchProducts;

  /// No description provided for @availableProducts.
  ///
  /// In en, this message translates to:
  /// **'Available Products'**
  String get availableProducts;

  /// No description provided for @buy.
  ///
  /// In en, this message translates to:
  /// **'BUY'**
  String get buy;

  /// No description provided for @perQuintal.
  ///
  /// In en, this message translates to:
  /// **'PER QUINTAL'**
  String get perQuintal;

  /// No description provided for @myStock.
  ///
  /// In en, this message translates to:
  /// **'My Stock'**
  String get myStock;

  /// No description provided for @orderedProducts.
  ///
  /// In en, this message translates to:
  /// **'Ordered Products'**
  String get orderedProducts;

  /// No description provided for @adminControlPanel.
  ///
  /// In en, this message translates to:
  /// **'Admin Control Panel'**
  String get adminControlPanel;

  /// No description provided for @userVerification.
  ///
  /// In en, this message translates to:
  /// **'User Verification'**
  String get userVerification;

  /// No description provided for @postMarketPrice.
  ///
  /// In en, this message translates to:
  /// **'Post Market Price'**
  String get postMarketPrice;

  /// No description provided for @systemSettings.
  ///
  /// In en, this message translates to:
  /// **'System Settings'**
  String get systemSettings;

  /// No description provided for @activityLogs.
  ///
  /// In en, this message translates to:
  /// **'Activity Logs'**
  String get activityLogs;

  /// No description provided for @productName.
  ///
  /// In en, this message translates to:
  /// **'Product Name'**
  String get productName;

  /// No description provided for @post.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get post;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @recentDayMarketPriceList.
  ///
  /// In en, this message translates to:
  /// **'Recent Day Market Price List'**
  String get recentDayMarketPriceList;

  /// No description provided for @noProductsFound.
  ///
  /// In en, this message translates to:
  /// **'No products found'**
  String get noProductsFound;

  /// No description provided for @noResultsFoundFor.
  ///
  /// In en, this message translates to:
  /// **'No results for \"{query}\"'**
  String noResultsFoundFor(String query);

  /// No description provided for @currentMarketPrices.
  ///
  /// In en, this message translates to:
  /// **'Current Market Prices'**
  String get currentMarketPrices;

  /// No description provided for @noMarketDataAvailable.
  ///
  /// In en, this message translates to:
  /// **'No market data available right now.'**
  String get noMarketDataAvailable;

  /// No description provided for @productNameHeader.
  ///
  /// In en, this message translates to:
  /// **'PRODUCT NAME'**
  String get productNameHeader;

  /// No description provided for @regionHeader.
  ///
  /// In en, this message translates to:
  /// **'REGION'**
  String get regionHeader;

  /// No description provided for @zoneHeader.
  ///
  /// In en, this message translates to:
  /// **'ZONE'**
  String get zoneHeader;

  /// No description provided for @priceHeader.
  ///
  /// In en, this message translates to:
  /// **'PRICE'**
  String get priceHeader;

  /// No description provided for @viewDigitalId.
  ///
  /// In en, this message translates to:
  /// **'View Digital ID'**
  String get viewDigitalId;

  /// No description provided for @viewLicense.
  ///
  /// In en, this message translates to:
  /// **'View License'**
  String get viewLicense;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @addRow.
  ///
  /// In en, this message translates to:
  /// **'Add Row'**
  String get addRow;

  /// No description provided for @noDataPosted.
  ///
  /// In en, this message translates to:
  /// **'No data posted yet.'**
  String get noDataPosted;

  /// No description provided for @errorPrefix.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get errorPrefix;

  /// No description provided for @pleaseFillFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill in all required fields'**
  String get pleaseFillFields;

  /// No description provided for @addNewProduct.
  ///
  /// In en, this message translates to:
  /// **'Add New Product'**
  String get addNewProduct;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @addProductButton.
  ///
  /// In en, this message translates to:
  /// **'Add Product'**
  String get addProductButton;

  /// No description provided for @productAddedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Product added successfully!'**
  String get productAddedSuccess;

  /// No description provided for @pleaseEnterName.
  ///
  /// In en, this message translates to:
  /// **'Please enter name'**
  String get pleaseEnterName;

  /// No description provided for @addProductPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add Product Photo'**
  String get addProductPhoto;

  /// No description provided for @noMessagesYet.
  ///
  /// In en, this message translates to:
  /// **'No messages yet. Start negotiating!'**
  String get noMessagesYet;

  /// No description provided for @completeDeal.
  ///
  /// In en, this message translates to:
  /// **'Complete Deal'**
  String get completeDeal;

  /// No description provided for @confirmFinalDeal.
  ///
  /// In en, this message translates to:
  /// **'Confirm Final Deal'**
  String get confirmFinalDeal;

  /// No description provided for @finalAgreedPrice.
  ///
  /// In en, this message translates to:
  /// **'Final Agreed Price (Birr)'**
  String get finalAgreedPrice;

  /// No description provided for @totalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get totalLabel;

  /// No description provided for @dealConfirmed.
  ///
  /// In en, this message translates to:
  /// **'DEAL CONFIRMED: {product} ({qty} {unit}) for {total} Birr'**
  String dealConfirmed(Object product, Object qty, Object total, Object unit);

  /// No description provided for @typeMessage.
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get typeMessage;

  /// No description provided for @orderConfirmedStock.
  ///
  /// In en, this message translates to:
  /// **'Order confirmed and stock updated!'**
  String get orderConfirmedStock;

  /// No description provided for @pleaseEnterPrice.
  ///
  /// In en, this message translates to:
  /// **'Please enter price'**
  String get pleaseEnterPrice;

  /// No description provided for @pleaseEnterQuantity.
  ///
  /// In en, this message translates to:
  /// **'Please enter quantity'**
  String get pleaseEnterQuantity;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @products.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get products;

  /// No description provided for @orders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get orders;

  /// No description provided for @transport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get transport;

  /// No description provided for @transportRequests.
  ///
  /// In en, this message translates to:
  /// **'Transport Requests'**
  String get transportRequests;

  /// No description provided for @myOrders.
  ///
  /// In en, this message translates to:
  /// **'My Orders'**
  String get myOrders;

  /// No description provided for @requestedTransport.
  ///
  /// In en, this message translates to:
  /// **'Requested Transport'**
  String get requestedTransport;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @failedToSend.
  ///
  /// In en, this message translates to:
  /// **'Failed to send: {error}'**
  String failedToSend(String error);

  /// No description provided for @noDescription.
  ///
  /// In en, this message translates to:
  /// **'No description provided.'**
  String get noDescription;

  /// No description provided for @seller.
  ///
  /// In en, this message translates to:
  /// **'Seller'**
  String get seller;

  /// No description provided for @birr.
  ///
  /// In en, this message translates to:
  /// **'Birr'**
  String get birr;

  /// No description provided for @grain.
  ///
  /// In en, this message translates to:
  /// **'Grain'**
  String get grain;

  /// No description provided for @vegetable.
  ///
  /// In en, this message translates to:
  /// **'Vegetable'**
  String get vegetable;

  /// No description provided for @fruit.
  ///
  /// In en, this message translates to:
  /// **'Fruit'**
  String get fruit;

  /// No description provided for @legume.
  ///
  /// In en, this message translates to:
  /// **'Legume'**
  String get legume;

  /// No description provided for @otherCategory.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get otherCategory;

  /// No description provided for @kg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get kg;

  /// No description provided for @quintal.
  ///
  /// In en, this message translates to:
  /// **'Quintal'**
  String get quintal;

  /// No description provided for @liter.
  ///
  /// In en, this message translates to:
  /// **'Liter'**
  String get liter;

  /// No description provided for @piece.
  ///
  /// In en, this message translates to:
  /// **'Piece'**
  String get piece;

  /// No description provided for @requestTransporter.
  ///
  /// In en, this message translates to:
  /// **'Request {name}'**
  String requestTransporter(String name);

  /// No description provided for @startLocation.
  ///
  /// In en, this message translates to:
  /// **'Start Location'**
  String get startLocation;

  /// No description provided for @startLocationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. My Farm, Gondar'**
  String get startLocationHint;

  /// No description provided for @destination.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get destination;

  /// No description provided for @destinationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Addis Ababa Market'**
  String get destinationHint;

  /// No description provided for @pleaseFillAllFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill all fields'**
  String get pleaseFillAllFields;

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send Request'**
  String get sendRequest;

  /// No description provided for @transportRequestMessage.
  ///
  /// In en, this message translates to:
  /// **'🚛 *TRANSPORT REQUEST*\n📍 From: {start}\n🏁 To: {dest}\n📦 Amount: {amount} {unit}\n\nPlease reply with your price and agreement.'**
  String transportRequestMessage(
    String start,
    String dest,
    String amount,
    String unit,
  );

  /// No description provided for @transactionHistory.
  ///
  /// In en, this message translates to:
  /// **'Transaction History'**
  String get transactionHistory;

  /// No description provided for @noTransactionsFound.
  ///
  /// In en, this message translates to:
  /// **'No transactions found.'**
  String get noTransactionsFound;

  /// No description provided for @totalBought.
  ///
  /// In en, this message translates to:
  /// **'Total Bought'**
  String get totalBought;

  /// No description provided for @totalSold.
  ///
  /// In en, this message translates to:
  /// **'Total Sold'**
  String get totalSold;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['am', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'am':
      return AppLocalizationsAm();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
