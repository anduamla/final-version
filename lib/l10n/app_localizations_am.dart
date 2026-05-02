// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Amharic (`am`).
class AppLocalizationsAm extends AppLocalizations {
  AppLocalizationsAm([String locale = 'am']) : super(locale);

  @override
  String get appName => 'የግብርና ገበያ';

  @override
  String get welcomeMessage => 'ወደ ስርአቱ እንኳን በደህና መጡ';

  @override
  String get welcomeSubMessage =>
      'አርሶ አደሮችን፣ ነጋዴዎችን እና ሸማቾችን በአንድ መድረክ በማገናኘት ላይ።';

  @override
  String get chooseRole => 'የእርስዎን ሚና ይምረጡ';

  @override
  String get chooseRoleSub => 'ገበያውን እንዴት መጠቀም እንደሚፈልጉ ይምረጡ';

  @override
  String get farmerRole => 'አርሶ አደር';

  @override
  String get farmerDesc => 'ምርትዎን ይዘርዝሩ፣ ምርትዎን ያስተዳድሩ እና ገዢዎችን በቀጥታ ያግኙ።';

  @override
  String get registerFarmer => 'አርሶ አደር ሆነው ይመዝገቡ';

  @override
  String get traderRole => 'ነጋዴ';

  @override
  String get traderDesc => 'በጅምላ ምርቶችን ያግኙ፣ ክምችትዎን ያስተዳድሩ እና አውታረ መረብዎን ያሳድጉ።';

  @override
  String get registerTrader => 'ነጋዴ ሆነው ይመዝገቡ';

  @override
  String get consumerRole => 'ሸማች';

  @override
  String get consumerDesc => 'ጥራት ያላቸውን ምርቶች በቀጥታ ከምንጩ በጥሩ ዋጋ ይግዙ።';

  @override
  String get registerConsumer => 'ሸማች ሆነው ይመዝገቡ';

  @override
  String get transporterRole => 'አጓጓዥ';

  @override
  String get transporterDesc => 'የማጓጓዣ አገልግሎቶችን ያቅርቡ እና ስራዎን በብቃት ያስተዳድሩ።';

  @override
  String get registerTransporter => 'አጓጓዥ ሆነው ይመዝገቡ';

  @override
  String get login => 'ግባ';

  @override
  String get loginFailed => 'መግባት አልተቻለም። እባክዎ መረጃዎን ወይም ኢንተርኔትዎን ያረጋግጡ።';

  @override
  String get pleaseLogin => 'እባክዎ ይግቡ';

  @override
  String get ok => 'እሺ';

  @override
  String get noOrdersReceived => 'እስካሁን ምንም ትዕዛዝ አልደረሰም።';

  @override
  String get noOrdersPlaced => 'እስካሁን ምንም ትዕዛዝ አላስቀመጡም።';

  @override
  String buyerLabel(Object name) {
    return 'ገዢ: $name';
  }

  @override
  String sellerLabel(Object name) {
    return 'ሻጭ: $name';
  }

  @override
  String quantityLabel(Object qty, Object unit) {
    return 'መጠን: $qty $unit';
  }

  @override
  String totalPriceLabel(Object price) {
    return 'ጠቅላላ ዋጋ: $price ብር';
  }

  @override
  String get orderConfirmedTitle => 'ትዕዛዝ ተረጋግጧል!';

  @override
  String orderConfirmedMessage(Object product) {
    return 'የ$product ትዕዛዝዎ በተሳካ ሁኔታ ተቀምጧል።';
  }

  @override
  String get invalidQuantity => 'የተሳሳተ መጠን';

  @override
  String transactionFailed(Object error) {
    return 'ክፍያ አልተሳካም: $error';
  }

  @override
  String get negotiateChat => 'መደራደር (ውይይት)';

  @override
  String get confirmOrder => 'ትዕዛዝ አረጋግጥ';

  @override
  String get agreedPrice => 'የተስማሙበት ዋጋ';

