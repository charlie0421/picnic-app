// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get blue_check_title => 'ব্লু চেক';

  @override
  String get blue_check_phone_status => 'ফোন নম্বর যাচাই';

  @override
  String get blue_check_phone_complete => 'যাচাই সম্পন্ন';

  @override
  String get blue_check_phone_incomplete => 'যাচাই হয়নি';

  @override
  String get blue_check_bonus_status => 'কেনাকাটার বোনাস';

  @override
  String get blue_check_bonus_eligible => 'যোগ্য';

  @override
  String get blue_check_bonus_ineligible => 'যোগ্য নয়';

  @override
  String get blue_check_bonus_setup_needed => 'প্রোফাইলের তথ্য প্রয়োজন';

  @override
  String get blue_check_start_verification => 'ফোন নম্বর যাচাই করুন';

  @override
  String get blue_check_enter_profile => 'প্রোফাইলের তথ্য দিন';

  @override
  String get blue_check_verified => 'ফোন নম্বর যাচাই হয়েছে';

  @override
  String get blue_check_benefit_setup =>
      'সুবিধার জন্য প্রোফাইলের অসম্পূর্ণ তথ্য পূরণ করুন। যাচাইকৃত ব্যাজ ও সুবিধা পাওয়ার যোগ্যতা আলাদাভাবে নির্ধারিত হয়।';

  @override
  String get blue_check_privacy =>
      'যাচাইয়ের SMS পাঠাতে এবং অপব্যবহার ঠেকাতে আপনার ফোন নম্বর ব্যবহার করি।';

  @override
  String get blue_check_region => 'দেশ / অঞ্চল';

  @override
  String get blue_check_phone => 'ফোন নম্বর';

  @override
  String get blue_check_code => 'যাচাইকরণ কোড (৪–১০ অঙ্ক)';

  @override
  String get blue_check_send => 'কোড পাঠান';

  @override
  String get blue_check_confirm => 'কোড যাচাই করুন';

  @override
  String get blue_check_resend => 'আবার কোড পাঠান';

  @override
  String get blue_check_restart => 'আবার শুরু / নম্বর পরিবর্তন';

  @override
  String get blue_check_save => 'প্রোফাইলের তথ্য সংরক্ষণ';

  @override
  String blue_check_expires(int seconds) {
    return 'কোডের মেয়াদ শেষ হবে $seconds সেকেন্ডে';
  }

  @override
  String blue_check_wait(int seconds) {
    return '$seconds সেকেন্ড পরে আবার শুরু বা পাঠাতে পারবেন';
  }

  @override
  String get blue_check_error_input => 'তথ্য যাচাই করে আবার চেষ্টা করুন।';

  @override
  String get blue_check_error_region => 'সমর্থিত দেশ বা অঞ্চল বেছে নিন।';

  @override
  String get blue_check_error_network =>
      'নেটওয়ার্ক যাচাই করা যায়নি। সংযোগ পরীক্ষা করে আবার চেষ্টা করুন।';

  @override
  String get blue_check_error_disabled =>
      'এখন ফোন যাচাই করা যাচ্ছে না। পরে চেষ্টা করুন।';

  @override
  String get blue_check_error_conflict =>
      'আগের অনুরোধের সঙ্গে দ্বন্দ্ব হয়েছে। অপেক্ষার সময় শেষে আবার শুরু করুন।';

  @override
  String get blue_check_error_pending =>
      'SMS অনুরোধ প্রক্রিয়াধীন। একই অনুরোধ পরীক্ষা করতে আবার চেষ্টা করুন।';

  @override
  String get blue_check_error_expired =>
      'কোডের মেয়াদ শেষ। নতুন কোড পেতে আবার শুরু করুন।';

  @override
  String get blue_check_error_code =>
      'কোড ভুল। SMS পরীক্ষা করে আবার চেষ্টা করুন।';

  @override
  String get blue_check_error_limited =>
      'অনেকবার চেষ্টা করা হয়েছে। আবার চেষ্টা করার আগে অপেক্ষা করুন।';

  @override
  String get blue_check_error_phone_in_use =>
      'এই নম্বরটি ইতিমধ্যে যাচাই করা হয়েছে। অন্য একটি মোবাইল নম্বর ব্যবহার করুন।';

  @override
  String get blue_check_change_number => 'অন্য নম্বর দিয়ে যাচাই করুন';

  @override
  String get blue_check_error_unavailable =>
      'ফল নিশ্চিত করা যায়নি। একই অনুরোধ আবার চেষ্টা করুন অথবা অপেক্ষার সময় শেষে আবার শুরু করুন।';

  @override
  String get achieve => 'Achieved';

  @override
  String get ads_available_time =>
      'বিজ্ঞাপনগুলি দেখার জন্য পরবর্তী উপলভ্য সময়';

  @override
  String get anonymous => 'Anonymous';

  @override
  String get anonymous_mode => 'বেনাম মোড';

  @override
  String get block_user_label => 'ব্যবহারকারীদের অবরুদ্ধ করা';

  @override
  String get button_cancel => 'Cancel';

  @override
  String get button_complete => 'Done';

  @override
  String get button_login => 'Sign in';

  @override
  String get button_ok => 'Confirm';

  @override
  String get comments => 'Comments';

  @override
  String get common_all => 'All';

  @override
  String get common_fail => 'Failed';

  @override
  String get common_retry_label => 'আবার চেষ্টা করুন';

  @override
  String get common_success => 'Success';

  @override
  String get common_text_no_data => 'কোনও ডেটা পাওয়া যায় না।';

  @override
  String get common_text_no_search_result =>
      'কোনও অনুসন্ধানের ফলাফল পাওয়া যায় নি।';

  @override
  String get common_text_search_error => 'অনুসন্ধানের সময় একটি ত্রুটি ঘটেছে।';

  @override
  String get common_text_search_recent_label => 'সাম্প্রতিক অনুসন্ধান';

  @override
  String get common_text_search_result_label => 'অনুসন্ধান ফলাফল';

  @override
  String get goonghap_activities_title => 'প্রস্তাবিত ক্রিয়াকলাপ';

  @override
  String get goonghap_artist_no_birthdate =>
      'এই আর্টিস্টের জন্ম তারিখ তথ্য না থাকায় সামঞ্জস্য দেখা সম্ভব নয়।';

  @override
  String get goonghap_agree_checkbox =>
      'আমি আমার প্রোফাইলে আমার লিঙ্গ এবং জন্মদিনের তথ্য সংরক্ষণ করতে সম্মত।';

  @override
  String get goonghap_analyze_start => 'Goong-Hap বিশ্লেষণ শুরু করুন';

  @override
  String get goonghap_analyzing => 'সামঞ্জস্য বিশ্লেষণ।';

  @override
  String get goonghap_analyzing_prepare => 'Preparing';

  @override
  String get goonghap_birthday => 'জন্মের তারিখ';

  @override
  String get goonghap_birthtime => 'জন্ম সময়';

  @override
  String get goonghap_couple_style => 'দম্পতি শৈলী';

  @override
  String get goonghap_duplicate_data_title =>
      'ইতিমধ্যে বিদ্যমান Goong-Hap ডেটা';

  @override
  String get goonghap_gender => 'Gender';

  @override
  String get goonghap_gender_female => 'Female';

  @override
  String get goonghap_gender_male => 'Male';

  @override
  String get goonghap_idol_style => 'প্রতিমা শৈলী';

  @override
  String get goonghap_new => 'নতুন গং-হ্যাপ দেখুন';

  @override
  String get goonghap_page_title => 'Goong-Hap';

  @override
  String get goonghap_purchase_confirm_message =>
      'গং-হ্যাপের ফলাফলগুলি পরীক্ষা করতে 100 স্টার ক্যান্ডি ব্যবহার করুন।';

  @override
  String get goonghap_remain_star_candy => 'অবশিষ্ট তারকা ক্যান্ডি';

  @override
  String get goonghap_result_not_found => 'এটি গং-হ্যাপ নয় 😔';

  @override
  String get goonghap_share_hashtag => '#পিকনিক #피크닠 #아이돌궁합 #GONGHAP #피크닠궁합';

  @override
  String goonghap_share_message(String artistName) {
    return '$artistName এর সাথে আমার চকচকে রসায়ন Goong-Hap কত শতাংশ? আমার হৃদয় দৌড়!';
  }

  @override
  String get goonghap_snackbar_error => 'একটি ত্রুটি ঘটেছে।';

  @override
  String get goonghap_snackbar_need_gender => 'একটি লিঙ্গ নির্বাচন করুন।';

  @override
  String get goonghap_snackbar_start => 'সামঞ্জস্য বিশ্লেষণ শুরু করুন।';

  @override
  String get goonghap_style_title => 'Goong-Hap শৈলী';

  @override
  String get goonghap_time_slot1 => 'ইঁদুরের ঘন্টা|(23:00-01:00)|🐀';

  @override
  String get goonghap_time_slot10 => 'মোরগের সময়|(17:00-19:00)|🐔';

  @override
  String get goonghap_time_slot11 => 'কুকুরের ঘন্টা|(19:00-21:00)|🐕';

  @override
  String get goonghap_time_slot12 => 'শুয়োরের সময়|(21:00-23:00)|🐖';

  @override
  String get goonghap_time_slot2 => 'ষাঁড়ের ঘন্টা|(01:00-03:00)|🐂';

  @override
  String get goonghap_time_slot3 => 'বাঘের ঘন্টা|(03:00-05:00)|🐅';

  @override
  String get goonghap_time_slot4 => 'খরগোশের সময়|(05:00-07:00)|🐇';

  @override
  String get goonghap_time_slot5 => 'ড্রাগনের সময়|(07:00-09:00)|🐉';

  @override
  String get goonghap_time_slot6 => 'সাপের সময়|(09:00-11:00)|🐍';

  @override
  String get goonghap_time_slot7 => 'ঘোড়ার ঘন্টা|(11:00-13:00)|🐎';

  @override
  String get goonghap_time_slot8 => 'ভেড়ার ঘন্টা|(13:00-15:00)|🐑';

  @override
  String get goonghap_time_slot9 => 'বানরের সময়|(15:00-17:00)|🐒';

  @override
  String get goonghap_tips_title => 'Goong-Hapর টিপস';

  @override
  String get goonghap_user_style => 'ব্যবহারকারী শৈলী';

  @override
  String get goonghap_waiting_message => 'দয়া করে এক মুহুর্ত অপেক্ষা করুন।';

  @override
  String get goonghap_warning_exit =>
      'আপনি যদি স্ক্রিনটি ছেড়ে যান তবে আপনাকে আবার বিশ্লেষণ করতে হবে।';

  @override
  String get dialog_button_cancel => 'Cancel';

  @override
  String get dialog_button_ok => 'Confirm';

  @override
  String get dialog_caution => '🚫 Caution 🚫';

  @override
  String get dialog_content_ads_exhausted =>
      'সমস্ত বিজ্ঞাপন ক্লান্ত হয়ে গেছে। পরের বার আবার চেষ্টা করুন।';

  @override
  String get dialog_content_login_required => 'লগইন প্রয়োজন';

  @override
  String get dialog_message_can_resignup =>
      'আপনি এখনই আপনার সদস্যপদ বাতিল করলে আবার যোগদান করতে পারবেন?';

  @override
  String get dialog_message_purchase_failed =>
      'আপনার ক্রয়ের সাথে একটি ত্রুটি ছিল, দয়া করে পরে আবার চেষ্টা করুন।';

  @override
  String get dialog_message_purchase_success =>
      'আপনার ক্রয় সফলভাবে সম্পন্ন হয়েছে।';

  @override
  String get dialog_title_ads_exhausted => 'সমস্ত বিজ্ঞাপন ক্লান্ত';

  @override
  String get dialog_title_vote_fail => 'ভোটদান ব্যর্থ';

  @override
  String get dialog_will_delete_star_candy => 'স্টার ক্যান্ডি মুছে ফেলা হবে';

  @override
  String get dialog_withdraw_message =>
      'আপনি যদি আপনার সদস্যতা বাতিল করেন তবে পিকনিকের উপর আপনার তারকা ক্যান্ডি এবং অ্যাকাউন্টের তথ্য অবিলম্বে মুছে ফেলা হবে এবং আপনি আবার যোগদানের সময় আপনার বিদ্যমান তথ্য এবং ডেটা পুনরুদ্ধার করা হবে না।';

  @override
  String get dialog_withdraw_title => 'আপনি কি নিশ্চিত যে আপনি চলে যেতে চান?';

  @override
  String get error_action_failed => 'অপারেশন করার সময় একটি ত্রুটি ঘটেছে।';

  @override
  String get error_content_parse =>
      'সামগ্রীটি পার্স করার সময় একটি ত্রুটি ঘটেছে।';

  @override
  String get error_invalid_data => 'অবৈধ ডেটা।';

  @override
  String get error_network_connection => 'আপনার নেটওয়ার্ক সংযোগ পরীক্ষা করুন।';

  @override
  String get error_request_timeout => 'অনুরোধ সময়সীমা শেষ।';

  @override
  String get error_title => 'Errors';

  @override
  String get error_unknown => 'একটি অজানা ত্রুটি ঘটেছে।';

  @override
  String get faq_category_all => 'All';

  @override
  String get fortune_advice => 'Advice';

  @override
  String get fortune_button_title => 'আমার শিল্পীর ভাগ্য টেলার';

  @override
  String get fortune_career => 'ব্যবসায়ের ভাগ্য';

  @override
  String get fortune_health => 'স্বাস্থ্য ভাগ্য';

  @override
  String get fortune_honor => 'Honor';

  @override
  String get fortune_lack_of_star_candy_message =>
      'পুরষ্কার তারকা ক্যান্ডিস এখানে ব্যবহার করা যাবে না। 😥';

  @override
  String get fortune_lack_of_star_candy_title =>
      'আপনার কাছে পর্যাপ্ত স্টার ক্যান্ডি নেই। দোকানের স্ক্রিনে সরানো।';

  @override
  String get fortune_lucky_color => 'ভাগ্যবান রঙ';

  @override
  String get fortune_lucky_days => 'সপ্তাহের ভাগ্যবান দিনগুলি';

  @override
  String get fortune_lucky_keyword => 'ভাগ্যবান কীওয়ার্ড';

  @override
  String get fortune_lucky_number => 'ভাগ্যবান সংখ্যা';

  @override
  String get fortune_money => 'ভাগ্য বলছি';

  @override
  String get fortune_month1 => 'ভাগ্য জানুয়ারির জন্য';

  @override
  String get fortune_month10 => 'অক্টোবরের জন্য ভাগ্য';

  @override
  String get fortune_month11 => 'নভেম্বরের জন্য ভাগ্য';

  @override
  String get fortune_month12 => 'ডিসেম্বরের জন্য ভাগ্য';

  @override
  String get fortune_month2 => 'ফেব্রুয়ারির জন্য ভাগ্য';

  @override
  String get fortune_month3 => 'মার্চ জন্য ভাগ্য';

  @override
  String get fortune_month4 => 'ভাগ্য এপ্রিলের জন্য';

  @override
  String get fortune_month5 => 'সৌভাগ্য মে জন্য';

  @override
  String get fortune_month6 => 'ভাগ্য জুনের জন্য';

  @override
  String get fortune_month7 => 'জুলাইয়ের জন্য ভাগ্য';

  @override
  String get fortune_month8 => 'আগস্টের জন্য ভাগ্য';

  @override
  String get fortune_month9 => 'ভাগ্য সেপ্টেম্বরের জন্য';

  @override
  String get fortune_monthly => 'মাসিক ভাগ্য';

  @override
  String get fortune_relationship => 'Interpersonal';

  @override
  String get fortune_total_title => 'বিস্তৃত ভাগ্য';

  @override
  String get fortune_with_me => 'আমার সাথে গং-হ্যাপ';

  @override
  String get hint_library_add => 'অ্যালবামের নাম';

  @override
  String get hint_nickname_input => 'দয়া করে একটি ডাক নাম লিখুন।';

  @override
  String get image_save_success => 'চিত্রটি সংরক্ষণ করা হয়েছে।';

  @override
  String get label_ads_exceeded =>
      'আপনি এই বোতামটির জন্য বিজ্ঞাপনগুলি দেখতে পারেন তার সংখ্যা ছাড়িয়ে গেছেন।';

  @override
  String get label_ads_get_star_candy => 'বিজ্ঞাপন থেকে স্টার ক্যান্ডি পান';

  @override
  String get label_ads_get_cotton_candy => 'বিজ্ঞাপন থেকে কটন ক্যান্ডি পান';

  @override
  String free_charge_ads_reward(String reward) {
    return '+কটন ক্যান্ডি $reward অর্জিত';
  }

  @override
  String label_ads_limits(int hourly, int daily) {
    return '$hourly প্রতি ঘন্টা, $daily প্রতিদিন';
  }

  @override
  String label_ads_limit_reached_hourly(int used, int limit) {
    return 'প্রতি ঘণ্টার সীমা পূর্ণ হয়েছে ($used/$limit)';
  }

  @override
  String label_ads_limit_reached_daily(int used, int limit) {
    return 'দৈনিক সীমা পূর্ণ হয়েছে ($used/$limit)';
  }

  @override
  String get label_ads_load_fail =>
      'বিজ্ঞাপন লোড করতে ব্যর্থ। আবার চেষ্টা করুন।';

  @override
  String get label_ads_temporarily_unavailable =>
      'এই বিজ্ঞাপন সাময়িকভাবে অনুপলব্ধ। অনুগ্রহ করে অন্য বিজ্ঞাপন চেষ্টা করুন।';

  @override
  String get label_ads_sdk_init_fail =>
      'এসডিকে সূচনা ব্যর্থ হয়েছে। আবার চেষ্টা করুন।';

  @override
  String get label_ads_show_fail => 'বিজ্ঞাপন দেখাতে ব্যর্থ। আবার চেষ্টা করুন।';

  @override
  String get label_agreement_privacy =>
      'ব্যক্তিগত তথ্য সংগ্রহ এবং ব্যবহারের সম্মতি';

  @override
  String get label_agreement_terms => 'ব্যবহারের শর্তাদি গ্রহণ করুন';

  @override
  String get label_album_add => 'একটি নতুন অ্যালবাম যুক্ত করুন';

  @override
  String get label_article_comment_empty => 'প্রথম মন্তব্য করুন!';

  @override
  String get label_asia_recommendation => 'এশিয়া বাছাই';

  @override
  String get label_bonus => 'Bonuses';

  @override
  String get label_button_agreement => 'Accept';

  @override
  String get label_button_close => 'Close';

  @override
  String get label_button_recharge => 'Charging';

  @override
  String get label_button_view_policy => 'নীতি দেখুন';

  @override
  String get label_button_vote => 'Vote';

  @override
  String get label_celeb_gallery => 'শিল্পী গ্যালারী';

  @override
  String get label_celeb_recommend => 'শিল্পী সুপারিশ';

  @override
  String get label_checkbox_entire_use => 'সম্পূর্ণ ব্যবহার';

  @override
  String get label_draw_image => 'একটি এলোমেলো চিত্র জয়ের সুযোগ';

  @override
  String get label_dropdown_oldest => 'Oldest';

  @override
  String get label_dropdown_recent => 'Newest';

  @override
  String get label_global_recommendation => 'গ্লোবাল পিক';

  @override
  String get label_hint_comment => 'একটি মন্তব্য দিন।';

  @override
  String get label_home_current_vote => 'চলমান ভোট';

  @override
  String get label_input_input => 'Input';

  @override
  String get label_korean_recommendation => 'কোরিয়ান বাছাই';

  @override
  String get label_last_provider => 'Recent';

  @override
  String get label_library_save => 'গ্রন্থাগার সংরক্ষণ করুন';

  @override
  String get label_library_tab_ai_photo => 'AI Photos';

  @override
  String get label_library_tab_library => 'Libraries';

  @override
  String get label_library_tab_pic => 'PIC';

  @override
  String get label_loading_ads => 'Loading ad';

  @override
  String get label_mission_get_star_candy => 'মিশনগুলি থেকে স্টার ক্যান্ডি পান';

  @override
  String get label_mission_get_bonus_star_candy =>
      'মিশন থেকে বোনাস স্টার ক্যান্ডি পান';

  @override
  String free_charge_mission_reward(String reward) {
    return '+বোনাস স্টার ক্যান্ডি $reward অর্জিত';
  }

  @override
  String get label_mission_short => 'Mission';

  @override
  String get label_moveto_celeb_gallery => 'শিল্পী গ্যালারী যান';

  @override
  String get label_mypage_faq => 'FAQ';

  @override
  String get label_mypage_logout => 'লগ আউট';

  @override
  String get label_mypage_my_artist => 'My Artists';

  @override
  String get label_mypage_no_artist => 'No Artist';

  @override
  String get label_mypage_notice => 'Notice';

  @override
  String get label_mypage_notifications => 'বিজ্ঞপ্তি বাক্স';

  @override
  String get label_mypage_picnic_id => 'Picnic ID';

  @override
  String get label_mypage_privacy_policy => 'গোপনীয়তা নীতি';

  @override
  String get label_mypage_setting => 'Settings';

  @override
  String get label_mypage_should_login => 'সাইন ইন করুন';

  @override
  String get label_mypage_terms_of_use => 'ব্যবহারের শর্তাদি';

  @override
  String get label_mypage_vote_history => 'স্টারক্যান্ডি ভোটদানের ইতিহাস';

  @override
  String get label_mypage_withdrawal => 'Withdrawal';

  @override
  String get label_no_celeb => 'আপনার কাছে এখনও কোনও শিল্পী বুকমার্ক নেই!';

  @override
  String get label_pic_chart => 'ছবি চার্ট';

  @override
  String get label_pic_pic_save_gallery => 'গ্যালারী সংরক্ষণ করুন';

  @override
  String get label_read_more_comment => 'আরও মন্তব্য';

  @override
  String get label_reply => 'একটি উত্তর জবাব';

  @override
  String get label_retry => 'Retrying';

  @override
  String get label_setting_alarm => 'Notifications';

  @override
  String get label_setting_appinfo => 'অ্যাপ্লিকেশন তথ্য';

  @override
  String get label_setting_current_version => 'বর্তমান সংস্করণ';

  @override
  String get label_setting_event_alarm => 'ইভেন্ট বিজ্ঞপ্তি';

  @override
  String get label_setting_event_alarm_desc => 'ঘটনা এবং ঘটনা।';

  @override
  String get label_setting_language => 'ভাষা সেটিংস';

  @override
  String get label_setting_push_alarm => 'বিজ্ঞপ্তিগুলি ধাক্কা';

  @override
  String get label_setting_recent_version => 'সর্বশেষ সংস্করণ';

  @override
  String get label_setting_recent_version_up_to_date => 'সর্বশেষ সংস্করণ';

  @override
  String get label_setting_remove_cache => 'ক্যাশে মেমরি মুছুন';

  @override
  String get label_setting_storage => 'স্টোরেজ পরিচালনা করুন';

  @override
  String get label_star_candy_pouch => 'স্টার ক্যান্ডি থলি';

  @override
  String get label_tabbar_vote_active => 'In Progress';

  @override
  String get label_tabbar_vote_end => 'Closed';

  @override
  String label_time_ago_day(int day) {
    return '$day দিন আগে';
  }

  @override
  String label_time_ago_hour(int hour) {
    return '$hour ঘন্টা আগে';
  }

  @override
  String get label_time_ago_right_now => 'ঠিক এক মুহুর্ত আগে';

  @override
  String get label_title_report => 'একটি প্রতিবেদন করুন';

  @override
  String get label_unlimited_rewards => 'সীমাহীন পুরষ্কার';

  @override
  String get label_vote_end => 'জরিপ বন্ধ করুন';

  @override
  String get label_vote_reward_list => 'পুরষ্কার তালিকা';

  @override
  String get label_vote_screen_title => 'Voting';

  @override
  String get label_vote_upcoming => 'ভোটদান শুরু না হওয়া পর্যন্ত';

  @override
  String get label_watch_ads_short => 'Watch';

  @override
  String get lable_my_celeb => 'My Artists';

  @override
  String get message_error_occurred => 'একটি ত্রুটি ঘটেছে।';

  @override
  String get message_noitem_vote_active => 'বর্তমানে কোনও সক্রিয় পোল নেই।';

  @override
  String get message_noitem_vote_end => 'বর্তমানে কোনও বন্ধ পোল নেই।';

  @override
  String get message_noitem_vote_upcoming => 'বর্তমানে আসন্ন কোনও পোল নেই।';

  @override
  String get message_pic_pic_save_fail => 'চিত্র সংরক্ষণ ব্যর্থ হয়েছে।';

  @override
  String get message_pic_pic_save_success => 'চিত্রটি সংরক্ষণ করা হয়েছে।';

  @override
  String get message_store_products_load_failed =>
      'পণ্যের তালিকা লোড করা যায়নি। অনুগ্রহ করে কিছুক্ষণ পরে আবার চেষ্টা করুন।';

  @override
  String get message_vote_is_ended => 'পোল বন্ধ';

  @override
  String get message_vote_is_upcoming => 'এটি একটি আসন্ন ভোট।';

  @override
  String get my_info => 'My Information';

  @override
  String get mypage_setting => 'Settings';

  @override
  String get nav_media => 'Media';

  @override
  String get nickname_validation_error =>
      '20 টি অক্ষর বা তার চেয়ে কম, বিশেষ অক্ষরগুলি বাদ দিয়ে।';

  @override
  String get page_title_mypage => 'My Page';

  @override
  String get page_title_post_write => 'একটি পোস্ট তৈরি করুন';

  @override
  String get page_title_vote_detail => 'Vote';

  @override
  String get popup_label_delete => 'Delete';

  @override
  String get post_anonymous => 'বেনামে পোস্টিং';

  @override
  String get post_board_already_exist => 'ইতিমধ্যে বিদ্যমান একটি বোর্ড।';

  @override
  String get post_board_create_request_complete =>
      'বোর্ড খোলার জন্য আপনার অনুরোধটি সম্পূর্ণ।';

  @override
  String get post_board_create_request_condition =>
      '*প্রতি আইডি প্রতি কেবলমাত্র একটি ছোটখাটো বোর্ড প্রয়োগ করা যেতে পারে।';

  @override
  String get post_board_request_label => 'অনুরোধ খোলা';

  @override
  String get post_comment_action_translate => 'Translation';

  @override
  String get post_comment_content_more => 'More';

  @override
  String get post_comment_delete_confirm =>
      'আপনি কি মন্তব্যটি মুছতে চান তা নিশ্চিত?';

  @override
  String get post_comment_delete_fail => 'মন্তব্য মুছে ফেলা ব্যর্থ।';

  @override
  String get post_comment_deleted_comment => 'এটি একটি মুছে ফেলা মন্তব্য।';

  @override
  String get post_comment_like_processing_fail => 'মত প্রক্রিয়া করতে ব্যর্থ।';

  @override
  String get post_comment_loading_fail => 'মন্তব্য লোড করতে ব্যর্থ।';

  @override
  String get post_comment_register_fail => 'মন্তব্য নিবন্ধকরণ ব্যর্থ।';

  @override
  String get post_comment_registered_comment =>
      'আপনার মন্তব্য নিবন্ধিত হয়েছে।';

  @override
  String get post_comment_reported_comment => 'এটি একটি প্রতিবেদন মন্তব্য।';

  @override
  String get post_comment_translate_fail => 'অনুবাদ ব্যর্থ হয়েছে।';

  @override
  String get post_comment_translated => 'Translated';

  @override
  String get post_comment_write_label => 'একটি মন্তব্য লিখুন';

  @override
  String get post_content_placeholder => 'কিছু লিখুন দয়া করে।';

  @override
  String get post_delete_scrap_confirm => 'আপনি কি স্ক্র্যাপটি মুছতে চান?';

  @override
  String get post_delete_scrap_title => 'একটি স্ক্র্যাপ মুছুন';

  @override
  String get post_flagged => 'অনুপযুক্ত সামগ্রী রয়েছে';

  @override
  String get post_go_to_boards => 'বোর্ডে যান';

  @override
  String get post_header_publish => 'Publishing';

  @override
  String get post_header_temporary_save => 'Drafts';

  @override
  String get post_hint_title => 'একটি শিরোনাম লিখুন দয়া করে।';

  @override
  String get post_hyperlink => 'Hyperlinks';

  @override
  String get post_insert_link => 'লিঙ্কগুলি সন্নিবেশ করা';

  @override
  String get post_minor_board_condition =>
      'দয়া করে কমপক্ষে 5 টি অক্ষরের একটি বিবরণ লিখুন এবং 20 টিরও বেশি অক্ষরের বেশি নেই।';

  @override
  String get post_minor_board_description => 'মাইনর বুলেটিন বোর্ডের বিবরণ';

  @override
  String get post_minor_board_description_input =>
      'আপনার ছোটখাটো বোর্ডের জন্য একটি বিবরণ লিখুন।';

  @override
  String get post_minor_board_name => 'মাইনর বোর্ডের নাম';

  @override
  String get post_minor_board_name_input =>
      'আপনার ছোটখাটো বোর্ডের জন্য একটি নাম লিখুন।';

  @override
  String get post_my_compatibilities => 'আমার সামঞ্জস্য';

  @override
  String get post_my_written_post => 'আমি লিখেছি পোস্ট';

  @override
  String get post_my_written_reply => 'মন্তব্য আমি লিখেছি';

  @override
  String get post_my_written_scrap => 'My Scraps';

  @override
  String get post_no_comment => 'No comments.';

  @override
  String get post_not_found => 'কোনও পোস্ট পাওয়া যায় নি।';

  @override
  String get post_deleted_title => 'মুছে ফেলা পোস্ট';

  @override
  String get post_deleted_desc => 'এই পোস্টটি লেখক দ্বারা মুছে ফেলা হয়েছে।';

  @override
  String get post_report_fail => 'প্রতিবেদন ব্যর্থ হয়েছে।';

  @override
  String get post_report_label => 'একটি প্রতিবেদন করুন';

  @override
  String get post_report_other_input => 'দয়া করে অন্য কোনও কারণে লিখুন।';

  @override
  String get post_report_reason_1 => 'অযৌক্তিক পোস্ট';

  @override
  String get post_report_reason_2 => 'যৌনতাবাদী, বর্ণবাদী পোস্ট';

  @override
  String get post_report_reason_3 => 'আপত্তিকর অশ্লীলতাযুক্ত পোস্ট';

  @override
  String get post_report_reason_4 => 'বিজ্ঞাপন/প্রচারমূলক পোস্ট';

  @override
  String get post_report_reason_5 => 'Other';

  @override
  String get post_report_reason_input =>
      'আপনার প্রতিবেদনের জন্য একটি কারণ নির্বাচন করুন।';

  @override
  String get post_report_reason_label => 'রিপোর্টিংয়ের কারণ';

  @override
  String get post_report_success => 'প্রতিবেদন সম্পূর্ণ।';

  @override
  String get post_title_placeholder => 'একটি শিরোনাম লিখুন দয়া করে।';

  @override
  String get post_youtube_link => 'ইউটিউব লিঙ্ক';

  @override
  String get purchase_confirm_button => 'Purchase';

  @override
  String get purchase_confirm_message =>
      'আপনি কি নিম্নলিখিত আইটেমটি কিনতে চান?';

  @override
  String get purchase_confirm_title => 'ক্রয় নিশ্চিতকরণ';

  @override
  String get previousTransactionPendingError =>
      'আপনার আগের অর্থ প্রদান এখনও স্টোর দ্বারা প্রক্রিয়া করা হচ্ছে। শীঘ্রই আবার চেষ্টা করুন।';

  @override
  String get purchase_in_progress_message =>
      'ক্রয় চলছে। দয়া করে এক মুহুর্ত অপেক্ষা করুন।';

  @override
  String get purchase_initializing_message =>
      'সূচনা এক মুহুর্তে আবার চেষ্টা করুন।';

  @override
  String get purchase_cancelled_message => 'ক্রয় বাতিল করা হয়েছে।';

  @override
  String get purchase_payment_amount => 'অর্থ প্রদানের পরিমাণ';

  @override
  String get purchase_web_message =>
      'যারা অ্যাপটি দিয়ে অর্থ প্রদান করতে পারবেন না তাদের জন্য এটি অর্থ প্রদানের উইন্ডো।\n আগে থেকে এলোমেলো আইডি অনুলিপি করুন।\n এটি অনুলিপি করার পরে, অর্থ প্রদানের সাথে এগিয়ে যেতে নীচের বোতামটি ক্লিক করুন।';

  @override
  String get qna_content => 'Content';

  @override
  String get qna_create_page_title => 'তদন্ত তৈরি করুন';

  @override
  String get qna_no_inquiries => 'কোনও তদন্তের ইতিহাস নেই';

  @override
  String get qna_status_closed => 'Closed';

  @override
  String get qna_status_open => 'Open';

  @override
  String get qna_submit_button => 'তদন্ত জমা দিন';

  @override
  String get qna_title => 'Title';

  @override
  String get replies => 'Comments';

  @override
  String get reward => 'Rewards';

  @override
  String get save => 'Save';

  @override
  String get seconds => 'seconds';

  @override
  String get share => 'Share';

  @override
  String get text_community_board_search => 'শিল্পী বোর্ড অনুসন্ধান';

  @override
  String get text_community_post_search => 'Search';

  @override
  String get text_copied => 'Copied.';

  @override
  String get ban_support_instruction =>
      'নীচের লগগুলি অনুলিপি করুন এবং সহায়তার সাথে যোগাযোগ করুন।';

  @override
  String get action_copy => 'Copy';

  @override
  String get text_draw_image =>
      'পুরো গ্যালারী থেকে 1 টি চিত্রের মালিকানা নিশ্চিত করেছে।';

  @override
  String get text_hint_search => 'শিল্পীদের জন্য অনুসন্ধান করুন';

  @override
  String get text_moveto_celeb_gallery =>
      'নির্বাচিত শিল্পীর বাড়িতে নেভিগেট করুন।';

  @override
  String get text_need_recharge => 'চার্জিং প্রয়োজন।';

  @override
  String get text_no_search_result => 'কোনও অনুসন্ধানের ফলাফল নেই।';

  @override
  String get text_purchase_vat_included => '*দাম ভ্যাট অন্তর্ভুক্ত।';

  @override
  String get text_vote_complete => 'ভোট সম্পূর্ণ';

  @override
  String text_vote_gap_behind_leader(String gap) {
    return '১ম স্থান থেকে $gap ভোট পিছিয়ে!';
  }

  @override
  String text_vote_rank(int rank) {
    return 'র‌্যাঙ্ক $rank';
  }

  @override
  String get text_vote_rank_in_reward => 'পুরষ্কারে র‌্যাঙ্ক';

  @override
  String get text_vote_where_is_my_bias => 'আমার প্রিয় কোথায়?';

  @override
  String get title_dialog_library_add => 'একটি নতুন অ্যালবাম যুক্ত করুন';

  @override
  String get title_select_language => 'একটি ভাষা নির্বাচন করুন';

  @override
  String get toast_bookmark_added => 'বুকমার্কে যোগ করা হয়েছে।';

  @override
  String get toast_bookmark_removed => 'বুকমার্ক থেকে সরানো হয়েছে।';

  @override
  String get toast_max_five_celeb =>
      'আপনি আপনার নিজের পাঁচটি শিল্পী যুক্ত করতে পারেন।';

  @override
  String get update_button => 'Update';

  @override
  String get update_cannot_open_appstore => 'আমি অ্যাপ স্টোরটি খুলতে পারি না।';

  @override
  String get update_required_title => 'একটি আপডেট প্রয়োজন।';

  @override
  String get views => 'Views';

  @override
  String get vote_item_request_can_apply => 'প্রয়োগ করতে পারেন';

  @override
  String get vote_item_request_search_artist => 'অনুসন্ধান শিল্পী';

  @override
  String get vote_item_request_status => 'অনুরোধ স্থিতি';

  @override
  String get vote_item_request_status_approved => 'Approved';

  @override
  String get vote_item_request_status_pending => 'Pending';

  @override
  String get vote_item_request_status_rejected => 'Rejected';

  @override
  String get vote_item_request_submit => 'Submit';

  @override
  String get vote_item_request_title => 'ভোট শিল্পীর অনুরোধ';

  @override
  String get vote_share_message => 'Voted!';

  @override
  String get vote_completed_message => 'I voted!';

  @override
  String get voting_share_benefit_text =>
      'প্রতি 100 ভোটের জন্য 1 বোনাস স্টার ক্যান্ডি পান!';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get loading => 'Loading...';

  @override
  String get retry => 'Retry';

  @override
  String get update => 'Update';

  @override
  String get ban_title => 'অ্যাকাউন্ট স্থগিত';

  @override
  String get ban_message =>
      'অনুপযুক্ত ক্রিয়াকলাপের কারণে আপনার অ্যাকাউন্টটি সাময়িকভাবে স্থগিত করা হয়েছে।';

  @override
  String get ban_contact =>
      'আপনার যদি কোনও প্রশ্ন থাকে তবে দয়া করে গ্রাহক পরিষেবার সাথে যোগাযোগ করুন।';

  @override
  String get goonghap_empty_state_title => 'কোনো গুংহাপ তথ্য নেই';

  @override
  String get goonghap_empty_state_subtitle => 'আপনার প্রথম গুংহাপ তৈরি করুন!';

  @override
  String get goonghap_login_required_title => 'লগইন প্রয়োজন';

  @override
  String get goonghap_login_required_subtitle =>
      'আপনার সামঞ্জস্যের ফলাফল দেখতে লগইন করুন';

  @override
  String get goonghap_login_button => 'লগইন';

  @override
  String get network_error_title => 'নেটওয়ার্ক ত্রুটি';

  @override
  String get network_error_message => 'আপনার ইন্টারনেট সংযোগ পরীক্ষা করুন।';

  @override
  String get notice_pinned => 'Pinned';

  @override
  String get title_dialog_error => 'Error';

  @override
  String get vote_item_request_waiting => 'Waiting';

  @override
  String get capture_failed => 'ক্যাপচার ব্যর্থ';

  @override
  String get qna_submit_success => 'আপনার তদন্ত সফলভাবে জমা দেওয়া হয়েছে';

  @override
  String get qna_list_title => 'My Inquiries';

  @override
  String get starCandy100 => '100 তারকা ক্যান্ডি';

  @override
  String get starCandy200 => '200 তারকা ক্যান্ডি';

  @override
  String get starCandy600 => '600 স্টার ক্যান্ডি';

  @override
  String get starCandy1000 => '1000 স্টার ক্যান্ডি';

  @override
  String get starCandy2000 => '2,000 তারা ক্যান্ডি';

  @override
  String get starCandy3000 => '3,000 তারা ক্যান্ডি';

  @override
  String get starCandy4000 => '4,000 তারা ক্যান্ডি';

  @override
  String get starCandy5000 => '5,000 স্টার ক্যান্ডি';

  @override
  String get update_required_message => 'অ্যাপ্লিকেশন আপডেট প্রয়োজন';

  @override
  String get vote_item_request_no_search_results =>
      'কোনও অনুসন্ধানের ফলাফল নেই';

  @override
  String get jma_voting_my_star_candy => 'আমার তারকা ক্যান্ডি';

  @override
  String get jma_voting_usable_jma_votes => 'উপলব্ধ জেএমএ ভোট';

  @override
  String get jma_voting_use_all => 'সব ব্যবহার করুন';

  @override
  String get jma_voting_input_amount =>
      'দয়া করে স্টার ক্যান্ডির পরিমাণ লিখুন।';

  @override
  String get jma_voting_daily_limit_error =>
      'আপনি প্রতিদিন 5 বার পর্যন্ত ভোট দিতে পারেন।';

  @override
  String get jma_voting_exchange_failed =>
      'স্টার ক্যান্ডি বিনিময় করার সময় একটি ত্রুটি ঘটেছে। আবার চেষ্টা করুন।';

  @override
  String get jma_voting_daily_limit_title => 'ভোটের সীমা';

  @override
  String get jma_voting_exchange_failed_title => 'এক্সচেঞ্জ ব্যর্থ হয়েছে';

  @override
  String get expiring_bonus_candy_guide =>
      'মেয়াদ শেষ হতে যাওয়া ক্যান্ডি নির্দেশিকা';

  @override
  String get qna_form_title_hint => 'কমপক্ষে 5 টি অক্ষরের একটি শিরোনাম লিখুন।';

  @override
  String get qna_form_content_hint =>
      'কমপক্ষে 10 টি অক্ষরের সামগ্রী লিখুন দয়া করে।';

  @override
  String get qna_attach_media => 'ফটো/ভিডিও সংযুক্ত করুন';

  @override
  String file_too_large_message(String fileName, int maxSize) {
    return '${fileName}__ ${maxSize}mb আকারের সীমা ছাড়িয়ে গেছে।';
  }

  @override
  String get qna_submit_fail => 'তদন্ত জমা দিতে ব্যর্থ';

  @override
  String qna_file_size_limit_notice(int maxSize) {
    return 'আপনি ${maxSize}mb পর্যন্ত ফাইলগুলি সংযুক্ত করতে পারেন।';
  }

  @override
  String get qna_cannot_send_message_closed =>
      'এই তদন্তটি বন্ধ হয়ে গেছে এবং আপনি আর বার্তা প্রেরণ করতে পারবেন না।';

  @override
  String get qna_message_sent_success => 'বার্তা সফলভাবে প্রেরণ।';

  @override
  String get qna_message_sent_fail => 'বার্তা পাঠাতে ব্যর্থ';

  @override
  String get qna_no_answer_yet => 'এখনও কোন উত্তর';

  @override
  String get qna_add_media_tooltip => 'মিডিয়া যোগ করুন';

  @override
  String get qna_load_fail_title => 'অনুসন্ধান লোড করতে ব্যর্থ';

  @override
  String get qna_category_label => 'Category';

  @override
  String get qna_category_required => 'অনুগ্রহ করে বিভাগ নির্বাচন করুন';

  @override
  String get qna_message_hint => 'বার্তা লিখুন';

  @override
  String get label_my_vote_history => 'আমার ভোটের ইতিহাস';

  @override
  String get bonus_candy_example_2_expire =>
      '__The_month_after_next__ 15 তম 00:00 (কেএসটি)';

  @override
  String get bonus_candy_example_earn_date => 'তারিখ উপার্জন';

  @override
  String get vote_item_request_status_unknown => 'Unknown';

  @override
  String get bonus_candy_expiration_policy_load_fail =>
      'মেয়াদোত্তীর্ণ বোনাস তথ্য লোড করতে ব্যর্থ।';

  @override
  String get bonus_candy_example_1_expire =>
      '__NEXT_MONTH__ 15 তম 00:00 (কেএসটি)';

  @override
  String get vote_item_request_status_in_progress => 'In Progress';

  @override
  String get bonus_candy_policy_2 =>
      '- ক্যান্ডি ব্যবহারের সময়, নিকটতম মেয়াদ শেষের তারিখ অনুযায়ী ক্রমান্বয়ে কাটা হয়। (কটন ক্যান্ডি -> বোনাস স্টার ক্যান্ডি -> স্টার ক্যান্ডি)';

  @override
  String goonghap_purchase_message(String artistName) {
    return 'আমার এবং $artistName-এর মধ্যে গুংহাপ স্কোর জানতে চান?';
  }

  @override
  String get label_mypage_charge_history => 'চার্জ (অ্যাডমিন)';

  @override
  String get goonghap_time_slot_unknown => 'জানি না';

  @override
  String get label_popup_hide_7days => '7 দিনের জন্য দেখুন না';

  @override
  String get expiring_soon_bonus_candy => 'বোনাস স্টার ক্যান্ডি মেয়াদোত্তীর্ণ';

  @override
  String get bonus_candy_expiration_policy_earn_period => 'সময়কাল উপার্জন';

  @override
  String get message_setting_remove_cache => 'ক্যাশে মেমরি মোছা সম্পূর্ণ।';

  @override
  String get error_loading_more_comments =>
      'মন্তব্যটি লোড করার একটি ত্রুটি ছিল।';

  @override
  String get purchase_timeout_message =>
      'ক্রয় প্রসেসিং খুব বেশি সময় নিচ্ছে।\nপরে আবার চেষ্টা করুন।';

  @override
  String get purchase_payment_accepted_message =>
      'আপনার পেমেন্ট গৃহীত হয়েছে। প্রক্রিয়া শেষ হলে স্টার ক্যান্ডি স্বয়ংক্রিয়ভাবে যোগ হবে।\nঅনুগ্রহ করে আবার পেমেন্ট করবেন না।';

  @override
  String get purchase_payment_unconfirmed_message =>
      'আপনার পেমেন্ট এখনও নিশ্চিত হয়নি। স্টোরের পেমেন্ট স্ক্রিনে পেমেন্ট এখনও সম্পন্ন না-ও হয়ে থাকতে পারে।\nইতিমধ্যে পেমেন্ট করে থাকলে, প্রক্রিয়া শেষ হলে স্টার ক্যান্ডি স্বয়ংক্রিয়ভাবে যোগ হবে। অনুগ্রহ করে আবার পেমেন্ট করবেন না।';

  @override
  String get purchase_payment_pending_message =>
      'আপনার পেমেন্ট এখনো সম্পন্ন হয়নি। আপনি যদি নগদ বা ব্যাংক ট্রান্সফারের মতো ধীর পেমেন্ট পদ্ধতি বেছে নিয়ে থাকেন, অনুগ্রহ করে দোকানে বা ব্যাংকে গিয়ে পেমেন্ট সম্পন্ন করুন।\nপেমেন্ট সফল হলে স্টার ক্যান্ডি স্বয়ংক্রিয়ভাবে যোগ হবে। অনুগ্রহ করে আবার পেমেন্ট করবেন না।';

  @override
  String get label_tabbar_vote_upcoming => 'Upcoming';

  @override
  String get bonus_candy_example_1_earn => '__Month__ 10 তম 14:00 (কেএসটি)';

  @override
  String get error_receipt_verification_failed =>
      'রসিদ যাচাইকরণ ব্যর্থ হয়েছে।';

  @override
  String get vote_item_request_status_cancelled => 'Cancelled';

  @override
  String get post_write_board_post => 'একটি পোস্ট তৈরি করুন';

  @override
  String get bonus_candy_policy_3 =>
      '- মেয়াদোত্তীর্ণ ক্যান্ডি পুনরুদ্ধার করা যায় না, তাই নির্ধারিত সময়ের মধ্যে ব্যবহার করুন।';

  @override
  String get message_update_nickname_fail =>
      'ডাকনাম পরিবর্তন ব্যর্থ হয়েছে।\nদয়া করে একটি আলাদা ডাক নাম নির্বাচন করুন।';

  @override
  String get bonus_candy_expiration_time_title => 'মেয়াদোত্তীর্ণ সময়';

  @override
  String get post_comment_action_show_translation => 'অনুবাদ দেখুন';

  @override
  String get fortune_lucky_direction => 'ভাগ্যের দিকনির্দেশ';

  @override
  String get error_message_login_failed => 'লগইন চলাকালীন একটি ত্রুটি ঘটেছে।';

  @override
  String get dialog_withdraw_button_ok => 'Unsubscribing';

  @override
  String get goonghap_birthtime_subtitle => '(ঐচ্ছিক)';

  @override
  String get title_dialog_success => 'Success';

  @override
  String get bonus_candy_policy_title => 'Picnic! ক্যান্ডি নীতি';

  @override
  String get bonus_candy_example_expiration_date => 'মেয়াদ শেষ হওয়ার তারিখ';

  @override
  String get label_tab_free_charge_station => 'বিনামূল্যে চার্জিং স্টেশন';

  @override
  String get error_user_not_authenticated =>
      'আপনার সাইন ইন করতে হবে। আবার লগ ইন করুন।';

  @override
  String get text_dialog_vote_amount_should_not_zero =>
      'ভোটের সংখ্যা শূন্য হতে পারে না।';

  @override
  String get message_agreement_success => 'শর্তাদি গ্রহণ সম্পূর্ণ।';

  @override
  String get bonus_candy_earn_period_1_to_14 => '১ম 00:00:00 ~ ১৪তম 23:59:59';

  @override
  String get goonghap_snackbar_need_birthday =>
      'আপনার জন্ম তারিখ লিখুন দয়া করে।';

  @override
  String update_recommend_text(String version) {
    return 'একটি নতুন সংস্করণ ($version) উপলব্ধ।';
  }

  @override
  String get error_product_not_found => 'আমরা কেনা পণ্যটি খুঁজে পাইনি।';

  @override
  String get label_popup_close => 'Close';

  @override
  String get jma_voting_info_text =>
      '-বোনাস স্টার ক্যান্ডি জেএমএর জন্য দিনে 5 বার ভোট দেওয়ার জন্য ব্যবহার করা যেতে পারে।\n-প্রয়োজনীয় তারা ক্যান্ডি স্বয়ংক্রিয়ভাবে রূপান্তরিত হয়। (30 তারা ক্যান্ডি = 1 জেএমএ ভোট)\nভোটে অংশগ্রহণ স্বয়ংক্রিয়ভাবে আপনাকে জাকার্তা কনসার্টে প্রবেশ করবে।';

  @override
  String get vote_item_request_search_artist_hint =>
      'শিল্পী বা গোষ্ঠীর জন্য অনুসন্ধান করুন';

  @override
  String get bonus_candy_expiration_month_after_next =>
      'পরের 15 তম 00:00:00 এর পরে মাস';

  @override
  String get post_comment_action_show_original => 'সম্পূর্ণ পাঠ্য দেখুন';

  @override
  String get goonghap_snackbar_need_profile_save_agree =>
      'আপনার প্রোফাইল সংরক্ষণ করতে আপনার সম্মতি দিন।';

  @override
  String get qna_content_min_length =>
      'তদন্ত সামগ্রী কমপক্ষে 10 টি অক্ষর হতে হবে';

  @override
  String get post_ask_go_to_temporary_save_list => 'খসড়া তালিকায় যেতে চান?';

  @override
  String get label_pic_pic_synthesizing_image => 'একটি চিত্র কম্পোজিং ...';

  @override
  String get label_tab_buy_star_candy => 'স্টার ক্যান্ডি কিনুন';

  @override
  String jma_voting_max_votes_exceeded(int maxVotes) {
    return 'বর্তমান সর্বোচ্চ সম্ভাব্য ভোটগুলি হ\'ল $maxVotes।';
  }

  @override
  String jma_voting_daily_limit_remaining(int remaining, int max) {
    return 'আজকের অবশিষ্ট বোনাস ভোট: $remaining বার (সর্বোচ্চ $max বার)';
  }

  @override
  String get post_temporary_save_complete => 'খসড়া সম্পূর্ণ।';

  @override
  String get bonus_candy_example_title => 'Example';

  @override
  String get label_pic_pic_initializing_camera => 'শুরু ক্যামেরা ...';

  @override
  String get post_write_post_recommend_write => 'একটি পোস্ট তৈরি করুন।';

  @override
  String get jma_voting_daily_limit_exhausted =>
      'আপনি আজকের জন্য সমস্ত বোনাস ভোট ব্যবহার করেছেন।';

  @override
  String get bonus_candy_policy_1 =>
      '- বোনাস স্টার ক্যান্ডি ও কটন ক্যান্ডির মেয়াদ শেষ হওয়ার তারিখ নির্ধারিত থাকে।';

  @override
  String get goonghap_perfect_score_exists_title => 'ইতিমধ্যে জিতেছে ডেটা মেলে';

  @override
  String get goonghap_duplicate_data_message =>
      'ইতিমধ্যে একই শর্তগুলির সাথে Goong-Hap ডেটা ইতিমধ্যে বিদ্যমান।';

  @override
  String label_time_ago_minute(int minute) {
    return '$minute মিনিট আগে';
  }

  @override
  String update_required_text(String version) {
    return 'আপনাকে একটি নতুন সংস্করণে আপডেট করতে হবে ($version)।';
  }

  @override
  String jma_voting_star_candy_shortage(int shortage) {
    return 'আপনার $shortage আরও স্টার ক্যান্ডিজ দরকার।';
  }

  @override
  String get bonus_candy_earn_period_15_to_end =>
      '১৫তম 00:00:00 ~ মাসের শেষ 23:59:59';

  @override
  String get error_message_withdrawal => 'একজন সদস্য যিনি সাবস্ক্রাইব করেছেন।';

  @override
  String text_achievement(int count) {
    return '🎉 আপনি এ পর্যন্ত $count গোলে পৌঁছেছেন! 🎉';
  }

  @override
  String get withdrawal_success =>
      'সাবস্ক্রাইবটি সফলভাবে প্রক্রিয়া করা হয়েছিল।';

  @override
  String get withdrawal_failed =>
      'অ্যাকাউন্ট মুছে ফেলা ব্যর্থ হয়েছে। কিছুক্ষণ পর আবার চেষ্টা করুন।';

  @override
  String get vote_item_request_already_applied_artist =>
      'আপনি ইতিমধ্যে এই শিল্পীর জন্য আবেদন করেছেন।';

  @override
  String get bonus_candy_expiration_policy_expiration_date =>
      'মেয়াদ শেষ হওয়ার তারিখ';

  @override
  String get bonus_candy_example_2_earn => '__Month__ 20 তম 14:00 (কেএসটি)';

  @override
  String get message_agreement_fail => 'শর্তাদি চুক্তি প্রয়োজন';

  @override
  String get vote_item_request_button => 'প্রার্থী সুপারিশ করুন';

  @override
  String get bonus_candy_expiration_next_month => 'পরের মাসে 15 তম 00:00:00';

  @override
  String get error_delete_post => 'পোস্টটি মুছে ফেলার সময় একটি ত্রুটি ঘটেছে।';

  @override
  String get qna_title_min_length =>
      'শিরোনাম অবশ্যই কমপক্ষে 5 টি অক্ষর হতে হবে';

  @override
  String get message_update_nickname_success =>
      'আপনার ডাক নাম সফলভাবে পরিবর্তন করা হয়েছে।';

  @override
  String get goonghap_new_ask => 'একটি নতুন গং-হ্যাপ দেখতে চান?';

  @override
  String post_replying_comment(String nickname) {
    return '$nickname...';
  }

  @override
  String get button_pic_pic_save => 'Save';

  @override
  String get goonghap_perfect_score_exists =>
      'দয়া করে নোট করুন যে এই শর্তের জন্য Goong-Hap ডেটা ইতিমধ্যে পুরষ্কার অর্জন করেছে, তাই আমরা অতিরিক্ত পুরষ্কার প্রদান করতে অক্ষম।';

  @override
  String get post_minor_board_create_request_message_input =>
      'একটি বোর্ড খোলার জন্য অনুরোধ করে একটি বার্তা লিখুন।';

  @override
  String get fortune_purchase_by_star_candy => 'স্টারক্যান্ডির সাথে চেক করুন';

  @override
  String get post_minor_board_create_request_message_condition =>
      'আপনার বার্তায় কমপক্ষে 10 টি অক্ষর অন্তর্ভুক্ত করুন একটি বোর্ড খোলার জন্য অনুরোধ করুন।';

  @override
  String get post_board_create_request_reviewing =>
      'একটি বোর্ড খোলার জন্য একটি অনুরোধ পর্যালোচনা';

  @override
  String get post_minor_board_create_request_message =>
      '* একটি বোর্ড খোলার জন্য বার্তা বার্তা।';

  @override
  String get goonghap_purchase_confirm_title =>
      'স্টার ক্যান্ডি দিয়ে ক্রয় করুন';

  @override
  String get post_board_create_request_label => 'একটি বোর্ড খোলার অনুরোধ';

  @override
  String get qna_auto_close_after_14_days_notice =>
      '১৪ দিনের মধ্যে অতিরিক্ত কথোপকথন না হলে অনুসন্ধানটি স্বয়ংক্রিয়ভাবে বন্ধ হবে।';

  @override
  String get qna_status_received => 'Received';

  @override
  String get qna_status_in_progress => 'In progress';

  @override
  String get qna_status_resolved => 'Resolved';

  @override
  String get ad_close_confirm_title => 'বিজ্ঞাপনটি বন্ধ করবেন?';

  @override
  String get ad_close_confirm_message =>
      'এখন বন্ধ করলে বোনাস পাওয়া যাবে না। আপনি কি সত্যিই বন্ধ করতে চান?';

  @override
  String get ad_more_info_button => 'আরও জানুন';

  @override
  String get ad_reward_success_message => 'রিওয়ার্ড জমা হয়েছে।';

  @override
  String get weekly_vote_info_title => '🎖️ সাপ্তাহিক ভোট নির্দেশিকা';

  @override
  String get weekly_vote_info_body =>
      'পিকনিকের Hall of Fame Award প্রতি সপ্তাহে অনুষ্ঠিত হয়!\n\nপ্রতি সপ্তাহের বিজয়ী বছরশেষের \'Hall of Fame Award\'-এর প্রার্থী হিসেবে স্বয়ংক্রিয়ভাবে নিবন্ধিত হয়,\n\nএবং বছরে মোট ৫০ জন সাপ্তাহিক বিজয়ী নির্বাচিত হয়।\n\n(※ একটি শিল্পী একবার জিতলে, সেই বছরে সাপ্তাহিক ভোটের প্রার্থী থেকে বাদ দেওয়া হয়।)';

  @override
  String get weekly_vote_info_link => 'সাপ্তাহিক ভোট কি?';

  @override
  String get label_setting_patch_section_title => 'প্যাচের অবস্থা';

  @override
  String get label_setting_patch_check_button => 'প্যাচ চেক করুন';

  @override
  String get label_setting_patch_apply_button => 'আপডেট প্রয়োগ করুন';

  @override
  String get label_setting_patch_checking => 'Checking...';

  @override
  String label_setting_patch_last_checked(String time) {
    return 'সর্বশেষ চেক: $time';
  }

  @override
  String get label_setting_patch_status_restart_required =>
      'আপডেট প্রস্তুত (রিস্টার্ট প্রয়োজন)';

  @override
  String get label_setting_patch_status_downloaded => 'আপডেট ডাউনলোড সম্পন্ন';

  @override
  String get label_setting_patch_status_available => 'আপডেট উপলব্ধ';

  @override
  String label_setting_patch_status_current_patch(int patchNumber) {
    return 'বর্তমান প্যাচ: $patchNumber';
  }

  @override
  String get label_setting_patch_status_none => 'কোনো প্যাচ প্রয়োগ করা হয়নি';

  @override
  String get message_setting_patch_restart_hint =>
      'নতুন প্যাচ ডাউনলোড হয়েছে। প্রয়োগ করতে রিস্টার্ট ট্যাপ করুন।';

  @override
  String get message_setting_patch_restart_hint_ios =>
      'আপডেট প্রয়োগ করতে অ্যাপ বন্ধ করে আবার খুলুন';

  @override
  String get message_setting_patch_web_not_supported =>
      'ওয়েব পরিবেশে প্যাচ ব্যবহার করা যায় না।';

  @override
  String get message_setting_patch_update_available =>
      'একটি নতুন প্যাচ উপলব্ধ আছে।';

  @override
  String get message_setting_patch_update_success =>
      'Patch update complete! Restart the app.';

  @override
  String get message_setting_patch_restarting => 'অ্যাপ রিস্টার্ট হচ্ছে...';

  @override
  String message_setting_patch_update_failed(String error) {
    return 'প্যাচ প্রয়োগ করতে ব্যর্থ হয়েছে: $error';
  }

  @override
  String message_setting_patch_status_failed(String error) {
    return 'প্যাচের অবস্থা চেক করতে ব্যর্থ হয়েছে: $error';
  }

  @override
  String get message_setting_patch_status_unavailable =>
      'প্যাচের অবস্থা চেক করা যাচ্ছে না। কিছুক্ষণ পরে আবার চেষ্টা করুন।';

  @override
  String get message_setting_patch_up_to_date =>
      'আপনি ইতিমধ্যে সর্বশেষ প্যাচ ব্যবহার করছেন।';

  @override
  String get message_patch_download_complete =>
      'আপডেট ডাউনলোড সম্পন্ন। পরবর্তী রিস্টার্টে প্রয়োগ হবে';

  @override
  String get message_patch_applied => 'আপডেট প্রয়োগ করা হয়েছে';

  @override
  String get dialog_setting_restart_title => 'অ্যাপ রিস্টার্ট';

  @override
  String get dialog_setting_restart_body =>
      'নতুন আপডেট প্রস্তুত। পরিবর্তন প্রয়োগ করতে অ্যাপ রিস্টার্ট হবে।\n\nচালিয়ে যেতে চান?';

  @override
  String get button_restart => 'রিস্টার্ট';

  @override
  String get button_update => 'আপডেট';

  @override
  String get notification_patch_update_ready_title => 'আপডেট প্রস্তুত';

  @override
  String get notification_patch_update_ready_body =>
      'অনুগ্রহ করে অ্যাপটি বন্ধ করে আবার খুলুন আপডেট প্রয়োগ করতে।';

  @override
  String get notification_patch_downloaded_title => 'আপডেট ডাউনলোড হয়েছে';

  @override
  String get notification_patch_downloaded_body =>
      'অনুগ্রহ করে অ্যাপটি রিস্টার্ট করুন আপডেট প্রয়োগ করতে।';

  @override
  String label_setting_patch_number(int patchNumber) {
    return ' / প্যাচ: $patchNumber';
  }

  @override
  String get vote_item_request_search_initial_guide =>
      'অনুরোধ করতে শিল্পী অনুসন্ধান করুন';

  @override
  String get vote_item_request_search_try_other_keyword =>
      'অন্য কীওয়ার্ড দিয়ে অনুসন্ধান করে দেখুন';

  @override
  String get goong_hap_what_is => 'গুংহাপ কি?';

  @override
  String get goong_hap_title => 'গুংহাপ (Goong-Hap)';

  @override
  String get goong_hap_subtitle => 'আপনার প্রিয় আইডলের সাথে আপনার নিয়তি কি?';

  @override
  String get goong_hap_tradition_title => 'কোরিয়ান ঐতিহ্যবাহী সংস্কৃতি';

  @override
  String get goong_hap_tradition_desc =>
      'গুংহাপ হল একটি কোরিয়ান ঐতিহ্যবাহী সংস্কৃতি যা শত শত বছর ধরে চলে আসছে। জন্মতারিখের উপর ভিত্তি করে দুই জনের মধ্যে নিয়তির সংযোগ খুঁজে বের করার একটি বিশেষ উপায়!';

  @override
  String get goong_hap_kpop_title => 'K-POP আর্টিস্টের সাথে আমার সম্পর্ক';

  @override
  String get goong_hap_kpop_desc =>
      'আপনার প্রিয় আইডলের সাথে আপনি কতটা মিলে যান? আপনার প্রিয় আইডলের সাথে নিয়তির সম্পর্ক দেখুন!';

  @override
  String get goong_hap_fun_title => 'ফ্যানডমের নতুন মজা';

  @override
  String get goong_hap_fun_desc =>
      'বন্ধুদের সাথে স্কোর তুলনা করুন এবং শেয়ার করুন! কে তাদের আইডলের সাথে সবচেয়ে ভালো মিলে যায়?';

  @override
  String get goong_hap_notice =>
      'গুংহাপ ফলাফল শুধুমাত্র মজা করার জন্য! K-POP এর সাথে কোরিয়ান ঐতিহ্যবাহী সংস্কৃতি অনুভব করুন';

  @override
  String get goong_hap_close_button => 'বন্ধ';

  @override
  String get goong_hap_zodiac_title => '১২ রাশি ও সময়';

  @override
  String get goong_hap_zodiac_desc =>
      'গুংহাপে জন্ম সময় গুরুত্বপূর্ণ! কোরিয়ায় ১২টি প্রাণী দিয়ে সময় ভাগ করার ঐতিহ্য আছে।';

  @override
  String get goong_hap_zodiac_subtitle => 'জন্ম সময় অনুযায়ী ১২ রাশি';

  @override
  String get goong_hap_zodiac_rat => '🐭 ইঁদুর ঘণ্টা ২৩:০০~০১:০০';

  @override
  String get goong_hap_zodiac_ox => '🐮 গরু ঘণ্টা ০১:০০~০৩:০০';

  @override
  String get goong_hap_zodiac_tiger => '🐯 বাঘ ঘণ্টা ০৩:০০~০৫:০০';

  @override
  String get goong_hap_zodiac_rabbit => '🐰 খরগোশ ঘণ্টা ০৫:০০~০৭:০০';

  @override
  String get goong_hap_zodiac_dragon => '🐲 ড্রাগন ঘণ্টা ০৭:০০~০৯:০০';

  @override
  String get goong_hap_zodiac_snake => '🐍 সাপ ঘণ্টা ০৯:০০~১১:০০';

  @override
  String get goong_hap_zodiac_horse => '🐴 ঘোড়া ঘণ্টা ১১:০০~১৩:০০';

  @override
  String get goong_hap_zodiac_sheep => '🐑 ভেড়া ঘণ্টা ১৩:০০~১৫:০০';

  @override
  String get goong_hap_zodiac_monkey => '🐒 বানর ঘণ্টা ১৫:০০~১৭:০০';

  @override
  String get goong_hap_zodiac_rooster => '🐔 মোরগ ঘণ্টা ১৭:০০~১৯:০০';

  @override
  String get goong_hap_zodiac_dog => '🐶 কুকুর ঘণ্টা ১৯:০০~২১:০০';

  @override
  String get goong_hap_zodiac_pig => '🐷 শূকর ঘণ্টা ২১:০০~২৩:০০';

  @override
  String get patch_update_ready_title => 'আপডেট প্রস্তুত';

  @override
  String get patch_update_ios_message =>
      'নতুন আপডেট ডাউনলোড হয়েছে। আপডেট প্রয়োগ করতে অ্যাপ বন্ধ করে আবার খুলুন।';

  @override
  String get patch_update_android_message =>
      'নতুন আপডেট ডাউনলোড হয়েছে। এখনই অ্যাপ রিস্টার্ট করে আপডেট প্রয়োগ করবেন?';

  @override
  String get patch_button_later => 'পরে';

  @override
  String get patch_button_restart => 'রিস্টার্ট';

  @override
  String get patch_button_ok => 'ঠিক আছে';

  @override
  String get patch_update_ios_message_detailed =>
      'নতুন আপডেট ডাউনলোড হয়েছে এবং প্রয়োগের জন্য প্রস্তুত। অনুগ্রহ করে অ্যাপটি সম্পূর্ণ বন্ধ করে আবার খুলুন।';

  @override
  String patch_auto_restart_countdown(int seconds) {
    return '$seconds সেকেন্ডে স্বয়ংক্রিয় রিস্টার্ট...';
  }

  @override
  String get patch_ios_how_to_close_title => 'অ্যাপ বন্ধ করার উপায়:';

  @override
  String get patch_ios_how_to_close_step1 =>
      '১. স্ক্রিনের নিচ থেকে উপরে সোয়াইপ করুন';

  @override
  String get patch_ios_how_to_close_step2 =>
      '২. অ্যাপ সুইচারে এই অ্যাপটি খুঁজুন';

  @override
  String get patch_ios_how_to_close_step3 =>
      '৩. বন্ধ করতে অ্যাপের উপর সোয়াইপ করুন';

  @override
  String get patch_button_restart_now => 'এখনই রিস্টার্ট';

  @override
  String get patch_button_understood => 'বুঝেছি';

  @override
  String get notifications_mark_all_read => 'সব পড়ুন';

  @override
  String get error_anti_abuse_ad_title => 'বিজ্ঞাপন দেখুন';

  @override
  String get error_anti_abuse_ad_message =>
      'এখন বিজ্ঞাপন দেখা যাচ্ছে না। কিছুক্ষণ পরে আবার চেষ্টা করুন।';

  @override
  String get error_anti_abuse_signup_title => 'সাইন-আপ সীমাবদ্ধ';

  @override
  String get error_anti_abuse_signup_message =>
      'সন্দেহজনক কার্যকলাপ সনাক্ত হওয়ায় সাইন-আপ সাময়িকভাবে সীমাবদ্ধ। এটি আপনি হলে গ্রাহক সেবার সাথে যোগাযোগ করুন।';

  @override
  String get error_anti_abuse_attendance_title => 'উপস্থিতি';

  @override
  String get error_anti_abuse_attendance_message =>
      'উপস্থিতি পরীক্ষায় সমস্যা হয়েছে। কিছুক্ষণ পরে আবার চেষ্টা করুন।';

  @override
  String get error_anti_abuse_artist_request_title => 'শিল্পী অনুরোধ';

  @override
  String get error_anti_abuse_artist_request_message =>
      'এখন শিল্পী অনুরোধ করা যাচ্ছে না। কিছুক্ষণ পরে আবার চেষ্টা করুন।';

  @override
  String get button_cs_inquiry => 'সাপোর্টের সাথে যোগাযোগ করুন';

  @override
  String get wallet_star_candy => 'স্টার ক্যান্ডি';

  @override
  String get wallet_bonus_star_candy => 'বোনাস স্টার ক্যান্ডি';

  @override
  String get bonus_star_candy_expiration_guide =>
      'বোনাস স্টার ক্যান্ডির মেয়াদোত্তীর্ণ সময়ের নির্দেশিকা';

  @override
  String get wallet_cotton_candy => 'কটন ক্যান্ডি';

  @override
  String wallet_cotton_expires_today(String amount) {
    return 'আজ মেয়াদ শেষ $amount';
  }

  @override
  String wallet_cotton_next_expiry(String date) {
    return 'পরবর্তী মেয়াদ শেষ $date';
  }

  @override
  String get wallet_load_failed => 'ওয়ালেট তথ্য লোড করা যায়নি।';

  @override
  String get wallet_history_title => 'ক্যান্ডি ইতিহাস';

  @override
  String get wallet_history_empty => 'এখনও কোনো ইতিহাস নেই।';

  @override
  String get candy_boost_day => 'Candy Boost Day';

  @override
  String get candy_boost_exact_double => 'মূল পুরস্কার + অতিরিক্ত বোনাস 100%';

  @override
  String get candy_boost_extra_bonus => 'মূল পুরস্কার + অতিরিক্ত বোনাস';

  @override
  String candy_boost_multiplier(String multiplier) {
    return '$multiplier× বোনাস';
  }

  @override
  String get candy_boost_promotion_checking => 'প্রোমোশন যাচাই চলছে';

  @override
  String get candy_boost_purchase_pending =>
      'এই পণ্যের একটি ক্রয় ইতিমধ্যে প্রক্রিয়াধীন রয়েছে।';

  @override
  String get candy_boost_late_purchase_explanation =>
      'প্রত্যাশার চেয়ে যাচাইকরণে বেশি সময় লেগেছে, তবে ক্রয়টি সফলভাবে সম্পন্ন হয়েছে।';

  @override
  String candy_boost_total_multiplier(String multiplier) {
    return 'ইভেন্ট বোনাস +$multiplier%';
  }

  @override
  String get purchase_reward_base => 'মূল পুরস্কার';

  @override
  String get purchase_reward_base_short => 'মূল';

  @override
  String get purchase_reward_event_short => 'ইভেন্ট';

  @override
  String get purchase_reward_product_bonus => 'মূল বোনাস';

  @override
  String get purchase_reward_event_bonus => 'ইভেন্ট বোনাস';

  @override
  String get purchase_reward_expected_total => 'আনুমানিক মোট';

  @override
  String get purchase_reward_total_short => 'মোট';

  @override
  String purchase_current_balance(Object amount) {
    return 'বর্তমান ব্যালেন্স $amount';
  }

  @override
  String purchase_expected_balance(Object amount) {
    return 'ক্রয়ের পর প্রত্যাশিত $amount';
  }

  @override
  String purchase_reward_plus_amount(String amount) {
    return '+$amount';
  }

  @override
  String get purchase_reward_estimate_note =>
      'এটি একটি আনুমানিক পরিমাণ। পেমেন্ট সম্পন্ন হলে সার্ভার চূড়ান্ত পরিমাণ নিশ্চিত করবে।';

  @override
  String candy_reward_receipt_total(String amount) {
    return 'মোট প্রাপ্ত $amount';
  }

  @override
  String get ad_reward_pending => 'আপনার পুরস্কার যাচাই করা হচ্ছে';

  @override
  String get ad_reward_granted => 'কটন ক্যান্ডি পেয়েছেন';

  @override
  String get ad_reward_not_granted => 'পুরস্কার দেওয়া হয়নি';

  @override
  String get candy_reward_receipt_title => 'ক্যান্ডি যোগ হয়েছে!';

  @override
  String get candy_reward_receipt_confirm => 'নিশ্চিত করুন';

  @override
  String candy_reward_receipt_amount(String amount) {
    return '+$amount';
  }

  @override
  String candy_reward_receipt_balance(String amount) {
    return 'বর্তমান ব্যালেন্স $amount';
  }

  @override
  String candy_reward_receipt_purchase_balance(Object amount) {
    return 'নতুন ব্যালেন্স $amount';
  }

  @override
  String get candy_reward_receipt_balance_unavailable =>
      'ব্যালেন্স শীঘ্রই আপডেট হবে';

  @override
  String candy_reward_receipt_expiry(String date) {
    return 'মেয়াদ শেষ $date';
  }

  @override
  String candy_reward_receipt_semantics(
    String currency,
    String granted,
    String balance,
  ) {
    return '$currency, যোগ হয়েছে $granted, বর্তমান ব্যালেন্স $balance';
  }

  @override
  String candy_reward_receipt_semantics_balance_unavailable(
    String currency,
    String granted,
  ) {
    return '$currency, যোগ হয়েছে $granted, ব্যালেন্স শীঘ্রই আপডেট হবে';
  }

  @override
  String candy_reward_receipt_semantics_with_expiry(
    String receipt,
    String expiry,
  ) {
    return '$receipt, $expiry';
  }

  @override
  String expiring_today_cotton_only(String cotton) {
    return 'আজ মেয়াদ শেষ: কটন ক্যান্ডি $cotton';
  }

  @override
  String expiring_today_cotton_and_bonus(String cotton, String bonus) {
    return 'আজ মেয়াদ শেষ: কটন ক্যান্ডি $cotton + বোনাস স্টার ক্যান্ডি $bonus';
  }

  @override
  String get cotton_candy_daily_expiry_notice =>
      'প্রতিদিন 00:00:00 (KST)-এ মেয়াদ শেষ হয়।';

  @override
  String get expiry_quantity_currency => 'মুদ্রা';

  @override
  String get expiry_quantity_date => 'মেয়াদ শেষের তারিখ';

  @override
  String get expiry_quantity_amount => 'পরিমাণ';

  @override
  String get expiry_tonight_at_midnight => 'আজ মধ্যরাতে';

  @override
  String get expiry_policy_guide => 'মেয়াদ শেষের নীতি';

  @override
  String get expiry_quantity_title => 'আমার মেয়াদ শেষ হতে যাওয়া ক্যান্ডি';

  @override
  String get expiry_quantity_description =>
      'বর্তমান অ্যাকাউন্টে মেয়াদ শেষ হওয়ার নির্ধারিত পরিমাণ।';

  @override
  String get expiry_policy_description => 'মুদ্রাভেদে মেয়াদ শেষের নিয়ম।';

  @override
  String get bonus_expiry_policy_summary =>
      '১–১৪ তারিখে অর্জিত অংশ পরের মাসের ১৫ তারিখে এবং ১৫–মাসের শেষ দিনে অর্জিত অংশ তার পরের মাসের ১৫ তারিখ ০০:০০ (KST)-এ মেয়াদ শেষ হবে।';

  @override
  String get error_ad_device_account_restricted_message =>
      'এই ডিভাইসে বর্তমান অ্যাকাউন্টের বিজ্ঞাপন দেখার সুবিধা সাময়িকভাবে সীমিত করা হয়েছে।';

  @override
  String get profile_photo_change => 'প্রোফাইলের ছবি পরিবর্তন করুন';

  @override
  String purchase_reward_blue_estimate(String amount) {
    return 'ব্লু চেক আনুমানিক $amount';
  }

  @override
  String get wallet_blue_purchase_bonus => 'ব্লু চেক কেনাকাটার বোনাস';

  @override
  String get shortform_playback_consent_title =>
      'ছোট ভিডিও দেখার বিশ্লেষণ (ঐচ্ছিক)';

  @override
  String get shortform_playback_consent_description =>
      'শিল্পী, ফ্যানডম ও অঞ্চলভিত্তিক দেখার পরিসংখ্যানের জন্য PICNIC অ্যাপের নিজস্ব ছোট ভিডিও বিজ্ঞাপনের প্রদর্শন ও প্রকৃত প্লেব্যাকের সময় আপনার অ্যাকাউন্টের সঙ্গে যুক্ত করে। এই পছন্দ শুধু এই ডিভাইসের এই অ্যাকাউন্টে অ্যাপ পুনরায় চালু করা বা ২৪ ঘণ্টা পার হওয়া পর্যন্ত প্রযোজ্য, যেটি আগে ঘটে। বন্ধ করলে পরবর্তী তথ্য সংগ্রহ বন্ধ হয়। বিজ্ঞাপনের পুরস্কারে কোনো প্রভাব পড়ে না।';

  @override
  String get shortform_playback_consent_error =>
      'সেটিং সংরক্ষণ করা যায়নি। বিশ্লেষণ বন্ধ আছে এবং অ্যাপ পুনরায় চালু করলেও বন্ধ থাকবে। আবার চেষ্টা করুন।';
}

