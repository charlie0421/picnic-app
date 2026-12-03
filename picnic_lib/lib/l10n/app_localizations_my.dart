// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Burmese (`my`).
class AppLocalizationsMy extends AppLocalizations {
  AppLocalizationsMy([String locale = 'my']) : super(locale);

  @override
  String get blue_check_title => 'Blue Check';

  @override
  String get blue_check_phone_status => 'ဖုန်းနံပါတ် အတည်ပြုခြင်း';

  @override
  String get blue_check_phone_complete => 'အတည်ပြုပြီး';

  @override
  String get blue_check_phone_incomplete => 'အတည်မပြုရသေး';

  @override
  String get blue_check_bonus_status => 'ဝယ်ယူမှု ဘောနပ်စ်';

  @override
  String get blue_check_bonus_eligible => 'အကျုံးဝင်သည်';

  @override
  String get blue_check_bonus_ineligible => 'အကျုံးမဝင်ပါ';

  @override
  String get blue_check_bonus_setup_needed =>
      'ပရိုဖိုင် အချက်အလက် ဖြည့်ရန် လိုအပ်သည်';

  @override
  String get blue_check_start_verification => 'ဖုန်းနံပါတ် အတည်ပြုရန်';

  @override
  String get blue_check_enter_profile => 'ပရိုဖိုင် အချက်အလက် ဖြည့်ရန်';

  @override
  String get blue_check_verified => 'ဖုန်းနံပါတ် အတည်ပြုပြီး';

  @override
  String get blue_check_benefit_setup =>
      'အကျိုးခံစားခွင့်အတွက် မပြည့်စုံသော ပရိုဖိုင်အချက်အလက်များကို ဖြည့်ပါ။ အတည်ပြုအမှတ်အသားနှင့် အကျိုးခံစားခွင့် အရည်အချင်းကို သီးခြားစစ်ဆေးပါသည်။';

  @override
  String get blue_check_privacy =>
      'အတည်ပြု SMS ပို့ရန်နှင့် အလွဲသုံးစားမှု ကာကွယ်ရန် ဖုန်းနံပါတ်ကို အသုံးပြုပါသည်။';

  @override
  String get blue_check_region => 'နိုင်ငံ / ဒေသ';

  @override
  String get blue_check_phone => 'ဖုန်းနံပါတ်';

  @override
  String get blue_check_code => 'အတည်ပြုကုဒ် (ဂဏန်း ၄–၁၀ လုံး)';

  @override
  String get blue_check_send => 'ကုဒ်ပို့မည်';

  @override
  String get blue_check_confirm => 'ကုဒ်အတည်ပြုမည်';

  @override
  String get blue_check_resend => 'ကုဒ်ပြန်ပို့မည်';

  @override
  String get blue_check_restart => 'ပြန်စမည် / နံပါတ်ပြောင်းမည်';

  @override
  String get blue_check_save => 'ပရိုဖိုင်အချက်အလက် သိမ်းမည်';

  @override
  String blue_check_expires(int seconds) {
    return 'ကုဒ်သည် $seconds စက္ကန့်တွင် သက်တမ်းကုန်မည်';
  }

  @override
  String blue_check_wait(int seconds) {
    return '$seconds စက္ကန့်အကြာတွင် ပြန်စနိုင် သို့မဟုတ် ပြန်ပို့နိုင်မည်';
  }

  @override
  String get blue_check_error_input =>
      'ထည့်ထားသည့် အချက်အလက်ကို စစ်ပြီး ပြန်ကြိုးစားပါ။';

  @override
  String get blue_check_error_region =>
      'ပံ့ပိုးထားသော နိုင်ငံ သို့မဟုတ် ဒေသကို ရွေးပါ။';

  @override
  String get blue_check_error_network =>
      'ကွန်ရက်ကို အတည်မပြုနိုင်ပါ။ ချိတ်ဆက်မှုကို စစ်ပြီး ပြန်ကြိုးစားပါ။';

  @override
  String get blue_check_error_disabled =>
      'ယခု ဖုန်းအတည်ပြုခြင်းကို မသုံးနိုင်ပါ။ နောက်မှ ပြန်ကြိုးစားပါ။';

  @override
  String get blue_check_error_conflict =>
      'ယခင်တောင်းဆိုမှုနှင့် ပဋိပက္ခဖြစ်နေသည်။ စောင့်ဆိုင်းချိန်ပြီးမှ ပြန်စပါ။';

  @override
  String get blue_check_error_pending =>
      'SMS တောင်းဆိုမှုကို ဆောင်ရွက်နေသည်။ တူညီသောတောင်းဆိုမှုကို စစ်ရန် ပြန်ကြိုးစားပါ။';

  @override
  String get blue_check_error_expired =>
      'ကုဒ်သက်တမ်းကုန်ပြီ။ ကုဒ်အသစ်ရရန် ပြန်စပါ။';

  @override
  String get blue_check_error_code =>
      'ကုဒ်မမှန်ပါ။ SMS ကို စစ်ပြီး ပြန်ကြိုးစားပါ။';

  @override
  String get blue_check_error_limited =>
      'ကြိုးစားမှုများလွန်းသည်။ ပြန်မကြိုးစားမီ စောင့်ပါ။';

  @override
  String get blue_check_error_phone_in_use =>
      'ဤနံပါတ်ကို အတည်ပြုပြီးပါပြီ။ အခြားဖုန်းနံပါတ်ဖြင့် အတည်ပြုပါ။';

  @override
  String get blue_check_change_number => 'အခြားနံပါတ်ဖြင့် အတည်ပြုရန်';

  @override
  String get blue_check_error_unavailable =>
      'ရလဒ်ကို အတည်မပြုနိုင်ပါ။ တူညီသောတောင်းဆိုမှုကို ပြန်ကြိုးစားပါ သို့မဟုတ် စောင့်ဆိုင်းချိန်ပြီးမှ ပြန်စပါ။';

  @override
  String get achieve => 'အောင်မြင်ချက်';

  @override
  String get ads_available_time =>
      'ကြော်ငြာများကိုကြည့်ရှုရန်လာမည့်ရရှိနိုင်သည့်အချိန်';

  @override
  String get anonymous => 'အမည်မထုတ်ဖေါ်သော';

  @override
  String get anonymous_mode => 'အမည်မသိ mode ကို';

  @override
  String get block_user_label => 'အသုံးပြုသူများကိုပိတ်ဆို့ခြင်း';

  @override
  String get button_cancel => 'ပျက်စေ';

  @override
  String get button_complete => 'ပြီးပြီ';

  @override
  String get button_login => 'ဆိုင်းအင်လုပ်ခြင်း';

  @override
  String get button_ok => 'အတည်ပြု';

  @override
  String get comments => 'မှတ်ချက်များ';

  @override
  String get common_all => 'အားလုံး';

  @override
  String get common_fail => 'မအောင်မြင်';

  @override
  String get common_retry_label => 'ထပ်ကြိုးစားပါ';

  @override
  String get common_success => 'အောင်မြင်ခြင်း';

  @override
  String get common_text_no_data => 'ဒေတာမရှိပါ။';

  @override
  String get common_text_no_search_result => 'ရှာဖွေမှုရလဒ်များကိုရှာမတွေ့ပါ။';

  @override
  String get common_text_search_error =>
      'ရှာဖွေရေးကာလအတွင်းအမှားတစ်ခုဖြစ်ပွားခဲ့သည်။';

  @override
  String get common_text_search_recent_label => 'လတ်တလောရှာဖွေမှုများ';

  @override
  String get common_text_search_result_label => 'ရှာဖွေမှုရလဒ်များ';

  @override
  String get goonghap_activities_title => 'အကြံပြုချက်များ';

  @override
  String get goonghap_artist_no_birthdate =>
      'ဤအနုပညာရှင်၏မွေးနေ့သည်လိုက်ဖက်မှုအတွက်မရှိပါ။';

  @override
  String get goonghap_agree_checkbox =>
      'ကျွန်ုပ်၏ကျားမနှင့်မွေးနေ့ကိုကျွန်ုပ်၏ပရိုဖိုင်းတွင်သိမ်းဆည်းရန်ကျွန်ုပ်သဘောတူသည်။';

  @override
  String get goonghap_analyze_start => 'လိုက်ဖက်တဲ့ခွဲခြမ်းစိတ်ဖြာစတင်ပါ';

  @override
  String get goonghap_analyzing => 'လိုက်ဖက်တဲ့ခွဲခြမ်းစိတ်ဖြာခွဲခြမ်းစိတ်ဖြာ။';

  @override
  String get goonghap_analyzing_prepare => 'ပြင်ဆင်နေ';

  @override
  String get goonghap_birthday => 'မွေးနေ့';

  @override
  String get goonghap_birthtime => 'မွေးဖွားချိန်';

  @override
  String get goonghap_couple_style => 'စုံတွဲများစတိုင်များ';

  @override
  String get goonghap_duplicate_data_title => 'ရှိပြီးသားတည်ရှိနေတဲ့သဟဇာတဒေတာ';

  @override
  String get goonghap_gender => 'ကျားကန်';

  @override
  String get goonghap_gender_female => 'မိန်းမ';

  @override
  String get goonghap_gender_male => 'ယောကျ်ားဖြစ်သော';

  @override
  String get goonghap_idol_style => 'Idol Style';

  @override
  String get goonghap_new => 'နယူး goong-hap တွက်ချက်';

  @override
  String get goonghap_page_title => 'လိုက်ကြားမှု';

  @override
  String get goonghap_purchase_confirm_message =>
      'အသေးစိတ် Goong-Hap ရလဒ်ကြည့်ရန် Star Candy ၁၀၀ သုံးမည်လား?';

  @override
  String get goonghap_remain_star_candy => 'ကျန်ရှိ Star Candy';

  @override
  String get goonghap_result_not_found => 'ဒါဟာ Goong-hap 😔မဟုတ်ပါဘူး။';

  @override
  String get goonghap_share_hashtag =>
      '#Picnic # 피크닠 # 아이돌궁합 # 아이돌궁합 #goGONGHAP # 피크닠궁합';

  @override
  String goonghap_share_message(String artistName) {
    return 'ကျွန်ုပ်၏တောက်ပသောဓာတုဗေဒလိုက်လျောညီထွေဖြစ်မှုသည် $artistName နှင့်မည်သည့်ရာခိုင်နှုန်းနှင့်လိုက်ဖက်သနည်း။ ငါ့နှလုံးကပြိုင်ကားနေပါတယ်';
  }

  @override
  String get goonghap_snackbar_error => 'အမှားတစ်ခုဖြစ်ပွားခဲ့သည်';

  @override
  String get goonghap_snackbar_need_gender => 'ကျေးဇူးပြုပြီးကျား,';

  @override
  String get goonghap_snackbar_start =>
      'လိုက်ဖက်တဲ့ခွဲခြမ်းစိတ်ဖြာစတင်လေ့လာပါ။';

  @override
  String get goonghap_style_title => 'လိုက်ဖက်တဲ့စတိုင်လ်';

  @override
  String get goonghap_time_slot1 => 'ကြွက်၏နာရီ | (23 း 30-01: 29) | 🐀';

  @override
  String get goonghap_time_slot10 =>
      'ကြက်ငှက်တုပ်ကွေး၏နာရီ (17: 30-19: 29) | 🐔 |';

  @override
  String get goonghap_time_slot11 => 'ခွေး၏နာရီ | (19 း 30-21 း 29) | 🐕 |';

  @override
  String get goonghap_time_slot12 => 'ဝက်ဝက်၏နာရီ | (21: 30-23: 29) | 🐖 |';

