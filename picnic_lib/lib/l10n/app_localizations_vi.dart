// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get blue_check_title => 'Blue Check';

  @override
  String get blue_check_phone_status => 'Xác minh số điện thoại';

  @override
  String get blue_check_phone_complete => 'Đã xác minh';

  @override
  String get blue_check_phone_incomplete => 'Chưa xác minh';

  @override
  String get blue_check_bonus_status => 'Thưởng mua hàng';

  @override
  String get blue_check_bonus_eligible => 'Đủ điều kiện';

  @override
  String get blue_check_bonus_ineligible => 'Chưa đủ điều kiện';

  @override
  String get blue_check_bonus_setup_needed => 'Cần bổ sung thông tin hồ sơ';

  @override
  String get blue_check_start_verification => 'Xác minh điện thoại';

  @override
  String get blue_check_enter_profile => 'Nhập thông tin hồ sơ';

  @override
  String get blue_check_verified => 'Đã xác minh số điện thoại';

  @override
  String get blue_check_benefit_setup =>
      'Bổ sung thông tin hồ sơ còn thiếu để nhận quyền lợi. Huy hiệu xác minh và điều kiện nhận quyền lợi được xét riêng.';

  @override
  String get blue_check_privacy =>
      'Chúng tôi dùng số điện thoại để gửi SMS xác minh và ngăn chặn lạm dụng.';

  @override
  String get blue_check_region => 'Quốc gia / khu vực';

  @override
  String get blue_check_phone => 'Số điện thoại';

  @override
  String get blue_check_code => 'Mã xác minh (4–10 chữ số)';

  @override
  String get blue_check_send => 'Gửi mã';

  @override
  String get blue_check_confirm => 'Xác minh mã';

  @override
  String get blue_check_resend => 'Gửi lại mã';

  @override
  String get blue_check_restart => 'Bắt đầu lại / đổi số';

  @override
  String get blue_check_save => 'Lưu thông tin hồ sơ';

  @override
  String blue_check_expires(int seconds) {
    return 'Mã hết hạn sau $seconds giây';
  }

  @override
  String blue_check_wait(int seconds) {
    return 'Có thể bắt đầu lại hoặc gửi lại sau $seconds giây';
  }

  @override
  String get blue_check_error_input =>
      'Kiểm tra thông tin đã nhập rồi thử lại.';

  @override
  String get blue_check_error_region =>
      'Chọn quốc gia hoặc khu vực được hỗ trợ.';

  @override
  String get blue_check_error_network =>
      'Không thể xác minh mạng. Kiểm tra kết nối rồi thử lại.';

  @override
  String get blue_check_error_disabled =>
      'Hiện không thể xác minh số điện thoại. Hãy thử lại sau.';

  @override
  String get blue_check_error_conflict =>
      'Yêu cầu xung đột với yêu cầu trước. Hãy bắt đầu lại sau thời gian chờ.';

  @override
  String get blue_check_error_pending =>
      'Đang xử lý yêu cầu SMS. Thử lại để kiểm tra cùng yêu cầu.';

  @override
  String get blue_check_error_expired =>
      'Mã đã hết hạn. Bắt đầu lại để yêu cầu mã mới.';

  @override
  String get blue_check_error_code =>
      'Mã không đúng. Kiểm tra SMS rồi thử lại.';

  @override
  String get blue_check_error_limited =>
      'Quá nhiều lần thử. Hãy chờ trước khi thử lại.';

  @override
  String get blue_check_error_phone_in_use =>
      'Số điện thoại này đã được xác minh. Vui lòng dùng số khác.';

  @override
  String get blue_check_change_number => 'Xác minh bằng số khác';

  @override
  String get blue_check_error_unavailable =>
      'Không thể xác nhận kết quả. Thử lại cùng yêu cầu hoặc bắt đầu lại sau thời gian chờ.';

  @override
  String get achieve => 'Đã đạt';

  @override
  String get ads_available_time => 'Thời gian tiếp theo để xem quảng cáo';

  @override
  String get anonymous => 'Vô danh';

  @override
  String get anonymous_mode => 'Chế độ ẩn danh';

  @override
  String get block_user_label => 'Chặn người dùng';

  @override
  String get button_cancel => 'Hủy bỏ';

  @override
  String get button_complete => 'Xong';

  @override
  String get button_login => 'Đăng nhập';

  @override
  String get button_ok => 'Xác nhận';

  @override
  String get comments => 'Nhận xét';

  @override
  String get common_all => 'Tất cả';

  @override
  String get common_fail => 'Thất bại';

  @override
  String get common_retry_label => 'Hãy thử lại';

  @override
  String get common_success => 'Thành công';

  @override
  String get common_text_no_data => 'Không có dữ liệu có sẵn.';

  @override
  String get common_text_no_search_result => 'Không tìm thấy kết quả tìm kiếm.';

  @override
  String get common_text_search_error =>
      'Một lỗi đã xảy ra trong quá trình tìm kiếm.';

  @override
  String get common_text_search_recent_label => 'Tìm kiếm gần đây';

  @override
  String get common_text_search_result_label => 'Kết quả tìm kiếm';

  @override
  String get goonghap_activities_title => 'Các hoạt động đề xuất';

  @override
  String get goonghap_artist_no_birthdate =>
      'Không thể xem tương hợp vì không có thông tin ngày sinh của nghệ sĩ này.';

  @override
  String get goonghap_agree_checkbox =>
      'Tôi đồng ý lưu trữ thông tin về giới tính và sinh nhật của tôi trong hồ sơ của tôi.';

  @override
  String get goonghap_analyze_start => 'Bắt đầu phân tích Goong-Hap';

  @override
  String get goonghap_analyzing => 'Phân tích Goong-Hap.';

  @override
  String get goonghap_analyzing_prepare => 'Chuẩn bị';

  @override
  String get goonghap_birthday => 'Ngày sinh';

  @override
  String get goonghap_birthtime => 'Thời gian sinh';

  @override
  String get goonghap_couple_style => 'Phong cách cặp đôi';

  @override
  String get goonghap_duplicate_data_title => 'Dữ liệu tương thích đã tồn tại';

  @override
  String get goonghap_gender => 'Giới tính';

  @override
  String get goonghap_gender_female => 'Nữ giới';

  @override
  String get goonghap_gender_male => 'Nam giới';

  @override
  String get goonghap_idol_style => 'Phong cách thần tượng';

  @override
  String get goonghap_new => 'Xem Goong-Hap mới';

  @override
  String get goonghap_page_title => 'Goong-Hap';

  @override
  String get goonghap_purchase_confirm_message =>
      'Sử dụng kẹo 100 sao để kiểm tra kết quả Goong-Hap.';

  @override
  String get goonghap_remain_star_candy => 'Kẹo sao còn lại';

  @override
  String get goonghap_result_not_found => 'Nó không phải là goong-hap.';

  @override
  String get goonghap_share_hashtag => '#Picnic #피크닠 #아이돌궁합 #goorghap #피크닠궁합';

  @override
  String goonghap_share_message(String artistName) {
    return 'Bao nhiêu phần trăm Goong-Hap hóa học của tôi với $artistName? Trái tim tôi đang chạy đua!';
  }

  @override
  String get goonghap_snackbar_error => 'Một lỗi đã xảy ra.';

  @override
  String get goonghap_snackbar_need_gender => 'Vui lòng chọn giới tính.';

  @override
  String get goonghap_snackbar_start => 'Bắt đầu phân tích Goong-Hap.';

  @override
  String get goonghap_style_title => 'Phong cách tương thích';

  @override
  String get goonghap_time_slot1 => 'Giờ của chuột|(23:00-01:00)|🐀';

  @override
  String get goonghap_time_slot10 => 'Giờ của con gà trống|(17:00-19:00)|🐔';

  @override
  String get goonghap_time_slot11 => 'Giờ của con chó|(19:00-21:00)|🐕';

  @override
  String get goonghap_time_slot12 => 'Giờ của con lợn|(21:00-23:00)|🐖';

  @override
  String get goonghap_time_slot2 => 'Giờ của Trâu|(01:00-03:00)|🐂';

  @override
  String get goonghap_time_slot3 => 'Giờ của Hổ|(03:00-05:00)|🐅';

  @override
  String get goonghap_time_slot4 => 'Giờ của thỏ|(05:00-07:00)|🐇';

  @override
  String get goonghap_time_slot5 => 'Giờ của con rồng|(07:00-09:00)|🐉';

  @override
  String get goonghap_time_slot6 => 'Giờ của con rắn|(09:00-11:00)|🐍';

  @override
  String get goonghap_time_slot7 => 'Giờ của con ngựa|(11:00-13:00)|🐎';

  @override
  String get goonghap_time_slot8 => 'Giờ của cừu|(13:00-15:00)|🐑';

  @override
  String get goonghap_time_slot9 => 'Giờ của con khỉ|(15:00-17:00)|🐒';

  @override
  String get goonghap_tips_title => 'Mẹo tương thích';

  @override
  String get goonghap_user_style => 'Kiểu người dùng';

  @override
  String get goonghap_waiting_message => 'Vui lòng đợi một chút.';

  @override
  String get goonghap_warning_exit =>
      'Nếu bạn rời khỏi màn hình, bạn sẽ cần phải thực hiện phân tích một lần nữa.';

  @override
  String get dialog_button_cancel => 'Hủy bỏ';

  @override
  String get dialog_button_ok => 'Xác nhận';

  @override
  String get dialog_caution => 'THẬN TRỌNG';

  @override
  String get dialog_content_ads_exhausted =>
      'Tất cả các quảng cáo đã cạn kiệt. Vui lòng thử lại lần sau.';

  @override
  String get dialog_content_login_required => 'Cần đăng nhập';

  @override
  String get dialog_message_can_resignup =>
      'Nếu hủy tài khoản bây giờ, khi nào tôi có thể đăng ký lại?';

  @override
  String get dialog_message_purchase_failed =>
      'Có một lỗi với việc mua hàng của bạn, vui lòng thử lại sau.';

  @override
  String get dialog_message_purchase_success =>
      'Mua hàng của bạn đã được hoàn thành thành công.';

  @override
  String get dialog_title_ads_exhausted => 'Đã cạn kiệt tất cả quảng cáo';

  @override
  String get dialog_title_vote_fail => 'Bình chọn thất bại';

  @override
  String get dialog_will_delete_star_candy => 'Star Candy sẽ bị xóa';

  @override
  String get dialog_withdraw_message =>
      'Nếu bạn hủy tài khoản, Star Candy và thông tin tài khoản Picnic sẽ bị xóa ngay lập tức; khi đăng ký lại, thông tin và dữ liệu trước đây sẽ không được khôi phục.';

  @override
  String get dialog_withdraw_title => 'Bạn có chắc bạn muốn rời đi?';

  @override
  String get error_action_failed =>
      'Một lỗi đã xảy ra trong khi thực hiện hoạt động.';

  @override
  String get error_content_parse =>
      'Một lỗi đã xảy ra trong khi phân tích nội dung.';

  @override
  String get error_invalid_data => 'Dữ liệu không hợp lệ.';

  @override
  String get error_network_connection => 'Kiểm tra kết nối mạng của bạn.';

  @override
  String get error_request_timeout => 'Yêu cầu hết thời gian.';

  @override
  String get error_title => 'Lỗi';

  @override
  String get error_unknown => 'Một lỗi không xác định xảy ra.';

  @override
  String get faq_category_all => 'Tất cả';

  @override
  String get fortune_advice => 'Khuyên bảo';

  @override
  String get fortune_button_title => 'Người làm tài sản của nghệ sĩ của tôi';

  @override
  String get fortune_career => 'Vận may kinh doanh';

  @override
  String get fortune_health => 'Vận may sức khỏe';

  @override
  String get fortune_honor => 'Tôn kính';

  @override
  String get fortune_lack_of_star_candy_message =>
      'Kẹo của Star Star không thể được sử dụng ở đây. 😥';

  @override
  String get fortune_lack_of_star_candy_title =>
      'Bạn không có đủ kẹo sao. Di chuyển đến màn hình cửa hàng.';

  @override
  String get fortune_lucky_color => 'Màu sắc may mắn';

  @override
  String get fortune_lucky_days => 'Những ngày may mắn trong tuần';

  @override
  String get fortune_lucky_keyword => 'Từ khóa may mắn';

  @override
  String get fortune_lucky_number => 'Những con số may mắn';

  @override
  String get fortune_money => 'Chuyên gia về vận may';

  @override
  String get fortune_month1 => 'Vận may cho tháng một';

  @override
  String get fortune_month10 => 'Vận may cho tháng Mười';

  @override
  String get fortune_month11 => 'Vận may cho tháng 11';

  @override
  String get fortune_month12 => 'Vận may cho tháng mười hai';

  @override
  String get fortune_month2 => 'Vận may cho tháng hai';

  @override
  String get fortune_month3 => 'Vận may cho tháng ba';

  @override
  String get fortune_month4 => 'Vận may cho tháng Tư';

  @override
  String get fortune_month5 => 'Vận may cho tháng Năm';

  @override
  String get fortune_month6 => 'Vận may cho tháng sáu';

  @override
  String get fortune_month7 => 'Vận may cho tháng 7';

  @override
  String get fortune_month8 => 'Vận may cho tháng 8';

  @override
  String get fortune_month9 => 'Vận may cho tháng Chín';

  @override
  String get fortune_monthly => 'Vận may hàng tháng';

  @override
  String get fortune_relationship => 'Liên cá nhân';

  @override
  String get fortune_total_title => 'Vận may toàn diện';

  @override
  String get fortune_with_me => 'Goong-Hap với tôi';

  @override
  String get hint_library_add => 'Tên album';

  @override
  String get hint_nickname_input => 'Vui lòng nhập một biệt danh.';

  @override
  String get image_save_success => 'Hình ảnh đã được lưu.';

  @override
  String get label_ads_exceeded =>
      'Bạn đã vượt quá số lần bạn có thể xem quảng cáo cho nút này.';

  @override
  String get label_ads_get_star_candy => 'Lấy kẹo sao từ quảng cáo';

  @override
  String get label_ads_get_cotton_candy => 'Nhận Cotton Candy từ quảng cáo';

  @override
  String free_charge_ads_reward(String reward) {
    return '+$reward Cotton Candy đã nhận';
  }

  @override
  String label_ads_limits(int hourly, int daily) {
    return '$hourly mỗi giờ, $daily mỗi ngày';
  }

  @override
  String label_ads_limit_reached_hourly(int used, int limit) {
    return 'Đã đạt giới hạn mỗi giờ ($used/$limit)';
  }

  @override
  String label_ads_limit_reached_daily(int used, int limit) {
    return 'Đã đạt giới hạn mỗi ngày ($used/$limit)';
  }

  @override
  String get label_ads_load_fail => 'Không tải được quảng cáo. Hãy thử lại.';

  @override
  String get label_ads_temporarily_unavailable =>
      'Quảng cáo này tạm thời không khả dụng. Vui lòng thử quảng cáo khác.';

  @override
  String get label_ads_sdk_init_fail =>
      'Khởi tạo SDK không thành công. Hãy thử lại.';

  @override
  String get label_ads_show_fail => 'Không hiển thị quảng cáo. Hãy thử lại.';

  @override
  String get label_agreement_privacy =>
      'Đồng ý với việc thu thập và sử dụng thông tin cá nhân';

  @override
  String get label_agreement_terms => 'Chấp nhận các điều khoản sử dụng';

  @override
  String get label_album_add => 'Thêm một album mới';

  @override
  String get label_article_comment_empty => 'Hãy là người đầu tiên bình luận!';

  @override
  String get label_asia_recommendation => 'Lựa chọn châu Á';

  @override
  String get label_bonus => 'Tiền thưởng';

  @override
  String get label_button_agreement => 'Chấp nhận';

  @override
  String get label_button_close => 'Đóng';

  @override
  String get label_button_recharge => 'Nạp';

  @override
  String get label_button_view_policy => 'Xem chính sách';

  @override
  String get label_button_vote => 'Bình chọn';

  @override
  String get label_celeb_gallery => 'Phòng trưng bày nghệ sĩ';

  @override
  String get label_celeb_recommend => 'Khuyến nghị của nghệ sĩ';

  @override
  String get label_checkbox_entire_use => 'Dùng tất cả';

  @override
  String get label_draw_image => 'Cơ hội để giành được một hình ảnh ngẫu nhiên';

  @override
  String get label_dropdown_oldest => 'Lâu đời nhất';

  @override
  String get label_dropdown_recent => 'Mới nhất';

  @override
  String get label_global_recommendation => 'Chọn toàn cầu';

  @override
  String get label_hint_comment => 'Để lại một bình luận.';

  @override
  String get label_home_current_vote => 'Bình chọn đang diễn ra';

  @override
  String get label_input_input => 'Nhập';

  @override
  String get label_korean_recommendation => 'Hàn Quốc chọn';

  @override
  String get label_last_provider => 'Gần đây';

  @override
  String get label_library_save => 'Lưu thư viện';

  @override
  String get label_library_tab_ai_photo => 'Ảnh AI';

  @override
  String get label_library_tab_library => 'Thư viện';

  @override
  String get label_library_tab_pic => 'Pic';

  @override
  String get label_loading_ads => 'Đang tải quảng cáo';

  @override
  String get label_mission_get_star_candy => 'Nhận Star Candy từ các nhiệm vụ';

  @override
  String get label_mission_get_bonus_star_candy =>
      'Nhận Bonus Star Candy từ nhiệm vụ';

  @override
  String free_charge_mission_reward(String reward) {
    return '+$reward Bonus Star Candy đã nhận';
  }

  @override
  String get label_mission_short => 'Nhiệm vụ';

  @override
  String get label_moveto_celeb_gallery => 'Đi đến Phòng trưng bày Nghệ sĩ';

  @override
  String get label_mypage_faq => 'Câu hỏi thường gặp';

  @override
  String get label_mypage_logout => 'Đăng xuất';

  @override
  String get label_mypage_my_artist => 'Nghệ sĩ của tôi';

  @override
  String get label_mypage_no_artist => 'Không có nghệ sĩ';

  @override
  String get label_mypage_notice => 'Thông báo';

  @override
  String get label_mypage_notifications => 'Hộp thông báo';

  @override
  String get label_mypage_picnic_id => 'ID Picnic';

  @override
  String get label_mypage_privacy_policy => 'Chính sách bảo mật';

  @override
  String get label_mypage_setting => 'Cài đặt';

  @override
  String get label_mypage_should_login => 'Vui lòng đăng nhập';

  @override
  String get label_mypage_terms_of_use => 'Điều khoản sử dụng';

  @override
  String get label_mypage_vote_history => 'Lịch sử bình chọn bằng Star Candy';

  @override
  String get label_mypage_withdrawal => 'Xóa tài khoản';

  @override
  String get label_no_celeb => 'Bạn chưa có bất kỳ nghệ sĩ nào được đánh dấu!';

  @override
  String get label_pic_chart => 'Biểu đồ pic';

  @override
  String get label_pic_pic_save_gallery => 'Lưu vào thư viện';

  @override
  String get label_read_more_comment => 'Thêm ý kiến';

  @override
  String get label_reply => 'Trả lời trả lời';

  @override
  String get label_retry => 'Thử lại';

  @override
  String get label_setting_alarm => 'Thông báo';

  @override
  String get label_setting_appinfo => 'Thông tin ứng dụng';

  @override
  String get label_setting_current_version => 'Phiên bản hiện tại';

  @override
  String get label_setting_event_alarm => 'Thông báo sự kiện';

  @override
  String get label_setting_event_alarm_desc => 'Sự kiện và tin tức.';

  @override
  String get label_setting_language => 'Cài đặt ngôn ngữ';

  @override
  String get label_setting_push_alarm => 'Thông báo đẩy';

  @override
  String get label_setting_recent_version => 'Phiên bản mới nhất';

  @override
  String get label_setting_recent_version_up_to_date => 'Phiên bản mới nhất';

  @override
  String get label_setting_remove_cache => 'Xóa bộ nhớ đệm';

  @override
  String get label_setting_storage => 'Quản lý lưu trữ';

  @override
  String get label_star_candy_pouch => 'Túi Star Candy';

  @override
  String get label_tabbar_vote_active => 'Đang diễn ra';

  @override
  String get label_tabbar_vote_end => 'Đã kết thúc';

  @override
  String label_time_ago_day(int day) {
    return '$day ngày trước';
  }

  @override
  String label_time_ago_hour(int hour) {
    return '$hour giờ trước';
  }

  @override
  String get label_time_ago_right_now => 'Chỉ một lúc trước';

  @override
  String get label_title_report => 'Làm một báo cáo';

  @override
  String get label_unlimited_rewards => 'Phần thưởng không giới hạn';

  @override
  String get label_vote_end => 'Kết thúc bình chọn';

  @override
  String get label_vote_reward_list => 'Danh sách phần thưởng';

  @override
  String get label_vote_screen_title => 'Bình chọn';

  @override
  String get label_vote_upcoming => 'Cho đến khi bình chọn bắt đầu';

  @override
  String get label_watch_ads_short => 'Xem';

  @override
  String get lable_my_celeb => 'Nghệ sĩ của tôi';

  @override
  String get message_error_occurred => 'Một lỗi đã xảy ra.';

  @override
  String get message_noitem_vote_active =>
      'Hiện không có cuộc bình chọn nào đang diễn ra.';

  @override
  String get message_noitem_vote_end =>
      'Hiện không có cuộc bình chọn nào đã kết thúc.';

  @override
  String get message_noitem_vote_upcoming =>
      'Hiện không có cuộc bình chọn nào sắp diễn ra.';

  @override
  String get message_pic_pic_save_fail => 'Lưu hình ảnh không thành công.';

  @override
  String get message_pic_pic_save_success => 'Hình ảnh đã được lưu.';

  @override
  String get message_store_products_load_failed =>
      'Không thể tải danh sách sản phẩm. Vui lòng thử lại sau.';

  @override
  String get message_vote_is_ended => 'Bình chọn đã kết thúc';

  @override
  String get message_vote_is_upcoming => 'Đây là một cuộc bình chọn sắp tới.';

  @override
  String get my_info => 'Thông tin của tôi';

  @override
  String get mypage_setting => 'Cài đặt';

  @override
  String get nav_media => 'Phương tiện truyền thông';

  @override
  String get nickname_validation_error =>
      '20 ký tự trở xuống, không bao gồm các ký tự đặc biệt.';

  @override
  String get page_title_mypage => 'Trang của tôi';

  @override
  String get page_title_post_write => 'Tạo một bài viết';

  @override
  String get page_title_vote_detail => 'Bình chọn';

  @override
  String get popup_label_delete => 'Xóa bỏ';

  @override
  String get post_anonymous => 'Bài đăng ẩn danh';

  @override
  String get post_board_already_exist => 'Một bảng đã tồn tại.';

  @override
  String get post_board_create_request_complete =>
      'Yêu cầu của bạn để mở một bảng đã hoàn tất.';

  @override
  String get post_board_create_request_condition =>
      '*Chỉ có thể áp dụng một bảng nhỏ cho mỗi ID.';

  @override
  String get post_board_request_label => 'Mở yêu cầu';

  @override
  String get post_comment_action_translate => 'Dịch';

  @override
  String get post_comment_content_more => 'Hơn';

  @override
  String get post_comment_delete_confirm =>
      'Bạn có chắc là bạn muốn xóa bình luận?';

  @override
  String get post_comment_delete_fail => 'Nhận xét xóa thất bại.';

  @override
  String get post_comment_deleted_comment => 'Đây là một nhận xét đã xóa.';

  @override
  String get post_comment_like_processing_fail => 'Không xử lý như thế.';

  @override
  String get post_comment_loading_fail => 'Nhận xét không tải.';

  @override
  String get post_comment_register_fail => 'Nhận xét đăng ký thất bại.';

  @override
  String get post_comment_registered_comment =>
      'Nhận xét của bạn đã được đăng ký.';

  @override
  String get post_comment_reported_comment =>
      'Đây là một nhận xét được báo cáo.';

  @override
  String get post_comment_translate_fail => 'Bản dịch không thành công.';

  @override
  String get post_comment_translated => 'Dịch';

  @override
  String get post_comment_write_label => 'Viết một bình luận';

  @override
  String get post_content_placeholder => 'Vui lòng nhập một cái gì đó.';

  @override
  String get post_delete_scrap_confirm => 'Bạn có muốn xóa phế liệu không?';

  @override
  String get post_delete_scrap_title => 'Xóa một phế liệu';

  @override
  String get post_flagged => 'Chứa nội dung không phù hợp';

  @override
  String get post_go_to_boards => 'Đi tới bảng';

  @override
  String get post_header_publish => 'Xuất bản';

  @override
  String get post_header_temporary_save => 'Bản nháp';

  @override
  String get post_hint_title => 'Vui lòng nhập một tiêu đề.';

  @override
  String get post_hyperlink => 'Siêu liên kết';

  @override
  String get post_insert_link => 'Chèn liên kết';

  @override
  String get post_minor_board_condition =>
      'Vui lòng nhập mô tả của ít nhất 5 ký tự và không quá 20 ký tự.';

  @override
  String get post_minor_board_description => 'Mô tả bảng thông báo nhỏ';

  @override
  String get post_minor_board_description_input =>
      'Vui lòng nhập một mô tả cho bảng nhỏ của bạn.';

  @override
  String get post_minor_board_name => 'Tên bảng nhỏ';

  @override
  String get post_minor_board_name_input =>
      'Vui lòng nhập tên cho bảng nhỏ của bạn.';

  @override
  String get post_my_compatibilities => 'Goong-Hap của tôi';

  @override
  String get post_my_written_post => 'Bài viết tôi đã viết';

  @override
  String get post_my_written_reply => 'Nhận xét tôi đã viết';

  @override
  String get post_my_written_scrap => 'Phế liệu của tôi';

  @override
  String get post_no_comment => 'Không có ý kiến.';

  @override
  String get post_not_found => 'Không có bài viết đã được tìm thấy.';

  @override
  String get post_deleted_title => 'Bài viết đã bị xóa';

  @override
  String get post_deleted_desc => 'Bài viết này đã bị xóa bởi tác giả.';

  @override
  String get post_report_fail => 'Báo cáo thất bại.';

  @override
  String get post_report_label => 'Làm một báo cáo';

  @override
  String get post_report_other_input => 'Vui lòng nhập bất kỳ lý do nào khác.';

  @override
  String get post_report_reason_1 => 'Bài viết không đáng tin cậy';

  @override
  String get post_report_reason_2 =>
      'Phân biệt giới tính, bài viết phân biệt chủng tộc';

  @override
  String get post_report_reason_3 => 'Các bài viết có chứa thô tục tấn công';

  @override
  String get post_report_reason_4 => 'Bài viết quảng cáo/quảng cáo';

  @override
  String get post_report_reason_5 => 'Khác';

  @override
  String get post_report_reason_input =>
      'Vui lòng chọn một lý do cho báo cáo của bạn.';

  @override
  String get post_report_reason_label => 'Lý do báo cáo';

  @override
  String get post_report_success => 'Báo cáo đã hoàn tất.';

  @override
  String get post_title_placeholder => 'Vui lòng nhập một tiêu đề.';

  @override
  String get post_youtube_link => 'Liên kết YouTube';

  @override
  String get purchase_confirm_button => 'Mua';

  @override
  String get purchase_confirm_message => 'Bạn có muốn mua mặt hàng sau không?';

  @override
  String get purchase_confirm_title => 'Xác nhận mua hàng';

  @override
  String get previousTransactionPendingError =>
      'Khoản thanh toán trước đây của bạn vẫn đang được xử lý bởi cửa hàng. Hãy thử lại trong thời gian ngắn.';

  @override
  String get purchase_in_progress_message =>
      'Mua đang được tiến hành. Vui lòng đợi một chút.';

  @override
  String get purchase_initializing_message =>
      'Khởi tạo. Hãy thử lại trong giây lát.';

  @override
  String get purchase_cancelled_message => 'Mua đã bị hủy bỏ.';

  @override
  String get purchase_payment_amount => 'Số tiền thanh toán';

  @override
  String get purchase_web_message =>
      'Đây là cửa sổ thanh toán cho những người không thể thanh toán với ứng dụng.\n Vui lòng sao chép id ngẫu nhiên trước.\n Sau khi sao chép nó, nhấp vào nút bên dưới để tiến hành thanh toán.';

  @override
  String get qna_content => 'Nội dung';

  @override
  String get qna_create_page_title => 'Tạo yêu cầu';

  @override
  String get qna_no_inquiries => 'Không có lịch sử yêu cầu';

  @override
  String get qna_status_closed => 'Đóng';

  @override
  String get qna_status_open => 'Mở';

  @override
  String get qna_submit_button => 'Gửi câu hỏi';

  @override
  String get qna_title => 'Tiêu đề';

  @override
  String get replies => 'Nhận xét';

  @override
  String get reward => 'Phần thưởng';

  @override
  String get save => 'Lưu';

  @override
  String get seconds => 'giây';

  @override
  String get share => 'Chia sẻ';

  @override
  String get text_community_board_search => 'Tìm kiếm bảng nghệ sĩ';

  @override
  String get text_community_post_search => 'Tìm kiếm';

  @override
  String get text_copied => 'Đã sao chép.';

  @override
  String get ban_support_instruction =>
      'Vui lòng sao chép nhật ký bên dưới và liên hệ với hỗ trợ.';

  @override
  String get action_copy => 'Sao chép';

  @override
  String get text_draw_image =>
      'Xác nhận quyền sở hữu của 1 hình ảnh từ toàn bộ phòng trưng bày.';

  @override
  String get text_hint_search => 'Tìm kiếm các nghệ sĩ';

  @override
  String get text_moveto_celeb_gallery =>
      'Điều hướng đến nhà của nghệ sĩ được chọn.';

  @override
  String get text_need_recharge => 'Cần nạp thêm.';

  @override
  String get text_no_search_result => 'Không có kết quả tìm kiếm.';

  @override
  String get text_purchase_vat_included => '*Giá bao gồm VAT.';

  @override
  String get text_vote_complete => 'Đã bình chọn';

  @override
  String text_vote_gap_behind_leader(String gap) {
    return 'Kém hạng 1 $gap phiếu!';
  }

  @override
  String text_vote_rank(int rank) {
    return 'Xếp hạng $rank';
  }

  @override
  String get text_vote_rank_in_reward => 'Xếp hạng trong phần thưởng';

  @override
  String get text_vote_where_is_my_bias => 'Nghệ sĩ yêu thích của tôi ở đâu?';

  @override
  String get title_dialog_library_add => 'Thêm một album mới';

  @override
  String get title_select_language => 'Chọn một ngôn ngữ';

  @override
  String get toast_bookmark_added => 'Đã thêm vào dấu trang.';

  @override
  String get toast_bookmark_removed => 'Đã xóa khỏi dấu trang.';

  @override
  String get toast_max_five_celeb => 'Bạn có thể thêm tối đa 5 nghệ sĩ.';

  @override
  String get update_button => 'Cập nhật';

  @override
  String get update_cannot_open_appstore =>
      'Tôi không thể mở cửa hàng ứng dụng.';

  @override
  String get update_required_title => 'Một bản cập nhật là bắt buộc.';

  @override
  String get views => 'Quan điểm';

  @override
  String get vote_item_request_can_apply => 'Có thể đề xuất';

  @override
  String get vote_item_request_search_artist => 'Tìm kiếm nghệ sĩ';

  @override
  String get vote_item_request_status => 'Trạng thái yêu cầu';

  @override
  String get vote_item_request_status_approved => 'Đã duyệt';

  @override
  String get vote_item_request_status_pending => 'Chờ duyệt';

  @override
  String get vote_item_request_status_rejected => 'Bị từ chối';

  @override
  String get vote_item_request_submit => 'Gửi yêu cầu';

  @override
  String get vote_item_request_title => 'Yêu cầu thêm ứng viên bình chọn';

  @override
  String get vote_share_message => 'Đã bình chọn!';

  @override
  String get vote_completed_message => 'Tôi đã bình chọn!';

  @override
  String get voting_share_benefit_text =>
      'Nhận 1 Bonus Star Candy cho mỗi 100 lượt bình chọn!';

  @override
  String get cancel => 'Hủy bỏ';

  @override
  String get confirm => 'Xác nhận';

  @override
  String get loading => 'Đang tải...';

  @override
  String get retry => 'Thử lại';

  @override
  String get update => 'Cập nhật';

  @override
  String get ban_title => 'Việc sử dụng thiết bị đã tạm thời bị đình chỉ';

  @override
  String get ban_message =>
      'Việc sử dụng thiết bị này đã tạm thời bị đình chỉ vì phát hiện vi phạm chính sách.';

  @override
  String get ban_contact =>
      'Nếu cho rằng đây là nhầm lẫn, vui lòng liên hệ bộ phận hỗ trợ.';

  @override
  String get goonghap_empty_state_title => 'Không có thông tin tương thích';

  @override
  String get goonghap_empty_state_subtitle => 'Tạo Goong-Hap đầu tiên của bạn!';

  @override
  String get goonghap_login_required_title => 'Cần đăng nhập';

  @override
  String get goonghap_login_required_subtitle =>
      'Vui lòng đăng nhập để xem kết quả tương hợp';

  @override
  String get goonghap_login_button => 'Đăng nhập';

  @override
  String get network_error_title => 'Lỗi mạng';

  @override
  String get network_error_message =>
      'Vui lòng kiểm tra kết nối Internet của bạn.';

  @override
  String get notice_pinned => 'Ghim';

  @override
  String get title_dialog_error => 'Lỗi';

  @override
  String get vote_item_request_waiting => 'Đang chờ';

  @override
  String get capture_failed => 'Chụp ảnh màn hình thất bại';

  @override
  String get qna_submit_success => 'Yêu cầu của bạn đã được gửi thành công';

  @override
  String get qna_list_title => 'Yêu cầu của tôi';

  @override
  String get starCandy100 => '100 Star Candy';

  @override
  String get starCandy200 => '200 Star Candy';

  @override
  String get starCandy600 => '600 Star Candy';

  @override
  String get starCandy1000 => '1.000 Star Candy';

  @override
  String get starCandy2000 => '2.000 Star Candy';

  @override
  String get starCandy3000 => '3.000 Star Candy';

  @override
  String get starCandy4000 => '4.000 Star Candy';

  @override
  String get starCandy5000 => '5.000 Star Candy';

  @override
  String get update_required_message => 'Cần cập nhật ứng dụng';

  @override
  String get vote_item_request_no_search_results => 'Không có kết quả tìm kiếm';

  @override
  String get jma_voting_my_star_candy => 'Candy ngôi sao của tôi';

  @override
  String get jma_voting_usable_jma_votes => 'Có sẵn phiếu bầu JMA';

  @override
  String get jma_voting_use_all => 'Sử dụng tất cả';

  @override
  String get jma_voting_input_amount => 'Vui lòng nhập lượng kẹo sao.';

  @override
  String get jma_voting_daily_limit_error =>
      'Bạn có thể bỏ phiếu lên tới 5 lần mỗi ngày.';

  @override
  String get jma_voting_exchange_failed =>
      'Một lỗi đã xảy ra trong khi trao đổi kẹo sao. Hãy thử lại.';

  @override
  String get jma_voting_daily_limit_title => 'Giới hạn bỏ phiếu';

  @override
  String get jma_voting_exchange_failed_title => 'Trao đổi thất bại';

  @override
  String get expiring_bonus_candy_guide => 'Hướng dẫn về Candy sắp hết hạn';

  @override
  String get qna_form_title_hint =>
      'Vui lòng nhập một tiêu đề ít nhất 5 ký tự.';

  @override
  String get qna_form_content_hint =>
      'Vui lòng nhập nội dung ít nhất 10 ký tự.';

  @override
  String get qna_attach_media => 'Đính kèm ảnh/video';

  @override
  String file_too_large_message(String fileName, int maxSize) {
    return '$fileName vượt quá giới hạn kích thước ${maxSize}MB.';
  }

  @override
  String get qna_submit_fail => 'Không thể gửi câu hỏi.';

  @override
  String qna_file_size_limit_notice(int maxSize) {
    return 'Bạn có thể đính kèm các tệp lên đến ${maxSize}MB.';
  }

  @override
  String get qna_cannot_send_message_closed =>
      'Yêu cầu này đã bị đóng và bạn không còn có thể gửi tin nhắn nữa.';

  @override
  String get qna_message_sent_success => 'Tin nhắn được gửi thành công.';

  @override
  String get qna_message_sent_fail => 'Không gửi tin nhắn';

  @override
  String get qna_no_answer_yet => 'Chưa có câu trả lời';

  @override
  String get qna_add_media_tooltip => 'Thêm phương tiện truyền thông';

  @override
  String get qna_load_fail_title => 'Không tải được yêu cầu';

  @override
  String get qna_category_label => 'Danh mục';

  @override
  String get qna_category_required => 'Vui lòng chọn danh mục';

  @override
  String get qna_message_hint => 'Nhập tin nhắn';

  @override
  String get label_my_vote_history => 'Lịch sử bình chọn của tôi';

  @override
  String get bonus_candy_example_2_expire =>
      '15 tháng __THE_MONTH_AFTER_NEXT__, 00:00 (KST)';

  @override
  String get bonus_candy_example_earn_date => 'Ngày tích lũy';

  @override
  String get vote_item_request_status_unknown => 'Không xác định';

  @override
  String get bonus_candy_expiration_policy_load_fail =>
      'Không thể tải thông tin Bonus Star Candy sắp hết hạn.';

  @override
  String get bonus_candy_example_1_expire =>
      '15 tháng __NEXT_MONTH__, 00:00 (KST)';

  @override
  String get vote_item_request_status_in_progress => 'Đang xử lý';

  @override
  String get bonus_candy_policy_2 =>
      '- Khi sử dụng, Candy sẽ bị trừ theo thứ tự ngày hết hạn gần nhất. (Cotton Candy -> Bonus Star Candy -> Star Candy)';

  @override
  String goonghap_purchase_message(String artistName) {
    return 'Nếu tôi muốn biết điểm số goong-hap giữa tôi và $artistName?';
  }

  @override
  String get label_mypage_charge_history => 'Phí (quản trị viên)';

  @override
  String get goonghap_time_slot_unknown => 'Không biết';

  @override
  String get label_popup_hide_7days => 'Đừng xem trong 7 ngày';

  @override
  String get expiring_soon_bonus_candy => 'Candy ngôi sao tiền thưởng hết hạn';

  @override
  String get bonus_candy_expiration_policy_earn_period => 'Kiếm thời gian';

  @override
  String get message_setting_remove_cache => 'Đã xóa bộ nhớ đệm.';

  @override
  String get error_loading_more_comments => 'Có một lỗi tải bình luận.';

  @override
  String get purchase_timeout_message =>
      'Xử lý mua hàng đang mất quá nhiều thời gian.\nVui lòng thử lại sau.';

  @override
  String get purchase_payment_accepted_message =>
      'Đã nhận được thanh toán của bạn. Star Candy sẽ tự động được cộng sau khi xử lý hoàn tất.\nVui lòng không thanh toán lại.';

  @override
  String get purchase_payment_unconfirmed_message =>
      'Chưa xác nhận được thanh toán của bạn. Có thể bạn chưa hoàn tất thanh toán trên màn hình thanh toán của cửa hàng.\nNếu bạn đã thanh toán, Star Candy sẽ tự động được cộng sau khi xử lý hoàn tất. Vui lòng không thanh toán lại.';

  @override
  String get purchase_payment_pending_message =>
      'Thanh toán của bạn vẫn chưa hoàn tất. Nếu bạn đã chọn phương thức thanh toán chậm như tiền mặt hoặc chuyển khoản ngân hàng, vui lòng hoàn tất thanh toán tại cửa hàng hoặc ngân hàng.\nStar Candy sẽ tự động được cộng sau khi thanh toán thành công. Vui lòng không thanh toán lại.';

  @override
  String get label_tabbar_vote_upcoming => 'Sắp tới';

  @override
  String get bonus_candy_example_1_earn => '10 tháng __MONTH__, 14:00 (KST)';

  @override
  String get error_receipt_verification_failed =>
      'Xác minh biên lai không thành công.';

  @override
  String get vote_item_request_status_cancelled => 'Đã hủy';

  @override
  String get post_write_board_post => 'Tạo một bài viết';

  @override
  String get bonus_candy_policy_3 =>
      '- Candy đã hết hạn không thể khôi phục, vui lòng sử dụng trong thời hạn.';

  @override
  String get message_update_nickname_fail =>
      'Không thể thay đổi biệt danh.\nVui lòng chọn một biệt danh khác.';

  @override
  String get bonus_candy_expiration_time_title => 'Thời gian hết hạn';

  @override
  String get post_comment_action_show_translation => 'Xem bản dịch';

  @override
  String get fortune_lucky_direction => 'Hướng của tài sản';

  @override
  String get error_message_login_failed =>
      'Một lỗi đã xảy ra trong quá trình đăng nhập.';

  @override
  String get dialog_withdraw_button_ok => 'Xóa tài khoản';

  @override
  String get goonghap_birthtime_subtitle => '(Tùy chọn)';

  @override
  String get title_dialog_success => 'Thành công';

  @override
  String get bonus_candy_policy_title => 'Chính sách Candy của Picnic!';

  @override
  String get bonus_candy_example_expiration_date => 'Ngày hết hạn';

  @override
  String get label_tab_free_charge_station => 'Trạm nạp miễn phí';

  @override
  String get error_user_not_authenticated =>
      'Bạn cần phải đăng nhập. Vui lòng đăng nhập lại.';

  @override
  String get text_dialog_vote_amount_should_not_zero =>
      'Số lượng phiếu bầu không thể bằng không.';

  @override
  String get message_agreement_success => 'Đã chấp nhận điều khoản.';

  @override
  String get bonus_candy_earn_period_1_to_14 =>
      'Ngày 1 00:00:00 ~ Ngày 14 23:59:59';

  @override
  String get goonghap_snackbar_need_birthday =>
      'Vui lòng nhập ngày sinh của bạn.';

  @override
  String update_recommend_text(String version) {
    return 'Một phiên bản mới ($version) có sẵn.';
  }

  @override
  String get error_product_not_found =>
      'Chúng tôi không thể tìm thấy sản phẩm đã mua.';

  @override
  String get label_popup_close => 'Đóng';

  @override
  String get jma_voting_info_text =>
      '-Bonus Star Candy có thể được sử dụng để JMA bỏ phiếu lên tới 5 lần một ngày.\n-Các kẹo sao yêu cầu được tự động chuyển đổi. (Kẹo 30 sao = 1 JMA bỏ phiếu)\n-Partionation trong phiếu bầu sẽ tự động đưa bạn vào buổi hòa nhạc Jakarta.';

  @override
  String get vote_item_request_search_artist_hint =>
      'Tìm kiếm nghệ sĩ hoặc nhóm';

  @override
  String get bonus_candy_expiration_month_after_next =>
      'Tháng sau ngày 15 00:00:00';

  @override
  String get post_comment_action_show_original => 'Xem toàn văn';

  @override
  String get goonghap_snackbar_need_profile_save_agree =>
      'Hãy đồng ý để lưu hồ sơ của bạn.';

  @override
  String get qna_content_min_length =>
      'Nội dung yêu cầu phải có ít nhất 10 ký tự';

  @override
  String get post_ask_go_to_temporary_save_list =>
      'Bạn muốn vào danh sách dự thảo?';

  @override
  String get label_pic_pic_synthesizing_image => 'Tổng hợp một hình ảnh ...';

  @override
  String get label_tab_buy_star_candy => 'Mua Star Candy';

  @override
  String jma_voting_max_votes_exceeded(int maxVotes) {
    return 'Các phiếu bầu tối đa có thể hiện tại là $maxVotes.';
  }

  @override
  String jma_voting_daily_limit_remaining(int remaining, int max) {
    return 'Bình chọn tiền thưởng còn lại của ngày hôm nay: $remaining lần (Max $max lần)';
  }

  @override
  String get post_temporary_save_complete => 'Dự thảo hoàn thành.';

  @override
  String get bonus_candy_example_title => 'Ví dụ';

  @override
  String get label_pic_pic_initializing_camera => 'Khởi tạo camera ...';

  @override
  String get post_write_post_recommend_write => 'Vui lòng tạo một bài viết.';

  @override
  String get jma_voting_daily_limit_exhausted =>
      'Bạn đã sử dụng tất cả các phiếu thưởng cho ngày hôm nay.';

  @override
  String get bonus_candy_policy_1 =>
      '- Bonus Star Candy và Cotton Candy đều có thời hạn sử dụng.';

  @override
  String get goonghap_perfect_score_exists_title => 'Đã thắng dữ liệu phù hợp';

  @override
  String get goonghap_duplicate_data_message =>
      'Dữ liệu tương thích với các điều kiện tương tự đã tồn tại.';

  @override
  String label_time_ago_minute(int minute) {
    return '$minute phút trước';
  }

  @override
  String update_required_text(String version) {
    return 'Bạn cần cập nhật lên phiên bản mới ($version).';
  }

  @override
  String jma_voting_star_candy_shortage(int shortage) {
    return 'Bạn cần $shortage thêm kẹo sao.';
  }

  @override
  String get bonus_candy_earn_period_15_to_end =>
      'Ngày 15 00:00:00 ~ Kết thúc tháng 23:59:59';

  @override
  String get error_message_withdrawal => 'Đây là tài khoản đã hủy.';

  @override
  String text_achievement(int count) {
    return '🎉 Bạn đã đạt được $count mục tiêu cho đến nay! 🎉';
  }

  @override
  String get withdrawal_success =>
      'Việc xóa tài khoản đã được xử lý thành công.';

  @override
  String get withdrawal_failed =>
      'Hủy tài khoản không thành công. Vui lòng thử lại sau giây lát.';

  @override
  String get vote_item_request_already_applied_artist =>
      'Bạn đã gửi yêu cầu cho nghệ sĩ này rồi.';

  @override
  String get bonus_candy_expiration_policy_expiration_date => 'Ngày hết hạn';

  @override
  String get bonus_candy_example_2_earn => '20 tháng __MONTH__, 14:00 (KST)';

  @override
  String get message_agreement_fail => 'Cần đồng ý với điều khoản';

  @override
  String get vote_item_request_button => 'Đề xuất ứng viên';

  @override
  String get bonus_candy_expiration_next_month => 'Tháng tới ngày 15 00:00:00';

  @override
  String get error_delete_post => 'Một lỗi đã xảy ra trong khi xóa bài viết.';

  @override
  String get qna_title_min_length => 'Tiêu đề phải có ít nhất 5 ký tự';

  @override
  String get message_update_nickname_success =>
      'Biệt danh của bạn đã được thay đổi thành công.';

  @override
  String get goonghap_new_ask => 'Bạn muốn xem một Goong-Hap mới?';

  @override
  String post_replying_comment(String nickname) {
    return 'Trả lời $nickname...';
  }

  @override
  String get button_pic_pic_save => 'Cứu';

  @override
  String get goonghap_perfect_score_exists =>
      'Xin lưu ý rằng dữ liệu tương thích cho điều kiện này đã kiếm được phần thưởng, vì vậy chúng tôi không thể trao phần thưởng bổ sung.';

  @override
  String get post_minor_board_create_request_message_input =>
      'Nhập tin nhắn yêu cầu mở bảng.';

  @override
  String get fortune_purchase_by_star_candy => 'Kiểm tra với Starcandy';

  @override
  String get post_minor_board_create_request_message_condition =>
      'Vui lòng bao gồm ít nhất 10 ký tự trong tin nhắn của bạn yêu cầu mở bảng.';

  @override
  String get post_board_create_request_reviewing =>
      'Xem lại yêu cầu mở hội đồng';

  @override
  String get post_minor_board_create_request_message =>
      '* Tin nhắn yêu cầu mở một bảng.';

  @override
  String get goonghap_purchase_confirm_title => 'Mua bằng kẹo sao';

  @override
  String get post_board_create_request_label => 'Yêu cầu mở một bảng';

  @override
  String get qna_auto_close_after_14_days_notice =>
      'Nếu không có trao đổi thêm trong 14 ngày, yêu cầu sẽ tự động đóng.';

  @override
  String get qna_status_received => 'Đã tiếp nhận';

  @override
  String get qna_status_in_progress => 'Đang xử lý';

  @override
  String get qna_status_resolved => 'Đã giải quyết';

  @override
  String get ad_close_confirm_title => 'Đóng quảng cáo?';

  @override
  String get ad_close_confirm_message =>
      'Đóng ngay bây giờ sẽ không nhận được phần thưởng. Bạn có chắc muốn đóng?';

  @override
  String get ad_more_info_button => 'Tìm hiểu thêm';

  @override
  String get ad_reward_success_message => 'Phần thưởng đã được cộng.';

  @override
  String get weekly_vote_info_title => '🎖️ Hướng dẫn Bình chọn Hàng tuần';

  @override
  String get weekly_vote_info_body =>
      'Đại sảnh Danh vọng của Picnic diễn ra hằng tuần!\n\nNghệ sĩ chiến thắng mỗi tuần sẽ tự động được đề cử vào \'Đại sảnh Danh vọng\' cuối năm,\n\ntổng cộng 50 nghệ sĩ chiến thắng hằng tuần sẽ được chọn trong năm.\n\n(※ Nghệ sĩ đã từng chiến thắng sẽ bị loại khỏi danh sách ứng viên Bình chọn Hàng tuần trong năm đó.)';

  @override
  String get weekly_vote_info_link => 'Bình chọn Hàng tuần là gì?';

  @override
  String get label_setting_patch_section_title => 'Trạng thái bản vá';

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
      'Cập nhật đã sẵn sàng (cần khởi động lại)';

  @override
  String get label_setting_patch_status_downloaded => 'Update downloaded';

  @override
  String get label_setting_patch_status_available => 'Update available';

  @override
  String label_setting_patch_status_current_patch(int patchNumber) {
    return 'Bản vá hiện tại: $patchNumber';
  }

  @override
  String get label_setting_patch_status_none => 'Chưa áp dụng bản vá';

  @override
  String get message_setting_patch_restart_hint =>
      'Bản vá mới đã được tải xuống. Nhấn Khởi động lại để áp dụng.';

  @override
  String get message_setting_patch_restart_hint_ios =>
      'Bản cập nhật mới đã được tải xuống. Vui lòng đóng và mở lại ứng dụng để áp dụng.';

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
  String get message_setting_patch_restarting =>
      'Đang khởi động lại ứng dụng...';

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
  String get message_setting_patch_up_to_date =>
      'Bạn đang sử dụng bản vá mới nhất.';

  @override
  String get message_patch_download_complete =>
      'Bản cập nhật đã sẵn sàng. Sẽ được áp dụng khi chuyển ứng dụng.';

  @override
  String get message_patch_applied =>
      'Ứng dụng đã được cập nhật lên phiên bản mới nhất.';

  @override
  String get dialog_setting_restart_title => 'Khởi động lại ứng dụng';

  @override
  String get dialog_setting_restart_body =>
      'Bản cập nhật mới đã sẵn sàng. Ứng dụng sẽ khởi động lại để áp dụng thay đổi.\n\nBạn có muốn tiếp tục không?';

  @override
  String get button_restart => 'Khởi động lại';

  @override
  String get button_update => 'Cập nhật';

  @override
  String get notification_patch_update_ready_title => 'Cập nhật đã sẵn sàng';

  @override
  String get notification_patch_update_ready_body =>
      'Vui lòng đóng và mở lại ứng dụng để áp dụng cập nhật.';

  @override
  String get notification_patch_downloaded_title => 'Đã tải xuống cập nhật';

  @override
  String get notification_patch_downloaded_body =>
      'Vui lòng khởi động lại ứng dụng để áp dụng cập nhật.';

  @override
  String label_setting_patch_number(int patchNumber) {
    return ' / Bản vá: $patchNumber';
  }

  @override
  String get vote_item_request_search_initial_guide =>
      'Tìm kiếm nghệ sĩ để đề xuất';

  @override
  String get vote_item_request_search_try_other_keyword =>
      'Hãy thử tìm kiếm với từ khóa khác';

  @override
  String get goong_hap_what_is => 'Goong-Hap là gì?';

  @override
  String get goong_hap_title => 'Goong-Hap';

  @override
  String get goong_hap_subtitle =>
      'Định mệnh của bạn với idol yêu thích là gì?';

  @override
  String get goong_hap_tradition_title => 'Văn hóa truyền thống Hàn Quốc';

  @override
  String get goong_hap_tradition_desc =>
      'Goong-Hap là văn hóa truyền thống Hàn Quốc đã được truyền lại hàng trăm năm. Đây là cách đặc biệt để khám phá hóa học định mệnh giữa hai người dựa trên ngày sinh của họ!';

  @override
  String get goong_hap_kpop_title => 'Độ tương hợp của tôi với nghệ sĩ K-POP';

  @override
  String get goong_hap_kpop_desc =>
      'Bạn phù hợp với idol yêu thích đến mức nào? Hãy kiểm tra độ tương hợp định mệnh với bias của bạn!';

  @override
  String get goong_hap_fun_title => 'Cách mới để tận hưởng Fandom';

  @override
  String get goong_hap_fun_desc =>
      'So sánh và chia sẻ điểm tương hợp với bạn bè! Ai phù hợp nhất với bias của họ?';

  @override
  String get goong_hap_notice =>
      'Hãy tận hưởng kết quả Goong-Hap chỉ để vui thôi! Trải nghiệm văn hóa truyền thống Hàn Quốc cùng K-POP';

  @override
  String get goong_hap_close_button => 'Đóng';

  @override
  String get goong_hap_zodiac_title => '12 Con Giáp & Giờ Sinh';

  @override
  String get goong_hap_zodiac_desc =>
      'Giờ sinh rất quan trọng trong Goong-Hap! Ở Hàn Quốc, có truyền thống chia thời gian thành 12 con vật.';

  @override
  String get goong_hap_zodiac_subtitle => '12 Con Giáp theo Giờ Sinh';

  @override
  String get goong_hap_zodiac_rat => '🐭 Giờ Tý (Chuột) 23:00~01:00';

  @override
  String get goong_hap_zodiac_ox => '🐮 Giờ Sửu (Trâu) 01:00~03:00';

  @override
  String get goong_hap_zodiac_tiger => '🐯 Giờ Dần (Hổ) 03:00~05:00';

  @override
  String get goong_hap_zodiac_rabbit => '🐰 Giờ Mão (Thỏ) 05:00~07:00';

  @override
  String get goong_hap_zodiac_dragon => '🐲 Giờ Thìn (Rồng) 07:00~09:00';

  @override
  String get goong_hap_zodiac_snake => '🐍 Giờ Tỵ (Rắn) 09:00~11:00';

  @override
  String get goong_hap_zodiac_horse => '🐴 Giờ Ngọ (Ngựa) 11:00~13:00';

  @override
  String get goong_hap_zodiac_sheep => '🐑 Giờ Mùi (Dê) 13:00~15:00';

  @override
  String get goong_hap_zodiac_monkey => '🐒 Giờ Thân (Khỉ) 15:00~17:00';

  @override
  String get goong_hap_zodiac_rooster => '🐔 Giờ Dậu (Gà) 17:00~19:00';

  @override
  String get goong_hap_zodiac_dog => '🐶 Giờ Tuất (Chó) 19:00~21:00';

  @override
  String get goong_hap_zodiac_pig => '🐷 Giờ Hợi (Lợn) 21:00~23:00';

  @override
  String get patch_update_ready_title => 'Cập nhật đã sẵn sàng';

  @override
  String get patch_update_ios_message =>
      'Bản cập nhật mới đã được tải xuống. Vui lòng đóng và mở lại ứng dụng để áp dụng cập nhật.';

  @override
  String get patch_update_android_message =>
      'Bản cập nhật mới đã được tải xuống. Bạn có muốn khởi động lại ứng dụng ngay bây giờ để áp dụng cập nhật không?';

  @override
  String get patch_button_later => 'Để sau';

  @override
  String get patch_button_restart => 'Khởi động lại';

  @override
  String get patch_button_ok => 'OK';

  @override
  String get patch_update_ios_message_detailed =>
      'Bản cập nhật mới đã được tải xuống và sẵn sàng áp dụng. Vui lòng đóng hoàn toàn ứng dụng và mở lại.';

  @override
  String patch_auto_restart_countdown(int seconds) {
    return 'Tự động khởi động lại sau $seconds giây...';
  }

  @override
  String get patch_ios_how_to_close_title => 'Cách đóng ứng dụng:';

  @override
  String get patch_ios_how_to_close_step1 =>
      '1. Vuốt lên từ cạnh dưới màn hình';

  @override
  String get patch_ios_how_to_close_step2 =>
      '2. Tìm ứng dụng này trong trình chuyển đổi ứng dụng';

  @override
  String get patch_ios_how_to_close_step3 =>
      '3. Vuốt lên trên ứng dụng để đóng';

  @override
  String get patch_button_restart_now => 'Khởi động lại ngay';

  @override
  String get patch_button_understood => 'Đã hiểu';

  @override
  String get notifications_mark_all_read => 'Đánh dấu đã đọc';

  @override
  String get error_anti_abuse_ad_title => 'Xem quảng cáo';

  @override
  String get error_anti_abuse_ad_message =>
      'Hiện không thể xem quảng cáo. Vui lòng thử lại sau.';

  @override
  String get error_anti_abuse_signup_title => 'Đăng ký bị hạn chế';

  @override
  String get error_anti_abuse_signup_message =>
      'Đăng ký tạm thời bị hạn chế do phát hiện hoạt động đáng ngờ. Nếu là bạn, vui lòng liên hệ bộ phận hỗ trợ.';

  @override
  String get error_anti_abuse_attendance_title => 'Điểm danh';

  @override
  String get error_anti_abuse_attendance_message =>
      'Có sự cố khi điểm danh. Vui lòng thử lại sau.';

  @override
  String get error_anti_abuse_artist_request_title => 'Yêu cầu nghệ sĩ';

  @override
  String get error_anti_abuse_artist_request_message =>
      'Hiện không thể yêu cầu thêm nghệ sĩ. Vui lòng thử lại sau.';

  @override
  String get button_cs_inquiry => 'Liên hệ hỗ trợ';

  @override
  String get wallet_star_candy => 'Star Candy';

  @override
  String get wallet_bonus_star_candy => 'Bonus Star Candy';

  @override
  String get bonus_star_candy_expiration_guide =>
      'Hướng dẫn thời điểm hết hạn của Bonus Star Candy';

  @override
  String get wallet_cotton_candy => 'Cotton Candy';

  @override
  String wallet_cotton_expires_today(String amount) {
    return 'Hết hạn hôm nay $amount';
  }

  @override
  String wallet_cotton_next_expiry(String date) {
    return 'Lần hết hạn tiếp theo $date';
  }

  @override
  String get wallet_load_failed => 'Không thể tải thông tin ví.';

  @override
  String get wallet_history_title => 'Lịch sử Candy';

  @override
  String get wallet_history_empty => 'Chưa có lịch sử.';

  @override
  String get candy_boost_day => 'Candy Boost Day';

  @override
  String get candy_boost_exact_double => 'Thưởng cơ bản + thưởng thêm 100%';

  @override
  String get candy_boost_extra_bonus => 'Thưởng cơ bản + thưởng thêm';

  @override
  String candy_boost_multiplier(String multiplier) {
    return 'Thưởng $multiplier×';
  }

  @override
  String get candy_boost_promotion_checking => 'Đang kiểm tra khuyến mãi';

  @override
  String get candy_boost_purchase_pending =>
      'Giao dịch mua sản phẩm này đang được xử lý.';

  @override
  String get candy_boost_late_purchase_explanation =>
      'Xác thực mất nhiều thời gian hơn dự kiến, nhưng giao dịch mua đã hoàn tất thành công.';

  @override
  String candy_boost_total_multiplier(String multiplier) {
    return 'Thưởng sự kiện +$multiplier%';
  }

  @override
  String get purchase_reward_base => 'Phần thưởng cơ bản';

  @override
  String get purchase_reward_base_short => 'Cơ bản';

  @override
  String get purchase_reward_event_short => 'Sự kiện';

  @override
  String get purchase_reward_product_bonus => 'Thưởng cơ bản';

  @override
  String get purchase_reward_event_bonus => 'Thưởng sự kiện';

  @override
  String get purchase_reward_expected_total => 'Tổng dự kiến';

  @override
  String get purchase_reward_total_short => 'Tổng';

  @override
  String purchase_current_balance(Object amount) {
    return 'Số dư hiện tại $amount';
  }

  @override
  String purchase_expected_balance(Object amount) {
    return 'Dự kiến sau khi mua $amount';
  }

  @override
  String purchase_reward_plus_amount(String amount) {
    return '+$amount';
  }

  @override
  String get purchase_reward_estimate_note =>
      'Đây là số lượng dự kiến. Số lượng cuối cùng được máy chủ xác nhận khi thanh toán hoàn tất.';

  @override
  String candy_reward_receipt_total(String amount) {
    return 'Tổng cộng nhận $amount';
  }

  @override
  String get ad_reward_pending => 'Đang kiểm tra phần thưởng của bạn';

  @override
  String get ad_reward_granted => 'Đã nhận Cotton Candy';

  @override
  String get ad_reward_not_granted => 'Phần thưởng chưa được trao';

  @override
  String get candy_reward_receipt_title => 'Đã cộng Candy!';

  @override
  String get candy_reward_receipt_confirm => 'Xác nhận';

  @override
  String candy_reward_receipt_amount(String amount) {
    return '+$amount';
  }

  @override
  String candy_reward_receipt_balance(String amount) {
    return 'Số dư hiện tại $amount';
  }

  @override
  String candy_reward_receipt_purchase_balance(Object amount) {
    return 'Số dư mới $amount';
  }

  @override
  String get candy_reward_receipt_balance_unavailable =>
      'Số dư sẽ sớm được cập nhật';

  @override
  String candy_reward_receipt_expiry(String date) {
    return 'Hết hạn $date';
  }

  @override
  String candy_reward_receipt_semantics(
    String currency,
    String granted,
    String balance,
  ) {
    return '$currency, đã cộng $granted, số dư hiện tại $balance';
  }

  @override
  String candy_reward_receipt_semantics_balance_unavailable(
    String currency,
    String granted,
  ) {
    return '$currency, đã cộng $granted, số dư sẽ sớm được cập nhật';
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
    return 'Hết hạn hôm nay: Cotton Candy $cotton';
  }

  @override
  String expiring_today_cotton_and_bonus(String cotton, String bonus) {
    return 'Hết hạn hôm nay: Cotton Candy $cotton + Bonus Star Candy $bonus';
  }

  @override
  String get cotton_candy_daily_expiry_notice =>
      'Hết hạn vào 00:00:00 (KST) mỗi ngày.';

  @override
  String get expiry_quantity_currency => 'Loại tiền';

  @override
  String get expiry_quantity_date => 'Ngày hết hạn';

  @override
  String get expiry_quantity_amount => 'Số lượng';

  @override
  String get expiry_tonight_at_midnight => 'Nửa đêm nay';

  @override
  String get expiry_policy_guide => 'Chính sách hết hạn';

  @override
  String get expiry_quantity_title => 'Kẹo sắp hết hạn của tôi';

  @override
  String get expiry_quantity_description =>
      'Số lượng dự kiến hết hạn trong tài khoản hiện tại.';

  @override
  String get expiry_policy_description =>
      'Quy định hết hạn theo từng loại tiền.';

  @override
  String get bonus_expiry_policy_summary =>
      'Phần nhận từ ngày 1–14 hết hạn vào ngày 15 tháng sau; phần nhận từ ngày 15 đến cuối tháng hết hạn lúc 00:00 (KST) ngày 15 của tháng kế tiếp nữa.';

  @override
  String get error_ad_device_account_restricted_message =>
      'Quyền truy cập quảng cáo của tài khoản này trên thiết bị này tạm thời bị hạn chế.';

  @override
  String get profile_photo_change => 'Thay đổi ảnh hồ sơ';

  @override
  String purchase_reward_blue_estimate(String amount) {
    return 'Blue Check dự kiến $amount';
  }

  @override
  String get wallet_blue_purchase_bonus => 'Thưởng mua hàng Blue Check';

  @override
  String get shortform_playback_consent_title =>
      'Phân tích lượt xem video ngắn (tùy chọn)';

  @override
  String get shortform_playback_consent_description =>
      'PICNIC liên kết lượt hiển thị quảng cáo video ngắn nội bộ và thời gian phát thực tế với tài khoản của bạn để thống kê lượt xem theo nghệ sĩ, cộng đồng người hâm mộ và khu vực. Lựa chọn này chỉ áp dụng cho tài khoản này trên thiết bị này cho đến khi khởi động lại ứng dụng hoặc sau 24 giờ, tùy thời điểm nào đến trước. Tắt sẽ ngừng thu thập dữ liệu tiếp theo. Phần thưởng quảng cáo không bị ảnh hưởng.';

  @override
  String get shortform_playback_consent_error =>
      'Không thể lưu cài đặt. Tính năng phân tích đang tắt và vẫn tắt sau khi khởi động lại ứng dụng. Vui lòng thử lại.';
}