/// The translations for Bengali Bangla, as used in Bangladesh (`bn_BD`).
class AppLocalizationsBnBd extends AppLocalizationsBn {
  AppLocalizationsBnBd() : super('bn_BD');

  @override
  String get blue_check_title => 'ব্লু চেক';

  @override
  String get blue_check_phone_status => 'ফোন নম্বর যাচাই';

  @override
  String get blue_check_phone_complete => 'যাচাই সম্পন্ন';

  @override
  String get blue_check_phone_incomplete => 'যাচাই হয়নি';

  @override
  String get blue_check_bonus_status => 'কেনাকাটার বোনাস';

  @override
  String get blue_check_bonus_eligible => 'যোগ্য';

  @override
  String get blue_check_bonus_ineligible => 'যোগ্য নয়';

  @override
  String get blue_check_bonus_setup_needed => 'প্রোফাইলের তথ্য প্রয়োজন';

  @override
  String get blue_check_start_verification => 'ফোন নম্বর যাচাই করুন';

  @override
  String get blue_check_enter_profile => 'প্রোফাইলের তথ্য দিন';

  @override
  String get blue_check_verified => 'ফোন নম্বর যাচাই হয়েছে';

  @override
  String get blue_check_benefit_setup =>
      'সুবিধার জন্য প্রোফাইলের অসম্পূর্ণ তথ্য পূরণ করুন। যাচাইকৃত ব্যাজ ও সুবিধা পাওয়ার যোগ্যতা আলাদাভাবে নির্ধারিত হয়।';