  @override
  String get goonghap_time_slot2 => 'နွား၏နာရီ | (01: 30-03 း 29) | 🐂 |';

  @override
  String get goonghap_time_slot3 => 'Tiger ၏နာရီ (03: 30-05: 29) | 🐅 |';

  @override
  String get goonghap_time_slot4 => 'ယုန်၏နာရီ | (05: 30-07: 29) | 🐇 |';

  @override
  String get goonghap_time_slot5 => 'နဂါး၏နာရီ (07: 30-09: 29) | 🐉 |';

  @override
  String get goonghap_time_slot6 => 'မြွေ၏နာရီ | (09 း 30-11: 29) | 🐍 |';

  @override
  String get goonghap_time_slot7 => 'မြင်း၏နာရီ (11 း 30-13: 29) | 🐎';

  @override
  String get goonghap_time_slot8 => 'သိုးများ၏နာရီ | (13: 30-15: 29) |';

  @override
  String get goonghap_time_slot9 => 'မျောက်၏အချိန် | (15 း 30-17: 29) | 🐒';

  @override
  String get goonghap_tips_title => 'လိုက်ဖက်တဲ့သိကောင်းစရာများ';

  @override
  String get goonghap_user_style => 'အသုံးပြုသူပုံစံများ';

  @override
  String get goonghap_waiting_message => 'ကျေးဇူးပြုပြီးခဏစောင့်ပါ';

  @override
  String get goonghap_warning_exit => 'အကယ်. သင်သည်မျက်နှာပြင်ကိုထားခဲ့ပါက,';

  @override
  String get dialog_button_cancel => 'ပျက်စေ';

  @override
  String get dialog_button_ok => 'အတည်ပြု';

  @override
  String get dialog_caution => '🚫သတိ🚫';

  @override
  String get dialog_content_ads_exhausted =>
      'ကြော်ငြာများအားလုံးကုန်ပြီ ကျေးဇူးပြုပြီးနောက်တစ်ခါထပ်ကြိုးစားပါ';

  @override
  String get dialog_content_login_required => 'login လိုအပ်သည်';

  @override
  String get dialog_message_can_resignup =>
      'သင်၏အသင်း 0 င်မှုကိုယခုသင်ဖျက်သိမ်းလျှင်သင်ပြန်လည်ဆုံတွေ့နိုင်သည့်အခါ?';

  @override
  String get dialog_message_purchase_failed =>
      'သင်၏ 0 ယ်ယူမှုနှင့်အတူအမှားတစ်ခုရှိခဲ့သည်, ကျေးဇူးပြု. နောက်မှထပ်ကြိုးစားပါ။';

  @override
  String get dialog_message_purchase_success =>
      'သင်၏ 0 ယ်ယူမှုကိုအောင်မြင်စွာပြီးစီးခဲ့သည်။';

  @override
  String get dialog_title_ads_exhausted => 'အားလုံးကြော်ငြာများမော';

  @override
  String get dialog_title_vote_fail => 'မဲပေးခွင့်မအောင်မြင်ပါ';

  @override
  String get dialog_will_delete_star_candy => 'ဖျက်ပစ်ခံရဖို့ကြယ်ပွင့်';

  @override
  String get dialog_withdraw_message =>
      'သင်၏အသင်း 0 င်ခြင်းကိုသင်ဖျက်သိမ်းပါကသင်၏ကြယ်ပွင့်သကြားလုံးနှင့်ပရော်ဖက်ရှင်နယ်ဆိုင်ရာအချက်အလက်များကိုချက်ချင်းဖျက်ပစ်လိမ့်မည်။';

  @override
  String get dialog_withdraw_title => 'မင်းထွက်သွားချင်တာသေချာလား';

  @override
  String get error_action_failed =>
      'စစ်ဆင်ရေးဖျော်ဖြေစဉ်အမှားတစ်ခုဖြစ်ပွားခဲ့သည်။';

  @override
  String get error_content_parse =>
      'အကြောင်းအရာခွဲခြမ်းစိတ်ဖြာနေစဉ်အမှားတစ်ခုဖြစ်ပွားခဲ့သည်။';

  @override
  String get error_invalid_data => 'မမှန်ကန်သောဒေတာ။';

  @override
  String get error_network_connection => 'သင်၏ network connection ကိုစစ်ဆေးပါ။';

  @override
  String get error_request_timeout => 'တောင်းဆိုမှုထွက်အချိန်မီ။';

  @override
  String get error_title => 'မှားယွင်းမှား';

  @override
  String get error_unknown => 'အမည်မသိအမှားတစ်ခုဖြစ်ပွားခဲ့သည်။';

  @override
  String get faq_category_all => 'အားလုံး';

  @override
  String get fortune_advice => 'အကြံ';

  @override
  String get fortune_button_title => 'ငါ့အနုပညာရှင်ရဲ့ Fortune Teller';

  @override
  String get fortune_career => 'စီးပွားရေးကံကြမ္မာ';

  @override
  String get fortune_health => 'ကျန်းမာရေးကံကြမ္မာ';

  @override
  String get fortune_honor => 'ဂုဏ်';

  @override
  String get fortune_lack_of_star_candy_message =>
      'Star Candy မလုံလောက်ပါ။ ဆိုင်တွင် ဖြည့်ပါ။';

  @override
  String get fortune_lack_of_star_candy_title =>
      'မင်းမှာကြယ်ပွင့်သကြားလုံးမရှိဘူး။ ဆိုင်မျက်နှာပြင်သို့ပြောင်းရွှေ့ခြင်း။';

  @override
  String get fortune_lucky_color => 'ကံကောင်းသည့်အရောင်များ';

  @override
  String get fortune_lucky_days => 'ရက်သတ္တပတ်၏ကံကောင်းနေ့ရက်ကာလ';

  @override
  String get fortune_lucky_keyword => 'ကံကောင်းသောသော့ချက်စာလုံးများ';

  @override
  String get fortune_lucky_number => 'Lucky နံပါတ်များ';

  @override
  String get fortune_money => 'Fortune ပြောပြခြင်း';

  @override
  String get fortune_month1 => 'ဇန်နဝါရီလအတွက်ကံဇာတာ';

  @override
  String get fortune_month10 => 'အောက်တိုဘာလ Fortune';

  @override
  String get fortune_month11 => 'နိုဝင်ဘာလများအတွက်ကံဇာတာ';

  @override
  String get fortune_month12 => 'ဒီဇင်ဘာလ Fortune';

  @override
  String get fortune_month2 => 'ဖေဖော်ဝါရီလအတွက် Fortune';

  @override
  String get fortune_month3 => 'မတ်လအတွက်ကံဇာတာ';

  @override
  String get fortune_month4 => 'April ပြီလ fortune';

  @override
  String get fortune_month5 => 'မေလအတွက်ကံဇာတာ';

  @override
  String get fortune_month6 => 'ဇွန်လအတွက်ကံဇာတာ';

  @override
  String get fortune_month7 => 'ဇူလိုင်လအတွက်ကံဇာတာ';

  @override
  String get fortune_month8 => 'သြဂုတ်လအတွက်ကံဇာတာ';

  @override
  String get fortune_month9 => 'စက်တင်ဘာလအတွက်ကံဇာတာ';

  @override
  String get fortune_monthly => 'လစဉ်ကံကြမ္မာ';

  @override
  String get fortune_relationship => 'အသေသတ်တတ်သော';

  @override
  String get fortune_total_title => 'ဘက်စုံစုံတသမတ်တည်း';

  @override
  String get fortune_with_me => 'ငါနှင့်အတူ goong-hap';

  @override
  String get hint_library_add => 'အယ်လ်ဘမ်အမည်';

  @override
  String get hint_nickname_input => 'ကျေးဇူးပြု. အမည်ပြောင်ကိုရိုက်ထည့်ပါ။';

  @override
  String get image_save_success => 'ပုံရိပ်ကိုကယ်တင်ခြင်းသို့ရောက်ပြီ';

  @override
  String get label_ads_exceeded =>
      'သင်သည်ဤခလုတ်အတွက်ကြော်ငြာများကိုကြည့်ရှုနိုင်သည့်အကြိမ်အရေအတွက်ထက်ကျော်လွန်ပြီ။';

  @override
  String get label_ads_get_star_candy => 'ကြော်ငြာမှကြယ်ပွင့်သကြားလုံးကိုရယူပါ';

  @override
  String get label_ads_get_cotton_candy => 'ကြော်ငြာမှ ချည်သကြားလုံးကိုရယူပါ';

  @override
  String free_charge_ads_reward(String reward) {
    return '+ချည်သကြားလုံး $reward ရရှိသည်';
  }

  @override
  String label_ads_limits(int hourly, int daily) {
    return 'တစ်နာရီလျှင် $hourly ကြိမ်၊ တစ်နေ့လျှင် $daily ကြိမ်';
  }

  @override
  String label_ads_limit_reached_hourly(int used, int limit) {
    return 'တစ်နာရီအကန့်အသတ် ပြည့်သွားပါပြီ ($used/$limit)';
  }

  @override
  String label_ads_limit_reached_daily(int used, int limit) {
    return 'တစ်နေ့အကန့်အသတ် ပြည့်သွားပါပြီ ($used/$limit)';
  }

  @override
  String get label_ads_load_fail =>
      'ကြော်ငြာတင်ရန်မအောင်မြင်ပါ ကျေးဇူးပြုပြီးထပ်ကြိုးစားပါ';

  @override
  String get label_ads_temporarily_unavailable =>
      'ဤကြော်ငြာကို ယာယီအသုံးပြု၍မရပါ။ ကျေးဇူးပြု၍ အခြားကြော်ငြာကိုစမ်းကြည့်ပါ။';

  @override
  String get label_ads_sdk_init_fail =>
      'SDK Initialization မအောင်မြင်ပါ။ ကျေးဇူးပြုပြီးထပ်ကြိုးစားပါ';

  @override
  String get label_ads_show_fail =>
      'ကြော်ငြာပြရန်မအောင်မြင်ပါ ကျေးဇူးပြုပြီးထပ်ကြိုးစားပါ';

  @override
  String get label_agreement_privacy =>
      'ပုဂ္ဂိုလ်ရေးသတင်းအချက်အလက်စုဆောင်းခြင်းနှင့်အသုံးပြုမှုမှသဘောတူသည်';

  @override
  String get label_agreement_terms => 'အသုံးပြုမှု၏စည်းကမ်းချက်များကိုလက်ခံပါ';

  @override
  String get label_album_add => 'အသစ်တစ်ခုအယ်လ်ဘမ်ထည့်ပါ';

  @override
  String get label_article_comment_empty => 'မှတ်ချက်ပေးရန်ပထမ ဦး ဆုံးဖြစ်!';

  @override
  String get label_asia_recommendation => 'အာရှရွေး';

  @override
  String get label_bonus => 'ဆုလာဘ်';

  @override
  String get label_button_agreement => 'သဘောတူလက်ခံ';

  @override
  String get label_button_close => 'ပိတ်ထားသော';

  @override
  String get label_button_recharge => 'သွင်းခြင်း';

  @override
  String get label_button_view_policy => 'မူဝါဒကြည့်ပါ';

  @override
  String get label_button_vote => 'မဲပေး';

  @override
  String get label_celeb_gallery => 'အနုပညာရှင်ပြခန်း';

  @override
  String get label_celeb_recommend => 'အဆိုတော်အကြံပြုချက်များ';

  @override
  String get label_checkbox_entire_use => 'အပြည့်အဝအသုံးပြုမှု';

