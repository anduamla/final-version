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

  /// No description provided for @wereda.
  ///
  /// In en, this message translates to:
  /// **'Wereda'**
  String get wereda;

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

  /// No description provided for @connectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection failed. Please check your internet connection.'**
  String get connectionFailed;

  /// No description provided for @serverError.
  ///
  /// In en, this message translates to:
  /// **'Server error. Please try again later.'**
  String get serverError;

  /// No description provided for @unexpectedError.
  ///
  /// In en, this message translates to:
  /// **'Unexpected error occurred.'**
  String get unexpectedError;

  /// No description provided for @invalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Login failed. Please check your phone number and password.'**
  String get invalidCredentials;

  /// No description provided for @userExists.
  ///
  /// In en, this message translates to:
  /// **'User already exists. Please try another phone number.'**
  String get userExists;

  /// No description provided for @userApprovedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'User approved successfully'**
  String get userApprovedSuccessfully;

  /// No description provided for @pleaseEnterReason.
  ///
  /// In en, this message translates to:
  /// **'Please enter a reason'**
  String get pleaseEnterReason;

  /// No description provided for @userRejected.
  ///
  /// In en, this message translates to:
  /// **'User Rejected'**
  String get userRejected;

  /// No description provided for @pleaseEnterMessage.
  ///
  /// In en, this message translates to:
  /// **'Please enter a message'**
  String get pleaseEnterMessage;

  /// No description provided for @announcementSentSuccess.
  ///
  /// In en, this message translates to:
  /// **'Announcement sent to all users successfully!'**
  String get announcementSentSuccess;

  /// No description provided for @failedToSendAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Failed to send announcement'**
  String get failedToSendAnnouncement;

  /// No description provided for @pleaseContactSupport.
  ///
  /// In en, this message translates to:
  /// **'Please contact support for more details.'**
  String get pleaseContactSupport;

  /// No description provided for @userBlocked.
  ///
  /// In en, this message translates to:
  /// **'User Blocked'**
  String get userBlocked;

  /// No description provided for @userUnblocked.
  ///
  /// In en, this message translates to:
  /// **'User Unblocked'**
  String get userUnblocked;

  /// No description provided for @profileImageUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile image updated successfully'**
  String get profileImageUpdated;

  /// No description provided for @failedToUpdateImage.
  ///
  /// In en, this message translates to:
  /// **'Failed to update image'**
  String get failedToUpdateImage;

  /// No description provided for @updated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get updated;

  /// No description provided for @failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get failed;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @deleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Delete failed'**
  String get deleteFailed;

  /// No description provided for @orderMarkedAsPickedUp.
  ///
  /// In en, this message translates to:
  /// **'Order marked as Picked Up'**
  String get orderMarkedAsPickedUp;

  /// No description provided for @transporterAssigned.
  ///
  /// In en, this message translates to:
  /// **'Transporter assigned: {name}'**
  String transporterAssigned(String name);

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'{label} copied to clipboard'**
  String copiedToClipboard(String label);

  /// No description provided for @errorPickingImage.
  ///
  /// In en, this message translates to:
  /// **'Error picking image'**
  String get errorPickingImage;

  /// No description provided for @failedToAssign.
  ///
  /// In en, this message translates to:
  /// **'Failed to assign'**
  String get failedToAssign;

  /// No description provided for @noPendingVerifications.
  ///
  /// In en, this message translates to:
  /// **'No pending verifications.'**
  String get noPendingVerifications;

  /// No description provided for @licensePermit.
  ///
  /// In en, this message translates to:
  /// **'License / Permit'**
  String get licensePermit;

  /// No description provided for @rejectUser.
  ///
  /// In en, this message translates to:
  /// **'REJECT USER'**
  String get rejectUser;

  /// No description provided for @approveUser.
  ///
  /// In en, this message translates to:
  /// **'APPROVE USER'**
  String get approveUser;

  /// No description provided for @rejectUserRegistration.
  ///
  /// In en, this message translates to:
  /// **'Reject User Registration'**
  String get rejectUserRegistration;

  /// No description provided for @whyRejectUser.
  ///
  /// In en, this message translates to:
  /// **'Why are you rejecting {name}?'**
  String whyRejectUser(String name);

  /// No description provided for @confirmRejection.
  ///
  /// In en, this message translates to:
  /// **'CONFIRM REJECTION'**
  String get confirmRejection;

  /// No description provided for @markAllAsRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as Read'**
  String get markAllAsRead;

  /// No description provided for @noUsersFound.
  ///
  /// In en, this message translates to:
  /// **'No users found.'**
  String get noUsersFound;

  /// No description provided for @userManagement.
  ///
  /// In en, this message translates to:
  /// **'User Management'**
  String get userManagement;

  /// No description provided for @sendAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Send Announcement'**
  String get sendAnnouncement;

  /// No description provided for @buyerAddressInfo.
  ///
  /// In en, this message translates to:
  /// **'Buyer Address Information'**
  String get buyerAddressInfo;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'CLOSE'**
  String get close;

  /// No description provided for @assignTransporterQuestion.
  ///
  /// In en, this message translates to:
  /// **'Assign {name} to this order?'**
  String assignTransporterQuestion(String name);

  /// No description provided for @requestTransport.
  ///
  /// In en, this message translates to:
  /// **'Request Transport'**
  String get requestTransport;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @toggleTheme.
  ///
  /// In en, this message translates to:
  /// **'Toggle between dark and light themes'**
  String get toggleTheme;

  /// No description provided for @paymentVerification.
  ///
  /// In en, this message translates to:
  /// **'Payment Verification'**
  String get paymentVerification;

  /// No description provided for @paymentScreenshot.
  ///
  /// In en, this message translates to:
  /// **'Payment Screenshot:'**
  String get paymentScreenshot;

  /// No description provided for @clickToUploadScreenshot.
  ///
  /// In en, this message translates to:
  /// **'Click to upload screenshot'**
  String get clickToUploadScreenshot;

  /// No description provided for @confirmAndPlaceOrder.
  ///
  /// In en, this message translates to:
  /// **'Confirm & Place Order'**
  String get confirmAndPlaceOrder;

  /// No description provided for @deleteEntry.
  ///
  /// In en, this message translates to:
  /// **'Delete Entry'**
  String get deleteEntry;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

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

  /// No description provided for @noOrdersFound.
  ///
  /// In en, this message translates to:
  /// **'No orders found.'**
  String get noOrdersFound;

  /// No description provided for @startLocation.
  ///
  /// In en, this message translates to:
  /// **'Start Location'**
  String get startLocation;

  /// No description provided for @destination.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get destination;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @transporterAssignedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Transporter assigned successfully!'**
  String get transporterAssignedSuccess;

  /// No description provided for @transporter.
  ///
  /// In en, this message translates to:
  /// **'Transporter'**
  String get transporter;

  /// No description provided for @buyer.
  ///
  /// In en, this message translates to:
  /// **'Buyer'**
  String get buyer;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @marketAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Market Analysis'**
  String get marketAnalysis;

  /// No description provided for @announcements.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get announcements;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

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

  /// No description provided for @startLocationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. My Farm, Gondar'**
  String get startLocationHint;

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
  /// **'TRANSPORT REQUEST\nFrom: {start}\nTo: {dest}\nAmount: {amount} {unit}\n\nPlease reply with your price and agreement.'**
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

  /// No description provided for @ourMission.
  ///
  /// In en, this message translates to:
  /// **'Our Mission'**
  String get ourMission;

  /// No description provided for @missionStatement.
  ///
  /// In en, this message translates to:
  /// **'To empower Ethiopian farmers and agribusinesses by providing a digital bridge to fair markets.'**
  String get missionStatement;

  /// No description provided for @selectYourRole.
  ///
  /// In en, this message translates to:
  /// **'Select Your Role'**
  String get selectYourRole;

  /// No description provided for @registerAction.
  ///
  /// In en, this message translates to:
  /// **'register'**
  String get registerAction;

  /// No description provided for @registrationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Please fill in the necessary information'**
  String get registrationSubtitle;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get alreadyHaveAccount;

  /// No description provided for @uploadAction.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get uploadAction;

  /// No description provided for @registrationTitle.
  ///
  /// In en, this message translates to:
  /// **'{roleTitle} Registration'**
  String registrationTitle(String roleTitle);

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @deleteHistory.
  ///
  /// In en, this message translates to:
  /// **'Delete History'**
  String get deleteHistory;

  /// No description provided for @confirmDeleteHistory.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this transaction history for {date}?'**
  String confirmDeleteHistory(String date);

  /// No description provided for @pickUp.
  ///
  /// In en, this message translates to:
  /// **'Pick up'**
  String get pickUp;

  /// No description provided for @transporterDetails.
  ///
  /// In en, this message translates to:
  /// **'Transporter Details'**
  String get transporterDetails;

  /// No description provided for @transporterName.
  ///
  /// In en, this message translates to:
  /// **'Transporter Name'**
  String get transporterName;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @trackTransporter.
  ///
  /// In en, this message translates to:
  /// **'Track Transporter'**
  String get trackTransporter;

  /// No description provided for @errorAssigningTransporter.
  ///
  /// In en, this message translates to:
  /// **'Error assigning transporter'**
  String get errorAssigningTransporter;

  /// No description provided for @transporterAssignedMessage.
  ///
  /// In en, this message translates to:
  /// **'I have assigned a transporter for {product}. They picked up your order and are on the way!\n\nTransporter Details:\nName: {name}\nPhone: {phone}\nPlate Number: {plate}'**
  String transporterAssignedMessage(
    String product,
    String name,
    String phone,
    String plate,
  );

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @orderAction.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get orderAction;

  /// No description provided for @commentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get commentsTitle;

  /// No description provided for @noCommentsYet.
  ///
  /// In en, this message translates to:
  /// **'No comments yet.'**
  String get noCommentsYet;

  /// No description provided for @addCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Add a comment...'**
  String get addCommentHint;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @myFavorites.
  ///
  /// In en, this message translates to:
  /// **'My Favorites'**
  String get myFavorites;

  /// No description provided for @invalidPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid phone number.'**
  String get invalidPhoneNumber;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get invalidEmail;

  /// No description provided for @invalidGmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid Gmail address.'**
  String get invalidGmail;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters long.'**
  String get passwordTooShort;

  /// No description provided for @invalidNameRegion.
  ///
  /// In en, this message translates to:
  /// **'This field should not contain numbers.'**
  String get invalidNameRegion;

  /// No description provided for @minOrderRequired.
  ///
  /// In en, this message translates to:
  /// **'Minimum order is 10 Quintals.'**
  String get minOrderRequired;

  /// No description provided for @searchTransporters.
  ///
  /// In en, this message translates to:
  /// **'Search transporters by name...'**
  String get searchTransporters;

  /// No description provided for @confirmAssignTransporter.
  ///
  /// In en, this message translates to:
  /// **'Confirm Assign Transporter'**
  String get confirmAssignTransporter;

  /// No description provided for @assignOtherTransporter.
  ///
  /// In en, this message translates to:
  /// **'Assign Other Transporter'**
  String get assignOtherTransporter;

  /// No description provided for @confirmPickedUp.
  ///
  /// In en, this message translates to:
  /// **'Confirm Picked Up'**
  String get confirmPickedUp;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phoneLabel;

  /// No description provided for @plateLabel.
  ///
  /// In en, this message translates to:
  /// **'Plate'**
  String get plateLabel;

  /// No description provided for @confirmPickedUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Picked Up'**
  String get confirmPickedUpTitle;

  /// No description provided for @confirmPickedUpMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure the transporter has picked up the order?'**
  String get confirmPickedUpMessage;

  /// No description provided for @pendingStatus.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pendingStatus;

  /// No description provided for @pickedUpStatus.
  ///
  /// In en, this message translates to:
  /// **'Picked Up'**
  String get pickedUpStatus;

  /// No description provided for @unassignedOrders.
  ///
  /// In en, this message translates to:
  /// **'Unassigned Orders'**
  String get unassignedOrders;

  /// No description provided for @requestToPick.
  ///
  /// In en, this message translates to:
  /// **'Request to Pick'**
  String get requestToPick;

  /// No description provided for @requestToPickSuccess.
  ///
  /// In en, this message translates to:
  /// **'Request sent successfully to the seller.'**
  String get requestToPickSuccess;

  /// No description provided for @poweredBy.
  ///
  /// In en, this message translates to:
  /// **'Powered by Ethio Trader Linkage System.'**
  String get poweredBy;

  /// No description provided for @copyrightText.
  ///
  /// In en, this message translates to:
  /// **'© 2025 Ethio Trader Linkage System. All Rights Reserved.'**
  String get copyrightText;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @blockUser.
  ///
  /// In en, this message translates to:
  /// **'Block User'**
  String get blockUser;

  /// No description provided for @blockReason.
  ///
  /// In en, this message translates to:
  /// **'Block Reason'**
  String get blockReason;

  /// No description provided for @searchUsers.
  ///
  /// In en, this message translates to:
  /// **'Search users by name...'**
  String get searchUsers;

  /// No description provided for @sendReport.
  ///
  /// In en, this message translates to:
  /// **'Send Report'**
  String get sendReport;

  /// No description provided for @reportMessage.
  ///
  /// In en, this message translates to:
  /// **'Report Message'**
  String get reportMessage;

  /// No description provided for @typeYourMessage.
  ///
  /// In en, this message translates to:
  /// **'Type your message here...'**
  String get typeYourMessage;

  /// No description provided for @reportSentSuccess.
  ///
  /// In en, this message translates to:
  /// **'Report sent successfully. Thank you for your feedback!'**
  String get reportSentSuccess;

  /// No description provided for @allUsers.
  ///
  /// In en, this message translates to:
  /// **'All Users'**
  String get allUsers;

  /// No description provided for @blockedStatus.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get blockedStatus;

  /// No description provided for @reasonForBlocking.
  ///
  /// In en, this message translates to:
  /// **'Please specify the reason for blocking this user.'**
  String get reasonForBlocking;

  /// No description provided for @enterReason.
  ///
  /// In en, this message translates to:
  /// **'Enter reason...'**
  String get enterReason;

  /// No description provided for @userReports.
  ///
  /// In en, this message translates to:
  /// **'User Reports'**
  String get userReports;

  /// No description provided for @priceTrend.
  ///
  /// In en, this message translates to:
  /// **'Price Trend'**
  String get priceTrend;

  /// No description provided for @adminPrice.
  ///
  /// In en, this message translates to:
  /// **'Official Price'**
  String get adminPrice;

  /// No description provided for @userPrice.
  ///
  /// In en, this message translates to:
  /// **'Market Price'**
  String get userPrice;

  /// No description provided for @minPrice.
  ///
  /// In en, this message translates to:
  /// **'Min'**
  String get minPrice;

  /// No description provided for @maxPrice.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get maxPrice;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backToHome;

  /// No description provided for @searchByRegionZone.
  ///
  /// In en, this message translates to:
  /// **'Search by region or zone...'**
  String get searchByRegionZone;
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