  @override
  String get blue_check_privacy =>
      'যাচাইয়ের SMS পাঠাতে এবং অপব্যবহার ঠেকাতে আপনার ফোন নম্বর ব্যবহার করি।';

  @override
  String get blue_check_region => 'দেশ / অঞ্চল';

  @override
  String get blue_check_phone => 'ফোন নম্বর';

  @override
  String get blue_check_code => 'যাচাইকরণ কোড (৪–১০ অঙ্ক)';

  @override
  String get blue_check_send => 'কোড পাঠান';

  @override
  String get blue_check_confirm => 'কোড যাচাই করুন';

  @override
  String get blue_check_resend => 'আবার কোড পাঠান';

  @override
  String get blue_check_restart => 'আবার শুরু / নম্বর পরিবর্তন';

  @override
  String get blue_check_save => 'প্রোফাইলের তথ্য সংরক্ষণ';

  @override
  String blue_check_expires(int seconds) {
    return 'কোডের মেয়াদ শেষ হবে $seconds সেকেন্ডে';
  }

  @override
  String blue_check_wait(int seconds) {
    return '$seconds সেকেন্ড পরে আবার শুরু বা পাঠাতে পারবেন';
  }

  @override
  String get blue_check_error_input => 'তথ্য যাচাই করে আবার চেষ্টা করুন।';