  @override
  String get label_draw_image => 'ကျပန်းပုံရိပ်ကိုအနိုင်ရရန်အခွင့်အလမ်း';

  @override
  String get label_dropdown_oldest => 'အသက်အကြီးဆုံး';

  @override
  String get label_dropdown_recent => 'နောက်ဆုံးပေါ်';

  @override
  String get label_global_recommendation => 'ကမ္ဘာလုံးဆိုင်ရာရွေး';

  @override
  String get label_hint_comment => 'မှတ်ချက်ချန်ထားပါ။';

  @override
  String get label_home_current_vote => 'လက်ရှိ မဲပေးပွဲ';

  @override
  String get label_input_input => 'အင်ပွတ်ပြုလုပ်';

  @override
  String get label_korean_recommendation => 'ကိုရီးယားရွေး';

  @override
  String get label_last_provider => 'မကြာမီကဖြစ်သော';

  @override
  String get label_library_save => 'စာကြည့်တိုက်ကိုသိမ်းပါ';

  @override
  String get label_library_tab_ai_photo => 'AI ဓါတ်ပုံများ';

  @override
  String get label_library_tab_library => 'စာကြည့်တိုက်များ';

  @override
  String get label_library_tab_pic => 'ပိုက်';

  @override
  String get label_loading_ads => 'ကြော်ငြာတင်နေသည်';

  @override
  String get label_mission_get_star_candy => 'မစ်ရှင်မှကြယ်ပွင့်သကြားလုံးရယူပါ';

  @override
  String get label_mission_get_bonus_star_candy =>
      'မစ်ရှင်မှ အပိုဆုကြယ်သကြားလုံးကိုရယူပါ';

  @override
  String free_charge_mission_reward(String reward) {
    return '+အပိုဆုကြယ်သကြားလုံး $reward ရရှိသည်';
  }

  @override
  String get label_mission_short => 'တိုက်ခိုက်ရေးလုပ်ငန်းတာဝန်';

  @override
  String get label_moveto_celeb_gallery => 'အနုပညာရှင်ပြခန်းကိုသွားပါ';

  @override
  String get label_mypage_faq => 'အမြဲမေးလေ့ရှိသောမေးခွန်းများ';

  @override
  String get label_mypage_logout => 'Log Out';

  @override
  String get label_mypage_my_artist => 'ငါ့အနုပညာရှင်တွေ';

  @override
  String get label_mypage_no_artist => 'အနုပညာရှင်မရှိ';

  @override
  String get label_mypage_notice => 'မှတ်သား';

  @override
  String get label_mypage_notifications => 'အကြောင်းကြားချက်များ';

  @override
  String get label_mypage_picnic_id => 'だろう။';

  @override
  String get label_mypage_privacy_policy => 'ကိုယ်ရေးအချက်အလက်မူဝါဒ';

  @override
  String get label_mypage_setting => 'ဆက်တင်များ';

  @override
  String get label_mypage_should_login => 'ကျေးဇူးပြု. ဆိုင်းအင်လုပ်ပါ';

  @override
  String get label_mypage_terms_of_use => 'သတ်မှတ်ချက်များ';

  @override
  String get label_mypage_vote_history => 'Starcandy မဲပေးမှုသမိုင်း';

  @override
  String get label_mypage_withdrawal => 'ဆုတ်ခွာ';

  @override
  String get label_no_celeb => 'မင်းမှာအနုပညာရှင်တွေရှိတယ်။';

  @override
  String get label_pic_chart => 'pic ဇယား';

  @override
  String get label_pic_pic_save_gallery => 'ပြခန်းမှကယ်တင်ပါ';

  @override
  String get label_read_more_comment => 'မှတ်ချက်များ';

  @override
  String get label_reply => 'ပြန်ကြားချက်ကိုပြန်ကြားခြင်း';

  @override
  String get label_retry => 'ပြန်လည်ကြိုးစားခြင်း';

  @override
  String get label_setting_alarm => 'အသိပေးချက်များ';

  @override
  String get label_setting_appinfo => 'appo အချက်အလက်';

  @override
  String get label_setting_current_version => 'လက်ရှိဗားရှင်း';

  @override
  String get label_setting_event_alarm => 'အဖြစ်အပျက်သတိပေးချက်များ';

  @override
  String get label_setting_event_alarm_desc => 'ဖြစ်ရပ်များနှင့်ဖြစ်ပျက်။';

  @override
  String get label_setting_language => 'ဘာသာစကားဆက်တင်များ';

  @override
  String get label_setting_push_alarm => 'သတိပေးချက်များကိုတွန်းအားပေး';

  @override
  String get label_setting_recent_version => 'နောက်ဆုံးဗားရှင်း';

  @override
  String get label_setting_recent_version_up_to_date => 'နောက်ဆုံးဗားရှင်း';

  @override
  String get label_setting_remove_cache => 'cache မှတ်ဉာဏ်ကိုဖျက်ပါ';

  @override
  String get label_setting_storage => 'သိုလှောင်မှုစီမံခန့်ခွဲ';

  @override
  String get label_star_candy_pouch => 'Star Candy အိတ်';

  @override
  String get label_tabbar_vote_active => 'ဆောင်ရွက်ဆဲဖြစ်သည်';

  @override
  String get label_tabbar_vote_end => 'ပိတ်ထားသော';

  @override
  String label_time_ago_day(int day) {
    return '$day လွန်ခဲ့သောရက်';
  }

  @override
  String label_time_ago_hour(int hour) {
    return '$hour လွန်ခဲ့သောနာရီ';
  }

  @override
  String get label_time_ago_right_now => 'ခဏအကြာက';

  @override
  String get label_title_report => 'အစီရင်ခံစာတစ်ခုလုပ်ပါ';

  @override
  String get label_unlimited_rewards => 'အကန့်အသတ်မရှိဆုများ';

  @override
  String get label_vote_end => 'စစ်တမ်းကိုပိတ်ပါ';

  @override
  String get label_vote_reward_list => 'ဆုလာဘ်စာရင်း';

  @override
  String get label_vote_screen_title => 'မဲပေးခြင်း';

  @override
  String get label_vote_upcoming => 'မဲပေးခြင်းသည်အထိ';

  @override
  String get label_watch_ads_short => 'စောင့်';

  @override
  String get lable_my_celeb => 'ငါ့အနုပညာရှင်တွေ';

  @override
  String get message_error_occurred => 'အမှားတစ်ခုဖြစ်ပွားခဲ့သည်';

  @override
  String get message_noitem_vote_active =>
      'လက်ရှိတက်ကြွသောရွေးကောက်ပွဲများမရှိပါ။';

  @override
  String get message_noitem_vote_end =>
      'လက်ရှိတွင်ပိတ်ထားသောရွေးကောက်ပွဲမရှိသေးပါ။';

  @override
  String get message_noitem_vote_upcoming => 'လက်ရှိအခြေအနေမရှိသေးပါ။';

  @override
  String get message_pic_pic_save_fail => 'ပုံကိုသိမ်းဆည်းခြင်းမအောင်မြင်ပါ';

  @override
  String get message_pic_pic_save_success =>
      'ပုံရိပ်ကိုကယ်တင်ခြင်းသို့ရောက်ပြီ';

  @override
  String get message_store_products_load_failed =>
      'ကုန်ပစ္စည်းစာရင်းကို ဖွင့်၍မရပါ။ ခဏအကြာတွင် ထပ်စမ်းကြည့်ပါ။';

  @override
  String get message_vote_is_ended => 'စစ်တမ်းပိတ်လိုက်သည်';

  @override
  String get message_vote_is_upcoming => 'ဒါကလာမယ့်မဲတစ်ခုပါ။';

  @override
  String get my_info => 'ကျွန်ုပ်၏သတင်းအချက်အလက်';

  @override
  String get mypage_setting => 'ဆက်တင်များ';

  @override
  String get nav_media => 'စာနယ်ဇင်းများ';

  @override
  String get nickname_validation_error =>
      'အထူးအက္ခရာများကိုဖယ်ထုတ်ပြီးစာလုံး 20 သို့မဟုတ်ထိုထက်နည်းသည်။';

  @override
  String get page_title_mypage => 'ငါ့စာမျက်နှာ';

  @override
  String get page_title_post_write => 'ပို့စ်တစ်ခုဖန်တီးပါ';

  @override
  String get page_title_vote_detail => 'မဲပေးပဲှ';

  @override
  String get popup_label_delete => 'ဖျက်';

  @override
  String get post_anonymous => 'အမည်မသိတင်ခြင်း';

  @override
  String get post_board_already_exist => 'ရှိပြီးသားဘုတ်အဖွဲ့။';

  @override
  String get post_board_create_request_complete =>
      'ဘုတ်တစ်ခုဖွင့်ရန်သင်၏တောင်းဆိုမှုသည်ပြည့်စုံသည်။';

  @override
  String get post_board_create_request_condition =>
      '* အသေးစားဘုတ်တစ်ခုသာ ID ကို အသုံးပြု. အသုံးပြုနိုင်သည်။';

  @override
  String get post_board_request_label => 'ပွင့်လင်းတောင်းဆိုမှုများ';

  @override
  String get post_comment_action_translate => 'ဘာသာပြန်ချက်';

  @override
  String get post_comment_content_more => 'နောက်ထပ်';

  @override
  String get post_comment_delete_confirm => 'မှတ်ချက်ကိုသင်ဖျက်ချင်ပါသလား။';

  @override
  String get post_comment_delete_fail => 'မှတ်ချက်ပယ်ဖျက်ခြင်းမအောင်မြင်ပါ';

  @override
  String get post_comment_deleted_comment =>
      'ဒါကဖျက်ပစ်လိုက်တဲ့မှတ်ချက်တစ်ခုပါ။';

  @override
  String get post_comment_like_processing_fail => 'တူအောင်လုပ်ဖို့ပျက်ကွက်။';

  @override
  String get post_comment_loading_fail => 'မှတ်ချက်ပေးရန်ပျက်ကွက်ခဲ့သည်။';

  @override
  String get post_comment_register_fail =>
      'မှတ်ချက်မှတ်ပုံတင်ခြင်းမှတ်ပုံတင်ခြင်းမအောင်မြင်ပါ။';

  @override
  String get post_comment_registered_comment =>
      'သင့်ထင်မြင်ချက်ကိုမှတ်ပုံတင်ထားသည်။';

  @override
  String get post_comment_reported_comment => 'ဤသည်အစီရင်ခံမှတ်ချက်ဖြစ်ပါတယ်။';

  @override
  String get post_comment_translate_fail => 'ဘာသာပြန်ချက်မအောင်မြင်ပါ';

  @override
  String get post_comment_translated => 'ဘာသာပြန်ထားသော';

  @override
  String get post_comment_write_label => 'မှတ်ချက်ရေးပါ';

  @override
  String get post_content_placeholder => 'ကျေးဇူးပြုပြီးတစ်ခုခုထည့်ပါ';

  @override
  String get post_delete_scrap_confirm => 'ဒီအပိုင်းကိုဖျက်ချင်ပါသလား။';

  @override
  String get post_delete_scrap_title => 'တစ်ခုအပိုင်းအစဖျက်ပါ';

  @override
  String get post_flagged => 'မသင့်လျော်သောအကြောင်းအရာများပါရှိသည်';

  @override
  String get post_go_to_boards => 'ဘုတ်အဖွဲ့သို့သွားပါ';

  @override
  String get post_header_publish => 'ပုံနှိပ်ထုတ်ဝေခြင်း';

