// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get blue_check_title => 'Blue Check';

  @override
  String get blue_check_phone_status => 'การยืนยันเบอร์โทรศัพท์';

  @override
  String get blue_check_phone_complete => 'ยืนยันแล้ว';

  @override
  String get blue_check_phone_incomplete => 'ยังไม่ยืนยัน';

  @override
  String get blue_check_bonus_status => 'โบนัสการซื้อ';

  @override
  String get blue_check_bonus_eligible => 'มีสิทธิ์';

  @override
  String get blue_check_bonus_ineligible => 'ไม่มีสิทธิ์';

  @override
  String get blue_check_bonus_setup_needed => 'ต้องกรอกข้อมูลโปรไฟล์';

  @override
  String get blue_check_start_verification => 'ยืนยันเบอร์โทรศัพท์';

  @override
  String get blue_check_enter_profile => 'กรอกข้อมูลโปรไฟล์';

  @override
  String get blue_check_verified => 'ยืนยันหมายเลขโทรศัพท์แล้ว';

  @override
  String get blue_check_benefit_setup =>
      'กรอกข้อมูลโปรไฟล์ที่ขาดเพื่อรับสิทธิประโยชน์ เครื่องหมายยืนยันและสิทธิ์รับประโยชน์พิจารณาแยกกัน';

  @override
  String get blue_check_privacy =>
      'เราใช้หมายเลขโทรศัพท์เพื่อส่ง SMS ยืนยันและป้องกันการใช้งานในทางที่ผิด';

  @override
  String get blue_check_region => 'ประเทศ / ภูมิภาค';

  @override
  String get blue_check_phone => 'หมายเลขโทรศัพท์';

  @override
  String get blue_check_code => 'รหัสยืนยัน (4–10 หลัก)';

  @override
  String get blue_check_send => 'ส่งรหัส';

  @override
  String get blue_check_confirm => 'ยืนยันรหัส';

  @override
  String get blue_check_resend => 'ส่งรหัสอีกครั้ง';

  @override
  String get blue_check_restart => 'เริ่มใหม่ / เปลี่ยนหมายเลข';

  @override
  String get blue_check_save => 'บันทึกข้อมูลโปรไฟล์';

  @override
  String blue_check_expires(int seconds) {
    return 'รหัสจะหมดอายุใน $seconds วินาที';
  }

  @override
  String blue_check_wait(int seconds) {
    return 'เริ่มใหม่หรือส่งอีกครั้งได้ใน $seconds วินาที';
  }

  @override
  String get blue_check_error_input => 'ตรวจสอบข้อมูลแล้วลองอีกครั้ง';

  @override
  String get blue_check_error_region => 'เลือกประเทศหรือภูมิภาคที่รองรับ';

  @override
  String get blue_check_error_network =>
      'ไม่สามารถยืนยันเครือข่ายได้ ตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง';

  @override
  String get blue_check_error_disabled =>
      'ขณะนี้ไม่สามารถยืนยันหมายเลขได้ โปรดลองภายหลัง';

  @override
  String get blue_check_error_conflict =>
      'คำขอนี้ขัดแย้งกับคำขอก่อนหน้า โปรดเริ่มใหม่เมื่อหมดเวลารอ';

  @override
  String get blue_check_error_pending =>
      'กำลังดำเนินการคำขอ SMS ลองอีกครั้งเพื่อตรวจสอบคำขอเดิม';

  @override
  String get blue_check_error_expired =>
      'รหัสหมดอายุแล้ว เริ่มใหม่เพื่อขอรหัสใหม่';

  @override
  String get blue_check_error_code =>
      'รหัสไม่ถูกต้อง ตรวจสอบ SMS แล้วลองอีกครั้ง';

  @override
  String get blue_check_error_limited =>
      'ลองหลายครั้งเกินไป โปรดรอก่อนลองอีกครั้ง';

  @override
  String get blue_check_error_phone_in_use =>
      'หมายเลขนี้ได้รับการยืนยันแล้ว โปรดใช้หมายเลขโทรศัพท์อื่น';

  @override
  String get blue_check_change_number => 'ยืนยันด้วยหมายเลขอื่น';

  @override
  String get blue_check_error_unavailable =>
      'ไม่สามารถยืนยันผลได้ ลองคำขอเดิมอีกครั้งหรือเริ่มใหม่เมื่อหมดเวลารอ';

  @override
  String get achieve => 'ความสำเร็จ';

  @override
  String get ads_available_time => 'เวลาที่พร้อมใช้งานถัดไปในการดูโฆษณา';

  @override
  String get anonymous => 'ไม่ระบุชื่อ';

  @override
  String get anonymous_mode => 'โหมดนิรนาม';

  @override
  String get block_user_label => 'การปิดกั้นผู้ใช้';

  @override
  String get button_cancel => 'ยกเลิก';

  @override
  String get button_complete => 'เสร็จแล้ว';

  @override
  String get button_login => 'ลงชื่อเข้าใช้';

  @override
  String get button_ok => 'ยืนยัน';

  @override
  String get comments => 'ความเห็น';

  @override
  String get common_all => 'ทั้งหมด';

  @override
  String get common_fail => 'ล้มเหลว';

  @override
  String get common_retry_label => 'ลองอีกครั้ง';

  @override
  String get common_success => 'ความสำเร็จ';

  @override
  String get common_text_no_data => 'ไม่มีข้อมูล';

  @override
  String get common_text_no_search_result => 'ไม่พบผลการค้นหา';

  @override
  String get common_text_search_error => 'เกิดข้อผิดพลาดระหว่างการค้นหา';

  @override
  String get common_text_search_recent_label => 'การค้นหาล่าสุด';

  @override
  String get common_text_search_result_label => 'ผลการค้นหา';

  @override
  String get goonghap_activities_title => 'กิจกรรมที่แนะนำ';

  @override
  String get goonghap_artist_no_birthdate =>
      'ไม่สามารถดูความเข้ากันได้เนื่องจากไม่มีข้อมูลวันเกิดของศิลปินคนนี้';

  @override
  String get goonghap_agree_checkbox =>
      'ฉันตกลงที่จะเก็บข้อมูลเพศและวันเกิดของฉันในโปรไฟล์ของฉัน';

  @override
  String get goonghap_analyze_start => 'เริ่มการวิเคราะห์Goong-Hap';

  @override
  String get goonghap_analyzing => 'การวิเคราะห์Goong-Hap';

  @override
  String get goonghap_analyzing_prepare => 'การเตรียม';

  @override
  String get goonghap_birthday => 'วันเกิด';

  @override
  String get goonghap_birthtime => 'เวลาเกิด';

  @override
  String get goonghap_couple_style => 'คู่สไตล์';

  @override
  String get goonghap_duplicate_data_title => 'ข้อมูลGoong-Hapที่มีอยู่แล้ว';

  @override
  String get goonghap_gender => 'เพศ';

  @override
  String get goonghap_gender_female => 'หญิง';

  @override
  String get goonghap_gender_male => 'ชาย';

  @override
  String get goonghap_idol_style => 'รูปแบบไอดอล';

  @override
  String get goonghap_new => 'ดู Goong-Hap ใหม่';

  @override
  String get goonghap_page_title => 'Goong-Hap';

  @override
  String get goonghap_purchase_confirm_message =>
      'ใช้ขนม 100 ดาวเพื่อตรวจสอบผลการทำงานของ GOONG-HAP';

  @override
  String get goonghap_remain_star_candy => 'ขนมดาวที่เหลืออยู่';

  @override
  String get goonghap_result_not_found => 'มันไม่ใช่ Goong-Hap 😔';

  @override
  String get goonghap_share_hashtag => '#picnic #피크닠 #아이돌궁합 #goonghap #피크닠궁합';

  @override
  String goonghap_share_message(String artistName) {
    return 'Goong-Hapกับเคมีที่ส่องแสงของฉันกับ $artistName หัวใจของฉันคือการแข่ง!';
  }

  @override
  String get goonghap_snackbar_error => 'เกิดข้อผิดพลาด';

  @override
  String get goonghap_snackbar_need_gender => 'โปรดเลือกเพศ';

  @override
  String get goonghap_snackbar_start => 'เริ่มวิเคราะห์Goong-Hap';

  @override
  String get goonghap_style_title => 'รูปแบบGoong-Hap';

  @override
  String get goonghap_time_slot1 => 'ชั่วโมงของหนู|(23:00-01:00)|🐀';

  @override
  String get goonghap_time_slot10 => 'ชั่วโมงของไก่|(17:00-19:00)|🐔';

  @override
  String get goonghap_time_slot11 => 'ชั่วโมงของสุนัข|(19:00-21:00)|🐕';

  @override
  String get goonghap_time_slot12 => 'ชั่วโมงของหมูป่า|(21:00-23:00)|🐖';

  @override
  String get goonghap_time_slot2 => 'ชั่วโมงของวัว|(01:00-03:00)|🐂';

  @override
  String get goonghap_time_slot3 => 'ชั่วโมงของเสือ|(03:00-05:00)|🐅';

  @override
  String get goonghap_time_slot4 => 'ชั่วโมงของกระต่าย|(05:00-07:00)|🐇';

  @override
  String get goonghap_time_slot5 => 'ชั่วโมงของมังกร|(07:00-09:00)|🐉';

  @override
  String get goonghap_time_slot6 => 'ชั่วโมงของงู|(09:00-11:00)|🐍';

  @override
  String get goonghap_time_slot7 => 'ชั่วโมงของม้า|(11:00-13:00)|🐎';

  @override
  String get goonghap_time_slot8 => 'ชั่วโมงของแกะ|(13:00-15:00)|🐑';

  @override
  String get goonghap_time_slot9 => 'ชั่วโมงของลิง|(15:00-17:00)|🐒';

  @override
  String get goonghap_tips_title => 'เคล็ดลับGoong-Hap';

  @override
  String get goonghap_user_style => 'สไตล์ผู้ใช้';

  @override
  String get goonghap_waiting_message => 'โปรดรอสักครู่';

  @override
  String get goonghap_warning_exit =>
      'หากคุณออกจากหน้าจอคุณจะต้องทำการวิเคราะห์อีกครั้ง';

  @override
  String get dialog_button_cancel => 'ยกเลิก';

  @override
  String get dialog_button_ok => 'ยืนยัน';

  @override
  String get dialog_caution => '🚫ข้อควรระวัง🚫';

  @override
  String get dialog_content_ads_exhausted =>
      'โฆษณาทั้งหมดหมดแล้ว โปรดลองอีกครั้งในครั้งต่อไป';

  @override
  String get dialog_content_login_required => 'ต้องเข้าสู่ระบบ';

  @override
  String get dialog_message_can_resignup =>
      'เมื่อคุณสามารถเข้าร่วมได้อีกครั้งหากคุณยกเลิกการเป็นสมาชิกตอนนี้?';

  @override
  String get dialog_message_purchase_failed =>
      'มีข้อผิดพลาดกับการซื้อของคุณโปรดลองอีกครั้งในภายหลัง';

  @override
  String get dialog_message_purchase_success => 'การซื้อของคุณเสร็จสมบูรณ์แล้ว';

  @override
  String get dialog_title_ads_exhausted => 'หมดโฆษณาทั้งหมด';

  @override
  String get dialog_title_vote_fail => 'การลงคะแนนล้มเหลว';

  @override
  String get dialog_will_delete_star_candy => 'ลูกอมดาวที่จะถูกลบ';

  @override
  String get dialog_withdraw_message =>
      'หากคุณยกเลิกการเป็นสมาชิกของคุณขนมและข้อมูลบัญชีของคุณเกี่ยวกับปิกนิกจะถูกลบทันทีและข้อมูลและข้อมูลที่มีอยู่ของคุณจะไม่ถูกกู้คืนเมื่อคุณเข้าร่วมอีกครั้ง';

  @override
  String get dialog_withdraw_title => 'แน่ใจหรือว่าอยากจากไป?';

  @override
  String get error_action_failed => 'เกิดข้อผิดพลาดขณะดำเนินการ';

  @override
  String get error_content_parse => 'เกิดข้อผิดพลาดในขณะที่แยกวิเคราะห์เนื้อหา';

  @override
  String get error_invalid_data => 'ข้อมูลไม่ถูกต้อง';

  @override
  String get error_network_connection => 'ตรวจสอบการเชื่อมต่อเครือข่ายของคุณ';

  @override
  String get error_request_timeout => 'คำขอหมดเวลา';

  @override
  String get error_title => 'ข้อผิดพลาด';

  @override
  String get error_unknown => 'เกิดข้อผิดพลาดที่ไม่รู้จัก';

  @override
  String get faq_category_all => 'ทั้งหมด';

  @override
  String get fortune_advice => 'คำแนะนำ';

  @override
  String get fortune_button_title => 'Fortune Teller ของศิลปินของฉัน';

  @override
  String get fortune_career => 'โชคชะตาธุรกิจ';

  @override
  String get fortune_health => 'โชคชะตาสุขภาพ';

  @override
  String get fortune_honor => 'ให้เกียรติ';

  @override
  String get fortune_lack_of_star_candy_message =>
      'ไม่สามารถใช้ขนมสตาร์รางวัลได้ที่นี่';

  @override
  String get fortune_lack_of_star_candy_title =>
      'คุณมีขนมสตาร์ไม่เพียงพอ ย้ายไปที่หน้าจอร้านค้า';

  @override
  String get fortune_lucky_color => 'สีโชคดี';

  @override
  String get fortune_lucky_days => 'Lucky Days of the Week';

  @override
  String get fortune_lucky_keyword => 'คำหลักที่โชคดี';

  @override
  String get fortune_lucky_number => 'หมายเลขโชคดี';

  @override
  String get fortune_money => 'Fortune Telling';

  @override
  String get fortune_month1 => 'โชคลาภสำหรับเดือนมกราคม';

  @override
  String get fortune_month10 => 'โชคลาภสำหรับเดือนตุลาคม';

  @override
  String get fortune_month11 => 'โชคลาภสำหรับเดือนพฤศจิกายน';

  @override
  String get fortune_month12 => 'โชคลาภสำหรับเดือนธันวาคม';

  @override
  String get fortune_month2 => 'โชคลาภสำหรับเดือนกุมภาพันธ์';

  @override
  String get fortune_month3 => 'โชคลาภสำหรับเดือนมีนาคม';

  @override
  String get fortune_month4 => 'โชคลาภสำหรับเดือนเมษายน';

  @override
  String get fortune_month5 => 'โชคลาภสำหรับเดือนพฤษภาคม';

  @override
  String get fortune_month6 => 'โชคลาภสำหรับเดือนมิถุนายน';

  @override
  String get fortune_month7 => 'โชคลาภสำหรับเดือนกรกฎาคม';

  @override
  String get fortune_month8 => 'โชคลาภสำหรับเดือนสิงหาคม';

  @override
  String get fortune_month9 => 'โชคลาภสำหรับเดือนกันยายน';

  @override
  String get fortune_monthly => 'โชคลาภรายเดือน';

  @override
  String get fortune_relationship => 'ระหว่างบุคคล';

  @override
  String get fortune_total_title => 'โชคลาภที่ครอบคลุม';

  @override
  String get fortune_with_me => 'GOONG-HAP กับฉัน';

  @override
  String get hint_library_add => 'ชื่ออัลบั้ม';

  @override
  String get hint_nickname_input => 'โปรดป้อนชื่อเล่น';

  @override
  String get image_save_success => 'ภาพได้รับการบันทึกแล้ว';

  @override
  String get label_ads_exceeded =>
      'คุณเกินจำนวนครั้งที่คุณสามารถดูโฆษณาสำหรับปุ่มนี้';

  @override
  String get label_ads_get_star_candy => 'รับ Candy Star จากโฆษณา';

  @override
  String get label_ads_get_cotton_candy => 'รับลูกอมสายไหมจากโฆษณา';

  @override
  String free_charge_ads_reward(String reward) {
    return '+ลูกอมสายไหม $reward ที่ได้รับ';
  }

  @override
  String label_ads_limits(int hourly, int daily) {
    return '$hourly ต่อชั่วโมง $daily ต่อวัน';
  }

  @override
  String label_ads_limit_reached_hourly(int used, int limit) {
    return 'ถึงขีดจำกัดต่อชั่วโมงแล้ว ($used/$limit)';
  }

  @override
  String label_ads_limit_reached_daily(int used, int limit) {
    return 'ถึงขีดจำกัดต่อวันแล้ว ($used/$limit)';
  }

  @override
  String get label_ads_load_fail => 'ไม่สามารถโหลดโฆษณาได้ โปรดลองอีกครั้ง';

  @override
  String get label_ads_temporarily_unavailable =>
      'โฆษณานี้ไม่สามารถใช้งานได้ชั่วคราว กรุณาลองโฆษณาอื่น';

  @override
  String get label_ads_sdk_init_fail =>
      'การเริ่มต้น SDK ล้มเหลว โปรดลองอีกครั้ง';

  @override
  String get label_ads_show_fail => 'ไม่สามารถแสดงโฆษณาได้ โปรดลองอีกครั้ง';

  @override
  String get label_agreement_privacy => 'ยินยอมให้รวบรวมและใช้ข้อมูลส่วนบุคคล';

  @override
  String get label_agreement_terms => 'ยอมรับข้อกำหนดการใช้งาน';

  @override
  String get label_album_add => 'เพิ่มอัลบั้มใหม่';

  @override
  String get label_article_comment_empty => 'เป็นคนแรกที่แสดงความคิดเห็น!';

  @override
  String get label_asia_recommendation => 'เอเชียเลือก';

  @override
  String get label_bonus => 'โบนัส';

  @override
  String get label_button_agreement => 'ยอมรับ';

  @override
  String get label_button_close => 'ปิด';

  @override
  String get label_button_recharge => 'การชาร์จ';

  @override
  String get label_button_view_policy => 'ดูนโยบาย';

  @override
  String get label_button_vote => 'โหวต';

  @override
  String get label_celeb_gallery => 'แกลเลอรีศิลปิน';

  @override
  String get label_celeb_recommend => 'คำแนะนำของศิลปิน';

  @override
  String get label_checkbox_entire_use => 'การใช้เต็มรูปแบบ';

  @override
  String get label_draw_image => 'โอกาสที่จะได้รับภาพสุ่ม';

  @override
  String get label_dropdown_oldest => 'เก่าแก่ที่สุด';

  @override
  String get label_dropdown_recent => 'ใหม่ล่าสุด';

  @override
  String get label_global_recommendation => 'ตัวเลือกระดับโลก';

  @override
  String get label_hint_comment => 'แสดงความคิดเห็น';

  @override
  String get label_home_current_vote => 'โหวตที่กำลังดำเนินอยู่';

  @override
  String get label_input_input => 'ป้อนข้อมูล';

  @override
  String get label_korean_recommendation => 'เลือกเกาหลี';

  @override
  String get label_last_provider => 'ล่าสุด';

  @override
  String get label_library_save => 'บันทึกห้องสมุด';

  @override
  String get label_library_tab_ai_photo => 'ภาพถ่าย AI';

  @override
  String get label_library_tab_library => 'ห้องสมุด';

  @override
  String get label_library_tab_pic => 'รูปถ่าย';

  @override
  String get label_loading_ads => 'กำลังโหลดโฆษณา';

  @override
  String get label_mission_get_star_candy => 'รับ Candy Star จากภารกิจ';

  @override
  String get label_mission_get_bonus_star_candy => 'รับลูกอมดาวโบนัสจากภารกิจ';

  @override
  String free_charge_mission_reward(String reward) {
    return '+ลูกอมดาวโบนัส $reward ที่ได้รับ';
  }

  @override
  String get label_mission_short => 'ภารกิจ';

  @override
  String get label_moveto_celeb_gallery => 'ไปที่แกลเลอรีศิลปิน';

  @override
  String get label_mypage_faq => 'คำถามที่พบบ่อย';

  @override
  String get label_mypage_logout => 'ออกจากระบบ';

  @override
  String get label_mypage_my_artist => 'ศิลปินของฉัน';

  @override
  String get label_mypage_no_artist => 'ไม่มีศิลปิน';

  @override
  String get label_mypage_notice => 'สังเกต';

  @override
  String get label_mypage_notifications => 'กล่องการแจ้งเตือน';

  @override
  String get label_mypage_picnic_id => 'ID ปิคนิค';

  @override
  String get label_mypage_privacy_policy => 'นโยบายความเป็นส่วนตัว';

  @override
  String get label_mypage_setting => 'การตั้งค่า';

  @override
  String get label_mypage_should_login => 'กรุณาลงชื่อเข้าใช้';

  @override
  String get label_mypage_terms_of_use => 'ข้อกำหนดการใช้งาน';

  @override
  String get label_mypage_vote_history => 'ประวัติการลงคะแนนเสียงของ Starcandy';

  @override
  String get label_mypage_withdrawal => 'การถอนตัว';

  @override
  String get label_no_celeb => 'คุณยังไม่มีศิลปินที่บุ๊กมาร์ก!';

  @override
  String get label_pic_chart => 'แผนภูมิรูป';

  @override
  String get label_pic_pic_save_gallery => 'บันทึกลงในแกลเลอรี่';

  @override
  String get label_read_more_comment => 'ความคิดเห็นเพิ่มเติม';

  @override
  String get label_reply => 'ตอบกลับคำตอบ';

  @override
  String get label_retry => 'การลองอีกครั้ง';

  @override
  String get label_setting_alarm => 'การแจ้งเตือน';

  @override
  String get label_setting_appinfo => 'ข้อมูลแอพ';

  @override
  String get label_setting_current_version => 'เวอร์ชันปัจจุบัน';

  @override
  String get label_setting_event_alarm => 'การแจ้งเตือนเหตุการณ์';

  @override
  String get label_setting_event_alarm_desc =>
      'เหตุการณ์และเหตุการณ์ที่เกิดขึ้น';

  @override
  String get label_setting_language => 'การตั้งค่าภาษา';

  @override
  String get label_setting_push_alarm => 'การแจ้งเตือน';

  @override
  String get label_setting_recent_version => 'เวอร์ชันล่าสุด';

  @override
  String get label_setting_recent_version_up_to_date => 'เวอร์ชันล่าสุด';

  @override
  String get label_setting_remove_cache => 'ลบหน่วยความจำแคช';

  @override
  String get label_setting_storage => 'จัดการที่เก็บข้อมูล';

  @override
  String get label_star_candy_pouch => 'กระเป๋าขนม';

  @override
  String get label_tabbar_vote_active => 'การดำเนินการ';

  @override
  String get label_tabbar_vote_end => 'ปิด';

  @override
  String label_time_ago_day(int day) {
    return '$day วันที่ผ่านมา';
  }

  @override
  String label_time_ago_hour(int hour) {
    return '$hour ชั่วโมงที่ผ่านมา';
  }

  @override
  String get label_time_ago_right_now => 'เพียงชั่วครู่ก่อน';

  @override
  String get label_title_report => 'ทำรายงาน';

  @override
  String get label_unlimited_rewards => 'รางวัลไม่ จำกัด';

  @override
  String get label_vote_end => 'ปิดการสำรวจความคิดเห็น';

  @override
  String get label_vote_reward_list => 'รายการรางวัล';

  @override
  String get label_vote_screen_title => 'การออกเสียง';

  @override
  String get label_vote_upcoming => 'จนกว่าการลงคะแนนจะเริ่มขึ้น';

  @override
  String get label_watch_ads_short => 'ดู';

  @override
  String get lable_my_celeb => 'ศิลปินของฉัน';

  @override
  String get message_error_occurred => 'เกิดข้อผิดพลาด';

  @override
  String get message_noitem_vote_active => 'ขณะนี้ไม่มีการสำรวจที่ใช้งานอยู่';

  @override
  String get message_noitem_vote_end => 'ขณะนี้ยังไม่มีการสำรวจปิด';

  @override
  String get message_noitem_vote_upcoming =>
      'ขณะนี้ยังไม่มีการสำรวจที่กำลังจะเกิดขึ้น';

  @override
  String get message_pic_pic_save_fail => 'การบันทึกภาพล้มเหลว';

  @override
  String get message_pic_pic_save_success => 'ภาพได้รับการบันทึกแล้ว';

  @override
  String get message_store_products_load_failed =>
      'ไม่สามารถโหลดรายการสินค้าได้ กรุณาลองใหม่อีกครั้งภายหลัง';

  @override
  String get message_vote_is_ended => 'แบบสำรวจปิด';

  @override
  String get message_vote_is_upcoming => 'นี่คือการโหวตที่กำลังจะมาถึง';

  @override
  String get my_info => 'ข้อมูลของฉัน';

  @override
  String get mypage_setting => 'การตั้งค่า';

  @override
  String get nav_media => 'สื่อ';

  @override
  String get nickname_validation_error =>
      '20 อักขระหรือน้อยกว่าไม่รวมอักขระพิเศษ';

  @override
  String get page_title_mypage => 'หน้าของฉัน';

  @override
  String get page_title_post_write => 'สร้างโพสต์';

  @override
  String get page_title_vote_detail => 'ลงคะแนนเสียง';

  @override
  String get popup_label_delete => 'ลบ';

  @override
  String get post_anonymous => 'โพสต์ที่ไม่ระบุชื่อ';

  @override
  String get post_board_already_exist => 'บอร์ดที่มีอยู่แล้ว';

  @override
  String get post_board_create_request_complete =>
      'คำขอของคุณในการเปิดบอร์ดเสร็จสมบูรณ์';

  @override
  String get post_board_create_request_condition =>
      '*สามารถใช้บอร์ดรองเพียงหนึ่งบอร์ดต่อ ID ได้';

  @override
  String get post_board_request_label => 'เปิดคำขอ';

  @override
  String get post_comment_action_translate => 'การแปล';

  @override
  String get post_comment_content_more => 'มากกว่า';

  @override
  String get post_comment_delete_confirm => 'แน่ใจหรือว่าต้องการลบความคิดเห็น?';

  @override
  String get post_comment_delete_fail => 'การลบความคิดเห็นล้มเหลว';

  @override
  String get post_comment_deleted_comment => 'นี่คือความคิดเห็นที่ถูกลบ';

  @override
  String get post_comment_like_processing_fail => 'ไม่สามารถประมวลผลได้เช่น';

  @override
  String get post_comment_loading_fail => 'ความคิดเห็นไม่สามารถโหลดได้';

  @override
  String get post_comment_register_fail => 'การลงทะเบียนความคิดเห็นล้มเหลว';

  @override
  String get post_comment_registered_comment =>
      'ความคิดเห็นของคุณได้รับการลงทะเบียนแล้ว';

  @override
  String get post_comment_reported_comment => 'นี่คือความคิดเห็นที่รายงาน';

  @override
  String get post_comment_translate_fail => 'การแปลล้มเหลว';

  @override
  String get post_comment_translated => 'ที่ได้ถูกแปล';

  @override
  String get post_comment_write_label => 'เขียนความคิดเห็น';

  @override
  String get post_content_placeholder => 'กรุณากรอกบางสิ่งบางอย่าง';

  @override
  String get post_delete_scrap_confirm => 'คุณต้องการลบเศษเหล็กหรือไม่?';

  @override
  String get post_delete_scrap_title => 'ลบเศษ';

  @override
  String get post_flagged => 'มีเนื้อหาที่ไม่เหมาะสม';

  @override
  String get post_go_to_boards => 'ไปที่กระดาน';

  @override
  String get post_header_publish => 'สำนักพิมพ์';

  @override
  String get post_header_temporary_save => 'ร่าง';

  @override
  String get post_hint_title => 'โปรดป้อนชื่อ';

  @override
  String get post_hyperlink => 'การเชื่อมโยงหลายมิติ';

  @override
  String get post_insert_link => 'การแทรกลิงค์';

  @override
  String get post_minor_board_condition =>
      'โปรดป้อนคำอธิบายอย่างน้อย 5 อักขระและไม่เกิน 20 อักขระ';

  @override
  String get post_minor_board_description => 'คำอธิบายกระดานข่าวเล็กน้อย';

  @override
  String get post_minor_board_description_input =>
      'โปรดป้อนคำอธิบายสำหรับบอร์ดรองของคุณ';

  @override
  String get post_minor_board_name => 'ชื่อคณะกรรมการรอง';

  @override
  String get post_minor_board_name_input => 'โปรดป้อนชื่อสำหรับบอร์ดรองของคุณ';

  @override
  String get post_my_compatibilities => 'Goong-Hapของฉัน';

  @override
  String get post_my_written_post => 'โพสต์ที่ฉันเขียน';

  @override
  String get post_my_written_reply => 'ความคิดเห็นที่ฉันเขียน';

  @override
  String get post_my_written_scrap => 'เศษของฉัน';

  @override
  String get post_no_comment => 'ไม่มีความคิดเห็น';

  @override
  String get post_not_found => 'ไม่พบโพสต์';

  @override
  String get post_deleted_title => 'โพสต์ที่ถูกลบ';

  @override
  String get post_deleted_desc => 'โพสต์นี้ถูกลบโดยผู้เขียน';

  @override
  String get post_report_fail => 'รายงานล้มเหลว';

  @override
  String get post_report_label => 'ทำรายงาน';

  @override
  String get post_report_other_input => 'โปรดป้อนเหตุผลอื่น ๆ';

  @override
  String get post_report_reason_1 => 'โพสต์ที่ไม่น่าดู';

  @override
  String get post_report_reason_2 => 'ผู้หญิงเพศตรงข้าม';

  @override
  String get post_report_reason_3 => 'โพสต์ที่มีคำหยาบคายที่น่ารังเกียจ';

  @override
  String get post_report_reason_4 => 'โพสต์โฆษณา/ส่งเสริมการขาย';

  @override
  String get post_report_reason_5 => 'อื่น';

  @override
  String get post_report_reason_input => 'โปรดเลือกเหตุผลสำหรับรายงานของคุณ';

  @override
  String get post_report_reason_label => 'เหตุผลในการรายงาน';

  @override
  String get post_report_success => 'รายงานเสร็จสมบูรณ์';

  @override
  String get post_title_placeholder => 'โปรดป้อนชื่อ';

  @override
  String get post_youtube_link => 'ลิงค์ YouTube';

  @override
  String get purchase_confirm_button => 'ซื้อ';

  @override
  String get purchase_confirm_message => 'คุณต้องการซื้อสินค้าต่อไปนี้หรือไม่?';

  @override
  String get purchase_confirm_title => 'การยืนยันการซื้อ';

  @override
  String get previousTransactionPendingError =>
      'การชำระเงินก่อนหน้าของคุณยังคงดำเนินการโดยร้านค้า โปรดลองอีกครั้งในไม่ช้า';

  @override
  String get purchase_in_progress_message =>
      'การซื้ออยู่ในระหว่างดำเนินการ โปรดรอสักครู่';

  @override
  String get purchase_initializing_message =>
      'การเริ่มต้น โปรดลองอีกครั้งในอีกสักครู่';

  @override
  String get purchase_cancelled_message => 'การซื้อถูกยกเลิก';

  @override
  String get purchase_payment_amount => 'จำนวนเงินการชำระเงิน';

  @override
  String get purchase_web_message =>
      'นี่คือหน้าต่างการชำระเงินสำหรับผู้ที่ไม่สามารถชำระเงินกับแอพได้\n กรุณาคัดลอกรหัสสุ่มล่วงหน้า\n หลังจากคัดลอกแล้วให้คลิกปุ่มด้านล่างเพื่อดำเนินการชำระเงิน';

  @override
  String get qna_content => 'เนื้อหา';

  @override
  String get qna_create_page_title => 'สร้างคำถาม';

  @override
  String get qna_no_inquiries => 'ไม่มีประวัติการสอบถาม';

  @override
  String get qna_status_closed => 'ปิด';

  @override
  String get qna_status_open => 'เปิด';

  @override
  String get qna_submit_button => 'ส่งคำถาม';

  @override
  String get qna_title => 'ชื่อ';

  @override
  String get replies => 'ความเห็น';

  @override
  String get reward => 'รางวัล';

  @override
  String get save => 'บันทึก';

  @override
  String get seconds => 'ไม่กี่วินาที';

  @override
  String get share => 'แบ่งปัน';

  @override
  String get text_community_board_search => 'ค้นหาบอร์ดศิลปิน';

  @override
  String get text_community_post_search => 'ค้นหา';

  @override
  String get text_copied => 'คัดลอกแล้ว';

  @override
  String get ban_support_instruction =>
      'คัดลอกล็อกด้านล่างแล้วติดต่อฝ่ายสนับสนุน';

  @override
  String get action_copy => 'คัดลอก';

  @override
  String get text_draw_image =>
      'ได้รับการยืนยันความเป็นเจ้าของ 1 ภาพจากแกลเลอรี่ทั้งหมด';

  @override
  String get text_hint_search => 'ค้นหาศิลปิน';

  @override
  String get text_moveto_celeb_gallery => 'นำทางไปยังบ้านของศิลปินที่เลือก';

  @override
  String get text_need_recharge => 'ต้องใช้การชาร์จ';

  @override
  String get text_no_search_result => 'ไม่มีผลการค้นหา';

  @override
  String get text_purchase_vat_included => '*ราคารวมภาษีมูลค่าเพิ่ม';

  @override
  String get text_vote_complete => 'การโหวตเสร็จสมบูรณ์';

  @override
  String text_vote_gap_behind_leader(String gap) {
    return 'ตามหลังอันดับ 1 อยู่ $gap โหวต!';
  }

  @override
  String text_vote_rank(int rank) {
    return 'อันดับ $rank';
  }

  @override
  String get text_vote_rank_in_reward => 'จัดอันดับในรางวัล';

  @override
  String get text_vote_where_is_my_bias => 'ที่ฉันชอบอยู่ที่ไหน';

  @override
  String get title_dialog_library_add => 'เพิ่มอัลบั้มใหม่';

  @override
  String get title_select_language => 'เลือกภาษา';

  @override
  String get toast_bookmark_added => 'เพิ่มในบุ๊กมาร์กแล้ว';

  @override
  String get toast_bookmark_removed => 'ลบออกจากบุ๊กมาร์กแล้ว';

  @override
  String get toast_max_five_celeb =>
      'คุณสามารถเพิ่มศิลปินของคุณเองได้มากถึงห้าคน';

  @override
  String get update_button => 'อัปเดต';

  @override
  String get update_cannot_open_appstore => 'ฉันไม่สามารถเปิด App Store ได้';

  @override
  String get update_required_title => 'จำเป็นต้องมีการอัปเดต';

  @override
  String get views => 'มุมมอง';

  @override
  String get vote_item_request_can_apply => 'สามารถสมัครได้';

  @override
  String get vote_item_request_search_artist => 'ค้นหาศิลปิน';

  @override
  String get vote_item_request_status => 'ขอสถานะ';

  @override
  String get vote_item_request_status_approved => 'ที่ได้รับการอนุมัติ';

  @override
  String get vote_item_request_status_pending => 'รอดำเนินการ';

  @override
  String get vote_item_request_status_rejected => 'ถูกปฏิเสธ';

  @override
  String get vote_item_request_submit => 'ส่ง';

  @override
  String get vote_item_request_title => 'โหวตศิลปินขอ';

  @override
  String get vote_share_message => 'โหวต';

  @override
  String get vote_completed_message => 'โหวตแล้ว!';

  @override
  String get voting_share_benefit_text =>
      'รับ 1 ลูกอมโบนัสสตาร์สำหรับทุก ๆ 100 คะแนน!';

  @override
  String get cancel => 'ยกเลิก';

  @override
  String get confirm => 'ยืนยัน';

  @override
  String get loading => 'กำลังโหลด ...';

  @override
  String get retry => 'ลองอีกครั้ง';

  @override
  String get update => 'อัปเดต';

  @override
  String get ban_title => 'บัญชีถูกระงับ';

  @override
  String get ban_message =>
      'บัญชีของคุณถูกระงับชั่วคราวเนื่องจากกิจกรรมที่ไม่เหมาะสม';

  @override
  String get ban_contact => 'กรุณาติดต่อฝ่ายบริการลูกค้าหากคุณมีคำถามใด ๆ';

  @override
  String get goonghap_empty_state_title => 'ไม่มีข้อมูลGoong-Hap';

  @override
  String get goonghap_empty_state_subtitle => 'สร้างGoong-Hapแรกของคุณ!';

  @override
  String get goonghap_login_required_title => 'ต้องเข้าสู่ระบบ';

  @override
  String get goonghap_login_required_subtitle =>
      'กรุณาเข้าสู่ระบบเพื่อดูผลความเข้ากัน';

  @override
  String get goonghap_login_button => 'เข้าสู่ระบบ';

  @override
  String get network_error_title => 'ข้อผิดพลาดเครือข่าย';

  @override
  String get network_error_message =>
      'โปรดตรวจสอบการเชื่อมต่ออินเทอร์เน็ตของคุณ';

  @override
  String get notice_pinned => 'ที่ถูกตรึง';

  @override
  String get title_dialog_error => 'ข้อผิดพลาด';

  @override
  String get vote_item_request_waiting => 'ซึ่งรอคอย';

  @override
  String get capture_failed => 'การจับภาพล้มเหลว';

  @override
  String get qna_submit_success => 'คำถามของคุณถูกส่งเรียบร้อยแล้ว';

  @override
  String get qna_list_title => 'ข้อสงสัยของฉัน';

  @override
  String get starCandy100 => 'ลูกอม 100 ดาว';

  @override
  String get starCandy200 => 'ขนม 200 ดาว';

  @override
  String get starCandy600 => 'ลูกอม 600 ดาว';

  @override
  String get starCandy1000 => 'ขนม 1,000 ดาว';

  @override
  String get starCandy2000 => 'ลูกอม 2,000 ดาว';

  @override
  String get starCandy3000 => 'ลูกอม 3,000 ดาว';

  @override
  String get starCandy4000 => 'ลูกอม 4,000 ดาว';

  @override
  String get starCandy5000 => 'ขนม 5,000 ดาว';

  @override
  String get update_required_message => 'จำเป็นต้องอัปเดตแอป';

  @override
  String get vote_item_request_no_search_results => 'ไม่มีผลการค้นหา';

  @override
  String get jma_voting_my_star_candy => 'ลูกอมดาวของฉัน';

  @override
  String get jma_voting_usable_jma_votes => 'โหวต JMA ที่มีอยู่';

  @override
  String get jma_voting_use_all => 'ใช้ทั้งหมด';

  @override
  String get jma_voting_input_amount => 'โปรดป้อนปริมาณของ Candy Star';

  @override
  String get jma_voting_daily_limit_error =>
      'คุณสามารถลงคะแนนได้มากถึง 5 ครั้งต่อวัน';

  @override
  String get jma_voting_exchange_failed =>
      'เกิดข้อผิดพลาดในขณะที่แลกเปลี่ยนลูกอมดาว โปรดลองอีกครั้ง';

  @override
  String get jma_voting_daily_limit_title => 'วงเงินการลงคะแนน';

  @override
  String get jma_voting_exchange_failed_title => 'การแลกเปลี่ยนล้มเหลว';

  @override
  String get expiring_bonus_candy_guide => 'คำแนะนำลูกอมที่ใกล้หมดอายุ';

  @override
  String get qna_form_title_hint => 'โปรดป้อนชื่ออย่างน้อย 5 อักขระ';

  @override
  String get qna_form_content_hint => 'โปรดป้อนเนื้อหาอย่างน้อย 10 อักขระ';

  @override
  String get qna_attach_media => 'แนบรูปภาพ/วิดีโอ';

  @override
  String file_too_large_message(String fileName, int maxSize) {
    return '$fileName เกินขีด จำกัด ขนาด ${maxSize}mb';
  }

  @override
  String get qna_submit_fail => 'ไม่สามารถส่งคำถาม';

  @override
  String qna_file_size_limit_notice(int maxSize) {
    return 'คุณสามารถแนบไฟล์ได้ถึง ${maxSize}mb';
  }

  @override
  String get qna_cannot_send_message_closed =>
      'คำถามนี้ถูกปิดและคุณไม่สามารถส่งข้อความได้อีกต่อไป';

  @override
  String get qna_message_sent_success => 'ข้อความที่ส่งสำเร็จ';

  @override
  String get qna_message_sent_fail => 'ไม่สามารถส่งข้อความ';

  @override
  String get qna_no_answer_yet => 'ยังไม่มีคำตอบ';

  @override
  String get qna_add_media_tooltip => 'เพิ่มสื่อ';

  @override
  String get qna_load_fail_title => 'โหลดสอบถามข้อมูลไม่ได้';

  @override
  String get qna_category_label => 'หมวดหมู่';

  @override
  String get qna_category_required => 'โปรดเลือกหมวดหมู่';

  @override
  String get qna_message_hint => 'ป้อนข้อความ';

  @override
  String get label_my_vote_history => 'ประวัติการโหวตของฉัน';

  @override
  String get bonus_candy_example_2_expire =>
      '__the_month_after_next__ 15th 00:00 (KST)';

  @override
  String get bonus_candy_example_earn_date => 'รับวันที่';

  @override
  String get vote_item_request_status_unknown => 'ไม่รู้จัก';

  @override
  String get bonus_candy_expiration_policy_load_fail =>
      'ไม่สามารถโหลดข้อมูลโบนัสที่หมดอายุได้';

  @override
  String get bonus_candy_example_1_expire => '__next_month__ 15th 00:00 (KST)';

  @override
  String get vote_item_request_status_in_progress => 'การดำเนินการ';

  @override
  String get bonus_candy_policy_2 =>
      '- เมื่อใช้ลูกอม ระบบจะหักตามลำดับวันหมดอายุที่ใกล้ที่สุดก่อน (ลูกอมสายไหม -> ลูกอมดาวโบนัส -> ลูกอมดาว)';

  @override
  String goonghap_purchase_message(String artistName) {
    return 'ถ้าฉันต้องการทราบคะแนน GOONG-HAP ระหว่างฉันกับ $artistName?';
  }

  @override
  String get label_mypage_charge_history => 'ค่าใช้จ่าย (ผู้ดูแลระบบ)';

  @override
  String get goonghap_time_slot_unknown => 'ไม่รู้จัก';

  @override
  String get label_popup_hide_7days => 'อย่าดูเป็นเวลา 7 วัน';

  @override
  String get expiring_soon_bonus_candy => 'ลูกอมโบนัส';

  @override
  String get bonus_candy_expiration_policy_earn_period => 'รับช่วงเวลา';

  @override
  String get message_setting_remove_cache => 'การลบหน่วยความจำแคชเสร็จสมบูรณ์';

  @override
  String get error_loading_more_comments => 'มีข้อผิดพลาดในการโหลดความคิดเห็น';

  @override
  String get purchase_timeout_message =>
      'การประมวลผลการซื้อใช้เวลานานเกินไป\nโปรดลองอีกครั้งในภายหลัง';

  @override
  String get purchase_payment_accepted_message =>
      'ได้รับการชำระเงินของคุณแล้ว ลูกอมดาวจะเข้าบัญชีโดยอัตโนมัติเมื่อประมวลผลเสร็จสิ้น\nกรุณาอย่าชำระเงินซ้ำ';

  @override
  String get purchase_payment_unconfirmed_message =>
      'ยังไม่สามารถยืนยันการชำระเงินของคุณได้ คุณอาจยังทำการชำระเงินไม่เสร็จสิ้นในหน้าชำระเงินของสโตร์\nหากคุณชำระเงินแล้ว ลูกอมดาวจะเข้าบัญชีโดยอัตโนมัติเมื่อประมวลผลเสร็จสิ้น กรุณาอย่าชำระเงินซ้ำ';

  @override
  String get purchase_payment_pending_message =>
      'การชำระเงินของคุณยังไม่เสร็จสมบูรณ์ หากคุณเลือกวิธีชำระเงินที่ใช้เวลา เช่น เงินสดหรือโอนผ่านธนาคาร กรุณาชำระเงินให้เสร็จสิ้นที่ร้านค้าหรือธนาคาร\nลูกอมดาวจะเข้าบัญชีโดยอัตโนมัติเมื่อการชำระเงินสำเร็จ กรุณาอย่าชำระเงินซ้ำ';

  @override
  String get label_tabbar_vote_upcoming => 'ที่กำลังจะมาถึง';

  @override
  String get bonus_candy_example_1_earn => '__month__ 10th 14:00 (KST)';

  @override
  String get error_receipt_verification_failed =>
      'การตรวจสอบใบเสร็จรับเงินล้มเหลว';

  @override
  String get vote_item_request_status_cancelled => 'ยกเลิก';

  @override
  String get post_write_board_post => 'สร้างโพสต์';

  @override
  String get bonus_candy_policy_3 =>
      '- ลูกอมที่หมดอายุแล้วไม่สามารถกู้คืนได้ กรุณาใช้ภายในระยะเวลาที่กำหนด';

  @override
  String get message_update_nickname_fail =>
      'การเปลี่ยนแปลงชื่อเล่นล้มเหลว\nโปรดเลือกชื่อเล่นอื่น';

  @override
  String get bonus_candy_expiration_time_title => 'เวลาหมดอายุ';

  @override
  String get post_comment_action_show_translation => 'ดูการแปล';

  @override
  String get fortune_lucky_direction => 'ทิศทางของโชคลาภ';

  @override
  String get error_message_login_failed =>
      'เกิดข้อผิดพลาดระหว่างการเข้าสู่ระบบ';

  @override
  String get dialog_withdraw_button_ok => 'การยกเลิกการสมัคร';

  @override
  String get goonghap_birthtime_subtitle => '(ไม่บังคับ)';

  @override
  String get title_dialog_success => 'ความสำเร็จ';

  @override
  String get bonus_candy_policy_title => 'นโยบายลูกอมของ Picnic!';

  @override
  String get bonus_candy_example_expiration_date => 'วันหมดอายุ';

  @override
  String get label_tab_free_charge_station => 'สถานีชาร์จฟรี';

  @override
  String get error_user_not_authenticated =>
      'คุณต้องลงชื่อเข้าใช้โปรดเข้าสู่ระบบอีกครั้ง';

  @override
  String get text_dialog_vote_amount_should_not_zero =>
      'จำนวนโหวตไม่สามารถเป็นศูนย์';

  @override
  String get message_agreement_success => 'การยอมรับข้อกำหนดนั้นเสร็จสมบูรณ์';

  @override
  String get bonus_candy_earn_period_1_to_14 =>
      'วันที่ 1 00:00:00 ~ วันที่ 14 23:59:59';

  @override
  String get goonghap_snackbar_need_birthday => 'โปรดป้อนวันเดือนปีเกิดของคุณ';

  @override
  String update_recommend_text(String version) {
    return 'มีเวอร์ชันใหม่ ($version)';
  }

  @override
  String get error_product_not_found => 'เราไม่พบผลิตภัณฑ์ที่ซื้อ';

  @override
  String get label_popup_close => 'ปิด';

  @override
  String get jma_voting_info_text =>
      '-bonus Star Candy สามารถใช้สำหรับ JMA ที่ลงคะแนนได้มากถึง 5 ครั้งต่อวัน\n-ลูกอมดาวที่ต้องการจะถูกแปลงโดยอัตโนมัติ (30 Star Candy = 1 JMA Vote)\n-การมีส่วนร่วมในการโหวตจะเข้าสู่คอนเสิร์ตจาการ์ตาโดยอัตโนมัติ';

  @override
  String get vote_item_request_search_artist_hint => 'ค้นหาศิลปินหรือกลุ่ม';

  @override
  String get bonus_candy_expiration_month_after_next => 'เดือนหลัง 15:00:00 น.';

  @override
  String get post_comment_action_show_original => 'ดูข้อความเต็ม';

  @override
  String get goonghap_snackbar_need_profile_save_agree =>
      'ให้ความยินยอมในการบันทึกโปรไฟล์ของคุณ';

  @override
  String get qna_content_min_length =>
      'เนื้อหาการสอบถามต้องมีอย่างน้อย 10 อักขระ';

  @override
  String get post_ask_go_to_temporary_save_list =>
      'ต้องการไปที่รายการร่างหรือไม่?';

  @override
  String get label_pic_pic_synthesizing_image => 'การรวบรวมภาพ ...';

  @override
  String get label_tab_buy_star_candy => 'ซื้อขนมดาว';

  @override
  String jma_voting_max_votes_exceeded(int maxVotes) {
    return 'คะแนนสูงสุดที่เป็นไปได้ในปัจจุบันคือ $maxVotes';
  }

  @override
  String jma_voting_daily_limit_remaining(int remaining, int max) {
    return 'โหวตโบนัสที่เหลืออยู่ของวันนี้: $remaining TIMES (MAX $max TIMES)';
  }

  @override
  String get post_temporary_save_complete => 'ร่างเสร็จสมบูรณ์';

  @override
  String get bonus_candy_example_title => 'ตัวอย่าง';

  @override
  String get label_pic_pic_initializing_camera => 'เริ่มต้นกล้อง ...';

  @override
  String get post_write_post_recommend_write => 'โปรดสร้างโพสต์';

  @override
  String get jma_voting_daily_limit_exhausted =>
      'คุณใช้โหวตโบนัสทั้งหมดสำหรับวันนี้';

  @override
  String get bonus_candy_policy_1 =>
      '- ลูกอมดาวโบนัสและลูกอมสายไหมมีวันหมดอายุ';

  @override
  String get goonghap_perfect_score_exists_title => 'ชนะข้อมูลการจับคู่แล้ว';

  @override
  String get goonghap_duplicate_data_message =>
      'ข้อมูลGoong-Hapกับเงื่อนไขเดียวกันมีอยู่แล้ว';

  @override
  String label_time_ago_minute(int minute) {
    return '$minute นาทีที่ผ่านมา';
  }

  @override
  String update_required_text(String version) {
    return 'คุณต้องอัปเดตเป็นเวอร์ชันใหม่ ($version)';
  }

  @override
  String jma_voting_star_candy_shortage(int shortage) {
    return 'คุณต้องการ $shortage ลูกอมดาวอื่น ๆ';
  }

  @override
  String get bonus_candy_earn_period_15_to_end =>
      'วันที่ 15 00:00:00 ~ สิ้นเดือน 23:59:59';

  @override
  String get error_message_withdrawal => 'สมาชิกที่ไม่ได้สมัครสมาชิก';

  @override
  String text_achievement(int count) {
    return '🎉คุณมาถึง $count เป้าหมายจนถึงตอนนี้!';
  }

  @override
  String get withdrawal_success => 'การยกเลิกการสมัครถูกประมวลผลสำเร็จ';

  @override
  String get withdrawal_failed =>
      'การยกเลิกบัญชีล้มเหลว กรุณาลองใหม่อีกครั้งในภายหลัง';

  @override
  String get vote_item_request_already_applied_artist =>
      'คุณได้สมัครศิลปินคนนี้แล้ว';

  @override
  String get bonus_candy_expiration_policy_expiration_date => 'วันหมดอายุ';

  @override
  String get bonus_candy_example_2_earn => '__month__ 20th 14:00 (KST)';

  @override
  String get message_agreement_fail => 'ข้อตกลงข้อกำหนดที่จำเป็น';

  @override
  String get vote_item_request_button => 'แนะนำผู้สมัคร';

  @override
  String get bonus_candy_expiration_next_month => 'เดือนหน้า 15 00:00:00 น';

  @override
  String get error_delete_post => 'เกิดข้อผิดพลาดในขณะที่ลบโพสต์';

  @override
  String get qna_title_min_length => 'ชื่อเรื่องต้องมีอย่างน้อย 5 อักขระ';

  @override
  String get message_update_nickname_success =>
      'ชื่อเล่นของคุณมีการเปลี่ยนแปลงเรียบร้อยแล้ว';

  @override
  String get goonghap_new_ask => 'ต้องการดู Goong-Hap ใหม่หรือไม่?';

  @override
  String post_replying_comment(String nickname) {
    return 'ตอบกลับ $nickname...';
  }

  @override
  String get button_pic_pic_save => 'บันทึก';

  @override
  String get goonghap_perfect_score_exists =>
      'โปรดทราบว่าข้อมูลGoong-Hapสำหรับเงื่อนไขนี้ได้รับรางวัลแล้วดังนั้นเราจึงไม่สามารถให้รางวัลเพิ่มเติมได้';

  @override
  String get post_minor_board_create_request_message_input =>
      'ป้อนข้อความที่ขอเปิดบอร์ด';

  @override
  String get fortune_purchase_by_star_candy => 'ตรวจสอบกับ Starcandy';

  @override
  String get post_minor_board_create_request_message_condition =>
      'โปรดระบุอักขระอย่างน้อย 10 ตัวในข้อความของคุณเพื่อขอเปิดบอร์ด';

  @override
  String get post_board_create_request_reviewing => 'ตรวจสอบคำขอเปิดบอร์ด';

  @override
  String get post_minor_board_create_request_message =>
      '* ข้อความที่ขอเปิดบอร์ด';

  @override
  String get goonghap_purchase_confirm_title => 'ซื้อด้วย Candy Star';

  @override
  String get post_board_create_request_label => 'ขอเปิดบอร์ด';

  @override
  String get qna_auto_close_after_14_days_notice =>
      'หากไม่มีการสนทนาเพิ่มเติมภายใน 14 วัน คำถามจะถูกปิดโดยอัตโนมัติ';

  @override
  String get qna_status_received => 'ได้รับแล้ว';

  @override
  String get qna_status_in_progress => 'กำลังดำเนินการ';

  @override
  String get qna_status_resolved => 'แก้ไขแล้ว';

  @override
  String get ad_close_confirm_title => 'ปิดโฆษณาหรือไม่?';

  @override
  String get ad_close_confirm_message =>
      'หากปิดตอนนี้จะไม่ได้รับโบนัส ยืนยันที่จะปิดหรือไม่?';

  @override
  String get ad_more_info_button => 'ดูเพิ่มเติม';

  @override
  String get ad_reward_success_message => 'บันทึกรางวัลแล้ว';

  @override
  String get weekly_vote_info_title => '🎖️ คู่มือโหวตรายสัปดาห์';

  @override
  String get weekly_vote_info_body =>
      'Hall of Fame Award ของ Picnic จัดขึ้นทุกสัปดาห์!\n\nผู้ชนะประจำสัปดาห์จะถูกบันทึกเป็นผู้ท้าชิง \'Hall of Fame Award\' ประจำปลายปีโดยอัตโนมัติ\n\nโดยจะคัดเลือกผู้ชนะรายสัปดาห์ทั้งหมด 50 คนต่อปี\n\n(※ เมื่อศิลปินชนะแล้ว จะถูกถอดจากผู้เข้าชิงโหวตรายสัปดาห์ในปีนั้น)';

  @override
  String get weekly_vote_info_link => 'Weekly Vote คืออะไร?';

  @override
  String get label_setting_patch_section_title => 'Patch status';

  @override
  String get label_setting_patch_check_button => 'Check for patches';

  @override
  String get label_setting_patch_apply_button => 'Apply update';

  @override
  String get label_setting_patch_checking => 'Checking...';

  @override
  String label_setting_patch_last_checked(String time) {
    return 'Last checked: $time';
  }

  @override
  String get label_setting_patch_status_restart_required =>
      'อัปเดตพร้อมแล้ว (ต้องรีสตาร์ท)';

  @override
  String get label_setting_patch_status_downloaded => 'Update downloaded';

  @override
  String get label_setting_patch_status_available => 'Update available';

  @override
  String label_setting_patch_status_current_patch(int patchNumber) {
    return 'Current patch: $patchNumber';
  }

  @override
  String get label_setting_patch_status_none => 'No patch applied';

  @override
  String get message_setting_patch_restart_hint =>
      'ดาวน์โหลดแพตช์ใหม่แล้ว แตะรีสตาร์ทเพื่อใช้งาน';

  @override
  String get message_setting_patch_restart_hint_ios =>
      'ดาวน์โหลดอัปเดตใหม่แล้ว กรุณาปิดและเปิดแอปอีกครั้งเพื่อใช้งาน';

  @override
  String get message_setting_patch_web_not_supported =>
      'Patch updates aren\'t available on web.';

  @override
  String get message_setting_patch_update_available =>
      'A new patch is available.';

  @override
  String get message_setting_patch_update_success =>
      'Patch update complete! Restart the app.';

  @override
  String get message_setting_patch_restarting => 'กำลังรีสตาร์ทแอป...';

  @override
  String message_setting_patch_update_failed(String error) {
    return 'Failed to apply the patch: $error';
  }

  @override
  String message_setting_patch_status_failed(String error) {
    return 'Failed to check patch status: $error';
  }

  @override
  String get message_setting_patch_status_unavailable =>
      'Patch status unavailable. Please try again later.';

  @override
  String get message_setting_patch_up_to_date => 'คุณใช้แพตช์ล่าสุดอยู่แล้ว';

  @override
  String get message_patch_download_complete =>
      'อัปเดตพร้อมแล้ว จะนำไปใช้เมื่อสลับแอป';

  @override
  String get message_patch_applied =>
      'แอปได้รับการอัปเดตเป็นเวอร์ชันล่าสุดแล้ว';

  @override
  String get dialog_setting_restart_title => 'รีสตาร์ทแอป';

  @override
  String get dialog_setting_restart_body =>
      'อัปเดตใหม่พร้อมแล้ว รีสตาร์ทแอปเพื่อใช้การเปลี่ยนแปลง\n\nดำเนินการต่อหรือไม่?';

  @override
  String get button_restart => 'รีสตาร์ท';

  @override
  String get button_update => 'อัปเดต';

  @override
  String get notification_patch_update_ready_title => 'อัปเดตพร้อมแล้ว';

  @override
  String get notification_patch_update_ready_body =>
      'กรุณาปิดและเปิดแอปใหม่เพื่อใช้งานอัปเดต';

  @override
  String get notification_patch_downloaded_title => 'ดาวน์โหลดอัปเดตแล้ว';

  @override
  String get notification_patch_downloaded_body =>
      'กรุณารีสตาร์ทแอปเพื่อใช้งานอัปเดต';

  @override
  String label_setting_patch_number(int patchNumber) {
    return ' / Patch: $patchNumber';
  }

  @override
  String get vote_item_request_search_initial_guide =>
      'ค้นหาศิลปินที่ต้องการสมัคร';

  @override
  String get vote_item_request_search_try_other_keyword =>
      'ลองค้นหาด้วยคำหลักอื่น';

  @override
  String get goong_hap_what_is => 'กุงฮับคืออะไร?';

  @override
  String get goong_hap_title => 'กุงฮับ (Goong-Hap)';

  @override
  String get goong_hap_subtitle => 'พรหมลิขิตของคุณกับไอดอลคนโปรดคืออะไร?';

  @override
  String get goong_hap_tradition_title => 'วัฒนธรรมดั้งเดิมของเกาหลี';

  @override
  String get goong_hap_tradition_desc =>
      'กุงฮับเป็นวัฒนธรรมดั้งเดิมของเกาหลีที่สืบทอดมาหลายร้อยปี เป็นวิธีพิเศษในการค้นพบเคมีแห่งโชคชะตาระหว่างสองคนตามวันเกิด!';

  @override
  String get goong_hap_kpop_title => 'ความเข้ากันของฉันกับศิลปิน K-POP';

  @override
  String get goong_hap_kpop_desc =>
      'คุณเข้ากับไอดอลคนโปรดได้ดีแค่ไหน? ตรวจสอบความเข้ากันแห่งโชคชะตากับ bias ของคุณ!';

  @override
  String get goong_hap_fun_title => 'วิธีใหม่ในการสนุกกับแฟนด้อม';

  @override
  String get goong_hap_fun_desc =>
      'เปรียบเทียบและแชร์คะแนนความเข้ากันกับเพื่อน! ใครเข้ากับ bias ได้ดีที่สุด?';

  @override
  String get goong_hap_notice =>
      'สนุกกับผลลัพธ์กุงฮับเพื่อความบันเทิงเท่านั้น! สัมผัสวัฒนธรรมดั้งเดิมของเกาหลีพร้อม K-POP';

  @override
  String get goong_hap_close_button => 'ปิด';

  @override
  String get goong_hap_zodiac_title => '12 นักษัตร & เวลาเกิด';

  @override
  String get goong_hap_zodiac_desc =>
      'เวลาเกิดสำคัญในกุงฮับ! ในเกาหลีมีประเพณีแบ่งเวลาเป็น 12 สัตว์';

  @override
  String get goong_hap_zodiac_subtitle => '12 นักษัตรตามเวลาเกิด';

  @override
  String get goong_hap_zodiac_rat => '🐭 ชั่วโมงชวด (หนู) 23:00~01:00';

  @override
  String get goong_hap_zodiac_ox => '🐮 ชั่วโมงฉลู (วัว) 01:00~03:00';

  @override
  String get goong_hap_zodiac_tiger => '🐯 ชั่วโมงขาล (เสือ) 03:00~05:00';

  @override
  String get goong_hap_zodiac_rabbit => '🐰 ชั่วโมงเถาะ (กระต่าย) 05:00~07:00';

  @override
  String get goong_hap_zodiac_dragon => '🐲 ชั่วโมงมะโรง (มังกร) 07:00~09:00';

  @override
  String get goong_hap_zodiac_snake => '🐍 ชั่วโมงมะเส็ง (งู) 09:00~11:00';

  @override
  String get goong_hap_zodiac_horse => '🐴 ชั่วโมงมะเมีย (ม้า) 11:00~13:00';

  @override
  String get goong_hap_zodiac_sheep => '🐑 ชั่วโมงมะแม (แพะ) 13:00~15:00';

  @override
  String get goong_hap_zodiac_monkey => '🐒 ชั่วโมงวอก (ลิง) 15:00~17:00';

  @override
  String get goong_hap_zodiac_rooster => '🐔 ชั่วโมงระกา (ไก่) 17:00~19:00';

  @override
  String get goong_hap_zodiac_dog => '🐶 ชั่วโมงจอ (สุนัข) 19:00~21:00';

  @override
  String get goong_hap_zodiac_pig => '🐷 ชั่วโมงกุน (หมู) 21:00~23:00';

  @override
  String get patch_update_ready_title => 'อัปเดตพร้อมแล้ว';

  @override
  String get patch_update_ios_message =>
      'ดาวน์โหลดอัปเดตใหม่แล้ว กรุณาปิดและเปิดแอปใหม่เพื่อใช้งานอัปเดต';

  @override
  String get patch_update_android_message =>
      'ดาวน์โหลดอัปเดตใหม่แล้ว ต้องการรีสตาร์ทแอปเพื่อใช้งานอัปเดตตอนนี้หรือไม่?';

  @override
  String get patch_button_later => 'ภายหลัง';

  @override
  String get patch_button_restart => 'รีสตาร์ท';

  @override
  String get patch_button_ok => 'ตกลง';

  @override
  String get patch_update_ios_message_detailed =>
      'ดาวน์โหลดอัปเดตใหม่แล้วและพร้อมใช้งาน กรุณาปิดแอปให้สมบูรณ์แล้วเปิดใหม่อีกครั้ง';

  @override
  String patch_auto_restart_countdown(int seconds) {
    return 'รีสตาร์ทอัตโนมัติใน $seconds วินาที...';
  }

  @override
  String get patch_ios_how_to_close_title => 'วิธีปิดแอป:';

  @override
  String get patch_ios_how_to_close_step1 => '1. ปัดขึ้นจากด้านล่างของหน้าจอ';

  @override
  String get patch_ios_how_to_close_step2 => '2. หาแอปนี้ในหน้าสลับแอป';

  @override
  String get patch_ios_how_to_close_step3 => '3. ปัดขึ้นบนแอปเพื่อปิด';

  @override
  String get patch_button_restart_now => 'รีสตาร์ทตอนนี้';

  @override
  String get patch_button_understood => 'เข้าใจแล้ว';

  @override
  String get notifications_mark_all_read => 'อ่านทั้งหมด';

  @override
  String get error_anti_abuse_ad_title => 'ดูโฆษณา';

  @override
  String get error_anti_abuse_ad_message =>
      'ขณะนี้ไม่สามารถดูโฆษณาได้ กรุณาลองอีกครั้งภายหลัง';

  @override
  String get error_anti_abuse_signup_title => 'การสมัครถูกจำกัด';

  @override
  String get error_anti_abuse_signup_message =>
      'การสมัครถูกจำกัดชั่วคราวเนื่องจากตรวจพบกิจกรรมที่ผิดปกติ หากเป็นคุณกรุณาติดต่อฝ่ายบริการลูกค้า';

  @override
  String get error_anti_abuse_attendance_title => 'เช็คอิน';

  @override
  String get error_anti_abuse_attendance_message =>
      'เกิดปัญหาในการเช็คอิน กรุณาลองอีกครั้งภายหลัง';

  @override
  String get error_anti_abuse_artist_request_title => 'คำขอศิลปิน';

  @override
  String get error_anti_abuse_artist_request_message =>
      'ขณะนี้ไม่สามารถส่งคำขอเพิ่มศิลปินได้ กรุณาลองอีกครั้งภายหลัง';

  @override
  String get button_cs_inquiry => 'ติดต่อฝ่ายสนับสนุน';

  @override
  String get wallet_star_candy => 'ลูกอมดาว';

  @override
  String get wallet_bonus_star_candy => 'ลูกอมดาวโบนัส';

  @override
  String get bonus_star_candy_expiration_guide =>
      'คำแนะนำเวลาหมดอายุของลูกอมดาวโบนัส';

  @override
  String get wallet_cotton_candy => 'ลูกอมสายไหม';

  @override
  String wallet_cotton_expires_today(String amount) {
    return 'หมดอายุวันนี้ $amount';
  }

  @override
  String wallet_cotton_next_expiry(String date) {
    return 'หมดอายุครั้งถัดไป $date';
  }

  @override
  String get wallet_load_failed => 'ไม่สามารถโหลดข้อมูลกระเป๋าได้';

  @override
  String get wallet_history_title => 'ประวัติลูกอม';

  @override
  String get wallet_history_empty => 'ยังไม่มีประวัติ';

  @override
  String get candy_boost_day => 'Candy Boost Day';

  @override
  String get candy_boost_exact_double => 'รางวัลพื้นฐาน + โบนัสเพิ่ม 100%';

  @override
  String get candy_boost_extra_bonus => 'รางวัลพื้นฐาน + โบนัสเพิ่ม';

  @override
  String candy_boost_multiplier(String multiplier) {
    return 'โบนัส $multiplier×';
  }

  @override
  String get candy_boost_promotion_checking => 'กำลังตรวจสอบโปรโมชั่น';

  @override
  String get candy_boost_purchase_pending =>
      'มีการซื้อสินค้านี้ที่กำลังประมวลผลอยู่แล้ว';

  @override
  String get candy_boost_late_purchase_explanation =>
      'การยืนยันตัวตนใช้เวลานานกว่าที่คาดไว้ แต่การซื้อเสร็จสมบูรณ์แล้ว';

  @override
  String candy_boost_total_multiplier(String multiplier) {
    return 'โบนัสอีเวนต์ +$multiplier%';
  }

  @override
  String get purchase_reward_base => 'รางวัลพื้นฐาน';

  @override
  String get purchase_reward_base_short => 'พื้นฐาน';

  @override
  String get purchase_reward_event_short => 'อีเวนต์';

  @override
  String get purchase_reward_product_bonus => 'โบนัสพื้นฐาน';

  @override
  String get purchase_reward_event_bonus => 'โบนัสอีเวนต์';

  @override
  String get purchase_reward_expected_total => 'ยอดรวมโดยประมาณ';

  @override
  String get purchase_reward_total_short => 'รวม';

  @override
  String purchase_current_balance(Object amount) {
    return 'ยอดคงเหลือปัจจุบัน $amount';
  }

  @override
  String purchase_expected_balance(Object amount) {
    return 'คาดว่าหลังซื้อ $amount';
  }

  @override
  String purchase_reward_plus_amount(String amount) {
    return '+$amount';
  }

  @override
  String get purchase_reward_estimate_note =>
      'เป็นจำนวนโดยประมาณ จำนวนสุดท้ายจะยืนยันโดยเซิร์ฟเวอร์เมื่อชำระเงินเสร็จสมบูรณ์';

  @override
  String candy_reward_receipt_total(String amount) {
    return 'ได้รับรวม $amount';
  }

  @override
  String get ad_reward_pending => 'กำลังตรวจสอบรางวัลของคุณ';

  @override
  String get ad_reward_granted => 'ได้รับลูกอมสายไหมแล้ว';

  @override
  String get ad_reward_not_granted => 'ไม่มีการมอบรางวัล';

  @override
  String get candy_reward_receipt_title => 'เพิ่มลูกอมแล้ว!';

  @override
  String get candy_reward_receipt_confirm => 'ยืนยัน';

  @override
  String candy_reward_receipt_amount(String amount) {
    return '+$amount';
  }

  @override
  String candy_reward_receipt_balance(String amount) {
    return 'ยอดคงเหลือปัจจุบัน $amount';
  }

  @override
  String candy_reward_receipt_purchase_balance(Object amount) {
    return 'ยอคงเหลือใหม่ $amount';
  }

  @override
  String get candy_reward_receipt_balance_unavailable =>
      'ยอดคงเหลือจะอัปเดตในไม่ช้า';

  @override
  String candy_reward_receipt_expiry(String date) {
    return 'หมดอายุ $date';
  }

  @override
  String candy_reward_receipt_semantics(
    String currency,
    String granted,
    String balance,
  ) {
    return '$currency, เพิ่ม $granted, ยอดคงเหลือปัจจุบัน $balance';
  }

  @override
  String candy_reward_receipt_semantics_balance_unavailable(
    String currency,
    String granted,
  ) {
    return '$currency, เพิ่ม $granted, ยอดคงเหลือจะอัปเดตในไม่ช้า';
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
    return 'หมดอายุวันนี้: ลูกอมสายไหม $cotton';
  }

  @override
  String expiring_today_cotton_and_bonus(String cotton, String bonus) {
    return 'หมดอายุวันนี้: ลูกอมสายไหม $cotton + ลูกอมดาวโบนัส $bonus';
  }

  @override
  String get cotton_candy_daily_expiry_notice =>
      'หมดอายุทุกวันเวลา 00:00:00 น. (KST)';

  @override
  String get expiry_quantity_currency => 'สกุลเงิน';

  @override
  String get expiry_quantity_date => 'วันที่หมดอายุ';

  @override
  String get expiry_quantity_amount => 'จำนวน';

  @override
  String get expiry_tonight_at_midnight => 'เที่ยงคืนคืนนี้';

  @override
  String get expiry_policy_guide => 'นโยบายการหมดอายุ';

  @override
  String get expiry_quantity_title => 'แคนดี้ของฉันที่กำลังจะหมดอายุ';

  @override
  String get expiry_quantity_description =>
      'จำนวนที่กำหนดให้หมดอายุในบัญชีปัจจุบัน';

  @override
  String get expiry_policy_description => 'เกณฑ์การหมดอายุแยกตามสกุลเงิน';

  @override
  String get bonus_expiry_policy_summary =>
      'ส่วนที่ได้รับวันที่ 1–14 จะหมดอายุวันที่ 15 ของเดือนถัดไป ส่วนที่ได้รับวันที่ 15–สิ้นเดือนจะหมดอายุเวลา 00:00 น. (KST) วันที่ 15 ของเดือนถัดจากเดือนหน้า';

  @override
  String get error_ad_device_account_restricted_message =>
      'การเข้าถึงโฆษณาของบัญชีนี้บนอุปกรณ์นี้ถูกจำกัดชั่วคราว';

  @override
  String get profile_photo_change => 'เปลี่ยนรูปโปรไฟล์';

  @override
  String purchase_reward_blue_estimate(String amount) {
    return 'Blue Check ประมาณ $amount';
  }

  @override
  String get wallet_blue_purchase_bonus => 'โบนัสการซื้อ Blue Check';

  @override
  String get shortform_playback_consent_title =>
      'การวิเคราะห์การรับชมวิดีโอสั้น (ไม่บังคับ)';

  @override
  String get shortform_playback_consent_description =>
      'PICNIC เชื่อมโยงข้อมูลการแสดงโฆษณาวิดีโอสั้นภายในแอปและเวลาเล่นจริงกับบัญชีของคุณ เพื่อจัดทำสถิติการรับชมตามศิลปิน แฟนด้อม และภูมิภาค ตัวเลือกนี้ใช้กับบัญชีนี้บนอุปกรณ์นี้เท่านั้น จนกว่าจะเริ่มแอปใหม่หรือครบ 24 ชั่วโมง แล้วแต่ว่าอย่างใดถึงก่อน เมื่อปิดจะหยุดการเก็บข้อมูลครั้งต่อไป โดยไม่กระทบต่อรางวัลโฆษณา';

  @override
  String get shortform_playback_consent_error =>
      'บันทึกการตั้งค่าไม่สำเร็จ การวิเคราะห์ปิดอยู่และจะยังปิดหลังเริ่มแอปใหม่ โปรดลองอีกครั้ง';
}