  @override
  String get blue_check_error_region => 'সমর্থিত দেশ বা অঞ্চল বেছে নিন।';

  @override
  String get blue_check_error_network =>
      'নেটওয়ার্ক যাচাই করা যায়নি। সংযোগ পরীক্ষা করে আবার চেষ্টা করুন।';

  @override
  String get blue_check_error_disabled =>
      'এখন ফোন যাচাই করা যাচ্ছে না। পরে চেষ্টা করুন।';

  @override
  String get blue_check_error_conflict =>
      'আগের অনুরোধের সঙ্গে দ্বন্দ্ব হয়েছে। অপেক্ষার সময় শেষে আবার শুরু করুন।';

  @override
  String get blue_check_error_pending =>
      'SMS অনুরোধ প্রক্রিয়াধীন। একই অনুরোধ পরীক্ষা করতে আবার চেষ্টা করুন।';

  @override
  String get blue_check_error_expired =>
      'কোডের মেয়াদ শেষ। নতুন কোড পেতে আবার শুরু করুন।';

  @override
  String get blue_check_error_code =>
      'কোড ভুল। SMS পরীক্ষা করে আবার চেষ্টা করুন।';

  @override
  String get blue_check_error_limited =>
      'অনেকবার চেষ্টা করা হয়েছে। আবার চেষ্টা করার আগে অপেক্ষা করুন।';