  @override
  String get post_header_temporary_save => 'မူကြမ်း';

  @override
  String get post_hint_title => 'ကျေးဇူးပြု. ခေါင်းစဉ်တစ်ခုထည့်ပါ။';

  @override
  String get post_hyperlink => 'Hyperlinks';

  @override
  String get post_insert_link => 'လင့်များထည့်သွင်းခြင်း';

  @override
  String get post_minor_board_condition =>
      'ကျေးဇူးပြု. အနည်းဆုံးစာလုံးရေ 5 လုံးနှင့်ဇာတ်ကောင် 20 ထက်မပိုပါ။';

  @override
  String get post_minor_board_description =>
      'အသေးစားစာစောင်ဘုတ်အဖွဲ့ဖော်ပြချက်များ';

  @override
  String get post_minor_board_description_input =>
      'ကျေးဇူးပြု. သင်၏အသေးစားဘုတ်အဖွဲ့အတွက်ဖော်ပြချက်တစ်ခုကိုထည့်ပါ။';

  @override
  String get post_minor_board_name => 'အသေးစားဘုတ်အဖွဲ့အမည်';

  @override
  String get post_minor_board_name_input =>
      'ကျေးဇူးပြု. သင်၏အသေးစားဘုတ်အဖွဲ့အတွက်နာမည်ထည့်ပါ။';

  @override
  String get post_my_compatibilities => 'ကျွန်တော့်လိုက်ဖက်တဲ့';

  @override
  String get post_my_written_post => 'ရေးသားထားသောရေးသားချက်များ';

  @override
  String get post_my_written_reply => 'မှတ်ချက်များငါရေးသားခဲ့သည်';

  @override
  String get post_my_written_scrap => 'ငါ့အပိုင်းအစတွေ';

  @override
  String get post_no_comment => 'အထူးပြောစရာမရှိ။';

  @override
  String get post_not_found => 'ပို့စ်များမရှိပါ။';

  @override
  String get post_deleted_title => 'ဖျက်ပြီးသော ပို့စ်';

  @override
  String get post_deleted_desc => 'ဤပို့စ်ကို ရေးသားသူမှ ဖျက်လိုက်ပါပြီ။';

  @override
  String get post_report_fail => 'အစီရင်ခံစာမအောင်မြင်ပါ';

  @override
  String get post_report_label => 'အစီရင်ခံစာတစ်ခုလုပ်ပါ';

  @override
  String get post_report_other_input =>
      'ကျေးဇူးပြု. အခြားအကြောင်းပြချက်များကိုဖြည့်ပါ။';

  @override
  String get post_report_reason_1 => 'မကြောက်မထားသောပို့စ်များ';

  @override
  String get post_report_reason_2 => 'လိင်ဗေဒပညာရှင်,';

  @override
  String get post_report_reason_3 =>
      'ထိုးစစ်ညစ်ညမ်းခြင်းပါဝင်သောရေးသားချက်များ';

  @override
  String get post_report_reason_4 => 'ကြော်ငြာ / မြှင့်တင်ရေးပို့စ်များ';

  @override
  String get post_report_reason_5 => 'အခြား';

  @override
  String get post_report_reason_input =>
      'ကျေးဇူးပြု. သင်၏အစီရင်ခံစာအတွက်အကြောင်းပြချက်ကိုရွေးချယ်ပါ။';

  @override
  String get post_report_reason_label => 'အစီရင်ခံရန်အကြောင်းပြချက်';

  @override
  String get post_report_success => 'အစီရင်ခံစာပြီးပြည့်စုံသည်။';

  @override
  String get post_title_placeholder => 'ကျေးဇူးပြု. ခေါင်းစဉ်တစ်ခုထည့်ပါ။';

  @override
  String get post_youtube_link => 'youtube link ကို';

  @override
  String get purchase_confirm_button => 'ဝယ်ယူပါ';

  @override
  String get purchase_confirm_message => 'အောက်ပါပစ္စည်းကိုဝယ်ယူလိုပါသလား။';

  @override
  String get purchase_confirm_title => 'ဝယ်ယူမှုအတည်ပြုခြင်း';

  @override
  String get previousTransactionPendingError =>
      'သင့်ယခင်ငွေပေးချေမှုကို Apple/Google မှပြုလုပ်နေဆဲဖြစ်သည်။ ကျေးဇူးပြု၍နောက်မှထပ်ကြိုးစားပါ။';

  @override
  String get purchase_in_progress_message =>
      'ဝယ်ယူမှုပြုလုပ်နေပါသည်။ ခဏစောင့်ပါ။';

  @override
  String get purchase_initializing_message =>
      'အစပြုနေပါသည်။ ခဏကြာလျှင်ထပ်ကြိုးစားပါ။';

  @override
  String get purchase_cancelled_message => 'ဝယ်ယူမှုကိုပယ်ဖျက်ပြီးပါပြီ။';

  @override
  String get purchase_payment_amount => 'ငွေပေးချေမှုပမာဏ';

  @override
  String get purchase_web_message =>
      'ဤသည်အက်ပလီကေးရှင်းနှင့်မပေးနိုင်သောသူများအတွက်ငွေပေးချေမှု 0 င်းဒိုးဖြစ်သည်။\n ကျေးဇူးပြု. ကျပန်း ID ကိုကြိုတင်ကူးထည့်ပါ။\n ၎င်းကိုကူးယူပြီးနောက်ငွေပေးချေမှုနှင့်အတူဆက်လက်ဆောင်ရွက်ရန်အောက်ပါခလုတ်ကိုနှိပ်ပါ။';

  @override
  String get qna_content => 'အကြောင်းအရာ';

  @override
  String get qna_create_page_title => 'စုံစမ်းမှုဖန်တီးပါ';

  @override
  String get qna_no_inquiries => 'စုံစမ်းမှုမှတ်တမ်းမရှိပါ';

  @override
  String get qna_status_closed => 'ပိတ်ထားသည်';

  @override
  String get qna_status_open => 'qna.status.open';

  @override
  String get qna_submit_button => 'စုံစမ်းမှုတင်သွင်းပါ';

  @override
  String get qna_title => 'ခေါင်းစဉ်';

  @override
  String get replies => 'မှတ်ချက်များ';

  @override
  String get reward => 'ဆုလာဘ်';

  @override
  String get save => 'Save';

  @override
  String get seconds => 'စက္ကန့်';

  @override
  String get share => 'Share';

  @override
  String get text_community_board_search => 'အနုပညာရှင်ဘုတ်ရှာဖွေခြင်း';

  @override
  String get text_community_post_search => 'ရှာဖေှခြင်း';

  @override
  String get text_copied => 'ကူးယူပြီးပါပြီ။';

  @override
  String get ban_support_instruction =>
      'အောက်ပါမှတ်တမ်းများကိုကူးယူပြီးအထောက်အပံ့သို့ဆက်သွယ်ပါ။';

  @override
  String get action_copy => 'ကူးယူပါ';

  @override
  String get text_draw_image =>
      'ပြခန်းတစ်ခုလုံးမှ 1 ပုံရိပ် 1 ပုံရိပ်ကိုအတည်ပြုခဲ့သည်။';

  @override
  String get text_hint_search => 'အနုပညာရှင်များရှာဖွေပါ';

  @override
  String get text_moveto_celeb_gallery =>
      'ရွေးချယ်ထားသောအနုပညာရှင်၏အိမ်သို့သွားပါ။';

  @override
  String get text_need_recharge => 'အားသွင်းလိုအပ်သည်။';

  @override
  String get text_no_search_result => 'ရှာဖွေမှုရလဒ်မရှိပါ။';

  @override
  String get text_purchase_vat_included => '* စျေးနှုန်းတွင် VAT ပါဝင်သည်။';

  @override
  String get text_vote_complete => 'အပြည့်အဝမဲပေး';

  @override
  String text_vote_gap_behind_leader(String gap) {
    return 'ပထမနေရာထက် မဲ $gap မဲ နောက်ကျနေသည်!';
  }

  @override
  String text_vote_rank(int rank) {
    return 'အဆင့် $rank';
  }

  @override
  String get text_vote_rank_in_reward => 'ဆုအတွက်ရာထူး';

  @override
  String get text_vote_where_is_my_bias => 'ငါ့အကြိုက်ဆုံးဘယ်မှာလဲ';

  @override
  String get title_dialog_library_add => 'အသစ်တစ်ခုအယ်လ်ဘမ်ထည့်ပါ';

  @override
  String get title_select_language => 'ဘာသာစကားတစ်ခုကိုရွေးချယ်ပါ';

  @override
  String get toast_bookmark_added => 'စာညွှန်းများသို့ ထည့်ထားပါပြီ။';

  @override
  String get toast_bookmark_removed => 'စာညွှန်းများမှ ဖယ်ရှားပြီးပါပြီ။';

  @override
  String get toast_max_five_celeb =>
      'သင်၏ကိုယ်ပိုင်အနုပညာရှင်ငါး ဦး ကိုသင်ထည့်နိုင်သည်။';

  @override
  String get update_button => 'နောက်ဆုံးသဘောပြု';

  @override
  String get update_cannot_open_appstore =>
      'App Store ကိုကျွန်တော်ဖွင့်လို့မရဘူး';

  @override
  String get update_required_title => 'အသစ်ပြောင်းခြင်းလိုအပ်သည်။';

  @override
  String get views => 'အမြင်များ';

  @override
  String get vote_item_request_can_apply => 'လျှောက်ထားနိုင်သည်';

  @override
  String get vote_item_request_search_artist => 'ရှာဖွေရေးအနုပညာရှင်';

  @override
  String get vote_item_request_status => 'တောင်းဆိုမှုအခြေအနေ';

  @override
  String get vote_item_request_status_approved => 'အတည်ပြု';

  @override
  String get vote_item_request_status_pending => 'လာမည့်';

  @override
  String get vote_item_request_status_rejected => 'ငြင်းပယ်ခဲ့သည်';

  @override
  String get vote_item_request_submit => 'နားထောင်';

  @override
  String get vote_item_request_title => 'မဲရေးဆွဲရေးတောင်းဆိုမှု';

  @override
  String get vote_share_message => 'မဲပေး!';

  @override
  String get vote_completed_message => 'မဲပေးပြီးပါပြီ!';

  @override
  String get voting_share_benefit_text =>
      'မဲ 100 တိုင်းအတွက်အပိုဆုကြယ်ပွင့်သကြားလုံး 1 ခုကိုရယူပါ။';

  @override
  String get cancel => 'ပျက်စေ';

  @override
  String get confirm => 'အတည်ပြု';

  @override
  String get loading => 'တင်နေသည်...';

  @override
  String get retry => 'ထပ်ကြိုးစားပါ';

  @override
  String get update => 'အပ်ဒိတ်လုပ်ပါ';

  @override
  String get ban_title => 'စက်ပိတ်ထားသည်';

  @override
  String get ban_message => 'ဤစက်ကိုမူဝါဒချိုးဖောက်မှုကြောင့်ယာယီပိတ်ထားသည်။';

  @override
  String get ban_contact =>
      'အမှားဖြစ်သည်ဟုယုံကြည်ပါက customer@picnicglobal.com သို့ဆက်သွယ်ပါ။';

  @override
  String get goonghap_empty_state_title => 'ကုန်းဟပ်အချက်အလက်မရှိပါ';

  @override
  String get goonghap_empty_state_subtitle => 'သင့်ပထမဆုံးကုန်းဟပ်ကိုဖန်တီးပါ!';