  @override
  String get amountToBuy => 'የሚገዛው መጠን';

  @override
  String get negotiateAndBuy => 'ተደራድረው ይግዙ';

  @override
  String get description => 'መግለጫ';

  @override
  String pricePerUnit(Object price, Object unit) {
    return '$price ብር / $unit';
  }

  @override
  String get welcomeBack => 'እንኳን ደህና ተመለሱ';

  @override
  String get enterDetailsAccess => 'ወደ መለያዎ ለመግባት ዝርዝሮችዎን ያስገቡ';

  @override
  String get phoneNumber => 'ስልክ ቁጥር';

  @override
  String get password => 'የይለፍ ቃል';

  @override
  String get dontHaveAccount => 'መለያ የለዎትም? ';

  @override
  String get register => 'ይመዝገቡ';

  @override
  String registerAs(String roleTitle) {
    return 'እንደ $roleTitle ይመዝገቡ';
  }

  @override
  String get personalInfo => 'የግል መረጃ';

  @override
  String get fullName => 'ሙሉ ስም';

  @override
  String get emailOptional => 'ኢሜይል (አማራጭ)';

  @override
  String get locationDetails => 'የአካባቢ መረጃ';

  @override
  String get region => 'ክልል';

  @override
  String get zone => 'ዞን';

  @override
  String get wereda => 'ወረዳ';

  @override
  String get vehicleDetails => 'የተሽከርካሪ ዝርዝሮች';

  @override
  String get carPlateNumber => 'የመኪና ታርጋ ቁጥር';

  @override
  String get verificationDocs => 'የማረጋገጫ ሰነዶች';

  @override
  String get docsRequiredText => 'እነዚህ ሰነዶች ለአስተዳዳሪ ማረጋገጫ ያስፈልጋሉ።';

  @override
  String get digitalId => 'ዲጂታል መታወቂያ';

  @override
  String get landLicense => 'የመሬት ማረጋገጫ / ሊዝ';

  @override
  String get tradeLicense => 'የንግድ ፈቃድ';

  @override
  String get tapToUpload => 'ለመጫን ይጫኑ';

  @override
  String get submitRegistration => 'ምዝገባን ያስገቡ';

  @override
  String get fieldRequired => 'ያስፈልጋል';

  @override
  String get pleaseEnterPassword => 'እባክዎ የይለፍ ቃል ያስገቡ';

  @override
  String get pleaseUploadDigitalId => 'እባክዎ ዲጂታል መታወቂያዎን ይጫኑ';

  @override
  String pleaseUploadLicense(String licenseType) {
    return 'እባክዎ የ$licenseType ፈቃድዎን ይጫኑ';
  }

  @override
  String get dashboard => 'ዳሽቦርድ';

  @override
  String get adminDashboard => 'የአስተዳዳሪ ዳሽቦርድ';

  @override
  String get approvalPending => 'ማረጋገጫ በመጠባበቅ ላይ';

  @override
  String get approvalPendingMessage =>
      'መለያዎ በተሳካ ሁኔታ ተመዝግቧል። አስተዳዳሪ ሰነዶችዎን አጣርቶ አንዴ ካረጋገጠ በኋላ ገበያውን ማግኘት ይችላሉ።';

  @override
  String get refreshStatus => 'ሁኔታውን ያድሱ';

  @override
  String get statusStillPending => 'ሁኔታው አሁንም በሂደት ላይ ነው። እባክዎ ይጠብቁ።';

  @override
  String get home => 'መነሻ';

  @override
  String get myProducts => 'የእኔ ምርቶች';

  @override
  String get messages => 'መልዕክቶች';

  @override
  String get settings => 'ቅንብሮች';

  @override
  String get aboutUs => 'ስለ እኛ';

  @override
  String get contact => 'ያግኙን';

  @override
  String get logout => 'ውጣ';

  @override
  String get searchProducts => 'ምርቶችን ይፈልጉ...';