  @override
  String get blue_check_error_phone_in_use =>
      'এই নম্বরটি ইতিমধ্যে যাচাই করা হয়েছে। অন্য একটি মোবাইল নম্বর ব্যবহার করুন।';

  @override
  String get blue_check_change_number => 'অন্য নম্বর দিয়ে যাচাই করুন';

  @override
  String get blue_check_error_unavailable =>
      'ফল নিশ্চিত করা যায়নি। একই অনুরোধ আবার চেষ্টা করুন অথবা অপেক্ষার সময় শেষে আবার শুরু করুন।';

  @override
  String get achieve => 'অর্জন';

  @override
  String get ads_available_time =>
      'বিজ্ঞাপনগুলি দেখার জন্য পরবর্তী উপলভ্য সময়';

  @override
  String get anonymous => 'বেনামে';

  @override
  String get anonymous_mode => 'বেনাম মোড';

  @override
  String get block_user_label => 'ব্যবহারকারীদের অবরুদ্ধ করা';

  @override
  String get button_cancel => 'বাতিল';

  @override
  String get button_complete => 'সম্পন্ন';

  @override
  String get button_login => 'সাইন ইন';

  @override
  String get button_ok => 'নিশ্চিত করুন';

  @override
  String get comments => 'মন্তব্য';

  @override
  String get common_all => 'সব';

  @override
  String get common_fail => 'ব্যর্থ';

  @override
  String get common_retry_label => 'আবার চেষ্টা করুন';

  @override
  String get common_success => 'সাফল্য';

  @override
  String get common_text_no_data => 'কোনও ডেটা পাওয়া যায় না।';

  @override
  String get common_text_no_search_result =>
      'কোনও অনুসন্ধানের ফলাফল পাওয়া যায় নি।';

  @override
  String get common_text_search_error => 'অনুসন্ধানের সময় একটি ত্রুটি ঘটেছে।';

  @override
  String get common_text_search_recent_label => 'সাম্প্রতিক অনুসন্ধান';

  @override
  String get common_text_search_result_label => 'অনুসন্ধান ফলাফল';

  @override
  String get goonghap_activities_title => 'প্রস্তাবিত ক্রিয়াকলাপ';

  @override
  String get goonghap_artist_no_birthdate =>
      'এই আর্টিস্টের জন্ম তারিখ তথ্য না থাকায় সামঞ্জস্য দেখা সম্ভব নয়।';

  @override
  String get goonghap_agree_checkbox =>
      'আমি আমার প্রোফাইলে আমার লিঙ্গ এবং জন্মদিনের তথ্য সংরক্ষণ করতে সম্মত।';

  @override
  String get goonghap_analyze_start => 'Goong-Hap বিশ্লেষণ শুরু করুন';

  @override
  String get goonghap_analyzing => 'সামঞ্জস্য বিশ্লেষণ।';

  @override
  String get goonghap_analyzing_prepare => 'প্রস্তুতি';

  @override
  String get goonghap_birthday => 'জন্মের তারিখ';

  @override
  String get goonghap_birthtime => 'জন্ম সময়';

  @override
  String get goonghap_couple_style => 'দম্পতি শৈলী';

  @override
  String get goonghap_duplicate_data_title =>
      'ইতিমধ্যে বিদ্যমান Goong-Hap ডেটা';

  @override
  String get goonghap_gender => 'লিঙ্গ';

  @override
  String get goonghap_gender_female => 'মহিলা';

  @override
  String get goonghap_gender_male => 'পুরুষ';

  @override
  String get goonghap_idol_style => 'প্রতিমা শৈলী';

  @override
  String get goonghap_new => 'নতুন গং-হ্যাপ দেখুন';

  @override
  String get goonghap_page_title => 'Goong-Hap';

  @override
  String get goonghap_purchase_confirm_message =>
      'গং-হ্যাপের ফলাফলগুলি পরীক্ষা করতে 100 স্টার ক্যান্ডি ব্যবহার করুন।';

  @override
  String get goonghap_remain_star_candy => 'অবশিষ্ট তারকা ক্যান্ডি';

  @override
  String get goonghap_result_not_found => 'এটি গং-হ্যাপ নয় 😔';

  @override
  String get goonghap_share_hashtag => '#পিকনিক #피크닠 #아이돌궁합 #GONGHAP #피크닠궁합';

  @override
  String goonghap_share_message(String artistName) {
    return '$artistName এর সাথে আমার চকচকে রসায়ন Goong-Hap কত শতাংশ? আমার হৃদয় দৌড়!';
  }

  @override
  String get goonghap_snackbar_error => 'একটি ত্রুটি ঘটেছে।';

  @override
  String get goonghap_snackbar_need_gender => 'একটি লিঙ্গ নির্বাচন করুন।';

  @override
  String get goonghap_snackbar_start => 'সামঞ্জস্য বিশ্লেষণ শুরু করুন।';

  @override
  String get goonghap_style_title => 'Goong-Hap শৈলী';

  @override
  String get goonghap_time_slot1 => 'ইঁদুরের ঘন্টা|(23:00-01:00)|🐀';

  @override
  String get goonghap_time_slot10 => 'মোরগের সময়|(17:00-19:00)|🐔';

  @override
  String get goonghap_time_slot11 => 'কুকুরের ঘন্টা|(19:00-21:00)|🐕';

  @override
  String get goonghap_time_slot12 => 'শুয়োরের সময়|(21:00-23:00)|🐖';

  @override
  String get goonghap_time_slot2 => 'ষাঁড়ের ঘন্টা|(01:00-03:00)|🐂';

  @override
  String get goonghap_time_slot3 => 'বাঘের ঘন্টা|(03:00-05:00)|🐅';

  @override
  String get goonghap_time_slot4 => 'খরগোশের সময়|(05:00-07:00)|🐇';

  @override
  String get goonghap_time_slot5 => 'ড্রাগনের সময়|(07:00-09:00)|🐉';

  @override
  String get goonghap_time_slot6 => 'সাপের সময়|(09:00-11:00)|🐍';

  @override
  String get goonghap_time_slot7 => 'ঘোড়ার ঘন্টা|(11:00-13:00)|🐎';

  @override
  String get goonghap_time_slot8 => 'ভেড়ার ঘন্টা|(13:00-15:00)|🐑';

  @override
  String get goonghap_time_slot9 => 'বানরের সময়|(15:00-17:00)|🐒';

  @override
  String get goonghap_tips_title => 'Goong-Hapর টিপস';

  @override
  String get goonghap_user_style => 'ব্যবহারকারী শৈলী';

  @override
  String get goonghap_waiting_message => 'দয়া করে এক মুহুর্ত অপেক্ষা করুন।';

  @override
  String get goonghap_warning_exit =>
      'আপনি যদি স্ক্রিনটি ছেড়ে যান তবে আপনাকে আবার বিশ্লেষণ করতে হবে।';

  @override
  String get dialog_button_cancel => 'বাতিল';

  @override
  String get dialog_button_ok => 'নিশ্চিত করুন';

  @override
  String get dialog_caution => '🚫 সতর্কতা 🚫';

  @override
  String get dialog_content_ads_exhausted =>
      'সমস্ত বিজ্ঞাপন ক্লান্ত হয়ে গেছে। পরের বার আবার চেষ্টা করুন।';

  @override
  String get dialog_content_login_required => 'লগইন প্রয়োজন';

  @override
  String get dialog_message_can_resignup =>
      'আপনি এখনই আপনার সদস্যপদ বাতিল করলে আবার যোগদান করতে পারবেন?';

  @override
  String get dialog_message_purchase_failed =>
      'আপনার ক্রয়ের সাথে একটি ত্রুটি ছিল, দয়া করে পরে আবার চেষ্টা করুন।';

  @override
  String get dialog_message_purchase_success =>
      'আপনার ক্রয় সফলভাবে সম্পন্ন হয়েছে।';

  @override
  String get dialog_title_ads_exhausted => 'সমস্ত বিজ্ঞাপন ক্লান্ত';

  @override
  String get dialog_title_vote_fail => 'ভোটদান ব্যর্থ';

  @override
  String get dialog_will_delete_star_candy => 'স্টার ক্যান্ডি মুছে ফেলা হবে';

  @override
  String get dialog_withdraw_message =>
      'আপনি যদি আপনার সদস্যতা বাতিল করেন তবে পিকনিকের উপর আপনার তারকা ক্যান্ডি এবং অ্যাকাউন্টের তথ্য অবিলম্বে মুছে ফেলা হবে এবং আপনি আবার যোগদানের সময় আপনার বিদ্যমান তথ্য এবং ডেটা পুনরুদ্ধার করা হবে না।';

  @override
  String get dialog_withdraw_title => 'আপনি কি নিশ্চিত যে আপনি চলে যেতে চান?';

  @override
  String get error_action_failed => 'অপারেশন করার সময় একটি ত্রুটি ঘটেছে।';

  @override
  String get error_content_parse =>
      'সামগ্রীটি পার্স করার সময় একটি ত্রুটি ঘটেছে।';

  @override
  String get error_invalid_data => 'অবৈধ ডেটা।';

  @override
  String get error_network_connection => 'আপনার নেটওয়ার্ক সংযোগ পরীক্ষা করুন।';

  @override
  String get error_request_timeout => 'অনুরোধ সময়সীমা শেষ।';

  @override
  String get error_title => 'ত্রুটি';

  @override
  String get error_unknown => 'একটি অজানা ত্রুটি ঘটেছে।';

  @override
  String get faq_category_all => 'সব';

  @override
  String get fortune_advice => 'পরামর্শ';

  @override
  String get fortune_button_title => 'আমার শিল্পীর ভাগ্য টেলার';

  @override
  String get fortune_career => 'ব্যবসায়ের ভাগ্য';

  @override
  String get fortune_health => 'স্বাস্থ্য ভাগ্য';

  @override
  String get fortune_honor => 'সম্মান';

  @override
  String get fortune_lack_of_star_candy_message =>
      'পুরষ্কার তারকা ক্যান্ডিস এখানে ব্যবহার করা যাবে না। 😥';

  @override
  String get fortune_lack_of_star_candy_title =>
      'আপনার কাছে পর্যাপ্ত স্টার ক্যান্ডি নেই। দোকানের স্ক্রিনে সরানো।';

  @override
  String get fortune_lucky_color => 'ভাগ্যবান রঙ';

  @override
  String get fortune_lucky_days => 'সপ্তাহের ভাগ্যবান দিনগুলি';

  @override
  String get fortune_lucky_keyword => 'ভাগ্যবান কীওয়ার্ড';

  @override
  String get fortune_lucky_number => 'ভাগ্যবান সংখ্যা';

  @override
  String get fortune_money => 'ভাগ্য বলছি';

  @override
  String get fortune_month1 => 'ভাগ্য জানুয়ারির জন্য';

  @override
  String get fortune_month10 => 'অক্টোবরের জন্য ভাগ্য';

  @override
  String get fortune_month11 => 'নভেম্বরের জন্য ভাগ্য';

  @override
  String get fortune_month12 => 'ডিসেম্বরের জন্য ভাগ্য';

  @override
  String get fortune_month2 => 'ফেব্রুয়ারির জন্য ভাগ্য';

  @override
  String get fortune_month3 => 'মার্চ জন্য ভাগ্য';

  @override
  String get fortune_month4 => 'ভাগ্য এপ্রিলের জন্য';

  @override
  String get fortune_month5 => 'সৌভাগ্য মে জন্য';

  @override
  String get fortune_month6 => 'ভাগ্য জুনের জন্য';

  @override
  String get fortune_month7 => 'জুলাইয়ের জন্য ভাগ্য';

  @override
  String get fortune_month8 => 'আগস্টের জন্য ভাগ্য';

  @override
  String get fortune_month9 => 'ভাগ্য সেপ্টেম্বরের জন্য';

  @override
  String get fortune_monthly => 'মাসিক ভাগ্য';

  @override
  String get fortune_relationship => 'আন্তঃব্যক্তিক';

  @override
  String get fortune_total_title => 'বিস্তৃত ভাগ্য';

  @override
  String get fortune_with_me => 'আমার সাথে গং-হ্যাপ';

  @override
  String get hint_library_add => 'অ্যালবামের নাম';

  @override
  String get hint_nickname_input => 'দয়া করে একটি ডাক নাম লিখুন।';

  @override
  String get image_save_success => 'চিত্রটি সংরক্ষণ করা হয়েছে।';

  @override
  String get label_ads_exceeded =>
      'আপনি এই বোতামটির জন্য বিজ্ঞাপনগুলি দেখতে পারেন তার সংখ্যা ছাড়িয়ে গেছেন।';

  @override
  String get label_ads_get_star_candy => 'বিজ্ঞাপন থেকে স্টার ক্যান্ডি পান';

  @override
  String get label_ads_get_cotton_candy => 'বিজ্ঞাপন থেকে কটন ক্যান্ডি পান';

  @override
  String free_charge_ads_reward(String reward) {
    return '+কটন ক্যান্ডি $reward অর্জিত';
  }

  @override
  String label_ads_limits(int hourly, int daily) {
    return '$hourly প্রতি ঘন্টা, $daily প্রতিদিন';
  }

  @override
  String label_ads_limit_reached_hourly(int used, int limit) {
    return 'প্রতি ঘণ্টার সীমা পূর্ণ হয়েছে ($used/$limit)';
  }

  @override
  String label_ads_limit_reached_daily(int used, int limit) {
    return 'দৈনিক সীমা পূর্ণ হয়েছে ($used/$limit)';
  }

  @override
  String get label_ads_load_fail =>
      'বিজ্ঞাপন লোড করতে ব্যর্থ। আবার চেষ্টা করুন।';

  @override
  String get label_ads_temporarily_unavailable =>
      'এই বিজ্ঞাপন সাময়িকভাবে অনুপলব্ধ। অনুগ্রহ করে অন্য বিজ্ঞাপন চেষ্টা করুন।';

  @override
  String get label_ads_sdk_init_fail =>
      'এসডিকে সূচনা ব্যর্থ হয়েছে। আবার চেষ্টা করুন।';

  @override
  String get label_ads_show_fail => 'বিজ্ঞাপন দেখাতে ব্যর্থ। আবার চেষ্টা করুন।';

  @override
  String get label_agreement_privacy =>
      'ব্যক্তিগত তথ্য সংগ্রহ এবং ব্যবহারের সম্মতি';

  @override
  String get label_agreement_terms => 'ব্যবহারের শর্তাদি গ্রহণ করুন';

  @override
  String get label_album_add => 'একটি নতুন অ্যালবাম যুক্ত করুন';

  @override
  String get label_article_comment_empty => 'প্রথম মন্তব্য করুন!';

  @override
  String get label_asia_recommendation => 'এশিয়া বাছাই';

  @override
  String get label_bonus => 'বোনাস';

  @override
  String get label_button_agreement => 'গ্রহণ';

  @override
  String get label_button_close => 'বন্ধ';

  @override
  String get label_button_recharge => 'চার্জিং';

  @override
  String get label_button_view_policy => 'নীতি দেখুন';

  @override
  String get label_button_vote => 'ভোট';

  @override
  String get label_celeb_gallery => 'শিল্পী গ্যালারী';

  @override
  String get label_celeb_recommend => 'শিল্পী সুপারিশ';

  @override
  String get label_checkbox_entire_use => 'সম্পূর্ণ ব্যবহার';

  @override
  String get label_draw_image => 'একটি এলোমেলো চিত্র জয়ের সুযোগ';

  @override
  String get label_dropdown_oldest => 'প্রাচীনতম';

  @override
  String get label_dropdown_recent => 'নতুন';

  @override
  String get label_global_recommendation => 'গ্লোবাল পিক';

  @override
  String get label_hint_comment => 'একটি মন্তব্য দিন।';

  @override
  String get label_home_current_vote => 'চলমান ভোট';

  @override
  String get label_input_input => 'ইনপুট';

  @override
  String get label_korean_recommendation => 'কোরিয়ান বাছাই';

  @override
  String get label_last_provider => 'সাম্প্রতিক';

  @override
  String get label_library_save => 'গ্রন্থাগার সংরক্ষণ করুন';

  @override
  String get label_library_tab_ai_photo => 'এআই ফটো';

  @override
  String get label_library_tab_library => 'গ্রন্থাগার';

  @override
  String get label_library_tab_pic => 'ছবি';

  @override
  String get label_loading_ads => 'বিজ্ঞাপন লোড হচ্ছে';

