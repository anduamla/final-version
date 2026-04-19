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
  String get errorPrefix => 'ስህተት';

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
  String get startLocation => 'መነሻ ቦታ';

  @override
  String get startLocationHint => 'ለምሳሌ፦ እኔ እርሻ፣ ጎንደር';

  @override
  String get destination => 'መድረሻ ቦታ';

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
    return '🚛 *የመጓጓዣ ጥያቄ*\n📍 ከመነሻ: $start\n🏁 ወደ መድረሻ: $dest\n📦 መጠን: $amount $unit\n\nእባክዎ ዋጋዎን እና ስምምነትዎን ይመልሱ።';
  }

  @override
  String get transactionHistory => 'የግብይት ታሪክ';

  @override
  String get noTransactionsFound => 'ምንም ግብይት አልተገኘም።';

  @override
  String get totalBought => 'የተገዛበት ጠቅላላ';

  @override
  String get totalSold => 'የተሸጠበት ጠቅላላ';
}