  @override
  String get availableProducts => 'የሚገኙ ምርቶች';

  @override
  String get buy => 'ግዛ';

  @override
  String get perQuintal => 'በኩንታል';

  @override
  String get myStock => 'የእኔ ክምችት';

  @override
  String get orderedProducts => 'የታዘዙ ምርቶች';

  @override
  String get adminControlPanel => 'የአስተዳዳሪ መቆጣጠሪያ ፓነል';

  @override
  String get userVerification => 'የተጠቃሚ ማረጋገጫ';

  @override
  String get postMarketPrice => 'የገበያ ዋጋን ይለጥፉ';

  @override
  String get systemSettings => 'የስርዓት ቅንብሮች';

  @override
  String get activityLogs => 'የእንቅስቃሴ ምዝግብ ማስታወሻዎች';

  @override
  String get productName => 'የምርት ስም';

  @override
  String get post => 'ለጥፍ';

  @override
  String get dateLabel => 'ቀን';

  @override
  String get recentDayMarketPriceList => 'የቅርብ ጊዜ የገበያ ዋጋ ዝርዝር';

  @override
  String get noProductsFound => 'ምንም ምርት አልተገኘም';

  @override
  String noResultsFoundFor(String query) {
    return 'ለ \"$query\" የሚሆን ውጤት አልተገኘም';
  }

  @override
  String get currentMarketPrices => 'ወቅታዊ የገበያ ዋጋ';

  @override
  String get noMarketDataAvailable => 'ምንም የገበያ መረጃ የለም';

  @override
  String get productNameHeader => 'የምርት ስም';

  @override
  String get regionHeader => 'ክልል';

  @override
  String get zoneHeader => 'ዞን';

  @override
  String get priceHeader => 'ዋጋ';

  @override
  String get viewDigitalId => 'ዲጂታል መታወቂያ ይዩ';

  @override
  String get viewLicense => 'ፈቃድ ይዩ';

  @override
  String get reject => 'ውድቅ ያድርጉ';

  @override
  String get approve => 'ያጽድቁ';

  @override
  String get addRow => 'ረድፍ ይጨምሩ';

  @override
  String get noDataPosted => 'እስካሁን የተለጠፈ መረጃ የለም።';

  @override
  String get connectionFailed => 'ግንኙነት አልተሳካም። እባክዎ ኢንተርኔትዎን ያረጋግጡ።';

  @override
  String get serverError => 'የሰርቨር ስህተት። እባክዎ ትንሽ ቆይተው እንደገና ይሞክሩ።';

  @override
  String get unexpectedError => 'ያልታወቀ ስህተት ተከስቷል።';

  @override
  String get invalidCredentials =>
      'መግባት አልተሳካም። እባክዎ የስልክ ቁጥርዎን እና የይለፍ ቃልዎን ያረጋግጡ።';

  @override
  String get userExists => 'ተጠቃሚው አስቀድሞ አለ። እባክዎ ሌላ የስልክ ቁጥር ይሞክሩ።';

  @override
  String get userApprovedSuccessfully => 'ተጠቃሚው በተሳካ ሁኔታ ጸድቋል';

  @override
  String get pleaseEnterReason => 'እባክዎ ምክንያት ያስገቡ';

  @override
  String get userRejected => 'ተጠቃሚው ውድቅ ተደርጓል';

  @override
  String get pleaseEnterMessage => 'እባክዎ መልዕክት ያስገቡ';

  @override
  String get announcementSentSuccess => 'ማስታወቂያው ለሁሉም ተጠቃሚዎች በተሳካ ሁኔታ ተልኳል!';

  @override
  String get failedToSendAnnouncement => 'ማስታወቂያ መላክ አልተሳካም';

  @override
  String get pleaseContactSupport => 'እባክዎ ለበለጠ መረጃ ድጋፍ ሰጪን ያግኙ።';

  @override
  String get userBlocked => 'ተጠቃሚው ታግዷል';