  @override
  String get label_mission_get_star_candy => 'মিশনগুলি থেকে স্টার ক্যান্ডি পান';

  @override
  String get label_mission_get_bonus_star_candy =>
      'মিশন থেকে বোনাস স্টার ক্যান্ডি পান';

  @override
  String free_charge_mission_reward(String reward) {
    return '+বোনাস স্টার ক্যান্ডি $reward অর্জিত';
  }

  @override
  String get label_mission_short => 'মিশন';

  @override
  String get label_moveto_celeb_gallery => 'শিল্পী গ্যালারী যান';

  @override
  String get label_mypage_faq => 'FAQ';

  @override
  String get label_mypage_logout => 'লগ আউট';

  @override
  String get label_mypage_my_artist => 'আমার শিল্পী';

  @override
  String get label_mypage_no_artist => 'কোন শিল্পী নেই';

  @override
  String get label_mypage_notice => 'বিজ্ঞপ্তি';

  @override
  String get label_mypage_notifications => 'বিজ্ঞপ্তি বাক্স';

  @override
  String get label_mypage_picnic_id => 'পিকনিক আইডি';

  @override
  String get label_mypage_privacy_policy => 'গোপনীয়তা নীতি';

  @override
  String get label_mypage_setting => 'সেটিংস';

  @override
  String get label_mypage_should_login => 'সাইন ইন করুন';

  @override
  String get label_mypage_terms_of_use => 'ব্যবহারের শর্তাদি';

  @override
  String get label_mypage_vote_history => 'স্টারক্যান্ডি ভোটদানের ইতিহাস';

  @override
  String get label_mypage_withdrawal => 'প্রত্যাহার';

  @override
  String get label_no_celeb => 'আপনার কাছে এখনও কোনও শিল্পী বুকমার্ক নেই!';

  @override
  String get label_pic_chart => 'ছবি চার্ট';

  @override
  String get label_pic_pic_save_gallery => 'গ্যালারী সংরক্ষণ করুন';

  @override
  String get label_read_more_comment => 'আরও মন্তব্য';

  @override
  String get label_reply => 'একটি উত্তর জবাব';

  @override
  String get label_retry => 'পুনরায় চেষ্টা করা';

  @override
  String get label_setting_alarm => 'বিজ্ঞপ্তি';

  @override
  String get label_setting_appinfo => 'অ্যাপ্লিকেশন তথ্য';

  @override
  String get label_setting_current_version => 'বর্তমান সংস্করণ';

  @override
  String get label_setting_event_alarm => 'ইভেন্ট বিজ্ঞপ্তি';

  @override
  String get label_setting_event_alarm_desc => 'ঘটনা এবং ঘটনা।';

  @override
  String get label_setting_language => 'ভাষা সেটিংস';

  @override
  String get label_setting_push_alarm => 'বিজ্ঞপ্তিগুলি ধাক্কা';

  @override
  String get label_setting_recent_version => 'সর্বশেষ সংস্করণ';

  @override
  String get label_setting_recent_version_up_to_date => 'সর্বশেষ সংস্করণ';

  @override
  String get label_setting_remove_cache => 'ক্যাশে মেমরি মুছুন';

  @override
  String get label_setting_storage => 'স্টোরেজ পরিচালনা করুন';

  @override
  String get label_star_candy_pouch => 'স্টার ক্যান্ডি থলি';

  @override
  String get label_tabbar_vote_active => 'অগ্রগতি';

  @override
  String get label_tabbar_vote_end => 'বন্ধ';

  @override
  String label_time_ago_day(int day) {
    return '$day দিন আগে';
  }

  @override
  String label_time_ago_hour(int hour) {
    return '$hour ঘন্টা আগে';
  }

  @override
  String get label_time_ago_right_now => 'ঠিক এক মুহুর্ত আগে';

  @override
  String get label_title_report => 'একটি প্রতিবেদন করুন';

  @override
  String get label_unlimited_rewards => 'সীমাহীন পুরষ্কার';

  @override
  String get label_vote_end => 'জরিপ বন্ধ করুন';

  @override
  String get label_vote_reward_list => 'পুরষ্কার তালিকা';

  @override
  String get label_vote_screen_title => 'ভোট';

  @override
  String get label_vote_upcoming => 'ভোটদান শুরু না হওয়া পর্যন্ত';

  @override
  String get label_watch_ads_short => 'দেখুন';

  @override
  String get lable_my_celeb => 'আমার শিল্পী';

  @override
  String get message_error_occurred => 'একটি ত্রুটি ঘটেছে।';

  @override
  String get message_noitem_vote_active => 'বর্তমানে কোনও সক্রিয় পোল নেই।';

  @override
  String get message_noitem_vote_end => 'বর্তমানে কোনও বন্ধ পোল নেই।';

  @override
  String get message_noitem_vote_upcoming => 'বর্তমানে আসন্ন কোনও পোল নেই।';

  @override
  String get message_pic_pic_save_fail => 'চিত্র সংরক্ষণ ব্যর্থ হয়েছে।';

  @override
  String get message_pic_pic_save_success => 'চিত্রটি সংরক্ষণ করা হয়েছে।';

  @override
  String get message_store_products_load_failed =>
      'পণ্যের তালিকা লোড করা যায়নি। অনুগ্রহ করে কিছুক্ষণ পরে আবার চেষ্টা করুন।';

  @override
  String get message_vote_is_ended => 'পোল বন্ধ';

  @override
  String get message_vote_is_upcoming => 'এটি একটি আসন্ন ভোট।';

  @override
  String get my_info => 'আমার তথ্য';

  @override
  String get mypage_setting => 'সেটিংস';

  @override
  String get nav_media => 'মিডিয়া';

  @override
  String get nickname_validation_error =>
      '20 টি অক্ষর বা তার চেয়ে কম, বিশেষ অক্ষরগুলি বাদ দিয়ে।';

  @override
  String get page_title_mypage => 'আমার পৃষ্ঠা';

  @override
  String get page_title_post_write => 'একটি পোস্ট তৈরি করুন';

  @override
  String get page_title_vote_detail => 'ভোট';

  @override
  String get popup_label_delete => 'মুছুন';

  @override
  String get post_anonymous => 'বেনামে পোস্টিং';

  @override
  String get post_board_already_exist => 'ইতিমধ্যে বিদ্যমান একটি বোর্ড।';

  @override
  String get post_board_create_request_complete =>
      'বোর্ড খোলার জন্য আপনার অনুরোধটি সম্পূর্ণ।';

  @override
  String get post_board_create_request_condition =>
      '*প্রতি আইডি প্রতি কেবলমাত্র একটি ছোটখাটো বোর্ড প্রয়োগ করা যেতে পারে।';

  @override
  String get post_board_request_label => 'অনুরোধ খোলা';

  @override
  String get post_comment_action_translate => 'অনুবাদ';

  @override
  String get post_comment_content_more => 'আরও';

  @override
  String get post_comment_delete_confirm =>
      'আপনি কি মন্তব্যটি মুছতে চান তা নিশ্চিত?';

  @override
  String get post_comment_delete_fail => 'মন্তব্য মুছে ফেলা ব্যর্থ।';

  @override
  String get post_comment_deleted_comment => 'এটি একটি মুছে ফেলা মন্তব্য।';

  @override
  String get post_comment_like_processing_fail => 'মত প্রক্রিয়া করতে ব্যর্থ।';

  @override
  String get post_comment_loading_fail => 'মন্তব্য লোড করতে ব্যর্থ।';

  @override
  String get post_comment_register_fail => 'মন্তব্য নিবন্ধকরণ ব্যর্থ।';

  @override
  String get post_comment_registered_comment =>
      'আপনার মন্তব্য নিবন্ধিত হয়েছে।';

  @override
  String get post_comment_reported_comment => 'এটি একটি প্রতিবেদন মন্তব্য।';

  @override
  String get post_comment_translate_fail => 'অনুবাদ ব্যর্থ হয়েছে।';

  @override
  String get post_comment_translated => 'অনুবাদ';

  @override
  String get post_comment_write_label => 'একটি মন্তব্য লিখুন';

  @override
  String get post_content_placeholder => 'কিছু লিখুন দয়া করে।';

  @override
  String get post_delete_scrap_confirm => 'আপনি কি স্ক্র্যাপটি মুছতে চান?';

  @override
  String get post_delete_scrap_title => 'একটি স্ক্র্যাপ মুছুন';

  @override
  String get post_flagged => 'অনুপযুক্ত সামগ্রী রয়েছে';

  @override
  String get post_go_to_boards => 'বোর্ডে যান';

  @override
  String get post_header_publish => 'প্রকাশনা';

  @override
  String get post_header_temporary_save => 'খসড়া';

  @override
  String get post_hint_title => 'একটি শিরোনাম লিখুন দয়া করে।';

  @override
  String get post_hyperlink => 'হাইপারলিঙ্কস';

  @override
  String get post_insert_link => 'লিঙ্কগুলি সন্নিবেশ করা';

  @override
  String get post_minor_board_condition =>
      'দয়া করে কমপক্ষে 5 টি অক্ষরের একটি বিবরণ লিখুন এবং 20 টিরও বেশি অক্ষরের বেশি নেই।';

  @override
  String get post_minor_board_description => 'মাইনর বুলেটিন বোর্ডের বিবরণ';

  @override
  String get post_minor_board_description_input =>
      'আপনার ছোটখাটো বোর্ডের জন্য একটি বিবরণ লিখুন।';

  @override
  String get post_minor_board_name => 'মাইনর বোর্ডের নাম';

  @override
  String get post_minor_board_name_input =>
      'আপনার ছোটখাটো বোর্ডের জন্য একটি নাম লিখুন।';

  @override
  String get post_my_compatibilities => 'আমার সামঞ্জস্য';

  @override
  String get post_my_written_post => 'আমি লিখেছি পোস্ট';

  @override
  String get post_my_written_reply => 'মন্তব্য আমি লিখেছি';

  @override
  String get post_my_written_scrap => 'আমার স্ক্র্যাপস';

  @override
  String get post_no_comment => 'কোন মন্তব্য।';

  @override
  String get post_not_found => 'কোনও পোস্ট পাওয়া যায় নি।';

  @override
  String get post_deleted_title => 'মুছে ফেলা পোস্ট';

  @override
  String get post_deleted_desc => 'এই পোস্টটি লেখক দ্বারা মুছে ফেলা হয়েছে।';

  @override
  String get post_report_fail => 'প্রতিবেদন ব্যর্থ হয়েছে।';

  @override
  String get post_report_label => 'একটি প্রতিবেদন করুন';

  @override
  String get post_report_other_input => 'দয়া করে অন্য কোনও কারণে লিখুন।';

  @override
  String get post_report_reason_1 => 'অযৌক্তিক পোস্ট';

  @override
  String get post_report_reason_2 => 'যৌনতাবাদী, বর্ণবাদী পোস্ট';

  @override
  String get post_report_reason_3 => 'আপত্তিকর অশ্লীলতাযুক্ত পোস্ট';

  @override
  String get post_report_reason_4 => 'বিজ্ঞাপন/প্রচারমূলক পোস্ট';

  @override
  String get post_report_reason_5 => 'অন্য';

  @override
  String get post_report_reason_input =>
      'আপনার প্রতিবেদনের জন্য একটি কারণ নির্বাচন করুন।';

  @override
  String get post_report_reason_label => 'রিপোর্টিংয়ের কারণ';

  @override
  String get post_report_success => 'প্রতিবেদন সম্পূর্ণ।';

  @override
  String get post_title_placeholder => 'একটি শিরোনাম লিখুন দয়া করে।';

  @override
  String get post_youtube_link => 'ইউটিউব লিঙ্ক';

  @override
  String get purchase_confirm_button => 'ক্রয়';

  @override
  String get purchase_confirm_message =>
      'আপনি কি নিম্নলিখিত আইটেমটি কিনতে চান?';

  @override
  String get purchase_confirm_title => 'ক্রয় নিশ্চিতকরণ';

  @override
  String get previousTransactionPendingError =>
      'আপনার আগের অর্থ প্রদান এখনও স্টোর দ্বারা প্রক্রিয়া করা হচ্ছে। শীঘ্রই আবার চেষ্টা করুন।';

  @override
  String get purchase_in_progress_message =>
      'ক্রয় চলছে। দয়া করে এক মুহুর্ত অপেক্ষা করুন।';

  @override
  String get purchase_initializing_message =>
      'সূচনা এক মুহুর্তে আবার চেষ্টা করুন।';

  @override
  String get purchase_cancelled_message => 'ক্রয় বাতিল করা হয়েছে।';

  @override
  String get purchase_payment_amount => 'অর্থ প্রদানের পরিমাণ';

  @override
  String get purchase_web_message =>
      'যারা অ্যাপটি দিয়ে অর্থ প্রদান করতে পারবেন না তাদের জন্য এটি অর্থ প্রদানের উইন্ডো।\n আগে থেকে এলোমেলো আইডি অনুলিপি করুন।\n এটি অনুলিপি করার পরে, অর্থ প্রদানের সাথে এগিয়ে যেতে নীচের বোতামটি ক্লিক করুন।';

  @override
  String get qna_content => 'বিষয়বস্তু';

  @override
  String get qna_create_page_title => 'তদন্ত তৈরি করুন';

  @override
  String get qna_no_inquiries => 'কোনও তদন্তের ইতিহাস নেই';

  @override
  String get qna_status_closed => 'বন্ধ';

  @override
  String get qna_status_open => 'খোলা';

  @override
  String get qna_submit_button => 'তদন্ত জমা দিন';

  @override
  String get qna_title => 'শিরোনাম';

  @override
  String get replies => 'মন্তব্য';

  @override
  String get reward => 'পুরষ্কার';

  @override
  String get save => 'সংরক্ষণ';

  @override
  String get seconds => 'সেকেন্ড';

  @override
  String get share => 'ভাগ';

  @override
  String get text_community_board_search => 'শিল্পী বোর্ড অনুসন্ধান';

  @override
  String get text_community_post_search => 'অনুসন্ধান';

  @override
  String get text_copied => 'কপি করা হয়েছে।';

  @override
  String get ban_support_instruction =>
      'নীচের লগগুলি অনুলিপি করুন এবং সহায়তার সাথে যোগাযোগ করুন।';

  @override
  String get action_copy => 'কপি';

  @override
  String get text_draw_image =>
      'পুরো গ্যালারী থেকে 1 টি চিত্রের মালিকানা নিশ্চিত করেছে।';

  @override
  String get text_hint_search => 'শিল্পীদের জন্য অনুসন্ধান করুন';

  @override
  String get text_moveto_celeb_gallery =>
      'নির্বাচিত শিল্পীর বাড়িতে নেভিগেট করুন।';

  @override
  String get text_need_recharge => 'চার্জিং প্রয়োজন।';

  @override
  String get text_no_search_result => 'কোনও অনুসন্ধানের ফলাফল নেই।';

  @override
  String get text_purchase_vat_included => '*দাম ভ্যাট অন্তর্ভুক্ত।';

  @override
  String get text_vote_complete => 'ভোট সম্পূর্ণ';

  @override
  String text_vote_gap_behind_leader(String gap) {
    return '১ম স্থান থেকে $gap ভোট পিছিয়ে!';
  }

  @override
  String text_vote_rank(int rank) {
    return 'র‌্যাঙ্ক $rank';
  }

  @override
  String get text_vote_rank_in_reward => 'পুরষ্কারে র‌্যাঙ্ক';

  @override
  String get text_vote_where_is_my_bias => 'আমার প্রিয় কোথায়?';

  @override
  String get title_dialog_library_add => 'একটি নতুন অ্যালবাম যুক্ত করুন';

  @override
  String get title_select_language => 'একটি ভাষা নির্বাচন করুন';

  @override
  String get toast_bookmark_added => 'বুকমার্কে যোগ করা হয়েছে।';

  @override
  String get toast_bookmark_removed => 'বুকমার্ক থেকে সরানো হয়েছে।';

  @override
  String get toast_max_five_celeb =>
      'আপনি আপনার নিজের পাঁচটি শিল্পী যুক্ত করতে পারেন।';

  @override
  String get update_button => 'আপডেট';

  @override
  String get update_cannot_open_appstore => 'আমি অ্যাপ স্টোরটি খুলতে পারি না।';

  @override
  String get update_required_title => 'একটি আপডেট প্রয়োজন।';

  @override
  String get views => 'ভিউ';

  @override
  String get vote_item_request_can_apply => 'প্রয়োগ করতে পারেন';

  @override
  String get vote_item_request_search_artist => 'অনুসন্ধান শিল্পী';

  @override
  String get vote_item_request_status => 'অনুরোধ স্থিতি';

  @override
  String get vote_item_request_status_approved => 'অনুমোদিত';

  @override
  String get vote_item_request_status_pending => 'মুলতুবি';

  @override
  String get vote_item_request_status_rejected => 'প্রত্যাখ্যান';

  @override
  String get vote_item_request_submit => 'জমা দিন';

  @override
  String get vote_item_request_title => 'ভোট শিল্পীর অনুরোধ';

  @override
  String get vote_share_message => 'ভোট!';

  @override
  String get vote_completed_message => 'আমি ভোট দিয়েছি!';

  @override
  String get voting_share_benefit_text =>
      'প্রতি 100 ভোটের জন্য 1 বোনাস স্টার ক্যান্ডি পান!';

  @override
  String get cancel => 'বাতিল';

  @override
  String get confirm => 'নিশ্চিত করুন';

  @override
  String get loading => 'লোড হচ্ছে ...';

  @override
  String get retry => 'পুনরায় চেষ্টা করুন';

  @override
  String get update => 'আপডেট';

  @override
  String get ban_title => 'অ্যাকাউন্ট স্থগিত';

  @override
  String get ban_message =>
      'অনুপযুক্ত ক্রিয়াকলাপের কারণে আপনার অ্যাকাউন্টটি সাময়িকভাবে স্থগিত করা হয়েছে।';

  @override
  String get ban_contact =>
      'আপনার যদি কোনও প্রশ্ন থাকে তবে দয়া করে গ্রাহক পরিষেবার সাথে যোগাযোগ করুন।';

  @override
  String get goonghap_empty_state_title => 'কোনও Goong-Hapর তথ্য নেই';

  @override
  String get goonghap_empty_state_subtitle =>
      'আপনার প্রথম Goong-Hap তৈরি করুন!';

  @override
  String get goonghap_login_required_title => 'লগইন প্রয়োজন';

  @override
  String get goonghap_login_required_subtitle =>
      'আপনার সামঞ্জস্যের ফলাফল দেখতে লগইন করুন';

  @override
  String get goonghap_login_button => 'লগইন';

  @override
  String get network_error_title => 'নেটওয়ার্ক ত্রুটি';

  @override
  String get network_error_message => 'আপনার ইন্টারনেট সংযোগ পরীক্ষা করুন।';

  @override
  String get notice_pinned => 'পিনড';

  @override
  String get title_dialog_error => 'ত্রুটি';

  @override
  String get vote_item_request_waiting => 'অপেক্ষা করছি';

  @override
  String get capture_failed => 'ক্যাপচার ব্যর্থ';

  @override
  String get qna_submit_success => 'আপনার তদন্ত সফলভাবে জমা দেওয়া হয়েছে';

  @override
  String get qna_list_title => 'আমার অনুসন্ধান';

  @override
  String get starCandy100 => '100 তারকা ক্যান্ডি';

  @override
  String get starCandy200 => '200 তারকা ক্যান্ডি';

  @override
  String get starCandy600 => '600 স্টার ক্যান্ডি';

  @override
  String get starCandy1000 => '1000 স্টার ক্যান্ডি';