  @override
  String get goonghap_login_required_title => 'ဝင်ရောက်ရန်လိုအပ်သည်';

  @override
  String get goonghap_login_required_subtitle =>
      'သင့်ကုန်းဟပ်ရလဒ်များကိုကြည့်ရန်ဝင်ရောက်ပါ';

  @override
  String get goonghap_login_button => 'ဝင်ရောက်ပါ';

  @override
  String get network_error_title => 'ကွန်ရက်အမှား';

  @override
  String get network_error_message => 'သင့်အင်တာနက်ချိတ်ဆက်မှုကိုစစ်ဆေးပါ။';

  @override
  String get notice_pinned => 'ကပ်စွာ';

  @override
  String get title_dialog_error => 'အမှား';

  @override
  String get vote_item_request_waiting => 'စောင့်နေသည်';

  @override
  String get capture_failed => 'ဖမ်းယူမှုမအောင်မြင်ပါ';

  @override
  String get qna_submit_success =>
      'သင့်စုံစမ်းမှုကိုအောင်မြင်စွာတင်သွင်းပြီးပါပြီ';

  @override
  String get qna_list_title => 'ကျွန်ုပ်၏စုံစမ်းမှုများ';

  @override
  String get starCandy100 => 'ကြယ်ပွင့်သကြားလုံး ၁၀၀';

  @override
  String get starCandy200 => 'ကြယ်ပွင့်သကြားလုံး ၂၀၀';

  @override
  String get starCandy600 => 'ကြယ်ပွင့်သကြားလုံး ၆၀၀';

  @override
  String get starCandy1000 => 'ကြယ်ပွင့်သကြားလုံး ၁,၀၀၀';

  @override
  String get starCandy2000 => 'ကြယ်ပွင့်သကြားလုံး ၂,၀၀၀';

  @override
  String get starCandy3000 => 'ကြယ်ပွင့်သကြားလုံး ၃,၀၀၀';

  @override
  String get starCandy4000 => 'ကြယ်ပွင့်သကြားလုံး ၄,၀၀၀';

  @override
  String get starCandy5000 => 'ကြယ်ပွင့်သကြားလုံး ၅,၀၀၀';

  @override
  String get update_required_message => 'အက်ပ်အပ်ဒိတ်လိုအပ်သည်';

  @override
  String get vote_item_request_no_search_results => 'ရှာဖွေမှုရလဒ်မရှိပါ';

  @override
  String get jma_voting_my_star_candy => 'ကျွန်ုပ်၏ကြယ်ပွင့်သကြားလုံး';

  @override
  String get jma_voting_usable_jma_votes => 'ရနိုင်သော JMA မဲများ';

  @override
  String get jma_voting_use_all => 'အားလုံးသုံးပါ';

  @override
  String get jma_voting_input_amount => 'ကြယ်ပွင့်သကြားလုံးပမာဏထည့်ပါ။';

  @override
  String get jma_voting_daily_limit_error =>
      'တစ်နေ့လျှင် ၅ ကြိမ်အထိမဲပေးနိုင်သည်။';

  @override
  String get jma_voting_exchange_failed =>
      'ကြယ်ပွင့်သကြားလုံးလဲလှယ်စဉ်အမှားဖြစ်ပွားသည်။ ထပ်ကြိုးစားပါ။';

  @override
  String get jma_voting_daily_limit_title => 'မဲပေးမှုကန့်သတ်ချက်';

  @override
  String get jma_voting_exchange_failed_title => 'လဲလှယ်မှုမအောင်မြင်ပါ';

  @override
  String get expiring_bonus_candy_guide =>
      'သက်တမ်းကုန်ဆုံးမည့် သကြားလုံးလမ်းညွှန်';

  @override
  String get qna_form_title_hint =>
      'အနည်းဆုံးစာလုံး ၅ လုံးပါသောခေါင်းစဉ်ထည့်ပါ။';

  @override
  String get qna_form_content_hint =>
      'အနည်းဆုံးစာလုံး ၁၀ လုံးပါသောအကြောင်းအရာထည့်ပါ။';

  @override
  String get qna_attach_media => 'ဓာတ်ပုံ/ဗီဒီယိုပူးတွဲပါ';

  @override
  String file_too_large_message(String fileName, int maxSize) {
    return '$fileName သည် ${maxSize}MB အရွယ်အစားကန့်သတ်ချက်ထက်ကျော်လွန်သည်။';
  }

  @override
  String get qna_submit_fail => 'စုံစမ်းမှုတင်သွင်းခြင်းမအောင်မြင်ပါ';

  @override
  String qna_file_size_limit_notice(int maxSize) {
    return '${maxSize}MB အထိဖိုင်များပူးတွဲနိုင်သည်။';
  }

  @override
  String get qna_cannot_send_message_closed =>
      'ဤစုံစမ်းမှုကိုပိတ်ထားပြီးစာပို့၍မရတော့ပါ။';

  @override
  String get qna_message_sent_success => 'စာပို့မှုအောင်မြင်ပါသည်။';

  @override
  String get qna_message_sent_fail => 'စာပို့မှုမအောင်မြင်ပါ';

  @override
  String get qna_no_answer_yet => 'အဖြေမရှိသေးပါ';

  @override
  String get qna_add_media_tooltip => 'မီဒီယာထည့်ပါ';

  @override
  String get qna_load_fail_title => 'စုံစမ်းမှုများတင်ခြင်းမအောင်မြင်ပါ';

  @override
  String get qna_category_label => 'အမျိုးအစား';

  @override
  String get qna_category_required => 'အမျိုးအစားရွေးချယ်ပါ';

  @override
  String get qna_message_hint => 'စာထည့်ပါ';

  @override
  String get label_my_vote_history => 'ကျွန်ုပ်၏မဲပေးမှုမှတ်တမ်း';

  @override
  String get bonus_candy_example_2_expire =>
      '__THE_MONTH_AFTER_NEXT__ ၁၅ ရက် ၀၀:၀၀(KST)';

  @override
  String get bonus_candy_example_earn_date => 'ရရှိသည့်နေ့စွဲ';

  @override
  String get vote_item_request_status_unknown => 'မသိသာသော';

  @override
  String get bonus_candy_expiration_policy_load_fail =>
      'သက်တမ်းကုန်ဆုံးမည့်ဘောနပ်အချက်အလက်တင်ခြင်းမအောင်မြင်ပါ။';

  @override
  String get bonus_candy_example_1_expire => '__NEXT_MONTH__ ၁၅ ရက် ၀၀:၀၀(KST)';

  @override
  String get vote_item_request_status_in_progress => 'ဆောင်ရွက်ဆဲဖြစ်သည်';

  @override
  String get bonus_candy_policy_2 =>
      '- သကြားလုံးအသုံးပြုသောအခါ သက်တမ်းကုန်ဆုံးရက် အနီးဆုံးမှစ၍ အစဉ်လိုက်နုတ်ယူပါသည်။ (ဝါဂွမ်းသကြားလုံး -> ဘောနပ်ကြယ်ပွင့်သကြားလုံး -> ကြယ်ပွင့်သကြားလုံး)';

  @override
  String goonghap_purchase_message(String artistName) {
    return 'ငါနဲ့ $artistName ကြားမှာ Goong-hap ရမှတ်ကိုငါသိချင်ရင်?';
  }

  @override
  String get label_mypage_charge_history => 'စွဲချက်';

  @override
  String get goonghap_time_slot_unknown => 'မသိဘူး';

  @override
  String get label_popup_hide_7days => '7 ရက်မကြည့်ပါနှင့်';

  @override
  String get expiring_soon_bonus_candy =>
      'မကြာမီသက်တမ်းကုန်မည့်ဘောနပ်ကြယ်ပွင့်သကြားလုံး';

  @override
  String get bonus_candy_expiration_policy_earn_period => 'ရရှိသည့်ကာလ';

  @override
  String get message_setting_remove_cache =>
      'cache မှတ်ဉာဏ်ဖျက်ခြင်းပြည့်စုံသည်။';

  @override
  String get error_loading_more_comments => 'မှတ်ချက်ပေးတဲ့အမှားတစ်ခုရှိတယ်။';

  @override
  String get purchase_timeout_message =>
      'ဝယ်ယူမှုလုပ်ဆောင်ခြင်းအချိန်ကြာမြင့်လွန်းသည်။\nထပ်ကြိုးစားပါ။';

  @override
  String get purchase_payment_accepted_message =>
      'သင့်ငွေပေးချေမှုကို လက်ခံရရှိပြီးပါပြီ။ လုပ်ဆောင်မှုပြီးဆုံးသည်နှင့် ကြယ်ပွင့်သကြားလုံးများ အလိုအလျောက် ထည့်သွင်းပေးပါမည်။\nထပ်မံ ငွေမပေးချေပါနှင့်။';

  @override
  String get purchase_payment_unconfirmed_message =>
      'သင့်ငွေပေးချေမှုကို အတည်ပြုနိုင်ခြင်း မရှိသေးပါ။ စတိုး၏ ငွေပေးချေမှုစာမျက်နှာတွင် ငွေပေးချေမှု မပြီးဆုံးသေးခြင်း ဖြစ်နိုင်ပါသည်။\nငွေပေးချေပြီးဖြစ်ပါက လုပ်ဆောင်မှုပြီးဆုံးသည်နှင့် ကြယ်ပွင့်သကြားလုံးများ အလိုအလျောက် ထည့်သွင်းပေးမည်ဖြစ်၍ ထပ်မံ ငွေမပေးချေပါနှင့်။';

  @override
  String get purchase_payment_pending_message =>
      'သင့်ငွေပေးချေမှု မပြီးဆုံးသေးပါ။ ငွေသားဖြင့်ပေးချေခြင်း သို့မဟုတ် ဘဏ်လွှဲပြောင်းခြင်းကဲ့သို့ အချိန်ကြာသည့် နည်းလမ်းကို ရွေးချယ်ထားပါက ဆိုင် သို့မဟုတ် ဘဏ်တွင် ငွေပေးချေမှုကို ပြီးမြောက်အောင် လုပ်ဆောင်ပါ။\nငွေပေးချေမှု အောင်မြင်ပါက ကြယ်ပွင့်သကြားလုံးများ အလိုအလျောက် ထည့်သွင်းပေးမည်ဖြစ်၍ ထပ်မံ ငွေမပေးချေပါနှင့်။';

  @override
  String get label_tabbar_vote_upcoming => 'လာမည့်';

  @override
  String get bonus_candy_example_1_earn => '__MONTH__ ၁၀ ရက် ၁၄:၀၀(KST)';

  @override
  String get error_receipt_verification_failed =>
      'ပြေစာအတည်ပြုခြင်းမအောင်မြင်ပါ။';

  @override
  String get vote_item_request_status_cancelled => 'ပယ်ဖျက်လိုက်သော';

  @override
  String get post_write_board_post => 'ပို့စ်တစ်ခုဖန်တီးပါ';

  @override
  String get bonus_candy_policy_3 =>
      '- သက်တမ်းကုန်ဆုံးသွားသော သကြားလုံးများကို ပြန်လည်ရယူ၍မရသောကြောင့် သတ်မှတ်ကာလအတွင်း အသုံးပြုပါ။';

  @override
  String get message_update_nickname_fail =>
      'အမည်ပြောင်ပြောင်းလဲမှုမအောင်မြင်ပါ\nကျေးဇူးပြု. အခြားအမည်ဝှက်ကိုရွေးချယ်ပါ။';

  @override
  String get bonus_candy_expiration_time_title => 'သက်တမ်းကုန်ဆုံးချိန်';