  @override
  String get userUnblocked => 'ተጠቃሚው ታግዶ ተነስቷል';

  @override
  String get profileImageUpdated => 'የመገለጫ ምስል በተሳካ ሁኔታ ዘምኗል';

  @override
  String get failedToUpdateImage => 'ምስል ማዘመን አልተሳካም';

  @override
  String get updated => 'ተዘምኗል';

  @override
  String get failed => 'አልተሳካም';

  @override
  String get error => 'ስህተት';

  @override
  String get deleteFailed => 'ማጥፋት አልተሳካም';

  @override
  String get orderMarkedAsPickedUp => 'ትዕዛዙ እንደተወሰደ ምልክት ተደርጎበታል';

  @override
  String transporterAssigned(String name) {
    return 'አጓጓዥ ተመድቧል: $name';
  }

  @override
  String copiedToClipboard(String label) {
    return '$label ወደ ቅንጥብ ሰሌዳ ተቀድቷል';
  }

  @override
  String get errorPickingImage => 'ምስል በመምረጥ ላይ ስህተት';

  @override
  String get failedToAssign => 'መመደብ አልተሳካም';

  @override
  String get noPendingVerifications => 'ምንም በመጠባበቅ ላይ ያለ ማረጋገጫ የለም።';

  @override
  String get licensePermit => 'ፈቃድ / ማረጋገጫ';

  @override
  String get rejectUser => 'ተጠቃሚን ውድቅ አድርግ';

  @override
  String get approveUser => 'ተጠቃሚን አጽድቅ';

  @override
  String get rejectUserRegistration => 'የተጠቃሚ ምዝገባን ውድቅ አድርግ';

  @override
  String whyRejectUser(String name) {
    return '$nameን ለምን ውድቅ ያደርጋሉ?';
  }

  @override
  String get confirmRejection => 'ውድቅ ማድረጉን አረጋግጥ';

  @override
  String get markAllAsRead => 'ሁሉንም እንደተነበበ ምልክት አድርግ';

  @override
  String get noUsersFound => 'ምንም ተጠቃሚዎች አልተገኙም።';

  @override
  String get userManagement => 'የተጠቃሚ አስተዳደር';

  @override
  String get sendAnnouncement => 'ማስታወቂያ ላክ';

  @override
  String get buyerAddressInfo => 'የገዢ አድራሻ መረጃ';

  @override
  String get close => 'ዝጋ';

  @override
  String assignTransporterQuestion(String name) {
    return '$nameን ለዚህ ትዕዛዝ ይመድቡ?';
  }

  @override
  String get requestTransport => 'ትራንስፖርት ይጠይቁ';

  @override
  String get editProfile => 'መገለጫን ያርትዑ';

  @override
  String get save => 'አስቀምጥ';

  @override
  String get changePassword => 'የይለፍ ቃል ቀይር';

  @override
  String get change => 'ቀይር';

  @override
  String get toggleTheme => 'በጨለማ እና በብርሃን ገጽታዎች መካከል ይቀያይሩ';

  @override
  String get paymentVerification => 'የክፍያ ማረጋገጫ';

  @override
  String get paymentScreenshot => 'የክፍያ ቅጽበታዊ ገጽ እይታ:';

  @override
  String get clickToUploadScreenshot => 'ቅጽበታዊ ገጽ እይታን ለመጫን ጠቅ ያድርጉ';

  @override
  String get confirmAndPlaceOrder => 'ያረጋግጡ እና ትዕዛዝ ያስገቡ';

  @override
  String get deleteEntry => 'ግቤትን አጥፋ';

  @override
  String get delete => 'አጥፋ';

  @override
  String get pleaseFillFields => 'እባክዎን ሁሉንም አስፈላጊ ቦታዎችን ይሙሉ';

  @override
  String get addNewProduct => 'አዲስ ምርት ይጨምሩ';

  @override
  String get category => 'ምድብ';

