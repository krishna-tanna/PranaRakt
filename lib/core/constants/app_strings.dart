/// Localization-ready strings supporting English, Hindi, and Gujarati.
/// Note: Core UI labels and safety banners are localized; domain records and
/// simulated institutional forms remain clearly labeled in this frontend prototype.
enum AppLanguage {
  en('English', 'EN'),
  hi('हिन्दी (Hindi)', 'HI'),
  gu('ગુજરાતી (Gujarati)', 'GU');

  const AppLanguage(this.displayName, this.code);
  final String displayName;
  final String code;
}

class AppStrings {
  AppStrings._();

  static const String medicalSafetyBanner =
      'PRANARAKT is a coordination platform only. Donor acceptance indicates willingness to be contacted—never medical clearance or confirmed donation. Final screening, cross-matching, eligibility, and blood release belong exclusively to licensed blood centres and authorized medical officers.';

  static const String whatsappPrivacyRule =
      'Privacy Rule: Sensitive screening results or diagnoses are never sent in ordinary WhatsApp messages or lock-screen previews.';

  static const String demoAuthBanner =
      'Simulated Demo Mode: Authentication, OTP verification, matching, and WhatsApp alerts run locally with mock Gujarat data.';

  static const Map<AppLanguage, Map<String, String>> _localized = {
    AppLanguage.en: {
      'appName': 'PRANARAKT',
      'tagline': 'Emergency Blood Donor Matching & Coordination',
      'sosTitle': 'Emergency SOS',
      'sosSubtitle': 'Alert nearby consenting compatible donors immediately',
      'createRequest': 'Create Blood Request',
      'nearbyDonors': 'Nearby Donors',
      'nearbyHospitals': 'Nearby Hospitals & Blood Banks',
      'upcomingCamps': 'Upcoming Blood Camps',
      'whatsappCentre': 'WhatsApp Communication Centre',
      'notifications': 'Notifications',
      'available': 'Available to Donate',
      'unavailable': 'Currently Unavailable',
      'acceptContact': 'Accept (Willing to Contact)',
      'decline': 'Decline',
      'settings': 'Settings',
      'language': 'Language',
      'darkMode': 'Dark Appearance',
      'logout': 'Log Out',
      'switchDemoRole': 'Switch Demo Role',
    },
    AppLanguage.hi: {
      'appName': 'प्राणरक्त (PRANARAKT)',
      'tagline': 'आपातकालीन रक्तदाता समन्वय मंच',
      'sosTitle': 'आपातकालीन SOS',
      'sosSubtitle': 'नजदीकी सहमति प्राप्त दाताओं को तुरंत सूचित करें',
      'createRequest': 'रक्त अनुरोध बनाएं',
      'nearbyDonors': 'नजदीकी दाता',
      'nearbyHospitals': 'नजदीकी अस्पताल एवं ब्लड बैंक',
      'upcomingCamps': 'आगामी रक्तदान शिविर',
      'whatsappCentre': 'व्हाट्सएप संचार केंद्र',
      'notifications': 'सूचनाएं',
      'available': 'रक्तदान के लिए उपलब्ध',
      'unavailable': 'वर्तमान में अनुपलब्ध',
      'acceptContact': 'स्वीकार करें (संपर्क के लिए सहमत)',
      'decline': 'अस्वीकार करें',
      'settings': 'सेटिंग्स',
      'language': 'भाषा (Language)',
      'darkMode': 'डार्क मोड',
      'logout': 'लॉग आउट',
      'switchDemoRole': 'डेमो भूमिका बदलें',
    },
    AppLanguage.gu: {
      'appName': 'પ્રાણરક્ત (PRANARAKT)',
      'tagline': 'તાત્કાલિક રક્તદાતા સંકલન પ્લેટફોર્મ',
      'sosTitle': 'તાત્કાલિક SOS',
      'sosSubtitle': 'નજીકના સંમત રક્તદાતાઓને તરત જાણ કરો',
      'createRequest': 'રક્ત વિનંતી બનાવો',
      'nearbyDonors': 'નજીકના દાતાઓ',
      'nearbyHospitals': 'નજીકની હોસ્પિટલો અને બ્લડ બેંક',
      'upcomingCamps': 'આગામી રક્તદાન કેમ્પ',
      'whatsappCentre': 'વોટ્સએપ કોમ્યુનિકેશન સેન્ટર',
      'notifications': 'સૂચનાઓ',
      'available': 'રક્તદાન માટે ઉપલબ્ધ',
      'unavailable': 'હાલમાં અનુપલબ્ધ',
      'acceptContact': 'સ્વીકારો (સંપર્ક માટે સંમત)',
      'decline': 'નકારો',
      'settings': 'સેટિંગ્સ',
      'language': 'ભાષા (Language)',
      'darkMode': 'ડાર્ક મોડ',
      'logout': 'લોગ આઉટ',
      'switchDemoRole': 'ડેમો રોલ બદલો',
    },
  };

  static String t(AppLanguage lang, String key) {
    return _localized[lang]?[key] ?? _localized[AppLanguage.en]![key] ?? key;
  }
}