  @override
  String get post_comment_action_show_translation =>
      'ဘာသာပြန်ချက်များကိုဘာသာပြန်ရန်';

  @override
  String get fortune_lucky_direction => 'ကံဇာတာ၏ ဦး တည်ချက်';

  @override
  String get error_message_login_failed =>
      'login စဉ်အတွင်းအမှားတစ်ခုဖြစ်ပွားခဲ့သည်။';

  @override
  String get dialog_withdraw_button_ok => 'ပယ်ဖျက်နိုင်ခြင်း';

  @override
  String get goonghap_birthtime_subtitle => '(ရွေးချယ်နိုင်)';

  @override
  String get title_dialog_success => 'အောင်မြင်ခြင်း';

  @override
  String get bonus_candy_policy_title => 'Picnic! သကြားလုံးမူဝါဒ';

  @override
  String get bonus_candy_example_expiration_date => 'သက်တမ်းကုန်ဆုံးရက်';

  @override
  String get label_tab_free_charge_station => 'အခမဲ့အားသွင်းဘူတာ';

  @override
  String get error_user_not_authenticated =>
      'သင်ဝင်ရောက်ရန်လိုအပ်သည်။ ထပ်မံဝင်ရောက်ပါ။';

  @override
  String get text_dialog_vote_amount_should_not_zero =>
      'မဲအရေအတွက်သည်သုညမဖြစ်နိုင်ပါ။';

  @override
  String get message_agreement_success =>
      'စည်းကမ်းချက်များကိုလက်ခံခြင်းသည်ပြီးပြည့်စုံသည်။';

  @override
  String get bonus_candy_earn_period_1_to_14 =>
      '၁ ရက် ၀၀:၀၀:၀၀ ~ ၁၄ ရက် ၂၃:၅၉:၅၉';

  @override
  String get goonghap_snackbar_need_birthday =>
      'ကျေးဇူးပြု. သင်၏မွေးနေ့ကိုထည့်ပါ။';

  @override
  String update_recommend_text(String version) {
    return 'ဗားရှင်းအသစ် ($version) ကိုရနိုင်သည်။';
  }

  @override
  String get error_product_not_found => 'ဝယ်ယူထားသောပစ္စည်းကိုရှာမတွေ့ပါ။';

  @override
  String get label_popup_close => 'ပိတ်ထားသော';

  @override
  String get jma_voting_info_text =>
      '-ဘောနပ်ကြယ်ပွင့်သကြားလုံးကို JMA မဲပေးခြင်းအတွက်အကန့်အသတ်ဖြင့်သုံးနိုင်သည်။';

  @override
  String get vote_item_request_search_artist_hint =>
      'အနုပညာရှင်သို့မဟုတ်အုပ်စုကိုရှာဖွေပါ';

  @override
  String get bonus_candy_expiration_month_after_next =>
      'နောက်တစ်လ ၁၅ ရက် ၀၀:၀၀:၀၀';

  @override
  String get post_comment_action_show_original => 'စာသားအပြည့်အစုံကိုကြည့်ပါ';

  @override
  String get goonghap_snackbar_need_profile_save_agree =>
      'သင်၏ပရိုဖိုင်းကိုကယ်တင်ရန်သင်၏ခွင့်ပြုချက်ကိုပေးပါ။';

  @override
  String get qna_content_min_length =>
      'စုံစမ်းမှုအကြောင်းအရာသည်အနည်းဆုံးစာလုံး ၁၀ လုံးရှိရမည်';

  @override
  String get post_ask_go_to_temporary_save_list =>
      'မူကြမ်းစာရင်းကိုသွားချင်ပါသလား။';

  @override
  String get label_pic_pic_synthesizing_image => 'ပုံတစ်ပုံကိုရေးပါ ...';

  @override
  String get label_tab_buy_star_candy => 'ကြယ်ပွင့်သကြားလုံးဝယ်ပါ';

  @override
  String jma_voting_max_votes_exceeded(int maxVotes) {
    return 'လက်ရှိအများဆုံးဖြစ်နိုင်သောမဲမှာ $maxVotes ဖြစ်သည်။';
  }

  @override
  String jma_voting_daily_limit_remaining(int remaining, int max) {
    return 'ယနေ့ကျန်ရှိသောဘောနပ်မဲများ: $remaining ကြိမ် ($max ကြိမ်)';
  }

  @override
  String get post_temporary_save_complete => 'ဖြည့်စွက်။';

  @override
  String get bonus_candy_example_title => 'ဥပမာ';

  @override
  String get label_pic_pic_initializing_camera => 'ကင်မရာကိုစတင်ရန် ...';

  @override
  String get post_write_post_recommend_write =>
      'ကျေးဇူးပြုပြီးပို့စ်တစ်ခုဖန်တီးပါ';

  @override
  String get jma_voting_daily_limit_exhausted =>
      'ယနေ့အတွက်ဘောနပ်မဲအားလုံးကိုသုံးပြီးပါပြီ။';

  @override
  String get bonus_candy_policy_1 =>
      '- ဘောနပ်ကြယ်ပွင့်သကြားလုံးနှင့် ဝါဂွမ်းသကြားလုံးတို့တွင် သက်တမ်းကုန်ဆုံးရက် သတ်မှတ်ထားပါသည်။';

  @override
  String get goonghap_perfect_score_exists_title => 'ပြီးသားအနိုင်ရဒေတာဒေတာ';

  @override
  String get goonghap_duplicate_data_message =>
      'တူညီသောအခြေအနေများနှင့်အတူလိုက်ဖက်တဲ့ဒေတာရှိပြီးသား။';

  @override
  String label_time_ago_minute(int minute) {
    return '$minute မိနစ်အကြာ';
  }

  @override
  String update_required_text(String version) {
    return 'သငျသညျဗားရှင်းအသစ် ($version) အသစ်သို့ update လုပ်ဖို့လိုအပ်ပါတယ်။';
  }

  @override
  String jma_voting_star_candy_shortage(int shortage) {
    return 'ကြယ်ပွင့်သကြားလုံး $shortage ခုထပ်လိုအပ်သည်။';
  }

  @override
  String get bonus_candy_earn_period_15_to_end =>
      '၁၅ ရက် ၀၀:၀၀:၀၀ ~ လကုန် ၂၃:၅၉:၅၉';

  @override
  String get error_message_withdrawal =>
      'နုတ်ထွက်ထားသော အဖွဲ့ဝင်များသည် ဤလုပ်ဆောင်ချက်ကို အသုံးပြု၍မရပါ။';

  @override
  String text_achievement(int count) {
    return '$count ပန်းတိုင်များကိုယခုအချိန်အထိသင်ရောက်ရှိခဲ့သည်။ 🎉';
  }

  @override
  String get withdrawal_success =>
      'အဆိုပါ unsubscribe အောင်မြင်စွာလုပ်ငန်းများ၌ခဲ့သည်။';

  @override
  String get withdrawal_failed =>
      'အကောင့်ဖျက်ခြင်း မအောင်မြင်ပါ။ ခဏအကြာတွင် ထပ်မံကြိုးစားပါ။';

  @override
  String get vote_item_request_already_applied_artist =>
      'သင်ဤအနုပညာရှင်အတွက်လျှောက်ထားပြီးပြီ';

  @override
  String get bonus_candy_expiration_policy_expiration_date =>
      'သက်တမ်းကုန်ဆုံးရက်';

  @override
  String get bonus_candy_example_2_earn => '__MONTH__ ၂၀ ရက် ၁၄:၀၀(KST)';

  @override
  String get message_agreement_fail => 'စည်းကမ်းသဘောတူရန်လိုအပ်သည်';

  @override
  String get vote_item_request_button => 'မဲလျှောက်ထားရန်လျှောက်ထားပါ';

  @override
  String get bonus_candy_expiration_next_month => 'နောက်လ ၁၅ ရက် ၀၀:၀၀:၀၀';

  @override
  String get error_delete_post => 'ပို့စ်ကိုဖျက်နေစဉ်အမှားတစ်ခုဖြစ်ပွားခဲ့သည်။';

  @override
  String get qna_title_min_length =>
      'ခေါင်းစဉ်သည်အနည်းဆုံးစာလုံး ၅ လုံးရှိရမည်';

  @override
  String get message_update_nickname_success =>
      'သင်၏အမည်ပြောင်ကိုအောင်မြင်စွာပြောင်းလဲသွားပြီ။';

  @override
  String get goonghap_new_ask => 'အသစ်တစ်ခုကို Goong-had ကြည့်ချင်ပါသလား?';

  @override
  String post_replying_comment(String nickname) {
    return '$nickname... တုံ့ပြန်ခြင်း';
  }

  @override
  String get button_pic_pic_save => 'ကယ်ဆယ်';

  @override
  String get goonghap_perfect_score_exists =>
      'ဤအခြေအနေအတွက်လိုက်ဖက်တဲ့အချက်အလက်များကအကျိုးကျေးဇူးများရရှိထားကြောင်း ကျေးဇူးပြု. မှတ်သားပါ။';

  @override
  String get post_minor_board_create_request_message_input =>
      'ဘုတ်အဖွဲ့တစ်ခုဖွင့်ရန်တောင်းဆိုသည့်စာကိုထည့်ပါ။';

  @override
  String get fortune_purchase_by_star_candy => 'Star Candy ဖြင့်ကြည့်ရန်';

  @override
  String get post_minor_board_create_request_message_condition =>
      'ကျေးဇူးပြု. သင်၏မက်ဆေ့ခ်ျတွင်အနည်းဆုံးစာလုံး 10 လုံးပါ 0 င်ပါ။';

  @override
  String get post_board_create_request_reviewing =>
      'ဘုတ်အဖွဲ့တစ်ခုဖွင့်ရန်တောင်းဆိုမှုကိုပြန်လည်သုံးသပ်';

  @override
  String get post_minor_board_create_request_message =>
      '* ဘုတ်အဖွဲ့တစ်ခုဖွင့်ရန်တောင်းဆိုခြင်းစာ။';

  @override
  String get goonghap_purchase_confirm_title => 'Goong-Hap ရလဒ်ကြည့်ရန်';

  @override
  String get post_board_create_request_label => 'ဘုတ်အဖွဲ့ဖွင့်ရန်တောင်းဆိုမှု';

  @override
  String get qna_auto_close_after_14_days_notice =>
      '၁၄ ရက်အတွင်းထပ်မံစကားပြောမှုမရှိပါကစုံစမ်းမှုကိုအလိုအလျောက်ပိတ်မည်။';

  @override
  String get qna_status_received => 'ခံယူ';

  @override
  String get qna_status_in_progress => 'ဆောင်ရွက်ဆဲဖြစ်သည်';

  @override
  String get qna_status_resolved => 'ဖြေရှင်း';

  @override
  String get ad_close_confirm_title => 'ကြော်ငြာပိတ်မလား။';

  @override
  String get ad_close_confirm_message =>
      'ယခုပိတ်ပါကဘောနပ်ဆုလာဘ်ရမည်မဟုတ်ပါ။ ပိတ်မလား။';

  @override
  String get ad_more_info_button => 'အသေးစိတ်';

  @override
  String get ad_reward_success_message => 'ဆုလာဘ်ရရှိပြီး။';

  @override
  String get weekly_vote_info_title => '🎖️ အပတ်စဉ်မဲပေးမှုလမ်းညွှန်';

  @override
  String get weekly_vote_info_body =>
      'Picnic ၏ Hall of Fame ဆုသည်အပတ်တိုင်းဖွင့်ထားသည်!\n\nအပတ်တိုင်း...';