  @override
  String get price => 'ዋጋ';

  @override
  String get quantity => 'መጠን';

  @override
  String get unit => 'መለኪያ';

  @override
  String get addProductButton => 'ምርት ይጨምሩ';

  @override
  String get productAddedSuccess => 'ምርቱ በተሳካ ሁኔታ ተጨምሯል!';

  @override
  String get pleaseEnterName => 'እባክዎ ስም ያስገቡ';

  @override
  String get addProductPhoto => 'የምርት ፎቶ ይጨምሩ';

  @override
  String get noMessagesYet => 'እስካሁን ምንም መልዕክት የለም። ውይይት ይጀምሩ!';

  @override
  String get completeDeal => 'ስምምነቱን ያጠናቅቁ';

  @override
  String get confirmFinalDeal => 'የመጨረሻውን ስምምነት ያረጋግጡ';

  @override
  String get finalAgreedPrice => 'የመጨረሻ የተስማሙበት ዋጋ (ብር)';

  @override
  String get totalLabel => 'ጠቅላላ';

  @override
  String dealConfirmed(Object product, Object qty, Object total, Object unit) {
    return 'ስምምነት ተረጋግጧል: $product ($qty $unit) በ $total ብር';
  }

  @override
  String get typeMessage => 'መልዕክት ይጻፉ...';

  @override
  String get orderConfirmedStock => 'ትዕዛዝ ተረጋግጧል እና ክምችት ተዘምኗል!';

  @override
  String get pleaseEnterPrice => 'እባክዎ ዋጋ ያስገቡ';

  @override
  String get pleaseEnterQuantity => 'እባክዎ መጠን ያስገቡ';

  @override
  String get cancel => 'ሰርዝ';

  @override
  String get products => 'ምርቶች';

  @override
  String get orders => 'ትዕዛዞች';

  @override
  String get transport => 'ትራንስፖርት';

  @override
  String get transportRequests => 'የመጓጓዣ ጥያቄዎች';

  @override
  String get myOrders => 'የእኔ ትዕዛዞች';

  @override
  String get requestedTransport => 'የተጠየቀ መጓጓዣ';

  @override
  String get online => 'መስመር ላይ';

  @override
  String failedToSend(String error) {
    return 'መላክ አልተቻለም: $error';
  }

  @override
  String get noOrdersFound => 'ምንም ትዕዛዞች አልተገኙም።';

  @override
  String get startLocation => 'መነሻ ቦታ';

  @override
  String get destination => 'መድረሻ ቦታ';

  @override
  String get unknown => 'ያልታወቀ';

  @override
  String get transporterAssignedSuccess => 'ትራንስፖርተር በተሳካ ሁኔታ ተመድቧል!';

  @override
  String get transporter => 'አጓጓዥ';

  @override
  String get buyer => 'ገዢ';

  @override
  String get reports => 'ሪፖርቶች';

  @override
  String get marketAnalysis => 'የገበያ ትንተና';

  @override
  String get announcements => 'ማስታወቂያዎች';

  @override
  String get search => 'ፈልግ';

  @override
  String get noDescription => 'ምንም መግለጫ አልተሰጠም።';

  @override
  String get seller => 'ሻጭ';

  @override
  String get birr => 'ብር';

  @override
  String get grain => 'ጥራጥሬ';

  @override
  String get vegetable => 'አትክልት';

  @override
  String get fruit => 'ፍራፍሬ';

  @override
  String get legume => 'ጥራጥሬ';

  @override
  String get otherCategory => 'ሌላ';

  @override
  String get kg => 'ኪሎ';

  @override
  String get quintal => 'ኩንታል';

  @override
  String get liter => 'ሊትር';

  @override
  String get piece => 'ፍሬ';

  @override
  String requestTransporter(String name) {
    return 'የመጓጓዣ ጥያቄ ለ $name';
  }

  @override
  String get startLocationHint => 'ለምሳሌ፦ እኔ እርሻ፣ ጎንደር';

