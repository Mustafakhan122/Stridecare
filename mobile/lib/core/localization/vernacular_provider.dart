import 'package:flutter/foundation.dart';

enum NerLanguage {
  english,
  assamese,
  bengali,
  manipuri,
  khasi,
  mizo,
  nagamese,
}

class VernacularProvider extends ChangeNotifier {
  NerLanguage _currentLanguage = NerLanguage.english;

  NerLanguage get currentLanguage => _currentLanguage;

  void setLanguage(NerLanguage lang) {
    _currentLanguage = lang;
    notifyListeners();
  }

  static const Map<NerLanguage, Map<String, String>> _translations = {
    NerLanguage.english: {
      'app_title': 'StrideCare NER',
      'walk_test': '5-Meter Gait Walk Test',
      'start_test': 'Start Biometric Walk Test',
      'knee_pain': 'Knee Joint Pain',
      'hip_pain': 'Hip Joint Pain',
      'low_risk': 'Low OA Risk',
      'moderate_risk': 'Moderate OA Risk',
      'high_risk': 'High OA Risk',
      'turmeric_rx': 'Lakadong Turmeric Regimen',
      'exercise_rx': 'Knee Isometric Exercises',
      'voice_logging': 'Tap to Speak Patient Symptoms',
      'aruco_calibrating': 'Calibrating Floor ArUco Marker...',
      'step_instruction': 'Instruct patient to walk at regular speed past the marker',
    },
    NerLanguage.assamese: {
      'app_title': 'ষ্ট্ৰাইডকেয়াৰ',
      'walk_test': '৫-মিটাৰ খোজ কঢ়া পৰীক্ষা',
      'start_test': 'খোজ কঢ়া পৰীক্ষা আৰম্ভ কৰক',
      'knee_pain': 'আঁঠুৰ বিষ',
      'hip_pain': 'কঁকালৰ বিষ',
      'low_risk': 'কম আশংকা',
      'moderate_risk': 'মধ্যমীয়া আশংকা',
      'high_risk': 'উচ্চ আশংকা',
      'turmeric_rx': 'লাকাডং হালধি সেৱন',
      'exercise_rx': 'আঁঠুৰ ব্যায়াম',
      'voice_logging': 'কথা কৈ ৰোগীৰ তথ্য দিয়ক',
      'aruco_calibrating': 'মজিয়াৰ মাৰ্কাৰ চিনাক্ত কৰা হৈছে...',
      'step_instruction': 'ৰোগীক মাৰ্কাৰটো পাৰ হৈ নিয়মীয়া গতিত খোজ কাঢ়িবলৈ কওক',
    },
    NerLanguage.bengali: {
      'app_title': 'স্ট্রাইডকেয়ার',
      'walk_test': '৫-মিটার হাঁটার পরীক্ষা',
      'start_test': 'হাঁটার পরীক্ষা শুরু করুন',
      'knee_pain': 'হাঁটুর ব্যথা',
      'hip_pain': 'কোমরের ব্যথা',
      'low_risk': 'স্বল্প ঝুঁকি',
      'moderate_risk': 'মাঝারি ঝুঁকি',
      'high_risk': 'উচ্চ ঝুঁকি',
      'turmeric_rx': 'লাকাডং হলুদ থেরাপি',
      'exercise_rx': 'হাঁটুর ব্যায়াম নির্দেশিকা',
      'voice_logging': 'কথা বলে লক্ষণ নথিভুক্ত করুন',
      'aruco_calibrating': 'মার্কার পরিমাপ করা হচ্ছে...',
      'step_instruction': 'রোগীকে স্বাভাবিক গতিতে সোজা হেঁটে যেতে বলুন',
    },
    NerLanguage.khasi: {
      'app_title': 'StrideCare Khasi',
      'walk_test': 'Ka Jingthew Iaid 5-Meter',
      'start_test': 'Sdang Ia ka Jingthew',
      'knee_pain': 'Pang Khohsiew',
      'hip_pain': 'Pang Shynrang Syngkai',
      'low_risk': 'Jingsyier Rit',
      'moderate_risk': 'Jingsyier Pdeng',
      'high_risk': 'Jingsyier Khraw',
      'turmeric_rx': 'Shynrai Lakadong',
      'exercise_rx': 'Jingkhih Khohsiew',
      'voice_logging': 'Kren ban thoh ia ki dak jingpang',
      'aruco_calibrating': 'Thew ia u dak ArUco ha madan...',
      'step_instruction': 'Hikai ia u nongpang ban iaid beit ha ka lynti',
    },
    NerLanguage.mizo: {
      'app_title': 'StrideCare Mizo',
      'walk_test': 'Kal Dan Enna 5-Meter',
      'start_test': 'Kal Enna Ṭan Rawh',
      'knee_pain': 'Khup Na',
      'hip_pain': 'Khaver Na',
      'low_risk': 'Hlauhawm Tlem',
      'moderate_risk': 'Hlauhawm Vawng',
      'high_risk': 'Hlauhawm Sang',
      'turmeric_rx': 'Aieng (Lakadong) Damdawi',
      'exercise_rx': 'Khup Sawizawi Dan',
      'voice_logging': 'Ṭawngin damlo dinhmun sawi rawh',
      'aruco_calibrating': 'ArUco chhuat teh mek a ni...',
      'step_instruction': 'Damlo chu ngil takin kal tir rawh',
    },
    NerLanguage.manipuri: {
      'app_title': 'StrideCare Manipuri',
      'walk_test': 'মিটার ৫ খোঙচৎ য়েংশিনবা',
      'start_test': 'খোঙচৎ য়েংশিনবা হৌবা',
      'knee_pain': 'খুক চিবা / চিকপা',
      'hip_pain': 'খোরোক চিকপা',
      'low_risk': 'খুদোংথিবা নেম্বা',
      'moderate_risk': 'খুদোংথিবা য়াওশিনবা',
      'high_risk': 'খুদোংথিবা য়াম্না ৱাংবা',
      'turmeric_rx': 'লাকাডোং য়াইঙং হিদাক',
      'exercise_rx': 'খুকগী এক্সরসাইজ',
      'voice_logging': 'ৱা ঙাংদুনা অনাবগী মতৌ ইশিনবা',
      'aruco_calibrating': 'অরুকো মার্কার লেপচবা...',
      'step_instruction': 'অনাবদুনা খুদম লান্থোক্না চুম্না চৎহনগদবনি',
    },
    NerLanguage.nagamese: {
      'app_title': 'StrideCare Nagamese',
      'walk_test': '5-Meter Rasta Bera Test',
      'start_test': 'Bera Test Shuru Kora',
      'knee_pain': 'Hatu Bikh',
      'hip_pain': 'Komor Bikh',
      'low_risk': 'Kom Risk',
      'moderate_risk': 'Biss Majhe Risk',
      'high_risk': 'Bisi Dangor Risk',
      'turmeric_rx': 'Lakadong Haldi Dawai',
      'exercise_rx': 'Hatu Exercise',
      'voice_logging': 'Kotha koi kene likhibi',
      'aruco_calibrating': 'Marker naap kora ase...',
      'step_instruction': 'Patient ke sidha rasta bera koibi',
    },
  };

  String getText(String key) {
    return _translations[_currentLanguage]?[key] ?? _translations[NerLanguage.english]?[key] ?? key;
  }
}