  @override
  String get weekly_vote_info_link => 'အပတ်စဉ်မဲပေးမှုဆိုတာဘာလဲ။';

  @override
  String get label_setting_patch_section_title => 'ပက်ချ်အခြေအနေ';

  @override
  String get label_setting_patch_check_button => 'ပက်ချ်စစ်ဆေးပါ';

  @override
  String get label_setting_patch_apply_button => 'အပ်ဒိတ်အသုံးပြုပါ';

  @override
  String get label_setting_patch_checking => 'စစ်ဆေးနေသည်...';

  @override
  String label_setting_patch_last_checked(String time) {
    return 'နောက်ဆုံးစစ်ဆေးချိန်: $time';
  }

  @override
  String get label_setting_patch_status_restart_required =>
      'အပ်ဒိတ်အဆင်သင့်ဖြစ်ပြီ (restart လိုအပ်သည်)';

  @override
  String get label_setting_patch_status_downloaded =>
      'အပ်ဒိတ်ဒေါင်းလုဒ်ပြီးပါပြီ';

  @override
  String get label_setting_patch_status_available => 'အပ်ဒိတ်ရနိုင်သည်';

  @override
  String label_setting_patch_status_current_patch(int patchNumber) {
    return 'လက်ရှိပက်ချ်: $patchNumber';
  }

  @override
  String get label_setting_patch_status_none => 'ပက်ချ်မသုံးထားပါ';

  @override
  String get message_setting_patch_restart_hint =>
      'ပက်ချ်အသစ်ဒေါင်းလုဒ်ပြီးပါပြီ။ အသုံးပြုရန် Restart နှိပ်ပါ။';

  @override
  String get message_setting_patch_restart_hint_ios =>
      'အပ်ဒိတ်အသုံးချရန် အက်ပ်ပိတ်ပြီးပြန်ဖွင့်ပါ';

  @override
  String get message_setting_patch_web_not_supported =>
      'ပက်ချ်အပ်ဒိတ်များသည်ဝဘ်တွင်မရနိုင်ပါ။';

  @override
  String get message_setting_patch_update_available => 'ပက်ချ်အသစ်ရနိုင်သည်။';

  @override
  String get message_setting_patch_update_success => 'ပက်ချ်အပ်ဒိတ်ပြီးပါပြီ!';

  @override
  String get message_setting_patch_restarting => 'အက်ပ်ပြန်စနေသည်...';

  @override
  String message_setting_patch_update_failed(String error) {
    return 'ပက်ချ်အသုံးပြုခြင်းမအောင်မြင်ပါ: $error';
  }

  @override
  String message_setting_patch_status_failed(String error) {
    return 'ပက်ချ်အခြေအနေစစ်ဆေးခြင်းမအောင်မြင်ပါ: $error';
  }

  @override
  String get message_setting_patch_status_unavailable =>
      'ပက်ချ်အခြေအနေမရနိုင်ပါ။ နောက်မှထပ်ကြိုးစားပါ။';

  @override
  String get message_setting_patch_up_to_date =>
      'သင်သည်နောက်ဆုံးပက်ချ်တွင်ရှိနှင့်ပြီးဖြစ်သည်။';

  @override
  String get message_patch_download_complete =>
      'အပ်ဒိတ်ဒေါင်းလုဒ်ပြီးပါပြီ။ နောက်တစ်ကြိမ်ပြန်စသောအခါအသုံးချမည်';

  @override
  String get message_patch_applied => 'အပ်ဒိတ်အသုံးချပြီးပါပြီ';

  @override
  String get dialog_setting_restart_title => 'အက်ပ် restart လုပ်ပါ';

  @override
  String get dialog_setting_restart_body =>
      'အပ်ဒိတ်အသစ်အဆင်သင့်ဖြစ်ပြီ။ အပ်ဒိတ်အသုံးပြုရန်အက်ပ် restart ဖြစ်မည်။';

  @override
  String get button_restart => 'Restart';

  @override
  String get button_update => 'အပ်ဒိတ်';

  @override
  String get notification_patch_update_ready_title => 'အပ်ဒိတ်အဆင်သင့်ဖြစ်ပြီ';

  @override
  String get notification_patch_update_ready_body =>
      'အပ်ဒိတ်အသုံးပြုရန် အက်ပ်ကိုပိတ်ပြီး ပြန်ဖွင့်ပါ။';

  @override
  String get notification_patch_downloaded_title =>
      'အပ်ဒိတ်ဒေါင်းလုဒ်ပြီးပါပြီ';

  @override
  String get notification_patch_downloaded_body =>
      'အပ်ဒိတ်အသုံးပြုရန် အက်ပ်ကို restart လုပ်ပါ။';

  @override
  String label_setting_patch_number(int patchNumber) {
    return ' / ပက်ချ်: $patchNumber';
  }

  @override
  String get vote_item_request_search_initial_guide =>
      'တောင်းဆိုရန်အနုပညာရှင်ရှာပါ';

  @override
  String get vote_item_request_search_try_other_keyword =>
      'အခြား keyword များဖြင့်ရှာဖွေကြည့်ပါ';

  @override
  String get goong_hap_what_is => 'ကုန်းဟပ်ဆိုတာဘာလဲ။';

  @override
  String get goong_hap_title => 'ကုန်းဟပ်';

  @override
  String get goong_hap_subtitle => 'သင့် bias နှင့်ကံကြမ္မာက ဘယ်လိုလဲ။';

  @override
  String get goong_hap_tradition_title => 'ကိုရီးယားရိုးရာယဉ်ကျေးမှု';

  @override
  String get goong_hap_tradition_desc =>
      'ကုန်းဟပ်သည်ရာစုနှစ်များစွာရှိနေသောကိုရီးယားရိုးရာယဉ်ကျေးမှုတစ်ခုဖြစ်သည်။';

  @override
  String get goong_hap_kpop_title =>
      'K-POP အနုပညာရှင်များနှင့်ကျွန်ုပ်၏ဓာတ်ပြု';

  @override
  String get goong_hap_kpop_desc =>
      'သင်အကြိုက်ဆုံး idol နှင့်ဘယ်လောက်ကိုက်ညီလဲ။ စစ်ဆေးကြည့်ပါ!';

  @override
  String get goong_hap_fun_title => 'Fandom ခံစားရန်နည်းလမ်းသစ်';

  @override
  String get goong_hap_fun_desc =>
      'သူငယ်ချင်းများနှင့်သင့်လိုက်ဖက်မှုရမှတ်များကိုနှိုင်းယှဉ်ပြီးမျှဝေပါ!';

  @override
  String get goong_hap_notice =>
      'ကုန်းဟပ်ရလဒ်များကိုပျော်ရွှင်စရာအဖြစ်ခံစားပါ! K-POP ကမ္ဘာကိုကုန်းဟပ်ဖြင့်ခံစားပါ။';

  @override
  String get goong_hap_close_button => 'ပိတ်ပါ';

  @override
  String get goong_hap_zodiac_title => '၁၂ ရာသီခွင်နှင့် အချိန်';

  @override
  String get goong_hap_zodiac_desc =>
      'ကုန်းဟပ်တွင် မွေးချိန်အရေးကြီးပါသည်! ကိုရီးယားတွင် အချိန်ကို တိရစ္ဆာန် ၁၂ ကောင်ဖြင့် ခွဲခြားသည့် ရိုးရာရှိပါသည်။';

  @override
  String get goong_hap_zodiac_subtitle => 'မွေးချိန်အလိုက် ၁၂ ရာသီခွင်';

  @override
  String get goong_hap_zodiac_rat => '🐭 ကြွက် နာရီ 23:00~01:00';

  @override
  String get goong_hap_zodiac_ox => '🐮 နွား နာရီ 01:00~03:00';

  @override
  String get goong_hap_zodiac_tiger => '🐯 ကျား နာရီ 03:00~05:00';

  @override
  String get goong_hap_zodiac_rabbit => '🐰 ယုန် နာရီ 05:00~07:00';

  @override
  String get goong_hap_zodiac_dragon => '🐲 နဂါး နာရီ 07:00~09:00';

  @override
  String get goong_hap_zodiac_snake => '🐍 မြွေ နာရီ 09:00~11:00';

  @override
  String get goong_hap_zodiac_horse => '🐴 မြင်း နာရီ 11:00~13:00';

  @override
  String get goong_hap_zodiac_sheep => '🐑 ဆိတ် နာရီ 13:00~15:00';

  @override
  String get goong_hap_zodiac_monkey => '🐒 မျောက် နာရီ 15:00~17:00';

  @override
  String get goong_hap_zodiac_rooster => '🐔 ကြက် နာရီ 17:00~19:00';

  @override
  String get goong_hap_zodiac_dog => '🐶 ခွေး နာရီ 19:00~21:00';

  @override
  String get goong_hap_zodiac_pig => '🐷 ဝက် နာရီ 21:00~23:00';

  @override
  String get patch_update_ready_title => 'အပ်ဒိတ်အဆင်သင့်ဖြစ်ပြီ';

  @override
  String get patch_update_ios_message =>
      'အပ်ဒိတ်အသစ်ဒေါင်းလုဒ်ပြီးပါပြီ။ အပ်ဒိတ်အသုံးပြုရန် အက်ပ်ကိုပိတ်ပြီး ပြန်ဖွင့်ပါ။';

  @override
  String get patch_update_android_message =>
      'အပ်ဒိတ်အသစ်ဒေါင်းလုဒ်ပြီးပါပြီ။ အပ်ဒိတ်အသုံးပြုရန် အက်ပ်ကို အခု restart လုပ်မလား။';

  @override
  String get patch_button_later => 'နောက်မှ';

  @override
  String get patch_button_restart => 'Restart';

  @override
  String get patch_button_ok => 'အိုကေ';

  @override
  String get patch_update_ios_message_detailed =>
      'အပ်ဒိတ်အသစ်ဒေါင်းလုဒ်ပြီး အသုံးပြုရန်အဆင်သင့်ဖြစ်ပါပြီ။ အက်ပ်ကို လုံးဝပိတ်ပြီး ပြန်ဖွင့်ပါ။';

  @override
  String patch_auto_restart_countdown(int seconds) {
    return '$seconds စက္ကန့်အတွင်း အလိုအလျောက် restart...';
  }

  @override
  String get patch_ios_how_to_close_title => 'အက်ပ်ပိတ်နည်း:';

  @override
  String get patch_ios_how_to_close_step1 =>
      '၁။ မျက်နှာပြင်အောက်ခြေမှ အပေါ်သို့ ပွတ်ဆွဲပါ';

  @override
  String get patch_ios_how_to_close_step2 =>
      '၂။ အက်ပ်ပြောင်းစခရင်တွင် ဤအက်ပ်ကိုရှာပါ';

  @override
  String get patch_ios_how_to_close_step3 =>
      '၃။ ပိတ်ရန် အက်ပ်ပေါ်တွင် အပေါ်သို့ ပွတ်ဆွဲပါ';

  @override
  String get patch_button_restart_now => 'အခု Restart';

  @override
  String get patch_button_understood => 'နားလည်ပါပြီ';

  @override
  String get notifications_mark_all_read => 'အားလုံးဖတ်';

  @override
  String get error_anti_abuse_ad_title => 'ကြော်ငြာကြည့်ရန်';

  @override
  String get error_anti_abuse_ad_message =>
      'ယခု ကြော်ငြာကြည့်၍မရပါ။ နောက်မှ ပြန်ကြိုးစားပါ။';