  @override
  String get destinationHint => 'ለምሳሌ፦ አዲስ አበባ ገበያ';

  @override
  String get pleaseFillAllFields => 'እባክዎ ሁሉንም መስኮች ይሙሉ';

  @override
  String get sendRequest => 'ጥያቄ ይላኩ';

  @override
  String transportRequestMessage(
    String start,
    String dest,
    String amount,
    String unit,
  ) {
    return 'የመጓጓዣ ጥያቄ\nከመነሻ: $start\nወደ መድረሻ: $dest\nመጠን: $amount $unit\n\nእባክዎ ዋጋዎን እና ስምምነትዎን ይመልሱ።';
  }

  @override
  String get transactionHistory => 'የግብይት ታሪክ';

  @override
  String get noTransactionsFound => 'ምንም ግብይት አልተገኘም።';

  @override
  String get totalBought => 'የተገዛበት ጠቅላላ';

  @override
  String get totalSold => 'የተሸጠበት ጠቅላላ';

  @override
  String get ourMission => 'ተልእኳችን';

  @override
  String get missionStatement =>
      'የኢትዮጵያን አርሶ አደሮች እና የግብርና ንግዶችን ፍትሃዊ ገበያ ጋር በማገናኘት ማብቃት።';

  @override
  String get selectYourRole => 'የእርስዎን ሚና ይምረጡ';

  @override
  String get registerAction => 'ይመዝገቡ';

  @override
  String get registrationSubtitle => 'አስፈላጊ መረጃዎችን እባክዎ ይሙሉ';

  @override
  String get alreadyHaveAccount => 'አስቀድሞ መለያ ካሎት ';

  @override
  String get uploadAction => 'ጫን';

  @override
  String registrationTitle(String roleTitle) {
    return 'የ$roleTitle መመዝገቢያ';
  }

  @override
  String get back => 'ተመለስ';

  @override
  String get deleteHistory => 'የግብይት ታሪክ አጥፋ';

  @override
  String confirmDeleteHistory(String date) {
    return 'ይህንን የ$date የግብይት ታሪክ ለማጥፋት እርግጠኛ ነዎት?';
  }

  @override
  String get pickUp => 'አንሳ';

  @override
  String get transporterDetails => 'የአጓጓዥ መረጃ';

  @override
  String get transporterName => 'የአጓጓዥ ስም';

  @override
  String get send => 'ላክ';

  @override
  String get trackTransporter => 'መጓጓዣን ተከታተል';

  @override
  String get errorAssigningTransporter => 'መጓጓዣን በመመደብ ላይ ስህተት ተከስቷል';

  @override
  String transporterAssignedMessage(
    String product,
    String name,
    String phone,
    String plate,
  ) {
    return 'ለ$product መጓጓዣ መድቤያለሁ። እቃውን ተቀብለው በመንገድ ላይ ናቸው!\n\nየአጓጓዥ መረጃ:\nስም: $name\nስልክ: $phone\nየሰሌዳ ቁጥር: $plate';
  }

  @override
  String get forgotPassword => 'የይለፍ ቃል ረስተዋል?';

  @override
  String get orderAction => 'ትዕዛዝ';

  @override
  String get commentsTitle => 'አስተያየቶች';

  @override
  String get noCommentsYet => 'እስካሁን ምንም አስተያየት የለም።';

  @override
  String get addCommentHint => 'አስተያየት ይጨምሩ...';

  @override
  String get favorites => 'ተወዳጆች';

  @override
  String get myFavorites => 'የእኔ ተወዳጆች';

  @override
  String get invalidPhoneNumber => 'እባክዎን ትክክለኛ የስልክ ቁጥር ያስገቡ።';

  @override
  String get invalidEmail => 'እባክዎን ትክክለኛ የኢሜይል አድራሻ ያስገቡ።';