  @override
  String get starCandy2000 => '2,000 তারা ক্যান্ডি';

  @override
  String get starCandy3000 => '3,000 তারা ক্যান্ডি';

  @override
  String get starCandy4000 => '4,000 তারা ক্যান্ডি';

  @override
  String get starCandy5000 => '5,000 স্টার ক্যান্ডি';

  @override
  String get update_required_message => 'অ্যাপ্লিকেশন আপডেট প্রয়োজন';

  @override
  String get vote_item_request_no_search_results =>
      'কোনও অনুসন্ধানের ফলাফল নেই';

  @override
  String get jma_voting_my_star_candy => 'আমার তারকা ক্যান্ডি';

  @override
  String get jma_voting_usable_jma_votes => 'উপলব্ধ জেএমএ ভোট';

  @override
  String get jma_voting_use_all => 'সব ব্যবহার করুন';

  @override
  String get jma_voting_input_amount =>
      'দয়া করে স্টার ক্যান্ডির পরিমাণ লিখুন।';

  @override
  String get jma_voting_daily_limit_error =>
      'আপনি প্রতিদিন 5 বার পর্যন্ত ভোট দিতে পারেন।';

  @override
  String get jma_voting_exchange_failed =>
      'স্টার ক্যান্ডি বিনিময় করার সময় একটি ত্রুটি ঘটেছে। আবার চেষ্টা করুন।';

  @override
  String get jma_voting_daily_limit_title => 'ভোটের সীমা';

  @override
  String get jma_voting_exchange_failed_title => 'এক্সচেঞ্জ ব্যর্থ হয়েছে';

  @override
  String get expiring_bonus_candy_guide =>
      'মেয়াদ শেষ হতে যাওয়া ক্যান্ডি নির্দেশিকা';

  @override
  String get qna_form_title_hint => 'কমপক্ষে 5 টি অক্ষরের একটি শিরোনাম লিখুন।';

  @override
  String get qna_form_content_hint =>
      'কমপক্ষে 10 টি অক্ষরের সামগ্রী লিখুন দয়া করে।';

  @override
  String get qna_attach_media => 'ফটো/ভিডিও সংযুক্ত করুন';

  @override
  String file_too_large_message(String fileName, int maxSize) {
    return '${fileName}__ ${maxSize}mb আকারের সীমা ছাড়িয়ে গেছে।';
  }

  @override
  String get qna_submit_fail => 'তদন্ত জমা দিতে ব্যর্থ';

  @override
  String qna_file_size_limit_notice(int maxSize) {
    return 'আপনি ${maxSize}mb পর্যন্ত ফাইলগুলি সংযুক্ত করতে পারেন।';
  }

  @override
  String get qna_cannot_send_message_closed =>
      'এই তদন্তটি বন্ধ হয়ে গেছে এবং আপনি আর বার্তা প্রেরণ করতে পারবেন না।';

  @override
  String get qna_message_sent_success => 'বার্তা সফলভাবে প্রেরণ।';

  @override
  String get qna_message_sent_fail => 'বার্তা পাঠাতে ব্যর্থ';

  @override
  String get qna_no_answer_yet => 'এখনও কোন উত্তর';

  @override
  String get qna_add_media_tooltip => 'মিডিয়া যোগ করুন';

  @override
  String get qna_load_fail_title => 'অনুসন্ধান লোড করতে ব্যর্থ';

  @override
  String get qna_category_label => 'বিভাগ';

  @override
  String get qna_category_required => 'অনুগ্রহ করে বিভাগ নির্বাচন করুন';

  @override
  String get qna_message_hint => 'বার্তা লিখুন';

  @override
  String get label_my_vote_history => 'আমার ভোটের ইতিহাস';

  @override
  String get bonus_candy_example_2_expire =>
      '__The_month_after_next__ 15 তম 00:00 (কেএসটি)';

  @override
  String get bonus_candy_example_earn_date => 'তারিখ উপার্জন';

  @override
  String get vote_item_request_status_unknown => 'অজানা';

  @override
  String get bonus_candy_expiration_policy_load_fail =>
      'মেয়াদোত্তীর্ণ বোনাস তথ্য লোড করতে ব্যর্থ।';

  @override
  String get bonus_candy_example_1_expire =>
      '__NEXT_MONTH__ 15 তম 00:00 (কেএসটি)';

  @override
  String get vote_item_request_status_in_progress => 'অগ্রগতি';

  @override
  String get bonus_candy_policy_2 =>
      '- ক্যান্ডি ব্যবহারের সময়, নিকটতম মেয়াদ শেষের তারিখ অনুযায়ী ক্রমান্বয়ে কাটা হয়। (কটন ক্যান্ডি -> বোনাস স্টার ক্যান্ডি -> স্টার ক্যান্ডি)';

  @override
  String goonghap_purchase_message(String artistName) {
    return 'আমি যদি আমার এবং $artistName এর মধ্যে গং-হ্যাপ স্কোর জানতে চাই?';
  }

  @override
  String get label_mypage_charge_history => 'চার্জ (অ্যাডমিন)';

  @override
  String get goonghap_time_slot_unknown => 'জানি না';

  @override
  String get label_popup_hide_7days => '7 দিনের জন্য দেখুন না';

  @override
  String get expiring_soon_bonus_candy => 'বোনাস স্টার ক্যান্ডি মেয়াদোত্তীর্ণ';

  @override
  String get bonus_candy_expiration_policy_earn_period => 'সময়কাল উপার্জন';

  @override
  String get message_setting_remove_cache => 'ক্যাশে মেমরি মোছা সম্পূর্ণ।';

  @override
  String get error_loading_more_comments =>
      'মন্তব্যটি লোড করার একটি ত্রুটি ছিল।';

  @override
  String get purchase_timeout_message =>
      'ক্রয় প্রসেসিং খুব বেশি সময় নিচ্ছে।\nপরে আবার চেষ্টা করুন।';

  @override
  String get purchase_payment_accepted_message =>
      'আপনার পেমেন্ট গৃহীত হয়েছে। প্রক্রিয়া শেষ হলে স্টার ক্যান্ডি স্বয়ংক্রিয়ভাবে যোগ হবে।\nঅনুগ্রহ করে আবার পেমেন্ট করবেন না।';

  @override
  String get purchase_payment_unconfirmed_message =>
      'আপনার পেমেন্ট এখনও নিশ্চিত হয়নি। স্টোরের পেমেন্ট স্ক্রিনে পেমেন্ট এখনও সম্পন্ন না-ও হয়ে থাকতে পারে।\nইতিমধ্যে পেমেন্ট করে থাকলে, প্রক্রিয়া শেষ হলে স্টার ক্যান্ডি স্বয়ংক্রিয়ভাবে যোগ হবে। অনুগ্রহ করে আবার পেমেন্ট করবেন না।';

  @override
  String get purchase_payment_pending_message =>
      'আপনার পেমেন্ট এখনো সম্পন্ন হয়নি। আপনি যদি নগদ বা ব্যাংক ট্রান্সফারের মতো ধীর পেমেন্ট পদ্ধতি বেছে নিয়ে থাকেন, অনুগ্রহ করে দোকানে বা ব্যাংকে গিয়ে পেমেন্ট সম্পন্ন করুন।\nপেমেন্ট সফল হলে স্টার ক্যান্ডি স্বয়ংক্রিয়ভাবে যোগ হবে। অনুগ্রহ করে আবার পেমেন্ট করবেন না।';

  @override
  String get label_tabbar_vote_upcoming => 'আসন্ন';

  @override
  String get bonus_candy_example_1_earn => '__Month__ 10 তম 14:00 (কেএসটি)';

  @override
  String get error_receipt_verification_failed =>
      'রসিদ যাচাইকরণ ব্যর্থ হয়েছে।';

  @override
  String get vote_item_request_status_cancelled => 'বাতিল';

  @override
  String get post_write_board_post => 'একটি পোস্ট তৈরি করুন';

  @override
  String get bonus_candy_policy_3 =>
      '- মেয়াদোত্তীর্ণ ক্যান্ডি পুনরুদ্ধার করা যায় না, তাই নির্ধারিত সময়ের মধ্যে ব্যবহার করুন।';

  @override
  String get message_update_nickname_fail =>
      'ডাকনাম পরিবর্তন ব্যর্থ হয়েছে।\nদয়া করে একটি আলাদা ডাক নাম নির্বাচন করুন।';

  @override
  String get bonus_candy_expiration_time_title => 'মেয়াদোত্তীর্ণ সময়';

  @override
  String get post_comment_action_show_translation => 'অনুবাদ দেখুন';

  @override
  String get fortune_lucky_direction => 'ভাগ্যের দিকনির্দেশ';

  @override
  String get error_message_login_failed => 'লগইন চলাকালীন একটি ত্রুটি ঘটেছে।';

  @override
  String get dialog_withdraw_button_ok => 'সাবস্ক্রাইব করা';

  @override
  String get goonghap_birthtime_subtitle => '(ঐচ্ছিক)';

  @override
  String get title_dialog_success => 'সাফল্য';

  @override
  String get bonus_candy_policy_title => 'Picnic! ক্যান্ডি নীতি';

  @override
  String get bonus_candy_example_expiration_date => 'মেয়াদ শেষ হওয়ার তারিখ';

  @override
  String get label_tab_free_charge_station => 'বিনামূল্যে চার্জিং স্টেশন';

  @override
  String get error_user_not_authenticated =>
      'আপনার সাইন ইন করতে হবে। আবার লগ ইন করুন।';

  @override
  String get text_dialog_vote_amount_should_not_zero =>
      'ভোটের সংখ্যা শূন্য হতে পারে না।';

  @override
  String get message_agreement_success => 'শর্তাদি গ্রহণ সম্পূর্ণ।';

  @override
  String get bonus_candy_earn_period_1_to_14 => '১ম 00:00:00 ~ ১৪তম 23:59:59';

  @override
  String get goonghap_snackbar_need_birthday =>
      'আপনার জন্ম তারিখ লিখুন দয়া করে।';

  @override
  String update_recommend_text(String version) {
    return 'একটি নতুন সংস্করণ ($version) উপলব্ধ।';
  }

  @override
  String get error_product_not_found => 'আমরা কেনা পণ্যটি খুঁজে পাইনি।';

  @override
  String get label_popup_close => 'বন্ধ';

  @override
  String get jma_voting_info_text =>
      '-বোনাস স্টার ক্যান্ডি জেএমএর জন্য দিনে 5 বার ভোট দেওয়ার জন্য ব্যবহার করা যেতে পারে।\n-প্রয়োজনীয় তারা ক্যান্ডি স্বয়ংক্রিয়ভাবে রূপান্তরিত হয়। (30 তারা ক্যান্ডি = 1 জেএমএ ভোট)\nভোটে অংশগ্রহণ স্বয়ংক্রিয়ভাবে আপনাকে জাকার্তা কনসার্টে প্রবেশ করবে।';

  @override
  String get vote_item_request_search_artist_hint =>
      'শিল্পী বা গোষ্ঠীর জন্য অনুসন্ধান করুন';

  @override
  String get bonus_candy_expiration_month_after_next =>
      'পরের 15 তম 00:00:00 এর পরে মাস';

  @override
  String get post_comment_action_show_original => 'সম্পূর্ণ পাঠ্য দেখুন';

  @override
  String get goonghap_snackbar_need_profile_save_agree =>
      'আপনার প্রোফাইল সংরক্ষণ করতে আপনার সম্মতি দিন।';

  @override
  String get qna_content_min_length =>
      'তদন্ত সামগ্রী কমপক্ষে 10 টি অক্ষর হতে হবে';

  @override
  String get post_ask_go_to_temporary_save_list => 'খসড়া তালিকায় যেতে চান?';

  @override
  String get label_pic_pic_synthesizing_image => 'একটি চিত্র কম্পোজিং ...';

  @override
  String get label_tab_buy_star_candy => 'স্টার ক্যান্ডি কিনুন';

  @override
  String jma_voting_max_votes_exceeded(int maxVotes) {
    return 'বর্তমান সর্বোচ্চ সম্ভাব্য ভোটগুলি হ\'ল $maxVotes।';
  }

  @override
  String jma_voting_daily_limit_remaining(int remaining, int max) {
    return 'আজকের অবশিষ্ট বোনাস ভোট: $remaining বার (সর্বোচ্চ $max বার)';
  }

  @override
  String get post_temporary_save_complete => 'খসড়া সম্পূর্ণ।';

  @override
  String get bonus_candy_example_title => 'উদাহরণ';

  @override
  String get label_pic_pic_initializing_camera => 'শুরু ক্যামেরা ...';

  @override
  String get post_write_post_recommend_write => 'একটি পোস্ট তৈরি করুন।';

  @override
  String get jma_voting_daily_limit_exhausted =>
      'আপনি আজকের জন্য সমস্ত বোনাস ভোট ব্যবহার করেছেন।';

  @override
  String get bonus_candy_policy_1 =>
      '- বোনাস স্টার ক্যান্ডি ও কটন ক্যান্ডির মেয়াদ শেষ হওয়ার তারিখ নির্ধারিত থাকে।';

  @override
  String get goonghap_perfect_score_exists_title => 'ইতিমধ্যে জিতেছে ডেটা মেলে';

  @override
  String get goonghap_duplicate_data_message =>
      'ইতিমধ্যে একই শর্তগুলির সাথে Goong-Hap ডেটা ইতিমধ্যে বিদ্যমান।';

  @override
  String label_time_ago_minute(int minute) {
    return '$minute মিনিট আগে';
  }

  @override
  String update_required_text(String version) {
    return 'আপনাকে একটি নতুন সংস্করণে আপডেট করতে হবে ($version)।';
  }

  @override
  String jma_voting_star_candy_shortage(int shortage) {
    return 'আপনার $shortage আরও স্টার ক্যান্ডিজ দরকার।';
  }

  @override
  String get bonus_candy_earn_period_15_to_end =>
      '১৫তম 00:00:00 ~ মাসের শেষ 23:59:59';

  @override
  String get error_message_withdrawal => 'একজন সদস্য যিনি সাবস্ক্রাইব করেছেন।';

  @override
  String text_achievement(int count) {
    return '🎉 আপনি এ পর্যন্ত $count গোলে পৌঁছেছেন! 🎉';
  }

  @override
  String get withdrawal_success =>
      'সাবস্ক্রাইবটি সফলভাবে প্রক্রিয়া করা হয়েছিল।';

  @override
  String get withdrawal_failed =>
      'অ্যাকাউন্ট মুছে ফেলা ব্যর্থ হয়েছে। কিছুক্ষণ পর আবার চেষ্টা করুন।';

  @override
  String get vote_item_request_already_applied_artist =>
      'আপনি ইতিমধ্যে এই শিল্পীর জন্য আবেদন করেছেন।';

  @override
  String get bonus_candy_expiration_policy_expiration_date =>
      'মেয়াদ শেষ হওয়ার তারিখ';

  @override
  String get bonus_candy_example_2_earn => '__Month__ 20 তম 14:00 (কেএসটি)';

  @override
  String get message_agreement_fail => 'শর্তাদি চুক্তি প্রয়োজন';

  @override
  String get vote_item_request_button => 'প্রার্থী সুপারিশ করুন';

  @override
  String get bonus_candy_expiration_next_month => 'পরের মাসে 15 তম 00:00:00';

  @override
  String get error_delete_post => 'পোস্টটি মুছে ফেলার সময় একটি ত্রুটি ঘটেছে।';

  @override
  String get qna_title_min_length =>
      'শিরোনাম অবশ্যই কমপক্ষে 5 টি অক্ষর হতে হবে';

  @override
  String get message_update_nickname_success =>
      'আপনার ডাক নাম সফলভাবে পরিবর্তন করা হয়েছে।';

  @override
  String get goonghap_new_ask => 'একটি নতুন গং-হ্যাপ দেখতে চান?';

  @override
  String post_replying_comment(String nickname) {
    return '$nickname...';
  }

  @override
  String get button_pic_pic_save => 'সংরক্ষণ করুন';

  @override
  String get goonghap_perfect_score_exists =>
      'দয়া করে নোট করুন যে এই শর্তের জন্য Goong-Hap ডেটা ইতিমধ্যে পুরষ্কার অর্জন করেছে, তাই আমরা অতিরিক্ত পুরষ্কার প্রদান করতে অক্ষম।';

  @override
  String get post_minor_board_create_request_message_input =>
      'একটি বোর্ড খোলার জন্য অনুরোধ করে একটি বার্তা লিখুন।';

  @override
  String get fortune_purchase_by_star_candy => 'স্টারক্যান্ডির সাথে চেক করুন';

  @override
  String get post_minor_board_create_request_message_condition =>
      'আপনার বার্তায় কমপক্ষে 10 টি অক্ষর অন্তর্ভুক্ত করুন একটি বোর্ড খোলার জন্য অনুরোধ করুন।';

  @override
  String get post_board_create_request_reviewing =>
      'একটি বোর্ড খোলার জন্য একটি অনুরোধ পর্যালোচনা';

  @override
  String get post_minor_board_create_request_message =>
      '* একটি বোর্ড খোলার জন্য বার্তা বার্তা।';

  @override
  String get goonghap_purchase_confirm_title =>
      'স্টার ক্যান্ডি দিয়ে ক্রয় করুন';

  @override
  String get post_board_create_request_label => 'একটি বোর্ড খোলার অনুরোধ';

  @override
  String get qna_auto_close_after_14_days_notice =>
      '১৪ দিনের মধ্যে অতিরিক্ত কথোপকথন না হলে অনুসন্ধানটি স্বয়ংক্রিয়ভাবে বন্ধ হবে।';

  @override
  String get qna_status_received => 'গ্রহণ করা হয়েছে';

  @override
  String get qna_status_in_progress => 'চলমান';

  @override
  String get qna_status_resolved => 'সমাধান সম্পন্ন';

  @override
  String get ad_close_confirm_title => 'বিজ্ঞাপনটি বন্ধ করবেন?';

  @override
  String get ad_close_confirm_message =>
      'এখন বন্ধ করলে বোনাস পাওয়া যাবে না। আপনি কি নিশ্চিত?';

  @override
  String get ad_more_info_button => 'আরও জানুন';

  @override
  String get ad_reward_success_message => 'রিওয়ার্ড জমা হয়েছে।';

  @override
  String get weekly_vote_info_title => '🎖️ সাপ্তাহিক ভোট নির্দেশিকা';

  @override
  String get weekly_vote_info_body =>
      'পিকনিকের Hall of Fame Award প্রতি সপ্তাহে অনুষ্ঠিত হয়!\n\nপ্রতি সপ্তাহের বিজয়ী বছরশেষের \'Hall of Fame Award\'-এর প্রার্থী হিসেবে স্বয়ংক্রিয়ভাবে নিবন্ধিত হয়,\n\nএবং বছরে মোট ৫০ জন সাপ্তাহিক বিজয়ী নির্বাচিত হয়।\n\n(※ একটি শিল্পী একবার জিতলে, সেই বছরে সাপ্তাহিক ভোটের প্রার্থী থেকে বাদ দেওয়া হয়।)';

  @override
  String get weekly_vote_info_link => 'সাপ্তাহিক ভোট কি?';

  @override
  String get label_setting_patch_section_title => 'প্যাচের অবস্থা';

  @override
  String get label_setting_patch_check_button => 'প্যাচ চেক করুন';

  @override
  String get label_setting_patch_apply_button => 'আপডেট প্রয়োগ করুন';

  @override
  String get label_setting_patch_checking => 'Checking...';

  @override
  String label_setting_patch_last_checked(String time) {
    return 'সর্বশেষ চেক: $time';
  }

  @override
  String get label_setting_patch_status_restart_required =>
      'আপডেট প্রস্তুত (রিস্টার্ট প্রয়োজন)';