  @override
  String get error_anti_abuse_signup_title => 'အကောင့်ဖွင့်ခြင်းကို ကန့်သတ်ထား';

  @override
  String get error_anti_abuse_signup_message =>
      'မမှန်ကန်သော လှုပ်ရှားမှုကို တွေ့ရှိ၍ အကောင့်ဖွင့်ခြင်းကို ယာယီကန့်သတ်ထားပါသည်။ သင်ဖြစ်ပါက customer support သို့ ဆက်သွယ်ပါ။';

  @override
  String get error_anti_abuse_attendance_title => 'တက်ရောက်မှု';

  @override
  String get error_anti_abuse_attendance_message =>
      'တက်ရောက်မှု စစ်ဆေးခြင်းတွင် ပြဿနာရှိနေပါသည်။ နောက်မှ ပြန်ကြိုးစားပါ။';

  @override
  String get error_anti_abuse_artist_request_title => 'အနုပညာရှင် တောင်းဆိုမှု';

  @override
  String get error_anti_abuse_artist_request_message =>
      'ယခု အနုပညာရှင်အတွက် ထပ်တောင်းဆို၍မရပါ။ နောက်မှ ပြန်ကြိုးစားပါ။';

  @override
  String get button_cs_inquiry => 'Customer Support သို့ ဆက်သွယ်ပါ';

  @override
  String get wallet_star_candy => 'ကြယ်ပွင့်သကြားလုံး';

  @override
  String get wallet_bonus_star_candy => 'ဘောနပ်ကြယ်ပွင့်သကြားလုံး';

  @override
  String get bonus_star_candy_expiration_guide =>
      'ဘောနပ်ကြယ်ပွင့်သကြားလုံး သက်တမ်းကုန်ဆုံးချိန် လမ်းညွှန်';

  @override
  String get wallet_cotton_candy => 'ဝါဂွမ်းသကြားလုံး';

  @override
  String wallet_cotton_expires_today(String amount) {
    return 'ယနေ့ ကုန်ဆုံးမည် $amount';
  }

  @override
  String wallet_cotton_next_expiry(String date) {
    return 'နောက်တစ်ကြိမ် ကုန်ဆုံးမည့်ရက် $date';
  }

  @override
  String get wallet_load_failed => 'ပိုက်ဆံအိတ်အချက်အလက်ကို ဖွင့်၍မရပါ။';

  @override
  String get wallet_history_title => 'သကြားလုံးမှတ်တမ်း';

  @override
  String get wallet_history_empty => 'မှတ်တမ်းမရှိသေးပါ။';

  @override
  String get candy_boost_day => 'Candy Boost Day';

  @override
  String get candy_boost_exact_double => 'အခြေခံဆု + ထပ်ဆောင်းဘောနပ် 100%';

  @override
  String get candy_boost_extra_bonus => 'အခြေခံဆု + ထပ်ဆောင်းဘောနပ်';

  @override
  String candy_boost_multiplier(String multiplier) {
    return 'ဘောနပ် $multiplier×';
  }

  @override
  String get candy_boost_promotion_checking => 'ပရိုမိုးရှင်းကို စစ်ဆေးနေပါသည်';

  @override
  String get candy_boost_purchase_pending =>
      'ဤကုန်ပစ္စည်းအတွက် ဝယ်ယူမှုတစ်ခုကို လုပ်ဆောင်နေပြီးဖြစ်ပါသည်။';

  @override
  String get candy_boost_late_purchase_explanation =>
      'အတည်ပြုချက် မျှော်လင့်ထားသည်ထက် ကြာခဲ့သော်လည်း ဝယ်ယူမှု အောင်မြင်စွာ ပြီးဆုံးပါပြီ။';

  @override
  String candy_boost_total_multiplier(String multiplier) {
    return 'အစီအစဉ် ဘောနပ်စ် +$multiplier%';
  }

  @override
  String get purchase_reward_base => 'အခြေခံဆုလာဘ်';

  @override
  String get purchase_reward_base_short => 'အခြေခံ';

  @override
  String get purchase_reward_event_short => 'အီဗင့်';

  @override
  String get purchase_reward_product_bonus => 'အခြေခံ ဘောနပ်စ်';

  @override
  String get purchase_reward_event_bonus => 'အီဗင့် ဘောနပ်စ်';

  @override
  String get purchase_reward_expected_total => 'ခန့်မှန်း စုစုပေါင်း';

  @override
  String get purchase_reward_total_short => 'စုစုပေါင်း';

  @override
  String purchase_current_balance(Object amount) {
    return 'လက်ရှိလက်ကျန် $amount';
  }

  @override
  String purchase_expected_balance(Object amount) {
    return 'ဝယ်ယူပြီး ခန့်မှန်း $amount';
  }

  @override
  String purchase_reward_plus_amount(String amount) {
    return '+$amount';
  }

  @override
  String get purchase_reward_estimate_note =>
      'ခန့်မှန်းအရေအတွက်ဖြစ်ပါသည်။ နောက်ဆုံးအရေအတွက်ကို ငွေပေးချေမှုပြီးဆုံးချိန်တွင် ဆာဗာက အတည်ပြုပါမည်။';

  @override
  String candy_reward_receipt_total(String amount) {
    return 'စုစုပေါင်း $amount ရရှိ';
  }

  @override
  String get ad_reward_pending => 'သင့်ဆုကို စစ်ဆေးနေပါသည်';

  @override
  String get ad_reward_granted => 'ဝါဂွမ်းသကြားလုံး ရရှိပါပြီ';

  @override
  String get ad_reward_not_granted => 'ဆုမပေးအပ်ခဲ့ပါ';

  @override
  String get candy_reward_receipt_title => 'သကြားလုံး ထည့်သွင်းပြီးပါပြီ!';

  @override
  String get candy_reward_receipt_confirm => 'အတည်ပြု';

  @override
  String candy_reward_receipt_amount(String amount) {
    return '+$amount';
  }

  @override
  String candy_reward_receipt_balance(String amount) {
    return 'လက်ရှိလက်ကျန် $amount';
  }

  @override
  String candy_reward_receipt_purchase_balance(Object amount) {
    return 'လက်ကျန်အသစ် $amount';
  }

  @override
  String get candy_reward_receipt_balance_unavailable =>
      'လက်ကျန်ကို မကြာမီ အသစ်ပြင်ဆင်ပါမည်';

  @override
  String candy_reward_receipt_expiry(String date) {
    return '$date ကုန်ဆုံးမည်';
  }

  @override
  String candy_reward_receipt_semantics(
    String currency,
    String granted,
    String balance,
  ) {
    return '$currency၊ $granted ထည့်သွင်းပြီး၊ လက်ရှိလက်ကျန် $balance';
  }

  @override
  String candy_reward_receipt_semantics_balance_unavailable(
    String currency,
    String granted,
  ) {
    return '$currency၊ $granted ထည့်သွင်းပြီး၊ လက်ကျန်ကို မကြာမီ ပြင်ဆင်ပါမည်';
  }

  @override
  String candy_reward_receipt_semantics_with_expiry(
    String receipt,
    String expiry,
  ) {
    return '$receipt၊ $expiry';
  }

  @override
  String expiring_today_cotton_only(String cotton) {
    return 'ယနေ့ သက်တမ်းကုန်ဆုံးမည်: ဝါဂွမ်းသကြားလုံး $cotton';
  }

  @override
  String expiring_today_cotton_and_bonus(String cotton, String bonus) {
    return 'ယနေ့ သက်တမ်းကုန်ဆုံးမည်: ဝါဂွမ်းသကြားလုံး $cotton + ဘောနပ်ကြယ်ပွင့်သကြားလုံး $bonus';
  }

  @override
  String get cotton_candy_daily_expiry_notice =>
      'နေ့စဉ် 00:00:00 (KST) တွင် သက်တမ်းကုန်ဆုံးပါသည်။';

  @override
  String get expiry_quantity_currency => 'ငွေကြေး';

  @override
  String get expiry_quantity_date => 'သက်တမ်းကုန်ရက်';

  @override
  String get expiry_quantity_amount => 'ပမာဏ';

  @override
  String get expiry_tonight_at_midnight => 'ယနေ့ည သန်းခေါင်ယံ';

  @override
  String get expiry_policy_guide => 'သက်တမ်းကုန်မူဝါဒ';

  @override
  String get expiry_quantity_title => 'သက်တမ်းကုန်တော့မည့် ကန်ဒီများ';

  @override
  String get expiry_quantity_description =>
      'လက်ရှိအကောင့်တွင် သက်တမ်းကုန်ရန် သတ်မှတ်ထားသော ပမာဏများ။';

  @override
  String get expiry_policy_description =>
      'ငွေကြေးအမျိုးအစားအလိုက် သက်တမ်းကုန်စည်းမျဉ်းများ။';

  @override
  String get bonus_expiry_policy_summary =>
      '၁–၁၄ ရက်အတွင်း ရရှိသောပမာဏသည် နောက်လ ၁၅ ရက်တွင်၊ ၁၅ ရက်မှ လကုန်အတွင်း ရရှိသောပမာဏသည် နောက်တစ်လကျော် ၁၅ ရက် 00:00 (KST) တွင် သက်တမ်းကုန်မည်။';

  @override
  String get error_ad_device_account_restricted_message =>
      'ဤစက်တွင် ယခုအကောင့်ဖြင့် ကြော်ငြာကြည့်ရှုခြင်းကို ယာယီကန့်သတ်ထားပါသည်။';

  @override
  String get profile_photo_change => 'ပရိုဖိုင်ဓာတ်ပုံ ပြောင်းရန်';

  @override
  String purchase_reward_blue_estimate(String amount) {
    return 'ခန့်မှန်း Blue Check $amount';
  }

  @override
  String get wallet_blue_purchase_bonus => 'Blue Check ဝယ်ယူမှု ဘောနပ်စ်';

  @override
  String get shortform_playback_consent_title =>
      'ဗီဒီယိုတို ကြည့်ရှုမှု ခွဲခြမ်းစိတ်ဖြာခြင်း (ရွေးချယ်နိုင်သည်)';

  @override
  String get shortform_playback_consent_description =>
      'PICNIC သည် အနုပညာရှင်၊ ပရိသတ်အဖွဲ့နှင့် ဒေသအလိုက် ကြည့်ရှုမှုစာရင်းအင်းများအတွက် အက်ပ်အတွင်း ဗီဒီယိုတိုကြော်ငြာ ပြသမှုနှင့် အမှန်တကယ်ဖွင့်ချိန်ကို သင့်အကောင့်နှင့် ချိတ်ဆက်ပါသည်။ ဤရွေးချယ်မှုသည် ဤစက်ပေါ်ရှိ ဤအကောင့်အတွက်သာ အက်ပ်ပြန်စသည့်အချိန် သို့မဟုတ် ၂၄ နာရီပြည့်သည့်အချိန်၊ စောသည့်အချိန်အထိ အကျုံးဝင်ပါသည်။ ပိတ်လိုက်လျှင် နောက်ထပ်ဒေတာစုဆောင်းမှု ရပ်တန့်ပါမည်။ ကြော်ငြာဆုလာဘ်များကို မထိခိုက်ပါ။';

  @override
  String get shortform_playback_consent_error =>
      'ဆက်တင်ကို မသိမ်းဆည်းနိုင်ပါ။ ခွဲခြမ်းစိတ်ဖြာခြင်း ပိတ်ထားပြီး အက်ပ်ပြန်စပြီးနောက်လည်း ပိတ်ထားမည်ဖြစ်သည်။ ထပ်ကြိုးစားပါ။';
}