  @override
  String get invalidGmail =>
      'እባክዎን ትክክለኛ የጂሜይል አድራሻ ያስገቡ (ለምሳሌ user@gmail.com)።';

  @override
  String get passwordTooShort => 'የይለፍ ቃል ቢያንስ 6 ቁምፊዎች መሆን አለበት።';

  @override
  String get invalidNameRegion => 'ይህ መስክ ቁጥሮችን መያዝ የለበትም።';

  @override
  String get minOrderRequired => 'ቢያንስ 10 ኩንታል ማዘዝ አለብዎት።';

  @override
  String get searchTransporters => 'አጓጓዦችን በስም ይፈልጉ...';

  @override
  String get confirmAssignTransporter => 'አጓጓዥ መድብ';

  @override
  String get assignOtherTransporter => 'ሌላ አጓጓዥ መድብ';

  @override
  String get confirmPickedUp => 'ተረክቧል አረጋግጥ';

  @override
  String get nameLabel => 'ስም';

  @override
  String get phoneLabel => 'ስልክ';

  @override
  String get plateLabel => 'ሰሌዳ';

  @override
  String get confirmPickedUpTitle => 'ተረክቧል አረጋግጥ';

  @override
  String get confirmPickedUpMessage => 'አጓጓዡ እቃውን መረከቡን እርግጠኛ ነዎት?';

  @override
  String get pendingStatus => 'በመጠባበቅ ላይ';

  @override
  String get pickedUpStatus => 'ተወስዷል';

  @override
  String get unassignedOrders => 'ያልተመደቡ ትዕዛዞች';

  @override
  String get requestToPick => 'መልበሻ ጠይቅ';

  @override
  String get requestToPickSuccess => 'ጥያቄው በተሳካ ሁኔታ ለሻጩ ተልኳል።';

  @override
  String get poweredBy => 'በኢትዮጵያ ነጋዴዎች ትስስር ሲስተም የተዘጋጀ።';

  @override
  String get copyrightText =>
      '© 2025 የኢትዮጵያ ነጋዴዎች ትስስር ሲስተም። መብቱ በህግ የተጠበቀ ነው።';

  @override
  String get confirmPassword => 'የይለፍ ቃል አረጋግጥ';

  @override
  String get passwordsDoNotMatch => 'የይለፍ ቃሎች አይዛመዱም';

  @override
  String get blockUser => 'ተጠቃሚን አግድ';

  @override
  String get blockReason => 'የእገዳ ምክንያት';

  @override
  String get searchUsers => 'ተጠቃሚዎችን በስም ፈልግ...';

  @override
  String get sendReport => 'ሪፖርት ላክ';

  @override
  String get reportMessage => 'የሪፖርት መልዕክት';

  @override
  String get typeYourMessage => 'መልዕክትዎን እዚህ ይጻፉ...';

  @override
  String get reportSentSuccess => 'ሪፖርት ተልኳል። ለአስተያየትዎ እናመሰግናለን!';

  @override
  String get allUsers => 'ሁሉም ተጠቃሚዎች';

  @override
  String get blockedStatus => 'የታገደ';

  @override
  String get reasonForBlocking => 'እባክዎ የዚህን ተጠቃሚ የመታገጃ ምክንያት ይጥቀሱ።';

  @override
  String get enterReason => 'ምክንያቱን ያስገቡ...';

  @override
  String get userReports => 'የተጠቃሚዎች ሪፖርት';

  @override
  String get priceTrend => 'የዋጋ አዝማሚያ';

  @override
  String get adminPrice => 'ኦፊሴላዊ ዋጋ';

  @override
  String get userPrice => 'የገበያ ዋጋ';

  @override
  String get minPrice => 'ዝቅተኛ';

  @override
  String get maxPrice => 'ከፍተኛ';

  @override
  String get backToHome => 'ወደ ዋናው ተመለስ';

  @override
  String get searchByRegionZone => 'በክልል ወይም በዞን ይፈልጉ...';
}