  @override
  String get label_setting_patch_status_downloaded => 'আপডেট ডাউনলোড সম্পন্ন';

  @override
  String get label_setting_patch_status_available => 'আপডেট উপলব্ধ';

  @override
  String label_setting_patch_status_current_patch(int patchNumber) {
    return 'বর্তমান প্যাচ: $patchNumber';
  }

  @override
  String get label_setting_patch_status_none => 'কোনো প্যাচ প্রয়োগ করা হয়নি';

  @override
  String get message_setting_patch_restart_hint =>
      'নতুন প্যাচ ডাউনলোড হয়েছে। প্রয়োগ করতে রিস্টার্ট ট্যাপ করুন।';

  @override
  String get message_setting_patch_restart_hint_ios =>
      'আপডেট প্রয়োগ করতে অ্যাপ বন্ধ করে আবার খুলুন';

  @override
  String get message_setting_patch_web_not_supported =>
      'ওয়েব পরিবেশে প্যাচ ব্যবহার করা যায় না।';

  @override
  String get message_setting_patch_update_available =>
      'একটি নতুন প্যাচ উপলব্ধ আছে।';

  @override
  String get message_setting_patch_update_success =>
      'Patch update complete! Restart the app.';

  @override
  String get message_setting_patch_restarting => 'অ্যাপ রিস্টার্ট হচ্ছে...';

  @override
  String message_setting_patch_update_failed(String error) {
    return 'প্যাচ প্রয়োগ করতে ব্যর্থ হয়েছে: $error';
  }

  @override
  String message_setting_patch_status_failed(String error) {
    return 'প্যাচের অবস্থা চেক করতে ব্যর্থ হয়েছে: $error';
  }

  @override
  String get message_setting_patch_status_unavailable =>
      'প্যাচের অবস্থা চেক করা যাচ্ছে না। কিছুক্ষণ পরে আবার চেষ্টা করুন।';

  @override
  String get message_setting_patch_up_to_date =>
      'আপনি ইতিমধ্যে সর্বশেষ প্যাচ ব্যবহার করছেন।';

  @override
  String get message_patch_download_complete =>
      'আপডেট ডাউনলোড সম্পন্ন। পরবর্তী রিস্টার্টে প্রয়োগ হবে';

  @override
  String get message_patch_applied => 'আপডেট প্রয়োগ করা হয়েছে';

  @override
  String get dialog_setting_restart_title => 'অ্যাপ রিস্টার্ট';

  @override
  String get dialog_setting_restart_body =>
      'নতুন আপডেট প্রস্তুত। পরিবর্তন প্রয়োগ করতে অ্যাপ রিস্টার্ট হবে।\n\nচালিয়ে যেতে চান?';

  @override
  String get button_restart => 'রিস্টার্ট';

  @override
  String get button_update => 'আপডেট';

  @override
  String get notification_patch_update_ready_title => 'আপডেট প্রস্তুত';

  @override
  String get notification_patch_update_ready_body =>
      'অনুগ্রহ করে অ্যাপটি বন্ধ করে আবার খুলুন আপডেট প্রয়োগ করতে।';

  @override
  String get notification_patch_downloaded_title => 'আপডেট ডাউনলোড হয়েছে';

  @override
  String get notification_patch_downloaded_body =>
      'অনুগ্রহ করে অ্যাপটি রিস্টার্ট করুন আপডেট প্রয়োগ করতে।';

  @override
  String label_setting_patch_number(int patchNumber) {
    return ' / প্যাচ: $patchNumber';
  }

  @override
  String get vote_item_request_search_initial_guide =>
      'অনুরোধ করতে শিল্পী অনুসন্ধান করুন';

  @override
  String get vote_item_request_search_try_other_keyword =>
      'অন্য কীওয়ার্ড দিয়ে অনুসন্ধান করে দেখুন';

  @override
  String get goong_hap_what_is => 'গুংহাপ কি?';

  @override
  String get goong_hap_title => 'গুংহাপ (Goong-Hap)';

  @override
  String get goong_hap_subtitle => 'আপনার প্রিয় আইডলের সাথে আপনার নিয়তি কি?';

  @override
  String get goong_hap_tradition_title => 'কোরিয়ান ঐতিহ্যবাহী সংস্কৃতি';

  @override
  String get goong_hap_tradition_desc =>
      'গুংহাপ হল একটি কোরিয়ান ঐতিহ্যবাহী সংস্কৃতি যা শত শত বছর ধরে চলে আসছে। জন্মতারিখের উপর ভিত্তি করে দুই জনের মধ্যে নিয়তির সংযোগ খুঁজে বের করার একটি বিশেষ উপায়!';

  @override
  String get goong_hap_kpop_title => 'K-POP আর্টিস্টের সাথে আমার সম্পর্ক';

  @override
  String get goong_hap_kpop_desc =>
      'আপনার প্রিয় আইডলের সাথে আপনি কতটা মিলে যান? আপনার প্রিয় আইডলের সাথে নিয়তির সম্পর্ক দেখুন!';

  @override
  String get goong_hap_fun_title => 'ফ্যানডমের নতুন মজা';

  @override
  String get goong_hap_fun_desc =>
      'বন্ধুদের সাথে স্কোর তুলনা করুন এবং শেয়ার করুন! কে তাদের আইডলের সাথে সবচেয়ে ভালো মিলে যায়?';

  @override
  String get goong_hap_notice =>
      'গুংহাপ ফলাফল শুধুমাত্র মজা করার জন্য! K-POP এর সাথে কোরিয়ান ঐতিহ্যবাহী সংস্কৃতি অনুভব করুন';

  @override
  String get goong_hap_close_button => 'বন্ধ';

  @override
  String get goong_hap_zodiac_title => '১২ রাশি ও সময়';

  @override
  String get goong_hap_zodiac_desc =>
      'গুংহাপে জন্ম সময় গুরুত্বপূর্ণ! কোরিয়ায় ১২টি প্রাণী দিয়ে সময় ভাগ করার ঐতিহ্য আছে।';

  @override
  String get goong_hap_zodiac_subtitle => 'জন্ম সময় অনুযায়ী ১২ রাশি';

  @override
  String get goong_hap_zodiac_rat => '🐭 ইঁদুর ঘণ্টা ২৩:০০~০১:০০';

  @override
  String get goong_hap_zodiac_ox => '🐮 গরু ঘণ্টা ০১:০০~০৩:০০';

  @override
  String get goong_hap_zodiac_tiger => '🐯 বাঘ ঘণ্টা ০৩:০০~০৫:০০';

  @override
  String get goong_hap_zodiac_rabbit => '🐰 খরগোশ ঘণ্টা ০৫:০০~০৭:০০';

  @override
  String get goong_hap_zodiac_dragon => '🐲 ড্রাগন ঘণ্টা ০৭:০০~০৯:০০';

  @override
  String get goong_hap_zodiac_snake => '🐍 সাপ ঘণ্টা ০৯:০০~১১:০০';

  @override
  String get goong_hap_zodiac_horse => '🐴 ঘোড়া ঘণ্টা ১১:০০~১৩:০০';

  @override
  String get goong_hap_zodiac_sheep => '🐑 ভেড়া ঘণ্টা ১৩:০০~১৫:০০';

  @override
  String get goong_hap_zodiac_monkey => '🐒 বানর ঘণ্টা ১৫:০০~১৭:০০';

  @override
  String get goong_hap_zodiac_rooster => '🐔 মোরগ ঘণ্টা ১৭:০০~১৯:০০';

  @override
  String get goong_hap_zodiac_dog => '🐶 কুকুর ঘণ্টা ১৯:০০~২১:০০';

  @override
  String get goong_hap_zodiac_pig => '🐷 শূকর ঘণ্টা ২১:০০~২৩:০০';

  @override
  String get patch_update_ready_title => 'আপডেট প্রস্তুত';

  @override
  String get patch_update_ios_message =>
      'নতুন আপডেট ডাউনলোড হয়েছে। আপডেট প্রয়োগ করতে অ্যাপ বন্ধ করে আবার খুলুন।';

  @override
  String get patch_update_android_message =>
      'নতুন আপডেট ডাউনলোড হয়েছে। এখনই অ্যাপ রিস্টার্ট করে আপডেট প্রয়োগ করবেন?';

  @override
  String get patch_button_later => 'পরে';

  @override
  String get patch_button_restart => 'রিস্টার্ট';

  @override
  String get patch_button_ok => 'ঠিক আছে';

  @override
  String get patch_update_ios_message_detailed =>
      'নতুন আপডেট ডাউনলোড হয়েছে এবং প্রয়োগের জন্য প্রস্তুত। অনুগ্রহ করে অ্যাপটি সম্পূর্ণ বন্ধ করে আবার খুলুন।';

  @override
  String patch_auto_restart_countdown(int seconds) {
    return '$seconds সেকেন্ডে স্বয়ংক্রিয় রিস্টার্ট...';
  }

  @override
  String get patch_ios_how_to_close_title => 'অ্যাপ বন্ধ করার উপায়:';

  @override
  String get patch_ios_how_to_close_step1 =>
      '১. স্ক্রিনের নিচ থেকে উপরে সোয়াইপ করুন';

  @override
  String get patch_ios_how_to_close_step2 =>
      '২. অ্যাপ সুইচারে এই অ্যাপটি খুঁজুন';

  @override
  String get patch_ios_how_to_close_step3 =>
      '৩. বন্ধ করতে অ্যাপের উপর সোয়াইপ করুন';

  @override
  String get patch_button_restart_now => 'এখনই রিস্টার্ট';

  @override
  String get patch_button_understood => 'বুঝেছি';

  @override
  String get notifications_mark_all_read => 'সব পড়ুন';

  @override
  String get error_anti_abuse_ad_title => 'বিজ্ঞাপন দেখুন';

  @override
  String get error_anti_abuse_ad_message =>
      'এখন বিজ্ঞাপন দেখা যাচ্ছে না। কিছুক্ষণ পরে আবার চেষ্টা করুন।';

  @override
  String get error_anti_abuse_signup_title => 'সাইন-আপ সীমাবদ্ধ';

  @override
  String get error_anti_abuse_signup_message =>
      'সন্দেহজনক কার্যকলাপ সনাক্ত হওয়ায় সাইন-আপ সাময়িকভাবে সীমাবদ্ধ। এটি আপনি হলে গ্রাহক সেবার সাথে যোগাযোগ করুন।';

  @override
  String get error_anti_abuse_attendance_title => 'উপস্থিতি';

  @override
  String get error_anti_abuse_attendance_message =>
      'উপস্থিতি পরীক্ষায় সমস্যা হয়েছে। কিছুক্ষণ পরে আবার চেষ্টা করুন।';

  @override
  String get error_anti_abuse_artist_request_title => 'শিল্পী অনুরোধ';

  @override
  String get error_anti_abuse_artist_request_message =>
      'এখন শিল্পী অনুরোধ করা যাচ্ছে না। কিছুক্ষণ পরে আবার চেষ্টা করুন।';

  @override
  String get button_cs_inquiry => 'সাপোর্টের সাথে যোগাযোগ করুন';

  @override
  String get wallet_star_candy => 'স্টার ক্যান্ডি';

  @override
  String get wallet_bonus_star_candy => 'বোনাস স্টার ক্যান্ডি';

  @override
  String get bonus_star_candy_expiration_guide =>
      'বোনাস স্টার ক্যান্ডির মেয়াদোত্তীর্ণ সময়ের নির্দেশিকা';

  @override
  String get wallet_cotton_candy => 'কটন ক্যান্ডি';

  @override
  String wallet_cotton_expires_today(String amount) {
    return 'আজ মেয়াদ শেষ $amount';
  }

  @override
  String wallet_cotton_next_expiry(String date) {
    return 'পরবর্তী মেয়াদ শেষ $date';
  }

  @override
  String get wallet_load_failed => 'ওয়ালেট তথ্য লোড করা যায়নি।';

  @override
  String get wallet_history_title => 'ক্যান্ডি ইতিহাস';

  @override
  String get wallet_history_empty => 'এখনও কোনো ইতিহাস নেই।';

  @override
  String get candy_boost_day => 'Candy Boost Day';

  @override
  String get candy_boost_exact_double => 'মূল পুরস্কার + অতিরিক্ত বোনাস 100%';

  @override
  String get candy_boost_extra_bonus => 'মূল পুরস্কার + অতিরিক্ত বোনাস';

  @override
  String candy_boost_multiplier(String multiplier) {
    return '$multiplier× বোনাস';
  }

  @override
  String get candy_boost_promotion_checking => 'প্রোমোশন যাচাই চলছে';

  @override
  String get candy_boost_purchase_pending =>
      'এই পণ্যের একটি ক্রয় ইতিমধ্যে প্রক্রিয়াধীন রয়েছে।';

  @override
  String get candy_boost_late_purchase_explanation =>
      'প্রত্যাশার চেয়ে যাচাইকরণে বেশি সময় লেগেছে, তবে ক্রয়টি সফলভাবে সম্পন্ন হয়েছে।';

  @override
  String candy_boost_total_multiplier(String multiplier) {
    return 'ইভেন্ট বোনাস +$multiplier%';
  }

  @override
  String get purchase_reward_base => 'মূল পুরস্কার';

  @override
  String get purchase_reward_base_short => 'মূল';

  @override
  String get purchase_reward_event_short => 'ইভেন্ট';

  @override
  String get purchase_reward_product_bonus => 'মূল বোনাস';

  @override
  String get purchase_reward_event_bonus => 'ইভেন্ট বোনাস';

  @override
  String get purchase_reward_expected_total => 'আনুমানিক মোট';

  @override
  String get purchase_reward_total_short => 'মোট';

  @override
  String purchase_current_balance(Object amount) {
    return 'বর্তমান ব্যালেন্স $amount';
  }

  @override
  String purchase_expected_balance(Object amount) {
    return 'ক্রয়ের পর প্রত্যাশিত $amount';
  }

  @override
  String purchase_reward_plus_amount(String amount) {
    return '+$amount';
  }

  @override
  String get purchase_reward_estimate_note =>
      'এটি একটি আনুমানিক পরিমাণ। পেমেন্ট সম্পন্ন হলে সার্ভার চূড়ান্ত পরিমাণ নিশ্চিত করবে।';

  @override
  String candy_reward_receipt_total(String amount) {
    return 'মোট প্রাপ্ত $amount';
  }

  @override
  String get ad_reward_pending => 'আপনার পুরস্কার যাচাই করা হচ্ছে';

  @override
  String get ad_reward_granted => 'কটন ক্যান্ডি পেয়েছেন';

  @override
  String get ad_reward_not_granted => 'পুরস্কার দেওয়া হয়নি';

  @override
  String get candy_reward_receipt_title => 'ক্যান্ডি যোগ হয়েছে!';

  @override
  String get candy_reward_receipt_confirm => 'নিশ্চিত করুন';

  @override
  String candy_reward_receipt_amount(String amount) {
    return '+$amount';
  }

  @override
  String candy_reward_receipt_balance(String amount) {
    return 'বর্তমান ব্যালেন্স $amount';
  }

  @override
  String candy_reward_receipt_purchase_balance(Object amount) {
    return 'নতুন ব্যালেন্স $amount';
  }

  @override
  String get candy_reward_receipt_balance_unavailable =>
      'ব্যালেন্স শীঘ্রই আপডেট হবে';

  @override
  String candy_reward_receipt_expiry(String date) {
    return 'মেয়াদ শেষ $date';
  }

  @override
  String candy_reward_receipt_semantics(
    String currency,
    String granted,
    String balance,
  ) {
    return '$currency, যোগ হয়েছে $granted, বর্তমান ব্যালেন্স $balance';
  }

  @override
  String candy_reward_receipt_semantics_balance_unavailable(
    String currency,
    String granted,
  ) {
    return '$currency, যোগ হয়েছে $granted, ব্যালেন্স শীঘ্রই আপডেট হবে';
  }

  @override
  String candy_reward_receipt_semantics_with_expiry(
    String receipt,
    String expiry,
  ) {
    return '$receipt, $expiry';
  }

  @override
  String expiring_today_cotton_only(String cotton) {
    return 'আজ মেয়াদ শেষ: কটন ক্যান্ডি $cotton';
  }

  @override
  String expiring_today_cotton_and_bonus(String cotton, String bonus) {
    return 'আজ মেয়াদ শেষ: কটন ক্যান্ডি $cotton + বোনাস স্টার ক্যান্ডি $bonus';
  }

  @override
  String get cotton_candy_daily_expiry_notice =>
      'প্রতিদিন 00:00:00 (KST)-এ মেয়াদ শেষ হয়।';

  @override
  String get expiry_quantity_currency => 'মুদ্রা';

  @override
  String get expiry_quantity_date => 'মেয়াদ শেষের তারিখ';

  @override
  String get expiry_quantity_amount => 'পরিমাণ';

  @override
  String get expiry_tonight_at_midnight => 'আজ মধ্যরাতে';

  @override
  String get expiry_policy_guide => 'মেয়াদ শেষের নীতি';

  @override
  String get expiry_quantity_title => 'আমার মেয়াদ শেষ হতে যাওয়া ক্যান্ডি';

  @override
  String get expiry_quantity_description =>
      'বর্তমান অ্যাকাউন্টে মেয়াদ শেষ হওয়ার নির্ধারিত পরিমাণ।';

  @override
  String get expiry_policy_description => 'মুদ্রাভেদে মেয়াদ শেষের নিয়ম।';

  @override
  String get bonus_expiry_policy_summary =>
      '১–১৪ তারিখে অর্জিত অংশ পরের মাসের ১৫ তারিখে এবং ১৫–মাসের শেষ দিনে অর্জিত অংশ তার পরের মাসের ১৫ তারিখ ০০:০০ (KST)-এ মেয়াদ শেষ হবে।';

  @override
  String get error_ad_device_account_restricted_message =>
      'এই ডিভাইসে বর্তমান অ্যাকাউন্টের বিজ্ঞাপন দেখার সুবিধা সাময়িকভাবে সীমিত করা হয়েছে।';

  @override
  String get profile_photo_change => 'প্রোফাইলের ছবি পরিবর্তন করুন';

  @override
  String purchase_reward_blue_estimate(String amount) {
    return 'ব্লু চেক আনুমানিক $amount';
  }

  @override
  String get wallet_blue_purchase_bonus => 'ব্লু চেক কেনাকাটার বোনাস';

  @override
  String get shortform_playback_consent_title =>
      'ছোট ভিডিও দেখার বিশ্লেষণ (ঐচ্ছিক)';

  @override
  String get shortform_playback_consent_description =>
      'শিল্পী, ফ্যানডম ও অঞ্চলভিত্তিক দেখার পরিসংখ্যানের জন্য PICNIC অ্যাপের নিজস্ব ছোট ভিডিও বিজ্ঞাপনের প্রদর্শন ও প্রকৃত প্লেব্যাকের সময় আপনার অ্যাকাউন্টের সঙ্গে যুক্ত করে। এই পছন্দ শুধু এই ডিভাইসের এই অ্যাকাউন্টে অ্যাপ পুনরায় চালু করা বা ২৪ ঘণ্টা পার হওয়া পর্যন্ত প্রযোজ্য, যেটি আগে ঘটে। বন্ধ করলে পরবর্তী তথ্য সংগ্রহ বন্ধ হয়। বিজ্ঞাপনের পুরস্কারে কোনো প্রভাব পড়ে না।';

  @override
  String get shortform_playback_consent_error =>
      'সেটিং সংরক্ষণ করা যায়নি। বিশ্লেষণ বন্ধ আছে এবং অ্যাপ পুনরায় চালু করলেও বন্ধ থাকবে। আবার চেষ্টা করুন।';
}
