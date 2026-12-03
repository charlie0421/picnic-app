// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get blue_check_title => '블루체크';

  @override
  String get blue_check_phone_status => '휴대폰 인증';

  @override
  String get blue_check_phone_complete => '인증 완료';

  @override
  String get blue_check_phone_incomplete => '인증 미완료';

  @override
  String get blue_check_bonus_status => '구매 보너스';

  @override
  String get blue_check_bonus_eligible => '적용 대상';

  @override
  String get blue_check_bonus_ineligible => '적용 대상 아님';

  @override
  String get blue_check_bonus_setup_needed => '프로필 정보 입력 필요';

  @override
  String get blue_check_start_verification => '휴대폰 인증하기';

  @override
  String get blue_check_enter_profile => '프로필 정보 입력';

  @override
  String get blue_check_verified => '휴대폰 인증 완료';

  @override
  String get blue_check_benefit_setup =>
      '혜택을 받으려면 누락된 프로필 정보를 입력해 주세요. 인증 배지와 혜택 대상 여부는 별개입니다.';

  @override
  String get blue_check_privacy => '휴대폰 번호는 인증 문자 발송과 부정 이용 방지에 사용합니다.';

  @override
  String get blue_check_region => '국가 / 지역';

  @override
  String get blue_check_phone => '휴대폰 번호';

  @override
  String get blue_check_code => '인증번호 (4~10자리)';

  @override
  String get blue_check_send => '인증번호 받기';

  @override
  String get blue_check_confirm => '인증하기';

  @override
  String get blue_check_resend => '인증번호 다시 받기';

  @override
  String get blue_check_restart => '다시 시작 / 번호 변경';

  @override
  String get blue_check_save => '프로필 정보 저장';

  @override
  String blue_check_expires(int seconds) {
    return '인증번호 만료까지 $seconds초';
  }

  @override
  String blue_check_wait(int seconds) {
    return '$seconds초 후 다시 시작하거나 재발송할 수 있어요';
  }

  @override
  String get blue_check_error_input => '입력한 정보를 확인하고 다시 시도해 주세요.';

  @override
  String get blue_check_error_region => '지원하는 국가 또는 지역을 선택해 주세요.';

  @override
  String get blue_check_error_network =>
      '네트워크를 확인할 수 없어요. 연결을 확인하고 다시 시도해 주세요.';

  @override
  String get blue_check_error_disabled =>
      '현재 휴대폰 인증을 사용할 수 없어요. 나중에 다시 시도해 주세요.';

  @override
  String get blue_check_error_conflict =>
      '이전 요청과 충돌했어요. 대기 시간이 지나면 다시 시작해 주세요.';

  @override
  String get blue_check_error_pending =>
      '문자 발송 요청을 처리 중이에요. 다시 시도하면 같은 요청을 확인해요.';

  @override
  String get blue_check_error_expired => '인증번호가 만료됐어요. 다시 시작해 새 번호를 받아 주세요.';

  @override
  String get blue_check_error_code => '인증번호가 올바르지 않아요. 문자를 확인하고 다시 입력해 주세요.';

  @override
  String get blue_check_error_limited => '시도 횟수가 너무 많아요. 잠시 후 다시 시도해 주세요.';

  @override
  String get blue_check_error_phone_in_use =>
      '이미 인증된 번호예요. 다른 휴대폰 번호로 인증해 주세요.';

  @override
  String get blue_check_change_number => '다른 번호로 인증하기';

  @override
  String get blue_check_error_unavailable =>
      '결과를 확인하지 못했어요. 같은 요청을 재시도하거나 대기 시간이 지나면 다시 시작해 주세요.';

  @override
  String get achieve => '성과';

  @override
  String get ads_available_time => '다음 광고 시청 가능 시간';

  @override
  String get anonymous => '익명';

  @override
  String get anonymous_mode => '익명 모드';

  @override
  String get block_user_label => '사용자 차단';

  @override
  String get button_cancel => '취소';

  @override
  String get button_complete => '완료';

  @override
  String get button_login => '로그인';

  @override
  String get button_ok => '확인';

  @override
  String get comments => '댓글';

  @override
  String get common_all => '전체';

  @override
  String get common_fail => '실패';

  @override
  String get common_retry_label => '다시 시도';

  @override
  String get common_success => '성공';

  @override
  String get common_text_no_data => '이용 가능한 데이터가 없습니다.';

  @override
  String get common_text_no_search_result => '검색 결과가 없습니다.';

  @override
  String get common_text_search_error => '검색 중 오류가 발생했습니다.';

  @override
  String get common_text_search_recent_label => '최근 검색';

  @override
  String get common_text_search_result_label => '검색 결과';

  @override
  String get goonghap_activities_title => '추천 활동';

  @override
  String get goonghap_artist_no_birthdate =>
      '이 아티스트의 생년월일 정보가 없어 궁합을 볼 수 없습니다.';

  @override
  String get goonghap_agree_checkbox => '내 프로필에 성별과 생년월일 정보 저장에 동의합니다.';

  @override
  String get goonghap_analyze_start => '궁합 분석 시작';

  @override
  String get goonghap_analyzing => '궁합 분석 중';

  @override
  String get goonghap_analyzing_prepare => '준비 중';

  @override
  String get goonghap_birthday => '생년월일';

  @override
  String get goonghap_birthtime => '출생 시간';

  @override
  String get goonghap_couple_style => '커플 스타일';

  @override
  String get goonghap_duplicate_data_title => '이미 존재하는 궁합 데이터';

  @override
  String get goonghap_gender => '성별';

  @override
  String get goonghap_gender_female => '여성';

  @override
  String get goonghap_gender_male => '남성';

  @override
  String get goonghap_idol_style => '아이돌 스타일';

  @override
  String get goonghap_new => '새 궁합 보기';

  @override
  String get goonghap_page_title => '궁합';

  @override
  String get goonghap_purchase_confirm_message =>
      '별사탕 100개를 사용하여 궁합 결과를 확인합니다.';

  @override
  String get goonghap_remain_star_candy => '남은 별사탕';

  @override
  String get goonghap_result_not_found => '궁합이 맞지 않네요 😔';

  @override
  String get goonghap_share_hashtag => '#피크닉 #피크닠 #아이돌궁합 #Goonghap #피크닠궁합';

  @override
  String goonghap_share_message(String artistName) {
    return '$artistName과 나의 빛나는 케미 궁합은 몇 퍼센트일까? 두근두근!';
  }

  @override
  String get goonghap_snackbar_error => '오류가 발생했습니다.';

  @override
  String get goonghap_snackbar_need_gender => '성별을 선택해주세요.';

  @override
  String get goonghap_snackbar_start => '궁합 분석을 시작합니다.';

  @override
  String get goonghap_style_title => '궁합 스타일';

  @override
  String get goonghap_time_slot1 => '자시|(23:00-01:00)|🐀';

  @override
  String get goonghap_time_slot10 => '유시|(17:00-19:00)|🐔';

  @override
  String get goonghap_time_slot11 => '술시|(19:00-21:00)|🐕';

  @override
  String get goonghap_time_slot12 => '해시|(21:00-23:00)|🐖';

  @override
  String get goonghap_time_slot2 => '축시|(01:00-03:00)|🐂';

  @override
  String get goonghap_time_slot3 => '인시|(03:00-05:00)|🐅';

  @override
  String get goonghap_time_slot4 => '묘시|(05:00-07:00)|🐇';

  @override
  String get goonghap_time_slot5 => '진시|(07:00-09:00)|🐉';

  @override
  String get goonghap_time_slot6 => '사시|(09:00-11:00)|🐍';

  @override
  String get goonghap_time_slot7 => '오시|(11:00-13:00)|🐎';

  @override
  String get goonghap_time_slot8 => '미시|(13:00-15:00)|🐑';

  @override
  String get goonghap_time_slot9 => '신시|(15:00-17:00)|🐒';

  @override
  String get goonghap_tips_title => '궁합 팁';

  @override
  String get goonghap_user_style => '사용자 스타일';

  @override
  String get goonghap_waiting_message => '잠시만 기다려주세요.';

  @override
  String get goonghap_warning_exit => '화면을 나가시면 분석을 다시 해야 합니다.';

  @override
  String get dialog_button_cancel => '취소';

  @override
  String get dialog_button_ok => '확인';

  @override
  String get dialog_caution => '🚫 Caution 🚫';

  @override
  String get dialog_content_ads_exhausted => '모든 광고가 소진되었습니다. 다음에 다시 시도해주세요.';

  @override
  String get dialog_content_login_required => '로그인이 필요합니다';

  @override
  String get dialog_message_can_resignup => '지금 탈퇴하면 언제 다시 가입할 수 있나요?';

  @override
  String get dialog_message_purchase_failed =>
      '구매 중 오류가 발생했습니다. 나중에 다시 시도해주세요.';

  @override
  String get dialog_message_purchase_success => '구매가 성공적으로 완료되었습니다.';

  @override
  String get dialog_title_ads_exhausted => '모든 광고 소진';

  @override
  String get dialog_title_vote_fail => '투표 실패';

  @override
  String get dialog_will_delete_star_candy => '삭제될 별사탕';

  @override
  String get dialog_withdraw_message =>
      '탈퇴하시면 피크닠의 별사탕과 계정 정보가 즉시 삭제되며, 재가입 시 기존 정보와 데이터는 복구되지 않습니다.';

  @override
  String get dialog_withdraw_title => '정말 떠나시겠습니까?';

  @override
  String get error_action_failed => '작업 수행 중 오류가 발생했습니다.';

  @override
  String get error_content_parse => '콘텐츠 파싱 중 오류가 발생했습니다.';

  @override
  String get error_invalid_data => '잘못된 데이터.';

  @override
  String get error_network_connection => '네트워크 연결을 확인하세요.';

  @override
  String get error_request_timeout => '요청이 시간 초과되었습니다.';

  @override
  String get error_title => '오류';

  @override
  String get error_unknown => '알 수 없는 오류가 발생했습니다.';

  @override
  String get faq_category_all => '전체';

  @override
  String get fortune_advice => '조언';

  @override
  String get fortune_button_title => '내 아티스트의 운세';

  @override
  String get fortune_career => '사업운';

  @override
  String get fortune_health => '건강운';

  @override
  String get fortune_honor => '명예';

  @override
  String get fortune_lack_of_star_candy_message =>
      '보너스 별사탕은 여기서 사용할 수 없습니다. 😥';

  @override
  String get fortune_lack_of_star_candy_title => '별사탕이 부족합니다. 상점 화면으로 이동합니다.';

  @override
  String get fortune_lucky_color => '행운의 색깔';

  @override
  String get fortune_lucky_days => '행운의 요일';

  @override
  String get fortune_lucky_keyword => '행운의 키워드';

  @override
  String get fortune_lucky_number => '행운의 숫자';

  @override
  String get fortune_money => '재물운';

  @override
  String get fortune_month1 => '1월 운세';

  @override
  String get fortune_month10 => '10월 운세';

  @override
  String get fortune_month11 => '11월 운세';

  @override
  String get fortune_month12 => '12월 운세';

  @override
  String get fortune_month2 => '2월 운세';

  @override
  String get fortune_month3 => '3월 운세';

  @override
  String get fortune_month4 => '4월 운세';

  @override
  String get fortune_month5 => '5월 운세';

  @override
  String get fortune_month6 => '6월 운세';

  @override
  String get fortune_month7 => '7월 운세';

  @override
  String get fortune_month8 => '8월 운세';

  @override
  String get fortune_month9 => '9월 운세';

  @override
  String get fortune_monthly => '월별 운세';

  @override
  String get fortune_relationship => '인간관계';

  @override
  String get fortune_total_title => '종합 운세';

  @override
  String get fortune_with_me => '나와의 궁합';

  @override
  String get hint_library_add => '앨범명';

  @override
  String get hint_nickname_input => '닉네임을 입력해주세요.';

  @override
  String get image_save_success => '이미지가 저장되었습니다.';

  @override
  String get label_ads_exceeded => '이 버튼의 광고 시청 횟수를 초과했습니다.';

  @override
  String get label_ads_get_star_candy => '광고에서 별사탕 받기';

  @override
  String get label_ads_get_cotton_candy => '광고에서 코튼캔디 받기';

  @override
  String free_charge_ads_reward(String reward) {
    return '+코튼캔디 $reward 획득';
  }

  @override
  String label_ads_limits(int hourly, int daily) {
    return '시간당 $hourly회, 일일 $daily회';
  }

  @override
  String label_ads_limit_reached_hourly(int used, int limit) {
    return '시간당 한도에 도달했습니다 ($used/$limit회)';
  }

  @override
  String label_ads_limit_reached_daily(int used, int limit) {
    return '일일 한도에 도달했습니다 ($used/$limit회)';
  }

  @override
  String get label_ads_load_fail => '광고 로드에 실패했습니다. 다시 시도해주세요.';

  @override
  String get label_ads_temporarily_unavailable =>
      '이 광고는 일시적으로 사용할 수 없습니다. 다른 광고를 이용해주세요.';

  @override
  String get label_ads_sdk_init_fail => 'SDK 초기화에 실패했습니다. 다시 시도해주세요.';

  @override
  String get label_ads_show_fail => '광고 표시에 실패했습니다. 다시 시도해주세요.';

  @override
  String get label_agreement_privacy => '개인정보 수집 및 이용 동의';

  @override
  String get label_agreement_terms => '이용약관 동의';

  @override
  String get label_album_add => '새 앨범 추가';

  @override
  String get label_article_comment_empty => '첫 번째 댓글을 남겨보세요!';

  @override
  String get label_asia_recommendation => '아시아 픽';

  @override
  String get label_bonus => '보너스';

  @override
  String get label_button_agreement => '동의';

  @override
  String get label_button_close => '닫기';

  @override
  String get label_button_recharge => '충전';

  @override
  String get label_button_view_policy => '정책보기';

  @override
  String get label_button_vote => '투표';

  @override
  String get label_celeb_gallery => '아티스트 갤러리';

  @override
  String get label_celeb_recommend => '아티스트 추천';

  @override
  String get label_checkbox_entire_use => '전체 사용';

  @override
  String get label_draw_image => '랜덤 이미지 당첨 기회';

  @override
  String get label_dropdown_oldest => '오래된순';

  @override
  String get label_dropdown_recent => '최신순';

  @override
  String get label_global_recommendation => '글로벌 픽';

  @override
  String get label_hint_comment => '댓글을 남겨주세요.';

  @override
  String get label_home_current_vote => '현재 진행중인 투표';

  @override
  String get label_input_input => '입력';

  @override
  String get label_korean_recommendation => '한국 픽';

  @override
  String get label_last_provider => '최근';

  @override
  String get label_library_save => '라이브러리 저장';

  @override
  String get label_library_tab_ai_photo => 'AI 사진';

  @override
  String get label_library_tab_library => '라이브러리';

  @override
  String get label_library_tab_pic => 'PIC';

  @override
  String get label_loading_ads => '광고 로딩 중';

  @override
  String get label_mission_get_star_candy => '미션에서 별사탕 받기';

  @override
  String get label_mission_get_bonus_star_candy => '미션에서 보너스 스타캔디 받기';

  @override
  String free_charge_mission_reward(String reward) {
    return '+보너스 스타캔디 획득';
  }

  @override
  String get label_mission_short => '미션';

  @override
  String get label_moveto_celeb_gallery => '아티스트 갤러리로 이동';

  @override
  String get label_mypage_faq => '자주 묻는 질문';

  @override
  String get label_mypage_logout => '로그아웃';

  @override
  String get label_mypage_my_artist => '내 아티스트';

  @override
  String get label_mypage_no_artist => '아티스트 없음';

  @override
  String get label_mypage_notice => '공지사항';

  @override
  String get label_mypage_notifications => '알림함';

  @override
  String get label_mypage_picnic_id => '피크닠 ID';

  @override
  String get label_mypage_privacy_policy => '개인정보처리방침';

  @override
  String get label_mypage_setting => '설정';

  @override
  String get label_mypage_should_login => '로그인해 주세요';

  @override
  String get label_mypage_terms_of_use => '이용약관';

  @override
  String get label_mypage_vote_history => '별사탕 투표 이력';

  @override
  String get label_mypage_withdrawal => '회원탈퇴';

  @override
  String get label_no_celeb => '아직 북마크한 아티스트가 없습니다!';

  @override
  String get label_pic_chart => '핔차트';

  @override
  String get label_pic_pic_save_gallery => '갤러리에 저장';

  @override
  String get label_read_more_comment => '댓글 더보기';

  @override
  String get label_reply => '답글에 답글';

  @override
  String get label_retry => '재시도';

  @override
  String get label_setting_alarm => '알림';

  @override
  String get label_setting_appinfo => '앱 정보';

  @override
  String get label_setting_current_version => '현재 버전';

  @override
  String get label_setting_event_alarm => '이벤트 알림';

  @override
  String get label_setting_event_alarm_desc => '이벤트 및 소식.';

  @override
  String get label_setting_language => '언어 설정';

  @override
  String get label_setting_push_alarm => '푸시 알림';

  @override
  String get label_setting_recent_version => '최신 버전';

  @override
  String get label_setting_recent_version_up_to_date => '최신 버전';

  @override
  String get label_setting_remove_cache => '캐시 메모리 삭제';

  @override
  String get label_setting_storage => '저장소 관리';

  @override
  String get label_star_candy_pouch => '별사탕 파우치';

  @override
  String get label_tabbar_vote_active => '진행중';

  @override
  String get label_tabbar_vote_end => '종료됨';

  @override
  String label_time_ago_day(int day) {
    return '$day일 전';
  }

  @override
  String label_time_ago_hour(int hour) {
    return '$hour시간 전';
  }

  @override
  String get label_time_ago_right_now => '방금 전';

  @override
  String get label_title_report => '신고하기';

  @override
  String get label_unlimited_rewards => '무제한 리워드';

  @override
  String get label_vote_end => '투표 마감';

  @override
  String get label_vote_reward_list => '리워드 목록';

  @override
  String get label_vote_screen_title => '투표';

  @override
  String get label_vote_upcoming => '투표 시작까지';

  @override
  String get label_watch_ads_short => '시청';

  @override
  String get lable_my_celeb => '내 아티스트';

  @override
  String get message_error_occurred => '오류가 발생했습니다.';

  @override
  String get message_noitem_vote_active => '현재 진행 중인 투표가 없습니다.';

  @override
  String get message_noitem_vote_end => '현재 마감된 투표가 없습니다.';

  @override
  String get message_noitem_vote_upcoming => '현재 예정된 투표가 없습니다.';

  @override
  String get message_pic_pic_save_fail => '이미지 저장에 실패했습니다.';

  @override
  String get message_pic_pic_save_success => '이미지가 저장되었습니다.';

  @override
  String get message_store_products_load_failed =>
      '상품 목록을 불러오지 못했습니다. 잠시 후 다시 시도해주세요.';

  @override
  String get message_vote_is_ended => '투표 마감됨';

  @override
  String get message_vote_is_upcoming => '예정된 투표입니다.';

  @override
  String get my_info => '내 정보';

  @override
  String get mypage_setting => '설정';

  @override
  String get nav_media => '미디어';

  @override
  String get nickname_validation_error => '특수문자 제외 20자 이하.';

  @override
  String get page_title_mypage => '내 페이지';

  @override
  String get page_title_post_write => '게시글 작성';

  @override
  String get page_title_vote_detail => '투표';

  @override
  String get popup_label_delete => '삭제';

  @override
  String get post_anonymous => '익명 게시';

  @override
  String get post_board_already_exist => '이미 존재하는 게시판입니다.';

  @override
  String get post_board_create_request_complete => '게시판 개설 요청이 완료되었습니다.';

  @override
  String get post_board_create_request_condition => '*ID당 하나의 소게시판만 신청 가능합니다.';

  @override
  String get post_board_request_label => '개설 요청';

  @override
  String get post_comment_action_translate => '번역';

  @override
  String get post_comment_content_more => '더보기';

  @override
  String get post_comment_delete_confirm => '댓글을 삭제하시겠습니까?';

  @override
  String get post_comment_delete_fail => '댓글 삭제에 실패했습니다.';

  @override
  String get post_comment_deleted_comment => '삭제된 댓글입니다.';

  @override
  String get post_comment_like_processing_fail => '좋아요 처리에 실패했습니다.';

  @override
  String get post_comment_loading_fail => '댓글 로드에 실패했습니다.';

  @override
  String get post_comment_register_fail => '댓글 등록에 실패했습니다.';

  @override
  String get post_comment_registered_comment => '댓글이 등록되었습니다.';

  @override
  String get post_comment_reported_comment => '신고된 댓글입니다.';

  @override
  String get post_comment_translate_fail => '번역에 실패했습니다.';

  @override
  String get post_comment_translated => '번역됨';

  @override
  String get post_comment_write_label => '댓글 쓰기';

  @override
  String get post_content_placeholder => '내용을 입력해주세요.';

  @override
  String get post_delete_scrap_confirm => '스크랩을 삭제하시겠습니까?';

  @override
  String get post_delete_scrap_title => '스크랩 삭제';

  @override
  String get post_flagged => '부적절한 내용 포함';

  @override
  String get post_go_to_boards => '게시판으로 이동';

  @override
  String get post_header_publish => '게시';

  @override
  String get post_header_temporary_save => '임시저장';

  @override
  String get post_hint_title => '제목을 입력해주세요.';

  @override
  String get post_hyperlink => '하이퍼링크';

  @override
  String get post_insert_link => '링크 삽입';

  @override
  String get post_minor_board_condition => '5자 이상 20자 이하로 설명을 입력해주세요.';

  @override
  String get post_minor_board_description => '소게시판 설명';

  @override
  String get post_minor_board_description_input => '소게시판 설명을 입력해주세요.';

  @override
  String get post_minor_board_name => '소게시판 이름';

  @override
  String get post_minor_board_name_input => '소게시판 이름을 입력해주세요.';

  @override
  String get post_my_compatibilities => '내 궁합';

  @override
  String get post_my_written_post => '내가 쓴 글';

  @override
  String get post_my_written_reply => '내가 쓴 댓글';

  @override
  String get post_my_written_scrap => '내 스크랩';

  @override
  String get post_no_comment => '댓글이 없습니다.';

  @override
  String get post_not_found => '게시글을 찾을 수 없습니다.';

  @override
  String get post_deleted_title => '삭제된 게시물';

  @override
  String get post_deleted_desc => '작성자가 삭제한 게시물입니다.';

  @override
  String get post_report_fail => '신고에 실패했습니다.';

  @override
  String get post_report_label => '신고하기';

  @override
  String get post_report_other_input => '기타 사유를 입력해주세요.';

  @override
  String get post_report_reason_1 => '불쾌한 게시글';

  @override
  String get post_report_reason_2 => '성차별적, 인종차별적 게시글';

  @override
  String get post_report_reason_3 => '모욕적인 욕설이 포함된 게시글';

  @override
  String get post_report_reason_4 => '광고/홍보성 게시글';

  @override
  String get post_report_reason_5 => '기타';

  @override
  String get post_report_reason_input => '신고 사유를 선택해주세요.';

  @override
  String get post_report_reason_label => '신고 사유';

  @override
  String get post_report_success => '신고가 완료되었습니다.';

  @override
  String get post_title_placeholder => '제목을 입력해주세요.';

  @override
  String get post_youtube_link => '유튜브 링크';

  @override
  String get purchase_confirm_button => '구매';

  @override
  String get purchase_confirm_message => '다음 항목을 구매하시겠습니까?';

  @override
  String get purchase_confirm_title => '구매 확인';

  @override
  String get previousTransactionPendingError =>
      '이전 결제가 스토어에서 처리 중입니다. 잠시 후 다시 시도해 주세요.';

  @override
  String get purchase_in_progress_message => '구매가 진행 중입니다. 잠시만 기다려주세요.';

  @override
  String get purchase_initializing_message => '초기화 중입니다. 잠시 후 다시 시도해주세요.';

  @override
  String get purchase_cancelled_message => '구매가 취소되었습니다.';

  @override
  String get purchase_payment_amount => '결제 금액';

  @override
  String get purchase_web_message =>
      '앱에서 결제할 수 없는 분들을 위한 결제 창입니다.\n미리 랜덤 ID를 복사해주세요.\n복사 후 아래 버튼을 눌러 결제를 진행해주세요.';

  @override
  String get qna_content => '내용';

  @override
  String get qna_create_page_title => '문의 작성';

  @override
  String get qna_no_inquiries => '문의 내역이 없습니다';

  @override
  String get qna_status_closed => '종료';

  @override
  String get qna_status_open => '진행중';

  @override
  String get qna_submit_button => '문의 등록';

  @override
  String get qna_title => '제목';

  @override
  String get replies => '댓글';

  @override
  String get reward => '리워드';

  @override
  String get save => '저장';

  @override
  String get seconds => '초';

  @override
  String get share => '공유';

  @override
  String get text_community_board_search => '아티스트 게시판 검색';

  @override
  String get text_community_post_search => '검색';

  @override
  String get text_copied => '복사 되었습니다.';

  @override
  String get ban_support_instruction => '아래 로그를 복사해서 고객센터로 문의 바랍니다';

  @override
  String get action_copy => '복사하기';

  @override
  String get text_draw_image => '전체 갤러리에서 이미지 1개 소유권을 확인했습니다.';

  @override
  String get text_hint_search => '아티스트 검색';

  @override
  String get text_moveto_celeb_gallery => '선택한 아티스트의 홈으로 이동.';

  @override
  String get text_need_recharge => '충전이 필요합니다.';

  @override
  String get text_no_search_result => '검색 결과가 없습니다.';

  @override
  String get text_purchase_vat_included => '*부가세 포함 가격';

  @override
  String get text_vote_complete => '투표 완료';

  @override
  String text_vote_gap_behind_leader(String gap) {
    return '1위와 $gap표 차이!';
  }

  @override
  String text_vote_rank(int rank) {
    return '순위 $rank';
  }

  @override
  String get text_vote_rank_in_reward => '리워드 순위';

  @override
  String get text_vote_where_is_my_bias => '내 최애는 어디에?';

  @override
  String get title_dialog_library_add => '새 앨범 추가';

  @override
  String get title_select_language => '언어 선택';

  @override
  String get toast_bookmark_added => '북마크에 추가되었습니다.';

  @override
  String get toast_bookmark_removed => '북마크가 해제되었습니다.';

  @override
  String get toast_max_five_celeb => '최대 5명의 아티스트를 추가할 수 있습니다.';

  @override
  String get update_button => '업데이트';

  @override
  String get update_cannot_open_appstore => '앱 스토어를 열 수 없습니다.';

  @override
  String get update_required_title => '업데이트가 필요합니다.';

  @override
  String get views => '조회수';

  @override
  String get vote_item_request_can_apply => '신청 가능';

  @override
  String get vote_item_request_search_artist => '아티스트 검색';

  @override
  String get vote_item_request_status => '요청 상태';

  @override
  String get vote_item_request_status_approved => '승인됨';

  @override
  String get vote_item_request_status_pending => '대기중';

  @override
  String get vote_item_request_status_rejected => '거절됨';

  @override
  String get vote_item_request_submit => '신청';

  @override
  String get vote_item_request_title => '투표 후보 신청';

  @override
  String get vote_share_message => '투표했습니다!';

  @override
  String get vote_completed_message => '투표했습니다!';

  @override
  String get voting_share_benefit_text => '100표마다 보너스 별사탕 1개 획득!';

  @override
  String get cancel => '취소';

  @override
  String get confirm => '확인';

  @override
  String get loading => '로딩 중...';

  @override
  String get retry => '재시도';

  @override
  String get update => '업데이트';

  @override
  String get ban_title => '기기 이용이 일시 정지되었습니다';

  @override
  String get ban_message => '정책 위반이 확인되어 이 기기 이용이 일시 정지되었습니다.';

  @override
  String get ban_contact => '오탐으로 판단되면 고객센터로 문의해주세요.';

  @override
  String get goonghap_empty_state_title => '궁합 정보가 없습니다';

  @override
  String get goonghap_empty_state_subtitle => '첫 번째 궁합을 만들어보세요!';

  @override
  String get goonghap_login_required_title => '로그인이 필요합니다';

  @override
  String get goonghap_login_required_subtitle => '궁합 결과를 보려면 로그인해주세요';

  @override
  String get goonghap_login_button => '로그인하기';

  @override
  String get network_error_title => '네트워크 오류';

  @override
  String get network_error_message => '인터넷 연결을 확인해주세요.';

  @override
  String get notice_pinned => '고정';

  @override
  String get title_dialog_error => '오류';

  @override
  String get vote_item_request_waiting => '대기 중';

  @override
  String get capture_failed => '캡처 실패';

  @override
  String get qna_submit_success => '문의가 성공적으로 등록되었습니다.';

  @override
  String get qna_list_title => '문의 내역';

  @override
  String get starCandy100 => '별사탕 100개';

  @override
  String get starCandy200 => '별사탕 200개';

  @override
  String get starCandy600 => '별사탕 600개';

  @override
  String get starCandy1000 => '별사탕 1000개';

  @override
  String get starCandy2000 => '별사탕 2000개';

  @override
  String get starCandy3000 => '별사탕 3000개';

  @override
  String get starCandy4000 => '별사탕 4000개';

  @override
  String get starCandy5000 => '별사탕 5000개';

  @override
  String get update_required_message => '앱 업데이트가 필요합니다';

  @override
  String get vote_item_request_no_search_results => '투표 신청 검색 결과가 없습니다';

  @override
  String get jma_voting_my_star_candy => '나의 별사탕';

  @override
  String get jma_voting_usable_jma_votes => '사용가능 JMA 투표권';

  @override
  String get jma_voting_use_all => '전체 사용';

  @override
  String get jma_voting_input_amount => '별사탕 수량을 입력해주세요.';

  @override
  String get jma_voting_daily_limit_error => '하루 최대 5번까지 투표할 수 있습니다.';

  @override
  String get jma_voting_exchange_failed => '별사탕 교환 중 오류가 발생했습니다. 다시 시도해주세요.';

  @override
  String get jma_voting_daily_limit_title => '투표 제한';

  @override
  String get jma_voting_exchange_failed_title => '교환 실패';

  @override
  String get expiring_bonus_candy_guide => '소멸 예정 캔디 안내';

  @override
  String get qna_form_title_hint => '제목을 5자 이상 입력해주세요.';

  @override
  String get qna_form_content_hint => '내용을 10자 이상 입력해주세요.';

  @override
  String get qna_attach_media => '사진/동영상 첨부';

  @override
  String file_too_large_message(String fileName, int maxSize) {
    return '$fileName 파일은 ${maxSize}MB 크기를 초과할 수 없습니다.';
  }

  @override
  String get qna_submit_fail => '문의 등록에 실패했습니다';

  @override
  String qna_file_size_limit_notice(int maxSize) {
    return '최대 ${maxSize}MB까지 파일을 첨부할 수 있습니다.';
  }

  @override
  String get qna_cannot_send_message_closed => '문의가 종료되어 더 이상 메시지를 보낼 수 없습니다.';

  @override
  String get qna_message_sent_success => '메시지를 성공적으로 보냈습니다.';

  @override
  String get qna_message_sent_fail => '메시지 전송에 실패했습니다';

  @override
  String get qna_no_answer_yet => '아직 답변이 없습니다. 잠시만 기다려주세요.';

  @override
  String get qna_add_media_tooltip => '미디어 추가';

  @override
  String get qna_load_fail_title => '문의 내역을 불러오는데 실패했습니다';

  @override
  String get qna_category_label => '카테고리';

  @override
  String get qna_category_required => '카테고리를 선택해 주세요';

  @override
  String get qna_message_hint => '메시지를 입력하세요';

  @override
  String get label_my_vote_history => '나의 투표 이력';

  @override
  String get bonus_candy_example_2_expire =>
      '__THE_MONTH_AFTER_NEXT__월 15일 00:00(KST)';

  @override
  String get bonus_candy_example_earn_date => '적립일';

  @override
  String get vote_item_request_status_unknown => '알 수 없음';

  @override
  String get bonus_candy_expiration_policy_load_fail =>
      '소멸 예정 보너스 정보를 불러오는데 실패했습니다.';

  @override
  String get bonus_candy_example_1_expire => '__NEXT_MONTH__월 15일 00:00(KST)';

  @override
  String get vote_item_request_status_in_progress => '진행중';

  @override
  String get bonus_candy_policy_2 =>
      '- 캔디 사용 시, 소멸일이 임박한 순서대로 차감됩니다. (코튼캔디->보너스 스타캔디->스타캔디)';

  @override
  String goonghap_purchase_message(String artistName) {
    return '$artistName과 나의 궁합 점수를 알고 싶다면?';
  }

  @override
  String get label_mypage_charge_history => '충전 내역 (관리자)';

  @override
  String get goonghap_time_slot_unknown => '모름';

  @override
  String get label_popup_hide_7days => '7일간 보지 않기';

  @override
  String get expiring_soon_bonus_candy => '소멸 예정 보너스 별사탕';

  @override
  String get bonus_candy_expiration_policy_earn_period => '적립 기간';

  @override
  String get message_setting_remove_cache => '캐시 메모리 삭제가 완료되었습니다.';

  @override
  String get error_loading_more_comments => '댓글 로딩 중 오류가 발생했습니다.';

  @override
  String get purchase_timeout_message =>
      '구매 처리 시간이 너무 오래 걸리고 있습니다.\n나중에 다시 시도해주세요.';

  @override
  String get purchase_payment_accepted_message =>
      '결제가 접수되었습니다. 처리가 끝나면 스타캔디가 자동으로 적립됩니다.\n다시 결제하지 마세요.';

  @override
  String get purchase_payment_unconfirmed_message =>
      '아직 결제가 확인되지 않았습니다. 스토어 결제 화면에서 결제가 완료되지 않았을 수 있습니다.\n이미 결제하셨다면 처리가 끝나는 대로 스타캔디가 자동으로 적립되니, 다시 결제하지 마세요.';

  @override
  String get purchase_payment_pending_message =>
      '결제가 아직 완료되지 않았습니다. 편의점 현금 결제나 계좌 이체처럼 시간이 걸리는 결제 수단을 선택하셨다면, 해당 장소에서 결제를 마쳐 주세요.\n결제가 완료되면 스타캔디가 자동으로 적립되니, 다시 결제하지 마세요.';

  @override
  String get label_tabbar_vote_upcoming => '예정됨';

  @override
  String get bonus_candy_example_1_earn => '__MONTH__월 10일 14:00(KST)';

  @override
  String get error_receipt_verification_failed => '영수증 검증에 실패했습니다.';

  @override
  String get vote_item_request_status_cancelled => '취소됨';

  @override
  String get post_write_board_post => '게시글 작성';

  @override
  String get bonus_candy_policy_3 => '- 소멸 된 캔디는 복구되지 않으니, 기간 내에 꼭 사용해 주세요';

  @override
  String get message_update_nickname_fail => '닉네임 변경에 실패했습니다.\n다른 닉네임을 선택해주세요.';

  @override
  String get bonus_candy_expiration_time_title => '소멸 시점 안내';

  @override
  String get post_comment_action_show_translation => '번역 보기';

  @override
  String get fortune_lucky_direction => '행운의 방향';

  @override
  String get error_message_login_failed => '로그인 중 오류가 발생했습니다.';

  @override
  String get dialog_withdraw_button_ok => '탈퇴하기';

  @override
  String get goonghap_birthtime_subtitle => '(선택)';

  @override
  String get title_dialog_success => '성공';

  @override
  String get bonus_candy_policy_title => 'Picnic! 캔디 정책';

  @override
  String get bonus_candy_example_expiration_date => '소멸일';

  @override
  String get label_tab_free_charge_station => '무료 충전소';

  @override
  String get error_user_not_authenticated => '사용자 인증이 필요합니다. 다시 로그인해주세요.';

  @override
  String get text_dialog_vote_amount_should_not_zero => '투표 수는 0이 될 수 없습니다.';

  @override
  String get message_agreement_success => '약관 동의가 완료되었습니다.';

  @override
  String get bonus_candy_earn_period_1_to_14 =>
      '01일 00:00:00(KST) ~ 14일 23:59:59(KST)';

  @override
  String get goonghap_snackbar_need_birthday => '생년월일을 입력해주세요.';

  @override
  String update_recommend_text(String version) {
    return '새 버전 ($version)이 사용 가능합니다.';
  }

  @override
  String get error_product_not_found => '구매한 상품을 찾을 수 없습니다.';

  @override
  String get label_popup_close => '닫기';

  @override
  String get jma_voting_info_text =>
      '-보너스 별사탕는 1일 최대 5개까지 JMA 투표에 사용 가능합니다.\n-필요한 별사탕는 자동으로 변환됩니다.(30star Candy = 1JMA Vote)\n-투표 참여 시 자카르타 콘서트에 자동 응모됩니다.';

  @override
  String get vote_item_request_search_artist_hint => '아티스트나 그룹을 검색하세요';

  @override
  String get bonus_candy_expiration_month_after_next =>
      '다다음달 15일 00:00:00(KST)';

  @override
  String get post_comment_action_show_original => '원문 보기';

  @override
  String get goonghap_snackbar_need_profile_save_agree => '프로필 저장에 동의해주세요.';

  @override
  String get qna_content_min_length => '내용은 최소 10자 이상 입력해주세요.';

  @override
  String get post_ask_go_to_temporary_save_list => '임시저장 목록으로 가시겠습니까?';

  @override
  String get label_pic_pic_synthesizing_image => '이미지 합성 중...';

  @override
  String get label_tab_buy_star_candy => '별사탕 구매';

  @override
  String jma_voting_max_votes_exceeded(int maxVotes) {
    return '현재 최대 가능 투표수는 $maxVotes개 입니다.';
  }

  @override
  String jma_voting_daily_limit_remaining(int remaining, int max) {
    return '오늘 남은 보너스 투표 갯수: $remaining회 (최대 $max회)';
  }

  @override
  String get post_temporary_save_complete => '임시저장 완료';

  @override
  String get bonus_candy_example_title => '예시';

  @override
  String get label_pic_pic_initializing_camera => '카메라 초기화 중...';

  @override
  String get post_write_post_recommend_write => 'Please create a post.';

  @override
  String get jma_voting_daily_limit_exhausted => '오늘 보너스 투표 갯수를 모두 사용했습니다.';

  @override
  String get bonus_candy_policy_1 => '- 보너스 스타캔디와 코튼캔디는 소멸 기한이 정해져 있습니다.';

  @override
  String get goonghap_perfect_score_exists_title => '이미 우승한 궁합 데이터';

  @override
  String get goonghap_duplicate_data_message => '동일한 조건의 궁합 데이터가 이미 존재합니다.';

  @override
  String label_time_ago_minute(int minute) {
    return '$minute분 전';
  }

  @override
  String update_required_text(String version) {
    return '새 버전 ($version)으로 업데이트해야 합니다.';
  }

  @override
  String jma_voting_star_candy_shortage(int shortage) {
    return '별사탕이 $shortage개 부족합니다.';
  }

  @override
  String get bonus_candy_earn_period_15_to_end =>
      '15일 00:00:00(KST) ~ 말일 23:59:59(KST)';

  @override
  String get error_message_withdrawal => '탈퇴한 회원입니다.';

  @override
  String text_achievement(int count) {
    return '🎉 지금까지 $count개의 목표를 달성했습니다! 🎉';
  }

  @override
  String get withdrawal_success => '회원탈퇴가 성공적으로 처리되었습니다.';

  @override
  String get withdrawal_failed => '탈퇴 처리에 실패했습니다. 잠시 후 다시 시도해 주세요.';

  @override
  String get vote_item_request_already_applied_artist =>
      '이미 해당 아티스트에 대해 신청하셨습니다.';

  @override
  String get bonus_candy_expiration_policy_expiration_date => '소멸 시점';

  @override
  String get bonus_candy_example_2_earn => '__MONTH__월 20일 14:00(KST)';

  @override
  String get message_agreement_fail => '약관 동의가 필요합니다';

  @override
  String get vote_item_request_button => '후보 추천하기';

  @override
  String get bonus_candy_expiration_next_month => '다음달 15일 00:00:00(KST)';

  @override
  String get error_delete_post => '게시글 삭제 중 오류가 발생했습니다.';

  @override
  String get qna_title_min_length => '제목은 최소 5자 이상 입력해주세요.';

  @override
  String get message_update_nickname_success => '닉네임이 성공적으로 변경되었습니다.';

  @override
  String get goonghap_new_ask => '새로운 궁합을 보고 싶나요?';

  @override
  String post_replying_comment(String nickname) {
    return '$nickname님에게 답글 중...';
  }

  @override
  String get button_pic_pic_save => '저장';

  @override
  String get goonghap_perfect_score_exists =>
      '이 조건의 궁합 데이터는 이미 리워드를 받았으므로 추가 리워드를 지급할 수 없습니다.';

  @override
  String get post_minor_board_create_request_message_input =>
      '게시판 개설 요청 메시지를 입력하세요.';

  @override
  String get fortune_purchase_by_star_candy => '별사탕으로 확인';

  @override
  String get post_minor_board_create_request_message_condition =>
      '게시판 개설 요청 메시지를 10자 이상 포함해주세요.';

  @override
  String get post_board_create_request_reviewing => '게시판 개설 요청 검토 중';

  @override
  String get post_minor_board_create_request_message => '* 게시판 개설 요청 메시지';

  @override
  String get goonghap_purchase_confirm_title => '별사탕으로 구매';

  @override
  String get post_board_create_request_label => '게시판 개설 요청';

  @override
  String get qna_auto_close_after_14_days_notice =>
      '14일간 추가 대화가 없을 경우 문의가 자동으로 종료됩니다.';

  @override
  String get qna_status_received => '접수됨';

  @override
  String get qna_status_in_progress => '처리중';

  @override
  String get qna_status_resolved => '해결됨';

  @override
  String get ad_close_confirm_title => '광고를 닫을까요?';

  @override
  String get ad_close_confirm_message => '닫으면 보너스 지급이 되지 않습니다. 정말 닫겠습니까?';

  @override
  String get ad_more_info_button => '더보기';

  @override
  String get ad_reward_success_message => '적립되었습니다.';

  @override
  String get weekly_vote_info_title => '🎖️ 위클리 투표 안내';

  @override
  String get weekly_vote_info_body =>
      '매주 열리는 피크닠의 명예의 전당!\n\n매주 우승한 아티스트는 연말 \'명예의 전당\' 후보로 자동 등록되며,\n\n연간 총 50명의 위클리 우승자가 선정됩니다.\n\n(※ 한 번 우승한 아티스트는 그 해 위클리 투표 후보에서 제외됩니다.)';

  @override
  String get weekly_vote_info_link => '위클리 투표란?';

  @override
  String get label_setting_patch_section_title => '패치 상태';

  @override
  String get label_setting_patch_check_button => '패치 확인';

  @override
  String get label_setting_patch_apply_button => '업데이트 적용';

  @override
  String get label_setting_patch_checking => '확인 중...';

  @override
  String label_setting_patch_last_checked(String time) {
    return '마지막 확인: $time';
  }

  @override
  String get label_setting_patch_status_restart_required =>
      '업데이트 준비 완료 (재시작 필요)';

  @override
  String get label_setting_patch_status_downloaded => '업데이트 다운로드 완료';

  @override
  String get label_setting_patch_status_available => '업데이트 가능';

  @override
  String label_setting_patch_status_current_patch(int patchNumber) {
    return '현재 패치: $patchNumber';
  }

  @override
  String get label_setting_patch_status_none => '적용된 패치 없음';

  @override
  String get message_setting_patch_restart_hint =>
      '새 패치가 다운로드되었습니다. 재시작을 눌러 적용하세요.';

  @override
  String get message_setting_patch_restart_hint_ios =>
      '새 업데이트가 다운로드되었습니다. 앱을 종료 후 다시 열어주세요.';

  @override
  String get message_setting_patch_web_not_supported =>
      '웹 환경에서는 패치를 사용할 수 없습니다.';

  @override
  String get message_setting_patch_update_available => '새 패치를 사용할 수 있습니다.';

  @override
  String get message_setting_patch_update_success => '패치 업데이트 완료!';

  @override
  String get message_setting_patch_restarting => '앱을 재시작합니다...';

  @override
  String message_setting_patch_update_failed(String error) {
    return '패치 적용에 실패했습니다: $error';
  }

  @override
  String message_setting_patch_status_failed(String error) {
    return '패치 상태 확인에 실패했습니다: $error';
  }

  @override
  String get message_setting_patch_status_unavailable =>
      '패치 상태를 확인할 수 없습니다. 잠시 후 다시 시도해주세요.';

  @override
  String get message_setting_patch_up_to_date => '이미 최신 패치를 사용 중입니다.';

  @override
  String get message_patch_download_complete =>
      '업데이트가 준비되었습니다. 앱 전환 시 자동 적용됩니다.';

  @override
  String get message_patch_applied => '앱이 최신 버전으로 업데이트되었습니다.';

  @override
  String get dialog_setting_restart_title => '앱 재시작';

  @override
  String get dialog_setting_restart_body =>
      '새 업데이트가 준비되었습니다. 변경 사항을 적용하려면 앱을 재시작합니다.\n\n계속할까요?';

  @override
  String get button_restart => '재시작';

  @override
  String get button_update => '업데이트';

  @override
  String get notification_patch_update_ready_title => '업데이트 준비 완료';

  @override
  String get notification_patch_update_ready_body =>
      '앱을 종료 후 다시 열어 업데이트를 적용해주세요.';

  @override
  String get notification_patch_downloaded_title => '업데이트 다운로드 완료';

  @override
  String get notification_patch_downloaded_body => '앱을 재시작하여 업데이트를 적용해주세요.';

  @override
  String label_setting_patch_number(int patchNumber) {
    return ' / 패치: $patchNumber';
  }

  @override
  String get vote_item_request_search_initial_guide => '신청할 아티스트를 검색하세요';

  @override
  String get vote_item_request_search_try_other_keyword => '다른 키워드로 검색해보세요';

  @override
  String get goong_hap_what_is => '궁합이란?';

  @override
  String get goong_hap_title => '궁합 (Goong-Hap)';

  @override
  String get goong_hap_subtitle => '나와 최애의 운명적 케미는?';

  @override
  String get goong_hap_tradition_title => '한국의 전통 문화';

  @override
  String get goong_hap_tradition_desc =>
      '궁합은 수백 년 동안 이어져 온 한국의 전통 문화예요. 생년월일로 두 사람의 운명적 케미를 알아보는 특별한 방법이에요!';

  @override
  String get goong_hap_kpop_title => 'K-POP 아티스트와 나의 궁합';

  @override
  String get goong_hap_kpop_desc =>
      '내가 좋아하는 아이돌과 나는 얼마나 잘 맞을까? 최애와의 운명적 궁합을 확인해 보세요!';

  @override
  String get goong_hap_fun_title => '덕질의 새로운 재미';

  @override
  String get goong_hap_fun_desc => '친구들과 궁합 점수를 비교하고 자랑해 보세요! 누가 최애와 가장 찰떡일까요?';

  @override
  String get goong_hap_notice =>
      '궁합 결과는 재미로 즐겨주세요! 한국의 전통 문화를 K-POP과 함께 경험해 보세요';

  @override
  String get goong_hap_close_button => '닫기';

  @override
  String get goong_hap_zodiac_title => '십이지신과 시간';

  @override
  String get goong_hap_zodiac_desc =>
      '궁합에서는 태어난 시간도 중요해요! 한국에서는 12가지 동물로 시간을 나누는 전통이 있어요.';

  @override
  String get goong_hap_zodiac_subtitle => '태어난 시간에 따른 12가지 동물띠';

  @override
  String get goong_hap_zodiac_rat => '🐭 자시 (쥐) 23:00~01:00';

  @override
  String get goong_hap_zodiac_ox => '🐮 축시 (소) 01:00~03:00';

  @override
  String get goong_hap_zodiac_tiger => '🐯 인시 (호랑이) 03:00~05:00';

  @override
  String get goong_hap_zodiac_rabbit => '🐰 묘시 (토끼) 05:00~07:00';

  @override
  String get goong_hap_zodiac_dragon => '🐲 진시 (용) 07:00~09:00';

  @override
  String get goong_hap_zodiac_snake => '🐍 사시 (뱀) 09:00~11:00';

  @override
  String get goong_hap_zodiac_horse => '🐴 오시 (말) 11:00~13:00';

  @override
  String get goong_hap_zodiac_sheep => '🐑 미시 (양) 13:00~15:00';

  @override
  String get goong_hap_zodiac_monkey => '🐒 신시 (원숭이) 15:00~17:00';

  @override
  String get goong_hap_zodiac_rooster => '🐔 유시 (닭) 17:00~19:00';

  @override
  String get goong_hap_zodiac_dog => '🐶 술시 (개) 19:00~21:00';

  @override
  String get goong_hap_zodiac_pig => '🐷 해시 (돼지) 21:00~23:00';

  @override
  String get patch_update_ready_title => '업데이트 준비 완료';

  @override
  String get patch_update_ios_message =>
      '새 업데이트가 다운로드되었습니다. 앱을 종료 후 다시 열어 업데이트를 적용해주세요.';

  @override
  String get patch_update_android_message =>
      '새 업데이트가 다운로드되었습니다. 지금 앱을 재시작하여 업데이트를 적용할까요?';

  @override
  String get patch_button_later => '나중에';

  @override
  String get patch_button_restart => '재시작';

  @override
  String get patch_button_ok => '확인';

  @override
  String get patch_update_ios_message_detailed =>
      '새 업데이트가 다운로드되어 적용 준비가 완료되었습니다. 앱을 완전히 종료한 후 다시 열어주세요.';

  @override
  String patch_auto_restart_countdown(int seconds) {
    return '$seconds초 후 자동 재시작...';
  }

  @override
  String get patch_ios_how_to_close_title => '앱 종료 방법:';

  @override
  String get patch_ios_how_to_close_step1 => '1. 화면 하단에서 위로 스와이프';

  @override
  String get patch_ios_how_to_close_step2 => '2. 앱 전환 화면에서 이 앱 찾기';

  @override
  String get patch_ios_how_to_close_step3 => '3. 앱 카드를 위로 스와이프하여 종료';

  @override
  String get patch_button_restart_now => '지금 재시작';

  @override
  String get patch_button_understood => '알겠습니다';

  @override
  String get notifications_mark_all_read => '모두 읽기';

  @override
  String get error_anti_abuse_ad_title => '광고 시청';

  @override
  String get error_anti_abuse_ad_message => '지금은 광고 시청이 어려워요. 잠시 후 다시 시도해주세요.';

  @override
  String get error_anti_abuse_signup_title => '회원가입 제한';

  @override
  String get error_anti_abuse_signup_message =>
      '비정상 활동이 감지되어 가입이 일시 제한되었어요. 본인이시라면 고객센터로 문의해주세요.';

  @override
  String get error_anti_abuse_attendance_title => '출석';

  @override
  String get error_anti_abuse_attendance_message =>
      '출석 처리에 문제가 있어요. 잠시 후 다시 시도해주세요.';

  @override
  String get error_anti_abuse_artist_request_title => '아티스트 요청';

  @override
  String get error_anti_abuse_artist_request_message =>
      '지금은 아티스트 추가 요청이 어려워요. 잠시 후 다시 시도해주세요.';

  @override
  String get button_cs_inquiry => '고객센터 문의';

  @override
  String get wallet_star_candy => '스타캔디';

  @override
  String get wallet_bonus_star_candy => '보너스 스타캔디';

  @override
  String get bonus_star_candy_expiration_guide => '보너스 스타캔디 소멸 시점 안내';

  @override
  String get wallet_cotton_candy => '코튼캔디';

  @override
  String wallet_cotton_expires_today(String amount) {
    return '오늘 만료 $amount';
  }

  @override
  String wallet_cotton_next_expiry(String date) {
    return '다음 만료 $date';
  }

  @override
  String get wallet_load_failed => '지갑 정보를 불러오지 못했습니다.';

  @override
  String get wallet_history_title => '캔디 내역';

  @override
  String get wallet_history_empty => '아직 내역이 없습니다.';

  @override
  String get candy_boost_day => '캔디 부스트 데이';

  @override
  String get candy_boost_exact_double => '기본 지급 + 추가 보너스 100%';

  @override
  String get candy_boost_extra_bonus => '기본 지급 + 추가 보너스';

  @override
  String candy_boost_multiplier(String multiplier) {
    return '$multiplier배';
  }

  @override
  String get candy_boost_promotion_checking => '프로모션 확인 중';

  @override
  String get candy_boost_purchase_pending => '동일 상품의 구매가 처리 중입니다.';

  @override
  String get candy_boost_late_purchase_explanation =>
      '인증에 예상보다 오래 걸렸지만 구매가 정상적으로 완료되었습니다.';

  @override
  String candy_boost_total_multiplier(String multiplier) {
    return '이벤트 보너스 +$multiplier%';
  }

  @override
  String get purchase_reward_base => '기본 지급';

  @override
  String get purchase_reward_base_short => '기본';

  @override
  String get purchase_reward_event_short => '이벤트';

  @override
  String get purchase_reward_product_bonus => '기본 보너스';

  @override
  String get purchase_reward_event_bonus => '이벤트 보너스';

  @override
  String get purchase_reward_expected_total => '예상 합계';

  @override
  String get purchase_reward_total_short => '합계';

  @override
  String purchase_current_balance(Object amount) {
    return '현재 잔액 $amount';
  }

  @override
  String purchase_expected_balance(Object amount) {
    return '구매 후 예상 $amount';
  }

  @override
  String purchase_reward_plus_amount(String amount) {
    return '+$amount';
  }

  @override
  String get purchase_reward_estimate_note =>
      '예상 수량이에요. 최종 지급 수량은 결제가 완료되는 시점에 서버 기준으로 확정돼요.';

  @override
  String candy_reward_receipt_total(String amount) {
    return '총 적립 $amount';
  }

  @override
  String get ad_reward_pending => '보상을 확인하고 있어요';

  @override
  String get ad_reward_granted => '코튼캔디를 받았어요';

  @override
  String get ad_reward_not_granted => '보상이 지급되지 않았어요';

  @override
  String get candy_reward_receipt_title => '캔디가 적립됐어요!';

  @override
  String get candy_reward_receipt_confirm => '확인';

  @override
  String candy_reward_receipt_amount(String amount) {
    return '+$amount';
  }

  @override
  String candy_reward_receipt_balance(String amount) {
    return '현재 보유 $amount';
  }

  @override
  String candy_reward_receipt_purchase_balance(Object amount) {
    return '구매 후 보유 $amount';
  }

  @override
  String get candy_reward_receipt_balance_unavailable => '잔액은 잠시 후 갱신돼요';

  @override
  String candy_reward_receipt_expiry(String date) {
    return '$date 만료';
  }

  @override
  String candy_reward_receipt_semantics(
    String currency,
    String granted,
    String balance,
  ) {
    return '$currency, $granted 적립, 현재 보유 $balance';
  }

  @override
  String candy_reward_receipt_semantics_balance_unavailable(
    String currency,
    String granted,
  ) {
    return '$currency, $granted 적립, 잔액은 잠시 후 갱신';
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
    return '오늘 만료 : 코튼캔디 $cotton';
  }

  @override
  String expiring_today_cotton_and_bonus(String cotton, String bonus) {
    return '오늘 만료 : 코튼캔디 $cotton + 보너스 스타캔디 $bonus';
  }

  @override
  String get cotton_candy_daily_expiry_notice =>
      '매일 자정 00:00:00 (KST) 에 소멸됩니다.';

  @override
  String get expiry_quantity_currency => '재화';

  @override
  String get expiry_quantity_date => '소멸 예정일';

  @override
  String get expiry_quantity_amount => '수량';

  @override
  String get expiry_tonight_at_midnight => '오늘밤 자정';

  @override
  String get expiry_policy_guide => '소멸 정책 안내';

  @override
  String get expiry_quantity_title => '내 소멸 예정 캔디';

  @override
  String get expiry_quantity_description => '현재 계정에서 예정된 소멸 수량입니다.';

  @override
  String get expiry_policy_description => '재화별 소멸 기준입니다.';

  @override
  String get bonus_expiry_policy_summary =>
      '1~14일 적립분은 다음달 15일, 15일~말일 적립분은 다다음달 15일 00:00(KST)에 소멸됩니다.';

  @override
  String get error_ad_device_account_restricted_message =>
      '이 기기에서 현재 계정의 광고 이용이 일시적으로 제한되었습니다.';

  @override
  String get profile_photo_change => '프로필 사진 변경';

  @override
  String purchase_reward_blue_estimate(String amount) {
    return '블루체크 $amount 예정';
  }

  @override
  String get wallet_blue_purchase_bonus => '블루체크 구매 보너스';

  @override
  String get shortform_playback_consent_title => '숏폼 시청 분석 (선택)';

  @override
  String get shortform_playback_consent_description =>
      'PICNIC 내부 숏폼 광고의 노출 정보와 실제 재생 시간을 계정에 연결하여 아티스트·팬덤·지역별 시청 통계에 사용합니다. 이 기기의 현재 계정에만 적용하며, 앱을 다시 시작하거나 24시간이 지나면 동의가 만료됩니다. 끄면 이후 수집을 중단합니다. 광고 보상에는 영향을 주지 않습니다.';

  @override
  String get shortform_playback_consent_error =>
      '설정을 저장하지 못했습니다. 분석은 꺼져 있으며 앱을 다시 시작해도 꺼진 상태로 유지됩니다. 다시 시도해 주세요.';
}
