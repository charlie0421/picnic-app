// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get blue_check_title => 'Blue Check';

  @override
  String get blue_check_phone_status => 'Phone verification';

  @override
  String get blue_check_phone_complete => 'Verified';

  @override
  String get blue_check_phone_incomplete => 'Not verified';

  @override
  String get blue_check_bonus_status => 'Purchase bonus';

  @override
  String get blue_check_bonus_eligible => 'Eligible';

  @override
  String get blue_check_bonus_ineligible => 'Not eligible';

  @override
  String get blue_check_bonus_setup_needed => 'Profile setup needed';

  @override
  String get blue_check_start_verification => 'Verify phone';

  @override
  String get blue_check_enter_profile => 'Enter profile details';

  @override
  String get blue_check_verified => 'Phone verified';

  @override
  String get blue_check_benefit_setup =>
      'Complete the missing profile information for benefits. Your verified badge is separate from benefit eligibility.';

  @override
  String get blue_check_privacy =>
      'We use your phone number to send a verification SMS and prevent abuse.';

  @override
  String get blue_check_region => 'Country / region';

  @override
  String get blue_check_phone => 'Phone number';

  @override
  String get blue_check_code => 'Verification code (4–10 digits)';

  @override
  String get blue_check_send => 'Send code';

  @override
  String get blue_check_confirm => 'Verify code';

  @override
  String get blue_check_resend => 'Resend code';

  @override
  String get blue_check_restart => 'Start again / change number';

  @override
  String get blue_check_save => 'Save profile information';

  @override
  String blue_check_expires(int seconds) {
    return 'Code expires in ${seconds}s';
  }

  @override
  String blue_check_wait(int seconds) {
    return 'You can restart or resend in ${seconds}s';
  }

  @override
  String get blue_check_error_input => 'Check your entries and try again.';

  @override
  String get blue_check_error_region => 'Select a supported country or region.';

  @override
  String get blue_check_error_network =>
      'Your network could not be verified. Check your connection and try again.';

  @override
  String get blue_check_error_disabled =>
      'Phone verification is currently unavailable. Try again later.';

  @override
  String get blue_check_error_conflict =>
      'This request conflicts with an earlier request. Restart after the waiting period.';

  @override
  String get blue_check_error_pending =>
      'Your SMS request is processing. Try again to check the same request.';

  @override
  String get blue_check_error_expired =>
      'This code has expired. Restart to request a new code.';

  @override
  String get blue_check_error_code =>
      'That code is incorrect. Check the SMS and try again.';

  @override
  String get blue_check_error_limited =>
      'Too many attempts. Wait before trying again.';

  @override
  String get blue_check_error_phone_in_use =>
      'This number is already verified. Please use a different phone number.';

  @override
  String get blue_check_change_number => 'Verify with another number';

  @override
  String get blue_check_error_unavailable =>
      'We could not confirm the result. Retry the same request, or restart after the waiting period.';

  @override
  String get achieve => 'Achieved';

  @override
  String get ads_available_time => 'Next available time to watch ads';

  @override
  String get anonymous => 'Anonymous';

  @override
  String get anonymous_mode => 'Anonymous Mode';

  @override
  String get block_user_label => 'Blocking users';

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
  String get common_retry_label => 'Try again';

  @override
  String get common_success => 'Success';

  @override
  String get common_text_no_data => 'No data is available.';

  @override
  String get common_text_no_search_result => 'No search results found.';

  @override
  String get common_text_search_error => 'An error occurred during the search.';

  @override
  String get common_text_search_recent_label => 'Recent searches';

  @override
  String get common_text_search_result_label => 'Search results';

  @override
  String get goonghap_activities_title => 'Suggested activities';

  @override
  String get goonghap_artist_no_birthdate =>
      'This artist\'s birth date is not available for goonghap.';

  @override
  String get goonghap_agree_checkbox =>
      'I agree to store my gender and birthday information in my profile.';

  @override
  String get goonghap_analyze_start => 'Start Goong-Hap analysis';

  @override
  String get goonghap_analyzing => 'Analyzing Goong-Hap.';

  @override
  String get goonghap_analyzing_prepare => 'Preparing';

  @override
  String get goonghap_birthday => 'Date of birth';

  @override
  String get goonghap_birthtime => 'Birth time';

  @override
  String get goonghap_couple_style => 'Couple styles';

  @override
  String get goonghap_duplicate_data_title =>
      'Goong-Hap data that already exists';

  @override
  String get goonghap_gender => 'Gender';

  @override
  String get goonghap_gender_female => 'Female';

  @override
  String get goonghap_gender_male => 'Male';

  @override
  String get goonghap_idol_style => 'Idol Styles';

  @override
  String get goonghap_new => 'View New Goong-Hap';

  @override
  String get goonghap_page_title => 'Goong-Hap';

  @override
  String get goonghap_purchase_confirm_message =>
      'Use 100 Star Candy to check Goong-Hap results.';

  @override
  String get goonghap_remain_star_candy => 'Remaining Star Candy';

  @override
  String get goonghap_result_not_found => 'It\'s not Goong-Hap 😔.';

  @override
  String get goonghap_share_hashtag => '#Picnic #피크닠 #아이돌궁합 #Goonghap #피크닠궁합';

  @override
  String goonghap_share_message(String artistName) {
    return 'What percentage is my shining chemistry Goong-Hap with $artistName? My heart is racing!';
  }

  @override
  String get goonghap_snackbar_error => 'An error occurred.';

  @override
  String get goonghap_snackbar_need_gender => 'Please select a gender.';

  @override
  String get goonghap_snackbar_start => 'Start analyzing Goong-Hap.';

  @override
  String get goonghap_style_title => 'Goong-Hap styles';

  @override
  String get goonghap_time_slot1 => 'Hour of the Rat|(23:00-01:00)|🐀';

  @override
  String get goonghap_time_slot10 => 'Hour of the Rooster|(17:00-19:00)|🐔';

  @override
  String get goonghap_time_slot11 => 'Hour of the Dog|(19:00-21:00)|🐕';

  @override
  String get goonghap_time_slot12 => 'Hour of the Boar|(21:00-23:00)|🐖';

  @override
  String get goonghap_time_slot2 => 'Hour of the Ox|(01:00-03:00)|🐂';

  @override
  String get goonghap_time_slot3 => 'Hour of the Tiger|(03:00-05:00)|🐅';

  @override
  String get goonghap_time_slot4 => 'Hour of the Rabbit|(05:00-07:00)|🐇';

  @override
  String get goonghap_time_slot5 => 'Hour of the Dragon|(07:00-09:00)|🐉';

  @override
  String get goonghap_time_slot6 => 'Hour of the Snake|(09:00-11:00)|🐍';

  @override
  String get goonghap_time_slot7 => 'Hour of the Horse|(11:00-13:00)|🐎';

  @override
  String get goonghap_time_slot8 => 'Hour of the Sheep|(13:00-15:00)|🐑';

  @override
  String get goonghap_time_slot9 => 'Hour of the Monkey|(15:00-17:00)|🐒';

  @override
  String get goonghap_tips_title => 'Goong-Hap tips';

  @override
  String get goonghap_user_style => 'User Styles';

  @override
  String get goonghap_waiting_message => 'Please wait a moment.';

  @override
  String get goonghap_warning_exit =>
      'If you leave the screen, you\'ll need to do the analysis again.';

  @override
  String get dialog_button_cancel => 'Cancel';

  @override
  String get dialog_button_ok => 'Confirm';

  @override
  String get dialog_caution => '🚫 Caution 🚫';

  @override
  String get dialog_content_ads_exhausted =>
      'All ads have been exhausted. Please try again next time.';

  @override
  String get dialog_content_login_required => 'Login required';

  @override
  String get dialog_message_can_resignup =>
      'When you can rejoin if you cancel your membership now?';

  @override
  String get dialog_message_purchase_failed =>
      'There was an error with your purchase, please try again later.';

  @override
  String get dialog_message_purchase_success =>
      'Your purchase has been successfully completed.';

  @override
  String get dialog_title_ads_exhausted => 'Exhausted all ads';

  @override
  String get dialog_title_vote_fail => 'Voting Failed';

  @override
  String get dialog_will_delete_star_candy => 'Star Candies to be deleted';

  @override
  String get dialog_withdraw_message =>
      'If you cancel your membership, your star candy and account information on Picnic will be deleted immediately, and your existing information and data will not be restored when you rejoin.';

  @override
  String get dialog_withdraw_title => 'Are you sure you want to leave?';

  @override
  String get error_action_failed =>
      'An error occurred while performing the operation.';

  @override
  String get error_content_parse =>
      'An error occurred while parsing the content.';

  @override
  String get error_invalid_data => 'Invalid data.';

  @override
  String get error_network_connection => 'Check your network connection.';

  @override
  String get error_request_timeout => 'The request timed out.';

  @override
  String get error_title => 'Errors';

  @override
  String get error_unknown => 'An unknown error occurred.';

  @override
  String get faq_category_all => 'All';

  @override
  String get fortune_advice => 'Advice';

  @override
  String get fortune_button_title => 'My Artist\'s Fortune teller';

  @override
  String get fortune_career => 'Business fortunes';

  @override
  String get fortune_health => 'Health fortunes';

  @override
  String get fortune_honor => 'Honor';

  @override
  String get fortune_lack_of_star_candy_message =>
      'Reward Star Candies cannot be used here. 😥';

  @override
  String get fortune_lack_of_star_candy_title =>
      'You don\'t have enough Star Candy. Moving to the shop screen.';

  @override
  String get fortune_lucky_color => 'Lucky colors';

  @override
  String get fortune_lucky_days => 'Lucky days of the week';

  @override
  String get fortune_lucky_keyword => 'Lucky keywords';

  @override
  String get fortune_lucky_number => 'Lucky numbers';

  @override
  String get fortune_money => 'Fortune Telling';

  @override
  String get fortune_month1 => 'Fortune for January';

  @override
  String get fortune_month10 => 'Fortune for October';

  @override
  String get fortune_month11 => 'Fortune for November';

  @override
  String get fortune_month12 => 'Fortune for December';

  @override
  String get fortune_month2 => 'Fortune for February';

  @override
  String get fortune_month3 => 'Fortune for March';

  @override
  String get fortune_month4 => 'Fortune for April';

  @override
  String get fortune_month5 => 'Fortune for May';

  @override
  String get fortune_month6 => 'Fortune for June';

  @override
  String get fortune_month7 => 'Fortune for July';

  @override
  String get fortune_month8 => 'Fortune for August';

  @override
  String get fortune_month9 => 'Fortune for September';

  @override
  String get fortune_monthly => 'Monthly Fortune';

  @override
  String get fortune_relationship => 'Interpersonal';

  @override
  String get fortune_total_title => 'Comprehensive Fortune';

  @override
  String get fortune_with_me => 'Goong-Hap with me';

  @override
  String get hint_library_add => 'Album name';

  @override
  String get hint_nickname_input => 'Please enter a nickname.';

  @override
  String get image_save_success => 'The image has been saved.';

  @override
  String get label_ads_exceeded =>
      'You have exceeded the number of times you can watch ads for this button.';

  @override
  String get label_ads_get_star_candy => 'Get Star Candy from Ads';

  @override
  String get label_ads_get_cotton_candy => 'Get Cotton Candy from Ads';

  @override
  String free_charge_ads_reward(String reward) {
    return '+Cotton Candy $reward earned';
  }

  @override
  String label_ads_limits(int hourly, int daily) {
    return '$hourly per hour, $daily per day';
  }

  @override
  String label_ads_limit_reached_hourly(int used, int limit) {
    return 'Hourly limit reached ($used/$limit)';
  }

  @override
  String label_ads_limit_reached_daily(int used, int limit) {
    return 'Daily limit reached ($used/$limit)';
  }

  @override
  String get label_ads_load_fail => 'Failed to load ad. Please try again.';

  @override
  String get label_ads_temporarily_unavailable =>
      'This ad is temporarily unavailable. Please try another ad.';

  @override
  String get label_ads_sdk_init_fail =>
      'SDK initialization failed. Please try again.';

  @override
  String get label_ads_show_fail => 'Failed to show ad. Please try again.';

  @override
  String get label_agreement_privacy =>
      'Consent to the collection and use of personal information';

  @override
  String get label_agreement_terms => 'Accept the Terms of Use';

  @override
  String get label_album_add => 'Add a new album';

  @override
  String get label_article_comment_empty => 'Be the first to comment!';

  @override
  String get label_asia_recommendation => 'Asia Pick';

  @override
  String get label_bonus => 'Bonuses';

  @override
  String get label_button_agreement => 'Accept';

  @override
  String get label_button_close => 'Close';

  @override
  String get label_button_recharge => 'Charging';

  @override
  String get label_button_view_policy => 'View Policy';

  @override
  String get label_button_vote => 'Vote';

  @override
  String get label_celeb_gallery => 'Artist Gallery';

  @override
  String get label_celeb_recommend => 'Artist recommendations';

  @override
  String get label_checkbox_entire_use => 'Full Use';

  @override
  String get label_draw_image => 'Chance to win a random image';

  @override
  String get label_dropdown_oldest => 'Oldest';

  @override
  String get label_dropdown_recent => 'Newest';

  @override
  String get label_global_recommendation => 'Global Pick';

  @override
  String get label_hint_comment => 'Leave a comment.';

  @override
  String get label_home_current_vote => 'Current Vote';

  @override
  String get label_input_input => 'Input';

  @override
  String get label_korean_recommendation => 'Korean Pick';

  @override
  String get label_last_provider => 'Recent';

  @override
  String get label_library_save => 'Save the library';

  @override
  String get label_library_tab_ai_photo => 'AI Photos';

  @override
  String get label_library_tab_library => 'Libraries';

  @override
  String get label_library_tab_pic => 'PIC';

  @override
  String get label_loading_ads => 'Loading ad';

  @override
  String get label_mission_get_star_candy => 'Get Star Candy from Missions';

  @override
  String get label_mission_get_bonus_star_candy =>
      'Get Bonus Star Candy from Missions';

  @override
  String free_charge_mission_reward(String reward) {
    return '+Bonus Star Candy $reward earned';
  }

  @override
  String get label_mission_short => 'Mission';

  @override
  String get label_moveto_celeb_gallery => 'Go to the Artist Gallery';

  @override
  String get label_mypage_faq => 'FAQ';

  @override
  String get label_mypage_logout => 'Log out';

  @override
  String get label_mypage_my_artist => 'My Artists';

  @override
  String get label_mypage_no_artist => 'No Artist';

  @override
  String get label_mypage_notice => 'Notice';

  @override
  String get label_mypage_notifications => 'Notification Box';

  @override
  String get label_mypage_picnic_id => 'Picnic ID';

  @override
  String get label_mypage_privacy_policy => 'Privacy Policy';

  @override
  String get label_mypage_setting => 'Settings';

  @override
  String get label_mypage_should_login => 'Please sign in';

  @override
  String get label_mypage_terms_of_use => 'Terms of Use';

  @override
  String get label_mypage_vote_history => 'StarCandy Voting History';

  @override
  String get label_mypage_withdrawal => 'Withdrawal';

  @override
  String get label_no_celeb => 'You don\'t have any artists bookmarked yet!';

  @override
  String get label_pic_chart => 'Pic Chart';

  @override
  String get label_pic_pic_save_gallery => 'Save to Gallery';

  @override
  String get label_read_more_comment => 'More comments';

  @override
  String get label_reply => 'Replying to a reply';

  @override
  String get label_retry => 'Retry';

  @override
  String get label_setting_alarm => 'Notifications';

  @override
  String get label_setting_appinfo => 'App info';

  @override
  String get label_setting_current_version => 'Current version';

  @override
  String get label_setting_event_alarm => 'Event notifications';

  @override
  String get label_setting_event_alarm_desc => 'Events and happenings.';

  @override
  String get label_setting_language => 'Language settings';

  @override
  String get label_setting_push_alarm => 'Push notifications';

  @override
  String get label_setting_recent_version => 'Latest version';

  @override
  String get label_setting_recent_version_up_to_date => 'Latest version';

  @override
  String get label_setting_remove_cache => 'Delete cache memory';

  @override
  String get label_setting_storage => 'Manage storage';

  @override
  String get label_star_candy_pouch => 'Star Candy Pouch';

  @override
  String get label_tabbar_vote_active => 'In Progress';

  @override
  String get label_tabbar_vote_end => 'Closed';

  @override
  String label_time_ago_day(int day) {
    return '$day days ago';
  }

  @override
  String label_time_ago_hour(int hour) {
    return '$hour hours ago';
  }

  @override
  String get label_time_ago_right_now => 'Just a moment ago';

  @override
  String get label_title_report => 'Make a report';

  @override
  String get label_unlimited_rewards => 'Unlimited rewards';

  @override
  String get label_vote_end => 'Close the poll';

  @override
  String get label_vote_reward_list => 'Rewards list';

  @override
  String get label_vote_screen_title => 'Voting';

  @override
  String get label_vote_upcoming => 'Until voting begins';

  @override
  String get label_watch_ads_short => 'Watch';

  @override
  String get lable_my_celeb => 'My Artists';

  @override
  String get message_error_occurred => 'An error occurred.';

  @override
  String get message_noitem_vote_active =>
      'There are currently no active polls.';

  @override
  String get message_noitem_vote_end => 'There are currently no closed polls.';

  @override
  String get message_noitem_vote_upcoming =>
      'There are currently no upcoming polls.';

  @override
  String get message_pic_pic_save_fail => 'Saving the image failed.';

  @override
  String get message_pic_pic_save_success => 'The image has been saved.';

  @override
  String get message_store_products_load_failed =>
      'Couldn\'t load the store products. Please try again later.';

  @override
  String get message_vote_is_ended => 'Poll closed';

  @override
  String get message_vote_is_upcoming => 'This is an upcoming vote.';

  @override
  String get my_info => 'My Information';

  @override
  String get mypage_setting => 'Settings';

  @override
  String get nav_media => 'Media';

  @override
  String get nickname_validation_error =>
      '20 characters or less, excluding special characters.';

  @override
  String get page_title_mypage => 'My Page';

  @override
  String get page_title_post_write => 'Create a post';

  @override
  String get page_title_vote_detail => 'Vote';

  @override
  String get popup_label_delete => 'Delete';

  @override
  String get post_anonymous => 'Anonymous posting';

  @override
  String get post_board_already_exist => 'A board that already exists.';

  @override
  String get post_board_create_request_complete =>
      'Your request to open a board is complete.';

  @override
  String get post_board_create_request_condition =>
      '*Only one minor board can be applied per ID.';

  @override
  String get post_board_request_label => 'Open requests';

  @override
  String get post_comment_action_translate => 'Translation';

  @override
  String get post_comment_content_more => 'More';

  @override
  String get post_comment_delete_confirm =>
      'Are you sure you want to delete the comment?';

  @override
  String get post_comment_delete_fail => 'Comment deletion failed.';

  @override
  String get post_comment_deleted_comment => 'This is a deleted comment.';

  @override
  String get post_comment_like_processing_fail => 'Failed to process like.';

  @override
  String get post_comment_loading_fail => 'Comment failed to load.';

  @override
  String get post_comment_register_fail => 'Comment registration failed.';

  @override
  String get post_comment_registered_comment =>
      'Your comment has been registered.';

  @override
  String get post_comment_reported_comment => 'This is a reported comment.';

  @override
  String get post_comment_translate_fail => 'The translation failed.';

  @override
  String get post_comment_translated => 'Translated';

  @override
  String get post_comment_write_label => 'Write a comment';

  @override
  String get post_content_placeholder => 'Please enter something.';

  @override
  String get post_delete_scrap_confirm => 'Do you want to delete the scrap?';

  @override
  String get post_delete_scrap_title => 'Delete a scrap';

  @override
  String get post_flagged => 'Contains inappropriate content';

  @override
  String get post_go_to_boards => 'Go to the board';

  @override
  String get post_header_publish => 'Publishing';

  @override
  String get post_header_temporary_save => 'Drafts';

  @override
  String get post_hint_title => 'Please enter a title.';

  @override
  String get post_hyperlink => 'Hyperlinks';

  @override
  String get post_insert_link => 'Inserting links';

  @override
  String get post_minor_board_condition =>
      'Please enter a description of at least 5 characters and no more than 20 characters.';

  @override
  String get post_minor_board_description =>
      'Minor bulletin board descriptions';

  @override
  String get post_minor_board_description_input =>
      'Please enter a description for your minor board.';

  @override
  String get post_minor_board_name => 'Minor board name';

  @override
  String get post_minor_board_name_input =>
      'Please enter a name for your minor board.';

  @override
  String get post_my_compatibilities => 'My Goong-Hap';

  @override
  String get post_my_written_post => 'Posts I\'ve written';

  @override
  String get post_my_written_reply => 'Comments I wrote';

  @override
  String get post_my_written_scrap => 'My Scraps';

  @override
  String get post_no_comment => 'No comments.';

  @override
  String get post_not_found => 'No posts were found.';

  @override
  String get post_deleted_title => 'Deleted Post';

  @override
  String get post_deleted_desc => 'This post has been deleted by the author.';

  @override
  String get post_report_fail => 'The report failed.';

  @override
  String get post_report_label => 'Make a report';

  @override
  String get post_report_other_input => 'Please enter any other reason.';

  @override
  String get post_report_reason_1 => 'Unsavory posts';

  @override
  String get post_report_reason_2 => 'Sexist, racist posts';

  @override
  String get post_report_reason_3 => 'Posts containing offensive profanity';

  @override
  String get post_report_reason_4 => 'Advertising/Promotional Posts';

  @override
  String get post_report_reason_5 => 'Other';

  @override
  String get post_report_reason_input =>
      'Please select a reason for your report.';

  @override
  String get post_report_reason_label => 'Reasons for reporting';

  @override
  String get post_report_success => 'The report is complete.';

  @override
  String get post_title_placeholder => 'Please enter a title.';

  @override
  String get post_youtube_link => 'YouTube link';

  @override
  String get purchase_confirm_button => 'Purchase';

  @override
  String get purchase_confirm_message =>
      'Would you like to purchase the following item?';

  @override
  String get purchase_confirm_title => 'Purchase Confirmation';

  @override
  String get previousTransactionPendingError =>
      'Your previous payment is still being processed by the Store. Please try again shortly.';

  @override
  String get purchase_in_progress_message =>
      'Purchase is in progress. Please wait a moment.';

  @override
  String get purchase_initializing_message =>
      'Initializing. Please try again in a moment.';

  @override
  String get purchase_cancelled_message => 'Purchase has been cancelled.';

  @override
  String get purchase_payment_amount => 'Payment Amount';

  @override
  String get purchase_web_message =>
      'This is the payment window for those who can\'t pay with the app.\n Please copy the random ID in advance.\n After copying it, click the button below to proceed with the payment.';

  @override
  String get qna_content => 'Content';

  @override
  String get qna_create_page_title => 'Create Inquiry';

  @override
  String get qna_no_inquiries => 'No inquiry history';

  @override
  String get qna_status_closed => 'Closed';

  @override
  String get qna_status_open => 'Open';

  @override
  String get qna_submit_button => 'Submit Inquiry';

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
  String get text_community_board_search => 'Searching the Artist Board';

  @override
  String get text_community_post_search => 'Search';

  @override
  String get text_copied => 'Copied.';

  @override
  String get ban_support_instruction =>
      'Please copy the logs below and contact support.';

  @override
  String get action_copy => 'Copy';

  @override
  String get text_draw_image =>
      'Confirmed ownership of 1 image from the entire gallery.';

  @override
  String get text_hint_search => 'Search for artists';

  @override
  String get text_moveto_celeb_gallery =>
      'Navigate to the selected artist\'s home.';

  @override
  String get text_need_recharge => 'Requires charging.';

  @override
  String get text_no_search_result => 'No search results.';

  @override
  String get text_purchase_vat_included => '*Price includes VAT.';

  @override
  String get text_vote_complete => 'Voting complete';

  @override
  String text_vote_gap_behind_leader(String gap) {
    return '$gap votes behind #1';
  }

  @override
  String text_vote_rank(int rank) {
    return 'Rank $rank';
  }

  @override
  String get text_vote_rank_in_reward => 'Rank in Rewards';

  @override
  String get text_vote_where_is_my_bias => 'Where\'s My Favorite?';

  @override
  String get title_dialog_library_add => 'Add a new album';

  @override
  String get title_select_language => 'Select a language';

  @override
  String get toast_bookmark_added => 'Added to bookmarks.';

  @override
  String get toast_bookmark_removed => 'Removed from bookmarks.';

  @override
  String get toast_max_five_celeb =>
      'You can add up to five of your own artists.';

  @override
  String get update_button => 'Update';

  @override
  String get update_cannot_open_appstore => 'I can\'t open the app store.';

  @override
  String get update_required_title => 'An update is required.';

  @override
  String get views => 'Views';

  @override
  String get vote_item_request_can_apply => 'Can apply';

  @override
  String get vote_item_request_search_artist => 'Search Artist';

  @override
  String get vote_item_request_status => 'Request status';

  @override
  String get vote_item_request_status_approved => 'Approved';

  @override
  String get vote_item_request_status_pending => 'Pending';

  @override
  String get vote_item_request_status_rejected => 'Rejected';

  @override
  String get vote_item_request_submit => 'Submit';

  @override
  String get vote_item_request_title => 'Vote Artist Request';

  @override
  String get vote_share_message => 'Voted!';

  @override
  String get vote_completed_message => 'I voted!';

  @override
  String get voting_share_benefit_text =>
      'Get 1 bonus star candy for every 100 votes!';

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
  String get ban_title => 'Device Suspended';

  @override
  String get ban_message =>
      'This device has been temporarily suspended due to policy violations.';

  @override
  String get ban_contact =>
      'If you believe this is a mistake, please contact customer support.';

  @override
  String get goonghap_empty_state_title => 'No Goong-Hap information';

  @override
  String get goonghap_empty_state_subtitle => 'Create your first Goong-Hap!';

  @override
  String get goonghap_login_required_title => 'Login required';

  @override
  String get goonghap_login_required_subtitle =>
      'Please log in to see your Goong-Hap results';

  @override
  String get goonghap_login_button => 'Log in';

  @override
  String get network_error_title => 'Network Error';

  @override
  String get network_error_message => 'Please check your internet connection.';

  @override
  String get notice_pinned => 'Pinned';

  @override
  String get title_dialog_error => 'Error';

  @override
  String get vote_item_request_waiting => 'Waiting';

  @override
  String get capture_failed => 'Capture failed';

  @override
  String get qna_submit_success =>
      'Your inquiry has been successfully submitted';

  @override
  String get qna_list_title => 'My Inquiries';

  @override
  String get starCandy100 => '100 Star Candy';

  @override
  String get starCandy200 => '200 Star Candy';

  @override
  String get starCandy600 => '600 Star Candy';

  @override
  String get starCandy1000 => '1,000 Star Candy';

  @override
  String get starCandy2000 => '2,000 Star Candy';

  @override
  String get starCandy3000 => '3,000 Star Candy';

  @override
  String get starCandy4000 => '4,000 Star Candy';

  @override
  String get starCandy5000 => '5,000 Star Candy';

  @override
  String get update_required_message => 'App update required';

  @override
  String get vote_item_request_no_search_results => 'No search results';

  @override
  String get jma_voting_my_star_candy => 'My Star Candy';

  @override
  String get jma_voting_usable_jma_votes => 'Available JMA Votes';

  @override
  String get jma_voting_use_all => 'Use All';

  @override
  String get jma_voting_input_amount =>
      'Please enter the amount of Star Candy.';

  @override
  String get jma_voting_daily_limit_error =>
      'You can vote up to 5 times per day.';

  @override
  String get jma_voting_exchange_failed =>
      'An error occurred while exchanging Star Candy. Please try again.';

  @override
  String get jma_voting_daily_limit_title => 'Voting Limit';

  @override
  String get jma_voting_exchange_failed_title => 'Exchange Failed';

  @override
  String get expiring_bonus_candy_guide => 'Expiring Candy Guide';

  @override
  String get qna_form_title_hint =>
      'Please enter a title of at least 5 characters.';

  @override
  String get qna_form_content_hint =>
      'Please enter content of at least 10 characters.';

  @override
  String get qna_attach_media => 'Attach Photo/Video';

  @override
  String file_too_large_message(String fileName, int maxSize) {
    return '$fileName exceeds the ${maxSize}MB size limit.';
  }

  @override
  String get qna_submit_fail => 'Failed to submit inquiry';

  @override
  String qna_file_size_limit_notice(int maxSize) {
    return 'You can attach files up to ${maxSize}MB.';
  }

  @override
  String get qna_cannot_send_message_closed =>
      'This inquiry has been closed and you can no longer send messages.';

  @override
  String get qna_message_sent_success => 'Message sent successfully.';

  @override
  String get qna_message_sent_fail => 'Failed to send message';

  @override
  String get qna_no_answer_yet => 'No answer yet';

  @override
  String get qna_add_media_tooltip => 'Add Media';

  @override
  String get qna_load_fail_title => 'Failed to load inquiries';

  @override
  String get qna_category_label => 'Category';

  @override
  String get qna_category_required => 'Please select a category';

  @override
  String get qna_message_hint => 'Enter message';

  @override
  String get label_my_vote_history => 'My Vote History';

  @override
  String get bonus_candy_example_2_expire =>
      '__THE_MONTH_AFTER_NEXT__ 15th 00:00(KST)';

  @override
  String get bonus_candy_example_earn_date => 'Earn Date';

  @override
  String get vote_item_request_status_unknown => 'Unknown';

  @override
  String get bonus_candy_expiration_policy_load_fail =>
      'Failed to load expiring bonus information.';

  @override
  String get bonus_candy_example_1_expire => '__NEXT_MONTH__ 15th 00:00(KST)';

  @override
  String get vote_item_request_status_in_progress => 'In Progress';

  @override
  String get bonus_candy_policy_2 =>
      '- Candy is spent in order of the nearest expiration date. (Cotton Candy -> Bonus Star Candy -> Star Candy)';

  @override
  String goonghap_purchase_message(String artistName) {
    return 'Want to know the Goong-Hap score between me and $artistName?';
  }

  @override
  String get label_mypage_charge_history => 'Charges (Admin)';

  @override
  String get goonghap_time_slot_unknown => 'Don\'t know';

  @override
  String get label_popup_hide_7days => 'Don\'t view for 7 days';

  @override
  String get expiring_soon_bonus_candy => 'Expiring Bonus Star Candy';

  @override
  String get bonus_candy_expiration_policy_earn_period => 'Earn Period';

  @override
  String get message_setting_remove_cache =>
      'Cache memory deletion is complete.';

  @override
  String get error_loading_more_comments =>
      'There was an error loading the comment.';

  @override
  String get purchase_timeout_message =>
      'Purchase processing is taking too long.\nPlease try again later.';

  @override
  String get purchase_payment_accepted_message =>
      'Your payment has been received. Your Star Candy will be credited automatically once processing finishes.\nPlease do not pay again.';

  @override
  String get purchase_payment_unconfirmed_message =>
      'Your payment has not been confirmed yet. You may not have completed the payment on the store\'s payment screen.\nIf you have already paid, your Star Candy will be credited automatically once processing finishes — please do not pay again.';

  @override
  String get purchase_payment_pending_message =>
      'Your payment is still being completed. If you chose a slow payment method such as cash or a bank transfer, please finish paying at the store or bank.\nYour Star Candy will be credited automatically once the payment goes through — please do not pay again.';

  @override
  String get label_tabbar_vote_upcoming => 'Upcoming';

  @override
  String get bonus_candy_example_1_earn => '__MONTH__ 10th 14:00(KST)';

  @override
  String get error_receipt_verification_failed =>
      'Receipt verification failed.';

  @override
  String get vote_item_request_status_cancelled => 'Cancelled';

  @override
  String get post_write_board_post => 'Create a post';

  @override
  String get bonus_candy_policy_3 =>
      '- Expired candy cannot be restored, so please use it within the period.';

  @override
  String get message_update_nickname_fail =>
      'Nickname change failed.\nPlease select a different nickname.';

  @override
  String get bonus_candy_expiration_time_title => 'Expiration Time';

  @override
  String get post_comment_action_show_translation => 'View translations';

  @override
  String get fortune_lucky_direction => 'Direction of Fortune';

  @override
  String get error_message_login_failed => 'An error occurred during login.';

  @override
  String get dialog_withdraw_button_ok => 'Unsubscribing';

  @override
  String get goonghap_birthtime_subtitle => '(Optional)';

  @override
  String get title_dialog_success => 'Success';

  @override
  String get bonus_candy_policy_title => 'Picnic! Candy Policy';

  @override
  String get bonus_candy_example_expiration_date => 'Expiration Date';

  @override
  String get label_tab_free_charge_station => 'Free charging stations';

  @override
  String get error_user_not_authenticated =>
      'You need to sign in. Please log in again.';

  @override
  String get text_dialog_vote_amount_should_not_zero =>
      'The number of votes cannot be zero.';

  @override
  String get message_agreement_success =>
      'Acceptance of the terms is complete.';

  @override
  String get bonus_candy_earn_period_1_to_14 => '1st 00:00:00 ~ 14th 23:59:59';

  @override
  String get goonghap_snackbar_need_birthday =>
      'Please enter your date of birth.';

  @override
  String update_recommend_text(String version) {
    return 'A new version ($version) is available.';
  }

  @override
  String get error_product_not_found =>
      'We couldn\'t find the purchased product.';

  @override
  String get label_popup_close => 'Close';

  @override
  String get jma_voting_info_text =>
      '-Bonus star candy can be used for JMA voting up to 5 times a day.\n-The required star candy is automatically converted. (30 Star Candy = 1 JMA Vote)\n-Participation in the vote will automatically enter you into the Jakarta concert.';

  @override
  String get vote_item_request_search_artist_hint =>
      'Search for artist or group';

  @override
  String get bonus_candy_expiration_month_after_next =>
      'Month after next 15th 00:00:00';

  @override
  String get post_comment_action_show_original => 'View full text';

  @override
  String get goonghap_snackbar_need_profile_save_agree =>
      'Give your consent to save your profile.';

  @override
  String get qna_content_min_length =>
      'Inquiry content must be at least 10 characters';

  @override
  String get post_ask_go_to_temporary_save_list =>
      'Want to go to the Drafts list?';

  @override
  String get label_pic_pic_synthesizing_image => 'Compositing an image...';

  @override
  String get label_tab_buy_star_candy => 'Buy star candy';

  @override
  String jma_voting_max_votes_exceeded(int maxVotes) {
    return 'The current maximum possible votes is $maxVotes.';
  }

  @override
  String jma_voting_daily_limit_remaining(int remaining, int max) {
    return 'Today\'s remaining bonus votes: $remaining times (max $max times)';
  }

  @override
  String get post_temporary_save_complete => 'Draft complete.';

  @override
  String get bonus_candy_example_title => 'Example';

  @override
  String get label_pic_pic_initializing_camera => 'Initializing camera...';

  @override
  String get post_write_post_recommend_write => 'Please create a post.';

  @override
  String get jma_voting_daily_limit_exhausted =>
      'You have used all bonus votes for today.';

  @override
  String get bonus_candy_policy_1 =>
      '- Bonus Star Candy and Cotton Candy have expiration dates.';

  @override
  String get goonghap_perfect_score_exists_title =>
      'Already Winning Matches Data';

  @override
  String get goonghap_duplicate_data_message =>
      'Goong-Hap data with the same conditions already exists.';

  @override
  String label_time_ago_minute(int minute) {
    return '$minute minutes ago';
  }

  @override
  String update_required_text(String version) {
    return 'You need to update to a new version ($version).';
  }

  @override
  String jma_voting_star_candy_shortage(int shortage) {
    return 'You need $shortage more star candies.';
  }

  @override
  String get bonus_candy_earn_period_15_to_end =>
      '15th 00:00:00 ~ end of month 23:59:59';

  @override
  String get error_message_withdrawal => 'A member who has unsubscribed.';

  @override
  String text_achievement(int count) {
    return '🎉 You\'ve reached $count goals so far! 🎉';
  }

  @override
  String get withdrawal_success =>
      'The unsubscribe was processed successfully.';

  @override
  String get withdrawal_failed =>
      'Account deletion failed. Please try again in a moment.';

  @override
  String get vote_item_request_already_applied_artist =>
      'You have already applied for this artist.';

  @override
  String get bonus_candy_expiration_policy_expiration_date => 'Expiration Date';

  @override
  String get bonus_candy_example_2_earn => '__MONTH__ 20th 14:00(KST)';

  @override
  String get message_agreement_fail => 'Terms agreement required';

  @override
  String get vote_item_request_button => 'Recommend Candidate';

  @override
  String get bonus_candy_expiration_next_month => 'Next month 15th 00:00:00';

  @override
  String get error_delete_post => 'An error occurred while deleting the post.';

  @override
  String get qna_title_min_length => 'Title must be at least 5 characters';

  @override
  String get message_update_nickname_success =>
      'Your nickname has been successfully changed.';

  @override
  String get goonghap_new_ask => 'Want to see a new Goong-Hap?';

  @override
  String post_replying_comment(String nickname) {
    return 'Replying to $nickname...';
  }

  @override
  String get button_pic_pic_save => 'Save';

  @override
  String get goonghap_perfect_score_exists =>
      'Please note that the Goong-Hap data for this condition has already earned rewards, so we are unable to award additional rewards.';

  @override
  String get post_minor_board_create_request_message_input =>
      'Enter a message requesting to open a board.';

  @override
  String get fortune_purchase_by_star_candy => 'Check with StarCandy';

  @override
  String get post_minor_board_create_request_message_condition =>
      'Please include at least 10 characters in your message requesting to open a board.';

  @override
  String get post_board_create_request_reviewing =>
      'Reviewing a request to open a board';

  @override
  String get post_minor_board_create_request_message =>
      '* Message requesting to open a board.';

  @override
  String get goonghap_purchase_confirm_title => 'Purchase with Star Candy';

  @override
  String get post_board_create_request_label => 'Request to open a board';

  @override
  String get qna_auto_close_after_14_days_notice =>
      'If there is no additional conversation for 14 days, the inquiry will be closed automatically.';

  @override
  String get qna_status_received => 'Received';

  @override
  String get qna_status_in_progress => 'In progress';

  @override
  String get qna_status_resolved => 'Resolved';

  @override
  String get ad_close_confirm_title => 'Close the ad?';

  @override
  String get ad_close_confirm_message =>
      'Closing now will not grant the bonus reward. Are you sure you want to close?';

  @override
  String get ad_more_info_button => 'More Info';

  @override
  String get ad_reward_success_message => 'Reward credited.';

  @override
  String get weekly_vote_info_title => '🎖️ Weekly Vote Guide';

  @override
  String get weekly_vote_info_body =>
      'Picnic\'s Hall of Fame Award opens every week!\n\nEach weekly winner is automatically nominated for the year-end \'Hall of Fame Award\',\n\nwith a total of 50 weekly winners selected annually.\n\n(※ Once an artist wins, they are excluded from weekly vote candidates for the rest of that year.)';

  @override
  String get weekly_vote_info_link => 'What is Weekly Vote?';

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
      'Update ready (restart required)';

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
      'A new patch has been downloaded. Tap Restart to apply it.';

  @override
  String get message_setting_patch_restart_hint_ios =>
      'A new update has been downloaded. Please close and reopen the app to apply it.';

  @override
  String get message_setting_patch_web_not_supported =>
      'Patch updates aren\'t available on web.';

  @override
  String get message_setting_patch_update_available =>
      'A new patch is available.';

  @override
  String get message_setting_patch_update_success => 'Patch update complete!';

  @override
  String get message_setting_patch_restarting => 'Restarting app...';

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
      'You\'re already on the latest patch.';

  @override
  String get message_patch_download_complete =>
      'Update ready. It will apply when you switch apps.';

  @override
  String get message_patch_applied =>
      'App has been updated to the latest version.';

  @override
  String get dialog_setting_restart_title => 'Restart app';

  @override
  String get dialog_setting_restart_body =>
      'A new update is ready. The app will restart to apply the changes.\n\nContinue?';

  @override
  String get button_restart => 'Restart';

  @override
  String get button_update => 'Update';

  @override
  String get notification_patch_update_ready_title => 'Update Ready';

  @override
  String get notification_patch_update_ready_body =>
      'Please close and reopen the app to apply the update.';

  @override
  String get notification_patch_downloaded_title => 'Update Downloaded';

  @override
  String get notification_patch_downloaded_body =>
      'Please restart the app to apply the update.';

  @override
  String label_setting_patch_number(int patchNumber) {
    return ' / Patch: $patchNumber';
  }

  @override
  String get vote_item_request_search_initial_guide =>
      'Search for an artist to request';

  @override
  String get vote_item_request_search_try_other_keyword =>
      'Try searching with different keywords';

  @override
  String get goong_hap_what_is => 'What is Goong-Hap?';

  @override
  String get goong_hap_title => 'Goong-Hap';

  @override
  String get goong_hap_subtitle => 'What\'s your destiny with your bias?';

  @override
  String get goong_hap_tradition_title => 'Korean Traditional Culture';

  @override
  String get goong_hap_tradition_desc =>
      'Goong-Hap is a traditional Korean culture that has been passed down for hundreds of years. It\'s a special way to discover the destined chemistry between two people based on their birthdates!';

  @override
  String get goong_hap_kpop_title => 'My Chemistry with K-POP Artists';

  @override
  String get goong_hap_kpop_desc =>
      'How well do you match with your favorite idol? Check out your destined Goong-Hap with your bias!';

  @override
  String get goong_hap_fun_title => 'A New Way to Enjoy Fandom';

  @override
  String get goong_hap_fun_desc =>
      'Compare and share your Goong-Hap scores with friends! Who matches best with their bias?';

  @override
  String get goong_hap_notice =>
      'Enjoy Goong-Hap results just for fun! Experience Korean traditional culture with K-POP';

  @override
  String get goong_hap_close_button => 'Close';

  @override
  String get goong_hap_zodiac_title => 'The 12 Zodiac Animals & Time';

  @override
  String get goong_hap_zodiac_desc =>
      'Birth time is important in Goong-Hap! In Korea, there\'s a tradition of dividing time into 12 animals.';

  @override
  String get goong_hap_zodiac_subtitle => '12 Zodiac Animals by Birth Time';

  @override
  String get goong_hap_zodiac_rat => '🐭 Ja-si (Rat) 23:00~01:00';

  @override
  String get goong_hap_zodiac_ox => '🐮 Chuk-si (Ox) 01:00~03:00';

  @override
  String get goong_hap_zodiac_tiger => '🐯 In-si (Tiger) 03:00~05:00';

  @override
  String get goong_hap_zodiac_rabbit => '🐰 Myo-si (Rabbit) 05:00~07:00';

  @override
  String get goong_hap_zodiac_dragon => '🐲 Jin-si (Dragon) 07:00~09:00';

  @override
  String get goong_hap_zodiac_snake => '🐍 Sa-si (Snake) 09:00~11:00';

  @override
  String get goong_hap_zodiac_horse => '🐴 O-si (Horse) 11:00~13:00';

  @override
  String get goong_hap_zodiac_sheep => '🐑 Mi-si (Sheep) 13:00~15:00';

  @override
  String get goong_hap_zodiac_monkey => '🐒 Sin-si (Monkey) 15:00~17:00';

  @override
  String get goong_hap_zodiac_rooster => '🐔 Yu-si (Rooster) 17:00~19:00';

  @override
  String get goong_hap_zodiac_dog => '🐶 Sul-si (Dog) 19:00~21:00';

  @override
  String get goong_hap_zodiac_pig => '🐷 Hae-si (Pig) 21:00~23:00';

  @override
  String get patch_update_ready_title => 'Update Ready';

  @override
  String get patch_update_ios_message =>
      'A new update has been downloaded. Please close and reopen the app to apply the update.';

  @override
  String get patch_update_android_message =>
      'A new update has been downloaded. Restart the app now to apply the update?';

  @override
  String get patch_button_later => 'Later';

  @override
  String get patch_button_restart => 'Restart';

  @override
  String get patch_button_ok => 'OK';

  @override
  String get patch_update_ios_message_detailed =>
      'A new update has been downloaded and is ready to apply. Please completely close the app and reopen it to apply the update.';

  @override
  String patch_auto_restart_countdown(int seconds) {
    return 'Auto restart in $seconds seconds...';
  }

  @override
  String get patch_ios_how_to_close_title => 'How to close the app:';

  @override
  String get patch_ios_how_to_close_step1 =>
      '1. Swipe up from the bottom of the screen';

  @override
  String get patch_ios_how_to_close_step2 =>
      '2. Find this app in the app switcher';

  @override
  String get patch_ios_how_to_close_step3 =>
      '3. Swipe up on the app to close it';

  @override
  String get patch_button_restart_now => 'Restart Now';

  @override
  String get patch_button_understood => 'Got it';

  @override
  String get notifications_mark_all_read => 'Read all';

  @override
  String get error_anti_abuse_ad_title => 'Watch Ads';

  @override
  String get error_anti_abuse_ad_message =>
      'Ad watching is currently limited. Please try again later.';

  @override
  String get error_anti_abuse_signup_title => 'Sign-up Restricted';

  @override
  String get error_anti_abuse_signup_message =>
      'Sign-up is temporarily restricted due to suspicious activity. Please contact customer support if this is a mistake.';

  @override
  String get error_anti_abuse_attendance_title => 'Attendance';

  @override
  String get error_anti_abuse_attendance_message =>
      'There\'s an issue with the attendance check. Please try again later.';

  @override
  String get error_anti_abuse_artist_request_title => 'Artist Request';

  @override
  String get error_anti_abuse_artist_request_message =>
      'Artist request is currently limited. Please try again later.';

  @override
  String get button_cs_inquiry => 'Contact Support';

  @override
  String get wallet_star_candy => 'Star Candy';

  @override
  String get wallet_bonus_star_candy => 'Bonus Star Candy';

  @override
  String get bonus_star_candy_expiration_guide =>
      'Bonus Star Candy Expiration Guide';

  @override
  String get wallet_cotton_candy => 'Cotton Candy';

  @override
  String wallet_cotton_expires_today(String amount) {
    return 'Expires today: $amount';
  }

  @override
  String wallet_cotton_next_expiry(String date) {
    return 'Next expiry: $date';
  }

  @override
  String get wallet_load_failed => 'Could not load wallet.';

  @override
  String get wallet_history_title => 'Candy history';

  @override
  String get wallet_history_empty => 'No history yet.';

  @override
  String get candy_boost_day => 'Candy Boost Day';

  @override
  String get candy_boost_exact_double => 'Base reward + 100% extra bonus';

  @override
  String get candy_boost_extra_bonus => 'Base reward + extra bonus';

  @override
  String candy_boost_multiplier(String multiplier) {
    return '$multiplier× bonus';
  }

  @override
  String get candy_boost_promotion_checking => 'Promotion review in progress';

  @override
  String get candy_boost_purchase_pending =>
      'A purchase for this product is already being processed.';

  @override
  String get candy_boost_late_purchase_explanation =>
      'Authentication took longer than expected, but the purchase completed successfully.';

  @override
  String candy_boost_total_multiplier(String multiplier) {
    return '+$multiplier% EVENT BONUS';
  }

  @override
  String get purchase_reward_base => 'Base reward';

  @override
  String get purchase_reward_base_short => 'Base';

  @override
  String get purchase_reward_event_short => 'Event';

  @override
  String get purchase_reward_product_bonus => 'Base bonus';

  @override
  String get purchase_reward_event_bonus => 'Event bonus';

  @override
  String get purchase_reward_expected_total => 'Est. total';

  @override
  String get purchase_reward_total_short => 'Total';

  @override
  String purchase_current_balance(Object amount) {
    return 'Current balance $amount';
  }

  @override
  String purchase_expected_balance(Object amount) {
    return 'Expected after purchase $amount';
  }

  @override
  String purchase_reward_plus_amount(String amount) {
    return '+$amount';
  }

  @override
  String get purchase_reward_estimate_note =>
      'Estimate. The final amount is confirmed by the server when your payment completes.';

  @override
  String candy_reward_receipt_total(String amount) {
    return 'Total added $amount';
  }

  @override
  String get ad_reward_pending => 'Checking your reward';

  @override
  String get ad_reward_granted => 'Cotton Candy received';

  @override
  String get ad_reward_not_granted => 'The reward was not granted';

  @override
  String get candy_reward_receipt_title => 'Candy added!';

  @override
  String get candy_reward_receipt_confirm => 'Confirm';

  @override
  String candy_reward_receipt_amount(String amount) {
    return '+$amount';
  }

  @override
  String candy_reward_receipt_balance(String amount) {
    return 'Current balance $amount';
  }

  @override
  String candy_reward_receipt_purchase_balance(Object amount) {
    return 'New balance $amount';
  }

  @override
  String get candy_reward_receipt_balance_unavailable =>
      'Balance will refresh shortly';

  @override
  String candy_reward_receipt_expiry(String date) {
    return 'Expires $date';
  }

  @override
  String candy_reward_receipt_semantics(
    String currency,
    String granted,
    String balance,
  ) {
    return '$currency, added $granted, current balance $balance';
  }

  @override
  String candy_reward_receipt_semantics_balance_unavailable(
    String currency,
    String granted,
  ) {
    return '$currency, added $granted, balance will refresh shortly';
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
    return 'Expiring today: Cotton Candy $cotton';
  }

  @override
  String expiring_today_cotton_and_bonus(String cotton, String bonus) {
    return 'Expiring today: Cotton Candy $cotton + Bonus Star Candy $bonus';
  }

  @override
  String get cotton_candy_daily_expiry_notice =>
      'Expires daily at 00:00:00 (KST).';

  @override
  String get expiry_quantity_currency => 'Currency';

  @override
  String get expiry_quantity_date => 'Expiry date';

  @override
  String get expiry_quantity_amount => 'Amount';

  @override
  String get expiry_tonight_at_midnight => 'Tonight at midnight';

  @override
  String get expiry_policy_guide => 'Expiration policy';

  @override
  String get expiry_quantity_title => 'My expiring candy';

  @override
  String get expiry_quantity_description =>
      'Scheduled expiration amounts for the current account.';

  @override
  String get expiry_policy_description => 'Expiration rules by currency.';

  @override
  String get bonus_expiry_policy_summary =>
      'Candy earned from the 1st–14th expires on the 15th of the next month. Candy earned from the 15th–end of month expires at 00:00 (KST) on the 15th of the month after next.';

  @override
  String get error_ad_device_account_restricted_message =>
      'Ad access for this account on this device is temporarily restricted.';

  @override
  String get profile_photo_change => 'Change profile photo';

  @override
  String purchase_reward_blue_estimate(String amount) {
    return 'Blue Check $amount estimated';
  }

  @override
  String get wallet_blue_purchase_bonus => 'Blue Check purchase bonus';

  @override
  String get shortform_playback_consent_title =>
      'Shortform viewing analysis (optional)';

  @override
  String get shortform_playback_consent_description =>
      'PICNIC links internal shortform ad impressions and actual playback time to your account for artist, fandom and regional viewing statistics. This choice applies to this account on this device until the app restarts or for 24 hours, whichever comes first. Turning it off stops future collection. Ad rewards are unaffected.';

  @override
  String get shortform_playback_consent_error =>
      'Could not save the setting. Analysis is off and will stay off after restarting the app. Please try again.';
}
