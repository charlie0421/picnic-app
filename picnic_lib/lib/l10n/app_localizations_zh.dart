// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get blue_check_title => '蓝色认证';

  @override
  String get blue_check_phone_status => '手机验证';

  @override
  String get blue_check_phone_complete => '已验证';

  @override
  String get blue_check_phone_incomplete => '未验证';

  @override
  String get blue_check_bonus_status => '购买奖励';

  @override
  String get blue_check_bonus_eligible => '符合条件';

  @override
  String get blue_check_bonus_ineligible => '不符合条件';

  @override
  String get blue_check_bonus_setup_needed => '需完善个人资料';

  @override
  String get blue_check_start_verification => '验证手机';

  @override
  String get blue_check_enter_profile => '填写个人资料';

  @override
  String get blue_check_verified => '手机号已验证';

  @override
  String get blue_check_benefit_setup => '请补全领取权益所需的个人资料。认证标记与权益资格分别判定。';

  @override
  String get blue_check_privacy => '手机号用于发送验证短信和防止滥用。';

  @override
  String get blue_check_region => '国家 / 地区';

  @override
  String get blue_check_phone => '手机号';

  @override
  String get blue_check_code => '验证码（4–10位数字）';

  @override
  String get blue_check_send => '发送验证码';

  @override
  String get blue_check_confirm => '验证';

  @override
  String get blue_check_resend => '重新发送验证码';

  @override
  String get blue_check_restart => '重新开始 / 更换号码';

  @override
  String get blue_check_save => '保存个人资料';

  @override
  String blue_check_expires(int seconds) {
    return '验证码将在$seconds秒后失效';
  }

  @override
  String blue_check_wait(int seconds) {
    return '$seconds秒后可重新开始或重发';
  }

  @override
  String get blue_check_error_input => '请检查输入内容后重试。';

  @override
  String get blue_check_error_region => '请选择支持的国家或地区。';

  @override
  String get blue_check_error_network => '无法验证网络。请检查连接后重试。';

  @override
  String get blue_check_error_disabled => '暂时无法验证手机号。请稍后重试。';

  @override
  String get blue_check_error_conflict => '此请求与之前的请求冲突。请等待后重新开始。';

  @override
  String get blue_check_error_pending => '正在处理短信请求。重试可查询同一个请求。';

  @override
  String get blue_check_error_expired => '验证码已过期。请重新开始以获取新验证码。';

  @override
  String get blue_check_error_code => '验证码不正确。请检查短信后重试。';

  @override
  String get blue_check_error_limited => '尝试次数过多。请稍后重试。';

  @override
  String get blue_check_error_phone_in_use => '此号码已通过验证。请使用其他手机号码验证。';

  @override
  String get blue_check_change_number => '使用其他号码验证';

  @override
  String get blue_check_error_unavailable => '无法确认结果。请重试同一请求，或等待后重新开始。';

  @override
  String get achieve => 'Achieved';

  @override
  String get ads_available_time => '下次可观看广告时间';

  @override
  String get anonymous => 'Anonymous';

  @override
  String get anonymous_mode => '匿名模式';

  @override
  String get block_user_label => '屏蔽用户';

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
  String get common_retry_label => '再次尝试';

  @override
  String get common_success => 'Success';

  @override
  String get common_text_no_data => '没有相关数据。';

  @override
  String get common_text_no_search_result => '未找到搜索结果。';

  @override
  String get common_text_search_error => '搜索过程中出现错误。';

  @override
  String get common_text_search_recent_label => '最近的搜索';

  @override
  String get common_text_search_result_label => '搜索结果';

  @override
  String get goonghap_activities_title => '建议开展的活动';

  @override
  String get goonghap_artist_no_birthdate => '由于没有该艺人的生日信息，无法查看缘分。';

  @override
  String get goonghap_agree_checkbox => '我同意在个人档案中存储我的性别和生日信息。';

  @override
  String get goonghap_analyze_start => '开始宫合分析';

  @override
  String get goonghap_analyzing => '分析宫合。';

  @override
  String get goonghap_analyzing_prepare => 'Preparing';

  @override
  String get goonghap_birthday => '出生日期';

  @override
  String get goonghap_birthtime => '出生时间';

  @override
  String get goonghap_couple_style => '情侣款式';

  @override
  String get goonghap_duplicate_data_title => '已有的宫合数据';

  @override
  String get goonghap_gender => 'Gender';

  @override
  String get goonghap_gender_female => 'Female';

  @override
  String get goonghap_gender_male => 'Male';

  @override
  String get goonghap_idol_style => '偶像风格';

  @override
  String get goonghap_new => '查看新宫合';

  @override
  String get goonghap_page_title => '宫合';

  @override
  String get goonghap_purchase_confirm_message => '使用100个星星糖果查看Goong-Hap结果。';

  @override
  String get goonghap_remain_star_candy => '剩余的糖果';

  @override
  String get goonghap_result_not_found => '这不是 Goong-Hap😔。';

  @override
  String get goonghap_share_hashtag =>
      '#Picnic #PICNIC #偶像宫合 #Goonghap #PICNIC宫合';

  @override
  String goonghap_share_message(String artistName) {
    return '我的闪亮化学宫合与 $artistName 的百分比是多少？?我的心在狂跳';
  }

  @override
  String get goonghap_snackbar_error => '出现错误。';

  @override
  String get goonghap_snackbar_need_gender => '请选择性别。';

  @override
  String get goonghap_snackbar_start => '开始分析宫合。';

  @override
  String get goonghap_style_title => '宫合样式';

  @override
  String get goonghap_time_slot1 => '老鼠的时刻|(23:00-01:00)|🐀';

  @override
  String get goonghap_time_slot10 => '鸡鸣时刻|(17:00-19:00)|🐔';

  @override
  String get goonghap_time_slot11 => '狗的时刻|(19:00-21:00)|🐕';

  @override
  String get goonghap_time_slot12 => '野猪的时刻|(21:00-23:00)|🐖';

  @override
  String get goonghap_time_slot2 => '牛的时刻|(01:00-03:00)|🐂';

  @override
  String get goonghap_time_slot3 => '虎啸龙吟|(03:00-05:00)|🐅';

  @override
  String get goonghap_time_slot4 => '兔子的时刻|(05:00-07:00)|🐇';

  @override
  String get goonghap_time_slot5 => '龙的时刻|(07:00-09:00)|🐉';

  @override
  String get goonghap_time_slot6 => '蛇的时刻|(09:00-11:00)|🐍';

  @override
  String get goonghap_time_slot7 => '马的时刻|(11:00-13:00)|🐎';

  @override
  String get goonghap_time_slot8 => '羊的时刻|(13:00-15:00)|🐑';

  @override
  String get goonghap_time_slot9 => '猴年春节|(15:00-17:00)|🐒';

  @override
  String get goonghap_tips_title => '宫合提示';

  @override
  String get goonghap_user_style => '用户风格';

  @override
  String get goonghap_waiting_message => '请稍候。';

  @override
  String get goonghap_warning_exit => '如果离开屏幕，则需要重新进行分析。';

  @override
  String get dialog_button_cancel => 'Cancel';

  @override
  String get dialog_button_ok => 'Confirm';

  @override
  String get dialog_caution => '🚫 Caution 🚫';

  @override
  String get dialog_content_ads_exhausted => '所有广告已用尽。请下次再试。';

  @override
  String get dialog_content_login_required => '需要登录';

  @override
  String get dialog_message_can_resignup => '如果现在取消会员资格，何时可以重新加入？';

  @override
  String get dialog_message_purchase_failed => '您的购买出现错误，请稍后再试。';

  @override
  String get dialog_message_purchase_success => '您的购买已成功完成。';

  @override
  String get dialog_title_ads_exhausted => '用尽所有广告';

  @override
  String get dialog_title_vote_fail => '投票失败';

  @override
  String get dialog_will_delete_star_candy => '将删除的星星糖果';

  @override
  String get dialog_withdraw_message =>
      '如果您取消会员资格，您在 Picnic 上的星星糖果和账户信息将被立即删除，重新加入时将无法恢复您的现有信息和数据。';

  @override
  String get dialog_withdraw_title => '你确定要离开吗？';

  @override
  String get error_action_failed => '执行操作时发生错误。';

  @override
  String get error_content_parse => '解析内容时发生错误。';

  @override
  String get error_invalid_data => '数据无效。';

  @override
  String get error_network_connection => '检查网络连接。';

  @override
  String get error_request_timeout => '请求超时。';

  @override
  String get error_title => 'Errors';

  @override
  String get error_unknown => '出现未知错误。';

  @override
  String get faq_category_all => 'All';

  @override
  String get fortune_advice => 'Advice';

  @override
  String get fortune_button_title => '我的艺术家算命先生';

  @override
  String get fortune_career => '商业财富';

  @override
  String get fortune_health => '健康运势';

  @override
  String get fortune_honor => 'Honor';

  @override
  String get fortune_lack_of_star_candy_message => '奖励星星糖果不能在此使用。😥';

  @override
  String get fortune_lack_of_star_candy_title => '您没有足够的星糖。进入商店界面。';

  @override
  String get fortune_lucky_color => '幸运颜色';

  @override
  String get fortune_lucky_days => '一周中的幸运日';

  @override
  String get fortune_lucky_keyword => '幸运关键词';

  @override
  String get fortune_lucky_number => '幸运数字';

  @override
  String get fortune_money => '算命';

  @override
  String get fortune_month1 => '一月份的财富';

  @override
  String get fortune_month10 => '十月财富';

  @override
  String get fortune_month11 => '十一月的财富';

  @override
  String get fortune_month12 => '十二月财富';

  @override
  String get fortune_month2 => '二月财富';

  @override
  String get fortune_month3 => '三月财富';

  @override
  String get fortune_month4 => '四月财富';

  @override
  String get fortune_month5 => '五月财富';

  @override
  String get fortune_month6 => '六月财富';

  @override
  String get fortune_month7 => '七月财富';

  @override
  String get fortune_month8 => '八月财富';

  @override
  String get fortune_month9 => '九月财富';

  @override
  String get fortune_monthly => '财富》月刊';

  @override
  String get fortune_relationship => 'Interpersonal';

  @override
  String get fortune_total_title => '综合财富';

  @override
  String get fortune_with_me => '与我的宫合';

  @override
  String get hint_library_add => '专辑名称';

  @override
  String get hint_nickname_input => '请输入昵称。';

  @override
  String get image_save_success => '图像已保存。';

  @override
  String get label_ads_exceeded => '您已超过此按钮的广告观看次数。';

  @override
  String get label_ads_get_star_candy => '从广告中获取星星糖果';

  @override
  String get label_ads_get_cotton_candy => '从广告中获取棉花糖';

  @override
  String free_charge_ads_reward(String reward) {
    return '+棉花糖 $reward 已获得';
  }

  @override
  String label_ads_limits(int hourly, int daily) {
    return '$hourly 每小时， $daily 每天';
  }

  @override
  String label_ads_limit_reached_hourly(int used, int limit) {
    return '已达到每小时上限（$used/$limit次）';
  }

  @override
  String label_ads_limit_reached_daily(int used, int limit) {
    return '已达到每天上限（$used/$limit次）';
  }

  @override
  String get label_ads_load_fail => '广告加载失败。请重试。';

  @override
  String get label_ads_temporarily_unavailable => '此广告暂时不可用。请尝试其他广告。';

  @override
  String get label_ads_sdk_init_fail => 'SDK 初始化失败。请重试。';

  @override
  String get label_ads_show_fail => '显示广告失败。请重试。';

  @override
  String get label_agreement_privacy => '同意收集和使用个人信息';

  @override
  String get label_agreement_terms => '接受使用条款';

  @override
  String get label_album_add => '添加新相册';

  @override
  String get label_article_comment_empty => '成为第一个发表评论的人！';

  @override
  String get label_asia_recommendation => '亚洲精选';

  @override
  String get label_bonus => 'Bonuses';

  @override
  String get label_button_agreement => 'Accept';

  @override
  String get label_button_close => 'Close';

  @override
  String get label_button_recharge => 'Charging';

  @override
  String get label_button_view_policy => '查看政策';

  @override
  String get label_button_vote => 'Vote';

  @override
  String get label_celeb_gallery => '艺术家画廊';

  @override
  String get label_celeb_recommend => '艺术家推荐';

  @override
  String get label_checkbox_entire_use => '全面使用';

  @override
  String get label_draw_image => '赢取随机图片的机会';

  @override
  String get label_dropdown_oldest => 'Oldest';

  @override
  String get label_dropdown_recent => 'Newest';

  @override
  String get label_global_recommendation => '全球精选';

  @override
  String get label_hint_comment => '发表评论。';

  @override
  String get label_home_current_vote => '当前进行中的投票';

  @override
  String get label_input_input => 'Input';

  @override
  String get label_korean_recommendation => '韩国精选';

  @override
  String get label_last_provider => 'Recent';

  @override
  String get label_library_save => '拯救图书馆';

  @override
  String get label_library_tab_ai_photo => 'AI Photos';

  @override
  String get label_library_tab_library => 'Libraries';

  @override
  String get label_library_tab_pic => 'PIC';

  @override
  String get label_loading_ads => 'Loading ad';

  @override
  String get label_mission_get_star_candy => '从任务中获取星星糖果';

  @override
  String get label_mission_get_bonus_star_candy => '从任务中获取奖励星星糖果';

  @override
  String free_charge_mission_reward(String reward) {
    return '+奖励星星糖果 $reward 已获得';
  }

  @override
  String get label_mission_short => 'Mission';

  @override
  String get label_moveto_celeb_gallery => '前往艺术家画廊';

  @override
  String get label_mypage_faq => 'FAQ';

  @override
  String get label_mypage_logout => '退出登录';

  @override
  String get label_mypage_my_artist => 'My Artists';

  @override
  String get label_mypage_no_artist => 'No Artist';

  @override
  String get label_mypage_notice => 'Notice';

  @override
  String get label_mypage_notifications => '通知箱';

  @override
  String get label_mypage_picnic_id => 'Picnic ID';

  @override
  String get label_mypage_privacy_policy => '隐私政策';

  @override
  String get label_mypage_setting => 'Settings';

  @override
  String get label_mypage_should_login => '请登录';

  @override
  String get label_mypage_terms_of_use => '使用条款';

  @override
  String get label_mypage_vote_history => '星星糖投票历史';

  @override
  String get label_mypage_withdrawal => 'Withdrawal';

  @override
  String get label_no_celeb => '您还没有收藏任何艺术家！';

  @override
  String get label_pic_chart => 'PIC 图表';

  @override
  String get label_pic_pic_save_gallery => '保存到图库';

  @override
  String get label_read_more_comment => '更多评论';

  @override
  String get label_reply => '回复';

  @override
  String get label_retry => 'Retrying';

  @override
  String get label_setting_alarm => 'Notifications';

  @override
  String get label_setting_appinfo => '应用程序信息';

  @override
  String get label_setting_current_version => '当前版本';

  @override
  String get label_setting_event_alarm => '活动通知';

  @override
  String get label_setting_event_alarm_desc => '活动和事件。';

  @override
  String get label_setting_language => '语言设置';

  @override
  String get label_setting_push_alarm => '推送通知';

  @override
  String get label_setting_recent_version => '最新版本';

  @override
  String get label_setting_recent_version_up_to_date => '最新版本';

  @override
  String get label_setting_remove_cache => '删除高速缓冲存储器';

  @override
  String get label_setting_storage => '管理存储';

  @override
  String get label_star_candy_pouch => '星形糖果袋';

  @override
  String get label_tabbar_vote_active => 'In Progress';

  @override
  String get label_tabbar_vote_end => 'Closed';

  @override
  String label_time_ago_day(int day) {
    return '$day 日前';
  }

  @override
  String label_time_ago_hour(int hour) {
    return '$hour 小时前';
  }

  @override
  String get label_time_ago_right_now => '就在刚才';

  @override
  String get label_title_report => '提交报告';

  @override
  String get label_unlimited_rewards => '无限奖励';

  @override
  String get label_vote_end => '关闭投票';

  @override
  String get label_vote_reward_list => '奖励清单';

  @override
  String get label_vote_screen_title => 'Voting';

  @override
  String get label_vote_upcoming => '投票开始前';

  @override
  String get label_watch_ads_short => 'Watch';

  @override
  String get lable_my_celeb => 'My Artists';

  @override
  String get message_error_occurred => '出现错误。';

  @override
  String get message_noitem_vote_active => '目前没有正在进行的投票。';

  @override
  String get message_noitem_vote_end => '目前没有已结束的投票。';

  @override
  String get message_noitem_vote_upcoming => '目前没有即将进行的投票。';

  @override
  String get message_pic_pic_save_fail => '保存图像失败。';

  @override
  String get message_pic_pic_save_success => '图像已保存。';

  @override
  String get message_store_products_load_failed => '无法加载商品列表，请稍后再试。';

  @override
  String get message_vote_is_ended => '投票结束';

  @override
  String get message_vote_is_upcoming => '这是一次即将进行的投票。';

  @override
  String get my_info => 'My Information';

  @override
  String get mypage_setting => 'Settings';

  @override
  String get nav_media => 'Media';

  @override
  String get nickname_validation_error => '20 个字符或更少，不包括特殊字符。';

  @override
  String get page_title_mypage => 'My Page';

  @override
  String get page_title_post_write => '创建一个职位';

  @override
  String get page_title_vote_detail => 'Vote';

  @override
  String get popup_label_delete => 'Delete';

  @override
  String get post_anonymous => '匿名张贴';

  @override
  String get post_board_already_exist => '一个已经存在的董事会。';

  @override
  String get post_board_create_request_complete => '您的开设留言板申请已完成。';

  @override
  String get post_board_create_request_condition => '*每个 ID 只能申请一个未成年人板。';

  @override
  String get post_board_request_label => '公开申请';

  @override
  String get post_comment_action_translate => 'Translation';

  @override
  String get post_comment_content_more => 'More';

  @override
  String get post_comment_delete_confirm => '您确定要删除评论吗？';

  @override
  String get post_comment_delete_fail => '评论删除失败。';

  @override
  String get post_comment_deleted_comment => '这是一条已删除的评论。';

  @override
  String get post_comment_like_processing_fail => '处理失败。';

  @override
  String get post_comment_loading_fail => '评论加载失败。';

  @override
  String get post_comment_register_fail => '评论注册失败。';

  @override
  String get post_comment_registered_comment => '您的评论已被注册。';

  @override
  String get post_comment_reported_comment => '这是据报道的评论。';

  @override
  String get post_comment_translate_fail => '翻译失败。';

  @override
  String get post_comment_translated => 'Translated';

  @override
  String get post_comment_write_label => '写评论';

  @override
  String get post_content_placeholder => '请输入内容。';

  @override
  String get post_delete_scrap_confirm => '您想删除废料吗？';

  @override
  String get post_delete_scrap_title => '删除废料';

  @override
  String get post_flagged => '包含不当内容';

  @override
  String get post_go_to_boards => '进入董事会';

  @override
  String get post_header_publish => 'Publishing';

  @override
  String get post_header_temporary_save => 'Drafts';

  @override
  String get post_hint_title => '请输入标题。';

  @override
  String get post_hyperlink => 'Hyperlinks';

  @override
  String get post_insert_link => '插入链接';

  @override
  String get post_minor_board_condition => '请输入至少 5 个字符、不超过 20 个字符的描述。';

  @override
  String get post_minor_board_description => '小公告栏说明';

  @override
  String get post_minor_board_description_input => '请为您的未成年人板输入描述。';

  @override
  String get post_minor_board_name => '小板名称';

  @override
  String get post_minor_board_name_input => '请输入未成年人板的名称。';

  @override
  String get post_my_compatibilities => '我的宫合';

  @override
  String get post_my_written_post => '我撰写的文章';

  @override
  String get post_my_written_reply => '我写的评论';

  @override
  String get post_my_written_scrap => 'My Scraps';

  @override
  String get post_no_comment => 'No comments.';

  @override
  String get post_not_found => '未找到任何帖子。';

  @override
  String get post_deleted_title => '已删除的帖子';

  @override
  String get post_deleted_desc => '此帖子已被作者删除。';

  @override
  String get post_report_fail => '报告没有通过。';

  @override
  String get post_report_label => '提交报告';

  @override
  String get post_report_other_input => '请输入任何其他原因。';

  @override
  String get post_report_reason_1 => '不雅帖子';

  @override
  String get post_report_reason_2 => '性别歧视和种族主义帖子';

  @override
  String get post_report_reason_3 => '包含冒犯性亵渎语言的帖子';

  @override
  String get post_report_reason_4 => '广告/宣传职位';

  @override
  String get post_report_reason_5 => 'Other';

  @override
  String get post_report_reason_input => '请选择报告原因。';

  @override
  String get post_report_reason_label => '报告原因';

  @override
  String get post_report_success => '报告已完成。';

  @override
  String get post_title_placeholder => '请输入标题。';

  @override
  String get post_youtube_link => 'YouTube 链接';

  @override
  String get purchase_confirm_button => 'Purchase';

  @override
  String get purchase_confirm_message => '您要购买以下商品吗？';

  @override
  String get purchase_confirm_title => '购买确认';

  @override
  String get previousTransactionPendingError => '您之前的付款仍在由商店处理。请稍后重试。';

  @override
  String get purchase_in_progress_message => '购买正在进行中。请稍等。';

  @override
  String get purchase_initializing_message => '购买正在进行中。请稍等。';

  @override
  String get purchase_cancelled_message => '购买已取消。';

  @override
  String get purchase_payment_amount => '支付金额';

  @override
  String get purchase_web_message =>
      '这是为无法使用应用程序付款的用户提供的付款窗口。\n 请提前复制随机 ID。\n 复制后，点击下面的按钮进行支付。';

  @override
  String get qna_content => 'Content';

  @override
  String get qna_create_page_title => '创建咨询';

  @override
  String get qna_no_inquiries => '没有找到咨询。按+按钮创建一个新的。';

  @override
  String get qna_status_closed => 'Closed';

  @override
  String get qna_status_open => 'Open';

  @override
  String get qna_submit_button => '提交咨询';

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
  String get text_community_board_search => '搜索艺术家板';

  @override
  String get text_community_post_search => 'Search';

  @override
  String get text_copied => 'Copied.';

  @override
  String get ban_support_instruction => '请复制下面的日志并联系客户支持。';

  @override
  String get action_copy => 'Copy';

  @override
  String get text_draw_image => '确认整个图库中 1 张图片的所有权。';

  @override
  String get text_hint_search => '搜索艺术家';

  @override
  String get text_moveto_celeb_gallery => '导航至所选艺术家的主页。';

  @override
  String get text_need_recharge => '需要充电。';

  @override
  String get text_no_search_result => '没有搜索结果。';

  @override
  String get text_purchase_vat_included => '*价格包含增值税。';

  @override
  String get text_vote_complete => '投票结束';

  @override
  String text_vote_gap_behind_leader(String gap) {
    return '落后第 1 名 $gap 票！';
  }

  @override
  String text_vote_rank(int rank) {
    return '排名 $rank';
  }

  @override
  String get text_vote_rank_in_reward => '奖励排名';

  @override
  String get text_vote_where_is_my_bias => '我的最爱在哪？';

  @override
  String get title_dialog_library_add => '添加新相册';

  @override
  String get title_select_language => '选择语言';

  @override
  String get toast_bookmark_added => '已添加到书签。';

  @override
  String get toast_bookmark_removed => '已从书签中移除。';

  @override
  String get toast_max_five_celeb => '您最多可以添加五位自己的艺术家。';

  @override
  String get update_button => 'Update';

  @override
  String get update_cannot_open_appstore => '我无法打开应用程序商店。';

  @override
  String get update_required_title => '需要更新。';

  @override
  String get views => 'Views';

  @override
  String get vote_item_request_can_apply => '可申请';

  @override
  String get vote_item_request_search_artist => '搜索艺术家';

  @override
  String get vote_item_request_status => '申请状态';

  @override
  String get vote_item_request_status_approved => 'Approved';

  @override
  String get vote_item_request_status_pending => 'Pending';

  @override
  String get vote_item_request_status_rejected => 'Rejected';

  @override
  String get vote_item_request_submit => 'Submit';

  @override
  String get vote_item_request_title => '投票艺术家请求';

  @override
  String get vote_share_message => 'Voted!';

  @override
  String get vote_completed_message => 'I voted!';

  @override
  String get voting_share_benefit_text => '每 100 次投票可获得 1 颗奖励星星糖果！';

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
  String get ban_title => '设备已被暂停使用';

  @override
  String get ban_message => '因违反政策，该设备的使用已被暂时停用。';

  @override
  String get ban_contact => '如认为为误判，请联系客户支持。';

  @override
  String get goonghap_empty_state_title => '暫無緣分資訊';

  @override
  String get goonghap_empty_state_subtitle => '創建你的第一個緣分吧！';

  @override
  String get goonghap_login_required_title => '需要登录';

  @override
  String get goonghap_login_required_subtitle => '请登录查看您的配对结果';

  @override
  String get goonghap_login_button => '登录';

  @override
  String get network_error_title => '网络错误';

  @override
  String get network_error_message => '请检查您的网络连接。';

  @override
  String get notice_pinned => 'Pinned';

  @override
  String get title_dialog_error => 'Error';

  @override
  String get vote_item_request_waiting => 'Waiting';

  @override
  String get capture_failed => '截图失败';

  @override
  String get qna_submit_success => '咨询已成功提交。';

  @override
  String get qna_list_title => 'My Inquiries';

  @override
  String get starCandy100 => '100个星星糖';

  @override
  String get starCandy200 => '200个星星糖';

  @override
  String get starCandy600 => '600个星星糖';

  @override
  String get starCandy1000 => '1000个星星糖';

  @override
  String get starCandy2000 => '2000个星星糖';

  @override
  String get starCandy3000 => '3000个星星糖';

  @override
  String get starCandy4000 => '4000个星星糖';

  @override
  String get starCandy5000 => '5000个星星糖';

  @override
  String get update_required_message => '需要更新应用';

  @override
  String get vote_item_request_no_search_results => '没有投票申请的搜索结果';

  @override
  String get jma_voting_my_star_candy => '我的星星糖';

  @override
  String get jma_voting_usable_jma_votes => '可用JMA投票券';

  @override
  String get jma_voting_use_all => '全部使用';

  @override
  String get jma_voting_input_amount => '请输入星星糖数量。';

  @override
  String get jma_voting_daily_limit_error => '每天最多可投票5次。';

  @override
  String get jma_voting_exchange_failed => '兑换星星糖时发生错误。请重试。';

  @override
  String get jma_voting_daily_limit_title => '投票限制';

  @override
  String get jma_voting_exchange_failed_title => '兑换失败';

  @override
  String get expiring_bonus_candy_guide => '即将失效糖果说明';

  @override
  String get qna_form_title_hint => '请输入至少5个字的标题。';

  @override
  String get qna_form_content_hint => '请输入至少10个字的内容。';

  @override
  String get qna_attach_media => '附加照片/视频';

  @override
  String file_too_large_message(String fileName, int maxSize) {
    return '$fileName 文件大小不能超过 ${maxSize}MB。';
  }

  @override
  String get qna_submit_fail => '提交查询失败';

  @override
  String qna_file_size_limit_notice(int maxSize) {
    return '最大可附加${maxSize}MB的文件。';
  }

  @override
  String get qna_cannot_send_message_closed => '此查询已关闭，您不能再发送消息。';

  @override
  String get qna_message_sent_success => '消息已成功发送。';

  @override
  String get qna_message_sent_fail => '发送消息失败';

  @override
  String get qna_no_answer_yet => '还没有答案。请稍等。';

  @override
  String get qna_add_media_tooltip => '添加媒体';

  @override
  String get qna_load_fail_title => '加载查询失败';

  @override
  String get qna_category_label => 'Category';

  @override
  String get qna_category_required => '请选择分类';

  @override
  String get qna_message_hint => '输入消息';

  @override
  String get label_my_vote_history => '我的投票历史';

  @override
  String get bonus_candy_example_2_expire =>
      '__THE_MONTH_AFTER_NEXT__月15日 00:00(KST)';

  @override
  String get bonus_candy_example_earn_date => '获得日期';

  @override
  String get vote_item_request_status_unknown => 'Unknown';

  @override
  String get bonus_candy_expiration_policy_load_fail => '加载即将失效的奖励信息失败。';

  @override
  String get bonus_candy_example_1_expire => '__NEXT_MONTH__月15日 00:00(KST)';

  @override
  String get vote_item_request_status_in_progress => 'In Progress';

  @override
  String get bonus_candy_policy_2 =>
      '- 使用糖果时，将按失效日期临近的顺序依次扣除。（棉花糖->奖励星星糖->星星糖）';

  @override
  String goonghap_purchase_message(String artistName) {
    return '想知道我和$artistName的緣分分數嗎？';
  }

  @override
  String get label_mypage_charge_history => '收费 (Admin)';

  @override
  String get goonghap_time_slot_unknown => '不知道';

  @override
  String get label_popup_hide_7days => '不查看 7 天';

  @override
  String get expiring_soon_bonus_candy => '即将失效的奖励星星糖';

  @override
  String get bonus_candy_expiration_policy_earn_period => '获得期间';

  @override
  String get message_setting_remove_cache => '缓存删除完成。';

  @override
  String get error_loading_more_comments => '加载评论时出现错误。';

  @override
  String get purchase_timeout_message => '购买处理时间过长。\\n请稍后重试。';

  @override
  String get purchase_payment_accepted_message =>
      '已收到您的付款。处理完成后，星星糖将自动到账。\n请勿重复付款。';

  @override
  String get purchase_payment_unconfirmed_message =>
      '尚未确认您的付款。您可能尚未在商店的付款页面完成付款。\n如果您已完成付款，处理完成后星星糖将自动到账，请勿重复付款。';

  @override
  String get purchase_payment_pending_message =>
      '您的付款尚未完成。如果您选择了现金或银行转账等需要时间的付款方式，请到相应地点完成付款。\n付款成功后星星糖将自动到账，请勿重复付款。';

  @override
  String get label_tabbar_vote_upcoming => 'Upcoming';

  @override
  String get bonus_candy_example_1_earn => '__MONTH__月10日 14:00(KST)';

  @override
  String get error_receipt_verification_failed => '收据验证失败。';

  @override
  String get vote_item_request_status_cancelled => 'Cancelled';

  @override
  String get post_write_board_post => '创建一个职位';

  @override
  String get bonus_candy_policy_3 => '- 已失效的糖果无法恢复，请务必在期限内使用。';

  @override
  String get message_update_nickname_fail => '昵称更改失败。\n请选择其他昵称。';

  @override
  String get bonus_candy_expiration_time_title => '失效时间说明';

  @override
  String get post_comment_action_show_translation => '查看翻译';

  @override
  String get fortune_lucky_direction => '财富的方向';

  @override
  String get error_message_login_failed => '登录时发生错误。';

  @override
  String get dialog_withdraw_button_ok => 'Unsubscribing';

  @override
  String get goonghap_birthtime_subtitle => '(可选)';

  @override
  String get title_dialog_success => 'Success';

  @override
  String get bonus_candy_policy_title => 'Picnic! 糖果政策';

  @override
  String get bonus_candy_example_expiration_date => '失效日期';

  @override
  String get label_tab_free_charge_station => '免费充电站';

  @override
  String get error_user_not_authenticated => '需要登录。请重新登录。';

  @override
  String get text_dialog_vote_amount_should_not_zero => '票数不能为零。';

  @override
  String get message_agreement_success => '条款接受完毕。';

  @override
  String get bonus_candy_earn_period_1_to_14 =>
      '01日 00:00:00(KST) ~ 14日 23:59:59(KST)';

  @override
  String get goonghap_snackbar_need_birthday => '请输入您的出生日期。';

  @override
  String update_recommend_text(String version) {
    return '新版本 ($version) 已发布。';
  }

  @override
  String get error_product_not_found => '我们找不到已购买的产品。';

  @override
  String get label_popup_close => 'Close';

  @override
  String get jma_voting_info_text =>
      '-奖励星星糖每天最多可用于JMA投票5次。\n-所需星星糖会自动转换。（30星星糖 = 1 JMA投票）\n-参与投票时将自动报名雅加达演唱会。';

  @override
  String get vote_item_request_search_artist_hint => '搜索艺术家或乐队';

  @override
  String get bonus_candy_expiration_month_after_next => '下下个月15日 00:00:00(KST)';

  @override
  String get post_comment_action_show_original => '查看全文';

  @override
  String get goonghap_snackbar_need_profile_save_agree => '同意保存您的个人资料。';

  @override
  String get qna_content_min_length => '咨询内容至少需要10个字符';

  @override
  String get post_ask_go_to_temporary_save_list => '想进入草稿列表吗？';

  @override
  String get label_pic_pic_synthesizing_image => '合成图像...';

  @override
  String get label_tab_buy_star_candy => '购买星星糖';

  @override
  String jma_voting_max_votes_exceeded(int maxVotes) {
    return '当前最多可投票数为$maxVotes票。';
  }

  @override
  String jma_voting_daily_limit_remaining(int remaining, int max) {
    return '今天剩余奖励投票次数：$remaining次（最多$max次）';
  }

  @override
  String get post_temporary_save_complete => '草案完成。';

  @override
  String get bonus_candy_example_title => 'Example';

  @override
  String get label_pic_pic_initializing_camera => '初始化摄像机...';

  @override
  String get post_write_post_recommend_write => '请创建一个帖子。';

  @override
  String get jma_voting_daily_limit_exhausted => '今天的奖励投票次数已全部用完。';

  @override
  String get bonus_candy_policy_1 => '- 奖励星星糖和棉花糖均设有失效期限。';

  @override
  String get goonghap_perfect_score_exists_title => '已获胜比赛数据';

  @override
  String get goonghap_duplicate_data_message => '相同条件下的宫合数据已经存在。';

  @override
  String label_time_ago_minute(int minute) {
    return '$minute 分钟前';
  }

  @override
  String update_required_text(String version) {
    return '您需要更新到新版本 ($version)。';
  }

  @override
  String jma_voting_star_candy_shortage(int shortage) {
    return '还差$shortage个星星糖。';
  }

  @override
  String get bonus_candy_earn_period_15_to_end =>
      '15日 00:00:00(KST) ~ 月末 23:59:59(KST)';

  @override
  String get error_message_withdrawal => '已取消订阅的会员。';

  @override
  String text_achievement(int count) {
    return '到目前为止，您已实现 $count 目标！🎉';
  }

  @override
  String get withdrawal_success => '退订已成功处理。';

  @override
  String get withdrawal_failed => '账号注销失败，请稍后重试。';

  @override
  String get vote_item_request_already_applied_artist => '您已为该艺术家提交过申请。';

  @override
  String get bonus_candy_expiration_policy_expiration_date => '失效时间';

  @override
  String get bonus_candy_example_2_earn => '__MONTH__月20日 14:00(KST)';

  @override
  String get message_agreement_fail => '需要同意条款';

  @override
  String get vote_item_request_button => '推荐候选人';

  @override
  String get bonus_candy_expiration_next_month => '下个月15日 00:00:00(KST)';

  @override
  String get error_delete_post => '删除帖子时出现错误。';

  @override
  String get qna_title_min_length => '标题至少需要5个字符';

  @override
  String get message_update_nickname_success => '您的昵称已成功更改。';

  @override
  String get goonghap_new_ask => '想看看新的配对吗？';

  @override
  String post_replying_comment(String nickname) {
    return '回复 $nickname...';
  }

  @override
  String get button_pic_pic_save => 'Save';

  @override
  String get goonghap_perfect_score_exists =>
      '请注意，此条件的宫合数据已获得奖励，因此我们无法再颁发额外奖励。';

  @override
  String get post_minor_board_create_request_message_input => '输入要求打开留言板的信息。';

  @override
  String get fortune_purchase_by_star_candy => '请向 Star Candy 查询';

  @override
  String get post_minor_board_create_request_message_condition =>
      '请在申请开设留言板的信息中至少包含 10 个字符。';

  @override
  String get post_board_create_request_reviewing => '审查开板申请';

  @override
  String get post_minor_board_create_request_message => '* 请求开设留言板的信息。';

  @override
  String get goonghap_purchase_confirm_title => '用星星糖果购买';

  @override
  String get post_board_create_request_label => '申请开设一个板块';

  @override
  String get qna_auto_close_after_14_days_notice => '14天内如无进一步交流，咨询将自动关闭。';

  @override
  String get qna_status_received => 'Received';

  @override
  String get qna_status_in_progress => 'In progress';

  @override
  String get qna_status_resolved => 'Resolved';

  @override
  String get ad_close_confirm_title => '要关闭广告吗？';

  @override
  String get ad_close_confirm_message => '现在关闭将无法获得奖励。确定要关闭吗？';

  @override
  String get ad_more_info_button => '了解更多';

  @override
  String get ad_reward_success_message => '已发放奖励。';

  @override
  String get weekly_vote_info_title => '🎖️ 每周投票指南';

  @override
  String get weekly_vote_info_body =>
      'Picnic 的 Hall of Fame Award 每周开启！\n\n每周的获胜艺人将自动登记为年末 \'Hall of Fame Award\' 的候选人，\n\n全年共评选出50名每周优胜者。\n\n（※ 已获胜的艺人在当年将不再作为每周投票候选人。）';

  @override
  String get weekly_vote_info_link => '什么是周投票?';

  @override
  String get label_setting_patch_section_title => '补丁状态';

  @override
  String get label_setting_patch_check_button => '检查补丁';

  @override
  String get label_setting_patch_apply_button => '应用更新';

  @override
  String get label_setting_patch_checking => 'Checking...';

  @override
  String label_setting_patch_last_checked(String time) {
    return '上次检查：$time';
  }

  @override
  String get label_setting_patch_status_restart_required => '更新准备就绪（需要重启）';

  @override
  String get label_setting_patch_status_downloaded => '更新下载完成';

  @override
  String get label_setting_patch_status_available => '有可用更新';

  @override
  String label_setting_patch_status_current_patch(int patchNumber) {
    return '当前补丁：$patchNumber';
  }

  @override
  String get label_setting_patch_status_none => '未应用任何补丁';

  @override
  String get message_setting_patch_restart_hint => '新补丁已下载完成，点击重启以应用更新。';

  @override
  String get message_setting_patch_restart_hint_ios =>
      '新更新已下载完成。请关闭并重新打开应用以应用更新。';

  @override
  String get message_setting_patch_web_not_supported => '网页环境下无法使用补丁。';

  @override
  String get message_setting_patch_update_available => '有新补丁可用。';

  @override
  String get message_setting_patch_update_success =>
      'Patch update complete! Restart the app.';

  @override
  String get message_setting_patch_restarting => '正在重启应用...';

  @override
  String message_setting_patch_update_failed(String error) {
    return '补丁应用失败：$error';
  }

  @override
  String message_setting_patch_status_failed(String error) {
    return '补丁状态检查失败：$error';
  }

  @override
  String get message_setting_patch_status_unavailable => '无法确认补丁状态。请稍后再试。';

  @override
  String get message_setting_patch_up_to_date => '您已使用最新补丁。';

  @override
  String get message_patch_download_complete => '更新已准备就绪，切换应用时将自动应用。';

  @override
  String get message_patch_applied => '应用已更新到最新版本。';

  @override
  String get dialog_setting_restart_title => '重启应用';

  @override
  String get dialog_setting_restart_body => '新更新已准备就绪，将重启应用以应用更改。\n\n是否继续？';

  @override
  String get button_restart => 'Restart';

  @override
  String get button_update => 'Update';

  @override
  String get notification_patch_update_ready_title => '更新准备就绪';

  @override
  String get notification_patch_update_ready_body => '请关闭并重新打开应用以应用更新。';

  @override
  String get notification_patch_downloaded_title => '更新下载完成';

  @override
  String get notification_patch_downloaded_body => '请重启应用以应用更新。';

  @override
  String label_setting_patch_number(int patchNumber) {
    return ' / 补丁：$patchNumber';
  }

  @override
  String get vote_item_request_search_initial_guide => '搜索要申请的艺术家';

  @override
  String get vote_item_request_search_try_other_keyword => '请尝试其他关键词搜索';

  @override
  String get goong_hap_what_is => '什么是宫合？';

  @override
  String get goong_hap_title => '宫合 (Goong-Hap)';

  @override
  String get goong_hap_subtitle => '你和偶像的命中注定是？';

  @override
  String get goong_hap_tradition_title => '韩国传统文化';

  @override
  String get goong_hap_tradition_desc =>
      '宫合是传承数百年的韩国传统文化。通过出生日期来了解两人之间命定缘分的特别方法！';

  @override
  String get goong_hap_kpop_title => '我和K-POP艺人的缘分';

  @override
  String get goong_hap_kpop_desc => '我和喜欢的偶像有多合适？快来看看你和偶像的命定缘分吧！';

  @override
  String get goong_hap_fun_title => '追星的新乐趣';

  @override
  String get goong_hap_fun_desc => '和朋友比较缘分分数，分享给大家！谁和偶像最有缘？';

  @override
  String get goong_hap_notice => '宫合结果仅供娱乐！和K-POP一起体验韩国传统文化吧';

  @override
  String get goong_hap_close_button => '关闭';

  @override
  String get goong_hap_zodiac_title => '十二地支与时辰';

  @override
  String get goong_hap_zodiac_desc => '宫合中出生时间也很重要！在韩国，有用12种动物来划分时间的传统。';

  @override
  String get goong_hap_zodiac_subtitle => '按出生时间的12种动物';

  @override
  String get goong_hap_zodiac_rat => '🐭 子时 (鼠) 23:00~01:00';

  @override
  String get goong_hap_zodiac_ox => '🐮 丑时 (牛) 01:00~03:00';

  @override
  String get goong_hap_zodiac_tiger => '🐯 寅时 (虎) 03:00~05:00';

  @override
  String get goong_hap_zodiac_rabbit => '🐰 卯时 (兔) 05:00~07:00';

  @override
  String get goong_hap_zodiac_dragon => '🐲 辰时 (龙) 07:00~09:00';

  @override
  String get goong_hap_zodiac_snake => '🐍 巳时 (蛇) 09:00~11:00';

  @override
  String get goong_hap_zodiac_horse => '🐴 午时 (马) 11:00~13:00';

  @override
  String get goong_hap_zodiac_sheep => '🐑 未时 (羊) 13:00~15:00';

  @override
  String get goong_hap_zodiac_monkey => '🐒 申时 (猴) 15:00~17:00';

  @override
  String get goong_hap_zodiac_rooster => '🐔 酉时 (鸡) 17:00~19:00';

  @override
  String get goong_hap_zodiac_dog => '🐶 戌时 (狗) 19:00~21:00';

  @override
  String get goong_hap_zodiac_pig => '🐷 亥时 (猪) 21:00~23:00';

  @override
  String get patch_update_ready_title => '更新准备就绪';

  @override
  String get patch_update_ios_message => '新更新已下载完成。请关闭并重新打开应用以应用更新。';

  @override
  String get patch_update_android_message => '新更新已下载完成。是否立即重启应用以应用更新？';

  @override
  String get patch_button_later => '稍后';

  @override
  String get patch_button_restart => '重启';

  @override
  String get patch_button_ok => '确定';

  @override
  String get patch_update_ios_message_detailed => '新更新已下载完成，准备就绪。请完全关闭应用后重新打开。';

  @override
  String patch_auto_restart_countdown(int seconds) {
    return '$seconds秒后自动重启...';
  }

  @override
  String get patch_ios_how_to_close_title => '如何关闭应用:';

  @override
  String get patch_ios_how_to_close_step1 => '1. 从屏幕底部向上滑动';

  @override
  String get patch_ios_how_to_close_step2 => '2. 在应用切换界面找到此应用';

  @override
  String get patch_ios_how_to_close_step3 => '3. 向上滑动关闭应用';

  @override
  String get patch_button_restart_now => '立即重启';

  @override
  String get patch_button_understood => '知道了';

  @override
  String get notifications_mark_all_read => '全部已读';

  @override
  String get error_anti_abuse_ad_title => '观看广告';

  @override
  String get error_anti_abuse_ad_message => '暂时无法观看广告，请稍后再试。';

  @override
  String get error_anti_abuse_signup_title => '注册受限';

  @override
  String get error_anti_abuse_signup_message =>
      '由于检测到可疑活动，注册暂时受限。如果是您本人，请联系客服。';

  @override
  String get error_anti_abuse_attendance_title => '签到';

  @override
  String get error_anti_abuse_attendance_message => '签到出现问题，请稍后再试。';

  @override
  String get error_anti_abuse_artist_request_title => '艺人申请';

  @override
  String get error_anti_abuse_artist_request_message => '暂时无法申请艺人，请稍后再试。';

  @override
  String get button_cs_inquiry => '联系客服';

  @override
  String get wallet_star_candy => '星星糖';

  @override
  String get wallet_bonus_star_candy => '奖励星星糖';

  @override
  String get bonus_star_candy_expiration_guide => '奖励星星糖失效时间说明';

  @override
  String get wallet_cotton_candy => '棉花糖';

  @override
  String wallet_cotton_expires_today(String amount) {
    return '今日失效 $amount';
  }

  @override
  String wallet_cotton_next_expiry(String date) {
    return '下次失效 $date';
  }

  @override
  String get wallet_load_failed => '无法加载钱包信息。';

  @override
  String get wallet_history_title => '糖果记录';

  @override
  String get wallet_history_empty => '暂无记录。';

  @override
  String get candy_boost_day => '糖果加倍日';

  @override
  String get candy_boost_exact_double => '基础发放 + 额外奖励100%';

  @override
  String get candy_boost_extra_bonus => '基础发放 + 额外奖励';

  @override
  String candy_boost_multiplier(String multiplier) {
    return '$multiplier倍奖励';
  }

  @override
  String get candy_boost_promotion_checking => '正在确认促销活动';

  @override
  String get candy_boost_purchase_pending => '同一商品的购买正在处理中。';

  @override
  String get candy_boost_late_purchase_explanation => '认证耗时比预期长，但购买已正常完成。';

  @override
  String candy_boost_total_multiplier(String multiplier) {
    return '活动奖励 +$multiplier%';
  }

  @override
  String get purchase_reward_base => '基础发放';

  @override
  String get purchase_reward_base_short => '基础';

  @override
  String get purchase_reward_event_short => '活动';

  @override
  String get purchase_reward_product_bonus => '基础奖励';

  @override
  String get purchase_reward_event_bonus => '活动奖励';

  @override
  String get purchase_reward_expected_total => '预计合计';

  @override
  String get purchase_reward_total_short => '合计';

  @override
  String purchase_current_balance(Object amount) {
    return '当前余额 $amount';
  }

  @override
  String purchase_expected_balance(Object amount) {
    return '购买后预计 $amount';
  }

  @override
  String purchase_reward_plus_amount(String amount) {
    return '+$amount';
  }

  @override
  String get purchase_reward_estimate_note => '此为预计数量。最终发放数量以支付完成时的服务器结果为准。';

  @override
  String candy_reward_receipt_total(String amount) {
    return '共获得$amount';
  }

  @override
  String get ad_reward_pending => '正在确认奖励';

  @override
  String get ad_reward_granted => '已获得棉花糖';

  @override
  String get ad_reward_not_granted => '奖励未发放';

  @override
  String get candy_reward_receipt_title => '糖果已到账！';

  @override
  String get candy_reward_receipt_confirm => '确认';

  @override
  String candy_reward_receipt_amount(String amount) {
    return '+$amount';
  }

  @override
  String candy_reward_receipt_balance(String amount) {
    return '当前持有 $amount';
  }

  @override
  String candy_reward_receipt_purchase_balance(Object amount) {
    return '购买后持有 $amount';
  }

  @override
  String get candy_reward_receipt_balance_unavailable => '余额稍后将自动更新';

  @override
  String candy_reward_receipt_expiry(String date) {
    return '$date 失效';
  }

  @override
  String candy_reward_receipt_semantics(
    String currency,
    String granted,
    String balance,
  ) {
    return '$currency，发放 $granted，当前持有 $balance';
  }

  @override
  String candy_reward_receipt_semantics_balance_unavailable(
    String currency,
    String granted,
  ) {
    return '$currency，发放 $granted，余额稍后更新';
  }

  @override
  String candy_reward_receipt_semantics_with_expiry(
    String receipt,
    String expiry,
  ) {
    return '$receipt，$expiry';
  }

  @override
  String expiring_today_cotton_only(String cotton) {
    return '今日失效：棉花糖 $cotton';
  }

  @override
  String expiring_today_cotton_and_bonus(String cotton, String bonus) {
    return '今日失效：棉花糖 $cotton + 奖励星星糖 $bonus';
  }

  @override
  String get cotton_candy_daily_expiry_notice => '每天 00:00:00（KST）失效。';

  @override
  String get expiry_quantity_currency => '貨幣';

  @override
  String get expiry_quantity_date => '到期日';

  @override
  String get expiry_quantity_amount => '數量';

  @override
  String get expiry_tonight_at_midnight => '今晚午夜';

  @override
  String get expiry_policy_guide => '到期政策';

  @override
  String get expiry_quantity_title => '我的即將到期糖果';

  @override
  String get expiry_quantity_description => '目前帳戶中預計到期的數量。';

  @override
  String get expiry_policy_description => '各貨幣的到期標準。';

  @override
  String get bonus_expiry_policy_summary =>
      '1～14日獲得的部分於下月15日到期；15日至月底獲得的部分於下下月15日00:00（KST）到期。';

  @override
  String get error_ad_device_account_restricted_message =>
      '此账号在此设备上的广告使用权限暂时受到限制。';

  @override
  String get profile_photo_change => '更换头像';

  @override
  String purchase_reward_blue_estimate(String amount) {
    return '蓝色认证预计 $amount';
  }

  @override
  String get wallet_blue_purchase_bonus => '蓝色认证购买奖励';

  @override
  String get shortform_playback_consent_title => '短视频观看分析（可选）';

  @override
  String get shortform_playback_consent_description =>
      'PICNIC会将应用内短视频广告的展示信息和实际播放时长关联到您的账户，用于按艺人、粉丝群体和地区统计观看情况。此选项仅适用于此设备上的当前账户，在应用重启或24小时后到期，以先发生者为准。关闭后将停止后续数据收集。广告奖励不受影响。';

  @override
  String get shortform_playback_consent_error =>
      '无法保存设置。分析已关闭，重启应用后也会保持关闭。请重试。';
}

/// The translations for Chinese, as used in China (`zh_CN`).
class AppLocalizationsZhCn extends AppLocalizationsZh {
  AppLocalizationsZhCn() : super('zh_CN');

  @override
  String get blue_check_title => '蓝色认证';

  @override
  String get blue_check_phone_status => '手机验证';

  @override
  String get blue_check_phone_complete => '已验证';

  @override
  String get blue_check_phone_incomplete => '未验证';

  @override
  String get blue_check_bonus_status => '购买奖励';

  @override
  String get blue_check_bonus_eligible => '符合条件';

  @override
  String get blue_check_bonus_ineligible => '不符合条件';

  @override
  String get blue_check_bonus_setup_needed => '需完善个人资料';

  @override
  String get blue_check_start_verification => '验证手机';

  @override
  String get blue_check_enter_profile => '填写个人资料';

  @override
  String get blue_check_verified => '手机号已验证';

  @override
  String get blue_check_benefit_setup => '请补全领取权益所需的个人资料。认证标记与权益资格分别判定。';

  @override
  String get blue_check_privacy => '手机号用于发送验证短信和防止滥用。';

  @override
  String get blue_check_region => '国家 / 地区';

  @override
  String get blue_check_phone => '手机号';

  @override
  String get blue_check_code => '验证码（4–10位数字）';

  @override
  String get blue_check_send => '发送验证码';

  @override
  String get blue_check_confirm => '验证';

  @override
  String get blue_check_resend => '重新发送验证码';

  @override
  String get blue_check_restart => '重新开始 / 更换号码';

  @override
  String get blue_check_save => '保存个人资料';

  @override
  String blue_check_expires(int seconds) {
    return '验证码将在$seconds秒后失效';
  }

  @override
  String blue_check_wait(int seconds) {
    return '$seconds秒后可重新开始或重发';
  }

  @override
  String get blue_check_error_input => '请检查输入内容后重试。';

  @override
  String get blue_check_error_region => '请选择支持的国家或地区。';

  @override
  String get blue_check_error_network => '无法验证网络。请检查连接后重试。';

  @override
  String get blue_check_error_disabled => '暂时无法验证手机号。请稍后重试。';

  @override
  String get blue_check_error_conflict => '此请求与之前的请求冲突。请等待后重新开始。';

  @override
  String get blue_check_error_pending => '正在处理短信请求。重试可查询同一个请求。';

  @override
  String get blue_check_error_expired => '验证码已过期。请重新开始以获取新验证码。';

  @override
  String get blue_check_error_code => '验证码不正确。请检查短信后重试。';

  @override
  String get blue_check_error_limited => '尝试次数过多。请稍后重试。';

  @override
  String get blue_check_error_phone_in_use => '此号码已通过验证。请使用其他手机号码验证。';

  @override
  String get blue_check_change_number => '使用其他号码验证';

  @override
  String get blue_check_error_unavailable => '无法确认结果。请重试同一请求，或等待后重新开始。';

  @override
  String get achieve => '成就';

  @override
  String get ads_available_time => '下次可观看广告时间';

  @override
  String get anonymous => '匿名';

  @override
  String get anonymous_mode => '匿名模式';

  @override
  String get block_user_label => '屏蔽用户';

  @override
  String get button_cancel => '取消';

  @override
  String get button_complete => '完成';

  @override
  String get button_login => '登录';

  @override
  String get button_ok => '确认';

  @override
  String get comments => '评论';

  @override
  String get common_all => '全部';

  @override
  String get common_fail => '失败';

  @override
  String get common_retry_label => '再次尝试';

  @override
  String get common_success => '成功';

  @override
  String get common_text_no_data => '没有相关数据。';

  @override
  String get common_text_no_search_result => '未找到搜索结果。';

  @override
  String get common_text_search_error => '搜索过程中出现错误。';

  @override
  String get common_text_search_recent_label => '最近的搜索';

  @override
  String get common_text_search_result_label => '搜索结果';

  @override
  String get goonghap_activities_title => '建议开展的活动';

  @override
  String get goonghap_artist_no_birthdate => '由于没有该艺人的生日信息，无法查看缘分。';

  @override
  String get goonghap_agree_checkbox => '我同意在个人档案中存储我的性别和生日信息。';

  @override
  String get goonghap_analyze_start => '开始宫合分析';

  @override
  String get goonghap_analyzing => '分析宫合。';

  @override
  String get goonghap_analyzing_prepare => '准备工作';

  @override
  String get goonghap_birthday => '出生日期';

  @override
  String get goonghap_birthtime => '出生时间';

  @override
  String get goonghap_couple_style => '情侣款式';

  @override
  String get goonghap_duplicate_data_title => '已有的宫合数据';

  @override
  String get goonghap_gender => '性别';

  @override
  String get goonghap_gender_female => '女性';

  @override
  String get goonghap_gender_male => '男';

  @override
  String get goonghap_idol_style => '偶像风格';

  @override
  String get goonghap_new => '查看新宫合';

  @override
  String get goonghap_page_title => '宫合';

  @override
  String get goonghap_purchase_confirm_message => '使用100个星星糖果查看Goong-Hap结果。';

  @override
  String get goonghap_remain_star_candy => '剩余的糖果';

  @override
  String get goonghap_result_not_found => '这不是 Goong-Hap😔。';

  @override
  String get goonghap_share_hashtag =>
      '#Picnic #PICNIC #偶像宫合 #Goonghap #PICNIC宫合';

  @override
  String goonghap_share_message(String artistName) {
    return '我的闪亮化学宫合与 $artistName 的百分比是多少？?我的心在狂跳';
  }

  @override
  String get goonghap_snackbar_error => '出现错误。';

  @override
  String get goonghap_snackbar_need_gender => '请选择性别。';

  @override
  String get goonghap_snackbar_start => '开始分析宫合。';

  @override
  String get goonghap_style_title => '宫合样式';

  @override
  String get goonghap_time_slot1 => '老鼠的时刻|(23:00-01:00)|🐀';

  @override
  String get goonghap_time_slot10 => '鸡鸣时刻|(17:00-19:00)|🐔';

  @override
  String get goonghap_time_slot11 => '狗的时刻|(19:00-21:00)|🐕';

  @override
  String get goonghap_time_slot12 => '野猪的时刻|(21:00-23:00)|🐖';

  @override
  String get goonghap_time_slot2 => '牛的时刻|(01:00-03:00)|🐂';

  @override
  String get goonghap_time_slot3 => '虎啸龙吟|(03:00-05:00)|🐅';

  @override
  String get goonghap_time_slot4 => '兔子的时刻|(05:00-07:00)|🐇';

  @override
  String get goonghap_time_slot5 => '龙的时刻|(07:00-09:00)|🐉';

  @override
  String get goonghap_time_slot6 => '蛇的时刻|(09:00-11:00)|🐍';

  @override
  String get goonghap_time_slot7 => '马的时刻|(11:00-13:00)|🐎';

  @override
  String get goonghap_time_slot8 => '羊的时刻|(13:00-15:00)|🐑';

  @override
  String get goonghap_time_slot9 => '猴年春节|(15:00-17:00)|🐒';

  @override
  String get goonghap_tips_title => '宫合提示';

  @override
  String get goonghap_user_style => '用户风格';

  @override
  String get goonghap_waiting_message => '请稍候。';

  @override
  String get goonghap_warning_exit => '如果离开屏幕，则需要重新进行分析。';

  @override
  String get dialog_button_cancel => '取消';

  @override
  String get dialog_button_ok => '确认';

  @override
  String get dialog_caution => '注意事项 🚫';

  @override
  String get dialog_content_ads_exhausted => '所有广告已用尽。请下次再试。';

  @override
  String get dialog_content_login_required => '需要登录';

  @override
  String get dialog_message_can_resignup => '如果现在取消会员资格，何时可以重新加入？';

  @override
  String get dialog_message_purchase_failed => '您的购买出现错误，请稍后再试。';

  @override
  String get dialog_message_purchase_success => '您的购买已成功完成。';

  @override
  String get dialog_title_ads_exhausted => '用尽所有广告';

  @override
  String get dialog_title_vote_fail => '投票失败';

  @override
  String get dialog_will_delete_star_candy => '将删除的星星糖果';

  @override
  String get dialog_withdraw_message =>
      '如果您取消会员资格，您在 Picnic 上的星星糖果和账户信息将被立即删除，重新加入时将无法恢复您的现有信息和数据。';

  @override
  String get dialog_withdraw_title => '你确定要离开吗？';

  @override
  String get error_action_failed => '执行操作时发生错误。';

  @override
  String get error_content_parse => '解析内容时发生错误。';

  @override
  String get error_invalid_data => '数据无效。';

  @override
  String get error_network_connection => '检查网络连接。';

  @override
  String get error_request_timeout => '请求超时。';

  @override
  String get error_title => '错误';

  @override
  String get error_unknown => '出现未知错误。';

  @override
  String get faq_category_all => '全部';

  @override
  String get fortune_advice => '建议';

  @override
  String get fortune_button_title => '我的艺术家算命先生';

  @override
  String get fortune_career => '商业财富';

  @override
  String get fortune_health => '健康运势';

  @override
  String get fortune_honor => '荣誉';

  @override
  String get fortune_lack_of_star_candy_message => '奖励星星糖果不能在此使用。😥';

  @override
  String get fortune_lack_of_star_candy_title => '您没有足够的星糖。进入商店界面。';

  @override
  String get fortune_lucky_color => '幸运颜色';

  @override
  String get fortune_lucky_days => '一周中的幸运日';

  @override
  String get fortune_lucky_keyword => '幸运关键词';

  @override
  String get fortune_lucky_number => '幸运数字';

  @override
  String get fortune_money => '算命';

  @override
  String get fortune_month1 => '一月份的财富';

  @override
  String get fortune_month10 => '十月财富';

  @override
  String get fortune_month11 => '十一月的财富';

  @override
  String get fortune_month12 => '十二月财富';

  @override
  String get fortune_month2 => '二月财富';

  @override
  String get fortune_month3 => '三月财富';

  @override
  String get fortune_month4 => '四月财富';

  @override
  String get fortune_month5 => '五月财富';

  @override
  String get fortune_month6 => '六月财富';

  @override
  String get fortune_month7 => '七月财富';

  @override
  String get fortune_month8 => '八月财富';

  @override
  String get fortune_month9 => '九月财富';

  @override
  String get fortune_monthly => '财富》月刊';

  @override
  String get fortune_relationship => '人际关系';

  @override
  String get fortune_total_title => '综合财富';

  @override
  String get fortune_with_me => '与我的宫合';

  @override
  String get hint_library_add => '专辑名称';

  @override
  String get hint_nickname_input => '请输入昵称。';

  @override
  String get image_save_success => '图像已保存。';

  @override
  String get label_ads_exceeded => '您已超过此按钮的广告观看次数。';

  @override
  String get label_ads_get_star_candy => '从广告中获取星星糖果';

  @override
  String get label_ads_get_cotton_candy => '从广告中获取棉花糖';

  @override
  String free_charge_ads_reward(String reward) {
    return '+棉花糖 $reward 已获得';
  }

  @override
  String label_ads_limits(int hourly, int daily) {
    return '$hourly 每小时， $daily 每天';
  }

  @override
  String label_ads_limit_reached_hourly(int used, int limit) {
    return '已达到每小时上限（$used/$limit次）';
  }

  @override
  String label_ads_limit_reached_daily(int used, int limit) {
    return '已达到每天上限（$used/$limit次）';
  }

  @override
  String get label_ads_load_fail => '广告加载失败。请重试。';

  @override
  String get label_ads_temporarily_unavailable => '此广告暂时不可用。请尝试其他广告。';

  @override
  String get label_ads_sdk_init_fail => 'SDK 初始化失败。请重试。';

  @override
  String get label_ads_show_fail => '显示广告失败。请重试。';

  @override
  String get label_agreement_privacy => '同意收集和使用个人信息';

  @override
  String get label_agreement_terms => '接受使用条款';

  @override
  String get label_album_add => '添加新相册';

  @override
  String get label_article_comment_empty => '成为第一个发表评论的人！';

  @override
  String get label_asia_recommendation => '亚洲精选';

  @override
  String get label_bonus => '奖金';

  @override
  String get label_button_agreement => '接受';

  @override
  String get label_button_close => '닫기';

  @override
  String get label_button_recharge => '充电';

  @override
  String get label_button_view_policy => '查看政策';

  @override
  String get label_button_vote => '投票';

  @override
  String get label_celeb_gallery => '艺术家画廊';

  @override
  String get label_celeb_recommend => '艺术家推荐';

  @override
  String get label_checkbox_entire_use => '全面使用';

  @override
  String get label_draw_image => '赢取随机图片的机会';

  @override
  String get label_dropdown_oldest => '最老';

  @override
  String get label_dropdown_recent => '最新';

  @override
  String get label_global_recommendation => '全球精选';

  @override
  String get label_hint_comment => '发表评论。';

  @override
  String get label_home_current_vote => '当前进行中的投票';

  @override
  String get label_input_input => '输入';

  @override
  String get label_korean_recommendation => '韩国精选';

  @override
  String get label_last_provider => '最近';

  @override
  String get label_library_save => '拯救图书馆';

  @override
  String get label_library_tab_ai_photo => '人工智能照片';

  @override
  String get label_library_tab_library => '图书馆';

  @override
  String get label_library_tab_pic => 'PIC';

  @override
  String get label_loading_ads => '加载广告';

  @override
  String get label_mission_get_star_candy => '从任务中获取星星糖果';

  @override
  String get label_mission_get_bonus_star_candy => '从任务中获取奖励星星糖果';

  @override
  String free_charge_mission_reward(String reward) {
    return '+奖励星星糖果 $reward 已获得';
  }

  @override
  String get label_mission_short => '使命';

  @override
  String get label_moveto_celeb_gallery => '前往艺术家画廊';

  @override
  String get label_mypage_faq => '常见问答（FAQ）';

  @override
  String get label_mypage_logout => '退出登录';

  @override
  String get label_mypage_my_artist => '我的艺术家';

  @override
  String get label_mypage_no_artist => '无艺术家';

  @override
  String get label_mypage_notice => '公告';

  @override
  String get label_mypage_notifications => '通知箱';

  @override
  String get label_mypage_picnic_id => 'ID';

  @override
  String get label_mypage_privacy_policy => '隐私政策';

  @override
  String get label_mypage_setting => '设置';

  @override
  String get label_mypage_should_login => '请登录';

  @override
  String get label_mypage_terms_of_use => '使用条款';

  @override
  String get label_mypage_vote_history => '星星糖投票历史';

  @override
  String get label_mypage_withdrawal => '退出';

  @override
  String get label_no_celeb => '您还没有收藏任何艺术家！';

  @override
  String get label_pic_chart => 'PIC 图表';

  @override
  String get label_pic_pic_save_gallery => '保存到图库';

  @override
  String get label_read_more_comment => '更多评论';

  @override
  String get label_reply => '回复';

  @override
  String get label_retry => '重试';

  @override
  String get label_setting_alarm => '通知';

  @override
  String get label_setting_appinfo => '应用程序信息';

  @override
  String get label_setting_current_version => '当前版本';

  @override
  String get label_setting_event_alarm => '活动通知';

  @override
  String get label_setting_event_alarm_desc => '活动和事件。';

  @override
  String get label_setting_language => '语言设置';

  @override
  String get label_setting_push_alarm => '推送通知';

  @override
  String get label_setting_recent_version => '最新版本';

  @override
  String get label_setting_recent_version_up_to_date => '最新版本';

  @override
  String get label_setting_remove_cache => '删除高速缓冲存储器';

  @override
  String get label_setting_storage => '管理存储';

  @override
  String get label_star_candy_pouch => '星形糖果袋';

  @override
  String get label_tabbar_vote_active => '进行中';

  @override
  String get label_tabbar_vote_end => '退出';

  @override
  String label_time_ago_day(int day) {
    return '$day 日前';
  }

  @override
  String label_time_ago_hour(int hour) {
    return '$hour 小时前';
  }

  @override
  String get label_time_ago_right_now => '就在刚才';

  @override
  String get label_title_report => '提交报告';

  @override
  String get label_unlimited_rewards => '无限奖励';

  @override
  String get label_vote_end => '关闭投票';

  @override
  String get label_vote_reward_list => '奖励清单';

  @override
  String get label_vote_screen_title => '投票';

  @override
  String get label_vote_upcoming => '投票开始前';

  @override
  String get label_watch_ads_short => '观看';

  @override
  String get lable_my_celeb => '我的艺术家';

  @override
  String get message_error_occurred => '出现错误。';

  @override
  String get message_noitem_vote_active => '目前没有正在进行的投票。';

  @override
  String get message_noitem_vote_end => '目前没有已结束的投票。';

  @override
  String get message_noitem_vote_upcoming => '目前没有即将进行的投票。';

  @override
  String get message_pic_pic_save_fail => '保存图像失败。';

  @override
  String get message_pic_pic_save_success => '图像已保存。';

  @override
  String get message_store_products_load_failed => '无法加载商品列表，请稍后再试。';

  @override
  String get message_vote_is_ended => '投票结束';

  @override
  String get message_vote_is_upcoming => '这是一次即将进行的投票。';

  @override
  String get my_info => '我的信息';

  @override
  String get mypage_setting => '设置';

  @override
  String get nav_media => '媒体';

  @override
  String get nickname_validation_error => '20 个字符或更少，不包括特殊字符。';

  @override
  String get page_title_mypage => '我的页面';

  @override
  String get page_title_post_write => '创建一个职位';

  @override
  String get page_title_vote_detail => '投票';

  @override
  String get popup_label_delete => '删除';

  @override
  String get post_anonymous => '匿名张贴';

  @override
  String get post_board_already_exist => '一个已经存在的董事会。';

  @override
  String get post_board_create_request_complete => '您的开设留言板申请已完成。';

  @override
  String get post_board_create_request_condition => '*每个 ID 只能申请一个未成年人板。';

  @override
  String get post_board_request_label => '公开申请';

  @override
  String get post_comment_action_translate => '翻译';

  @override
  String get post_comment_content_more => '更多信息';

  @override
  String get post_comment_delete_confirm => '您确定要删除评论吗？';

  @override
  String get post_comment_delete_fail => '评论删除失败。';

  @override
  String get post_comment_deleted_comment => '这是一条已删除的评论。';

  @override
  String get post_comment_like_processing_fail => '处理失败。';

  @override
  String get post_comment_loading_fail => '评论加载失败。';

  @override
  String get post_comment_register_fail => '评论注册失败。';

  @override
  String get post_comment_registered_comment => '您的评论已被注册。';

  @override
  String get post_comment_reported_comment => '这是据报道的评论。';

  @override
  String get post_comment_translate_fail => '翻译失败。';

  @override
  String get post_comment_translated => '已翻译';

  @override
  String get post_comment_write_label => '写评论';

  @override
  String get post_content_placeholder => '请输入内容。';

  @override
  String get post_delete_scrap_confirm => '您想删除废料吗？';

  @override
  String get post_delete_scrap_title => '删除废料';

  @override
  String get post_flagged => '包含不当内容';

  @override
  String get post_go_to_boards => '进入董事会';

  @override
  String get post_header_publish => '出版';

  @override
  String get post_header_temporary_save => '草稿';

  @override
  String get post_hint_title => '请输入标题。';

  @override
  String get post_hyperlink => '超链接';

  @override
  String get post_insert_link => '插入链接';

  @override
  String get post_minor_board_condition => '请输入至少 5 个字符、不超过 20 个字符的描述。';

  @override
  String get post_minor_board_description => '小公告栏说明';

  @override
  String get post_minor_board_description_input => '请为您的未成年人板输入描述。';

  @override
  String get post_minor_board_name => '小板名称';

  @override
  String get post_minor_board_name_input => '请输入未成年人板的名称。';

  @override
  String get post_my_compatibilities => '我的宫合';

  @override
  String get post_my_written_post => '我撰写的文章';

  @override
  String get post_my_written_reply => '我写的评论';

  @override
  String get post_my_written_scrap => '我的废品';

  @override
  String get post_no_comment => '无评论。';

  @override
  String get post_not_found => '未找到任何帖子。';

  @override
  String get post_deleted_title => '已删除的帖子';

  @override
  String get post_deleted_desc => '此帖子已被作者删除。';

  @override
  String get post_report_fail => '报告没有通过。';

  @override
  String get post_report_label => '提交报告';

  @override
  String get post_report_other_input => '请输入任何其他原因。';

  @override
  String get post_report_reason_1 => '不雅帖子';

  @override
  String get post_report_reason_2 => '性别歧视和种族主义帖子';

  @override
  String get post_report_reason_3 => '包含冒犯性亵渎语言的帖子';

  @override
  String get post_report_reason_4 => '广告/宣传职位';

  @override
  String get post_report_reason_5 => '其他';

  @override
  String get post_report_reason_input => '请选择报告原因。';

  @override
  String get post_report_reason_label => '报告原因';

  @override
  String get post_report_success => '报告已完成。';

  @override
  String get post_title_placeholder => '请输入标题。';

  @override
  String get post_youtube_link => 'YouTube 链接';

  @override
  String get purchase_confirm_button => '购买';

  @override
  String get purchase_confirm_message => '您要购买以下商品吗？';

  @override
  String get purchase_confirm_title => '购买确认';

  @override
  String get previousTransactionPendingError => '您之前的付款仍在由商店处理。请稍后重试。';

  @override
  String get purchase_in_progress_message => '购买正在进行中。请稍等。';

  @override
  String get purchase_initializing_message => '购买正在进行中。请稍等。';

  @override
  String get purchase_cancelled_message => '购买已取消。';

  @override
  String get purchase_payment_amount => '支付金额';

  @override
  String get purchase_web_message =>
      '这是为无法使用应用程序付款的用户提供的付款窗口。\n 请提前复制随机 ID。\n 复制后，点击下面的按钮进行支付。';

  @override
  String get qna_content => 'Content';

  @override
  String get qna_create_page_title => '创建咨询';

  @override
  String get qna_no_inquiries => '没有找到咨询。按+按钮创建一个新的。';

  @override
  String get qna_status_closed => '已关闭';

  @override
  String get qna_status_open => 'Open';

  @override
  String get qna_submit_button => '提交咨询';

  @override
  String get qna_title => '标题';

  @override
  String get replies => '评论';

  @override
  String get reward => '奖励';

  @override
  String get save => '保存';

  @override
  String get seconds => '秒钟';

  @override
  String get share => '分享';

  @override
  String get text_community_board_search => '搜索艺术家板';

  @override
  String get text_community_post_search => '搜索';

  @override
  String get text_copied => '已复制。';

  @override
  String get ban_support_instruction => '请复制下面的日志并联系客户支持。';

  @override
  String get action_copy => '复制';

  @override
  String get text_draw_image => '确认整个图库中 1 张图片的所有权。';

  @override
  String get text_hint_search => '搜索艺术家';

  @override
  String get text_moveto_celeb_gallery => '导航至所选艺术家的主页。';

  @override
  String get text_need_recharge => '需要充电。';

  @override
  String get text_no_search_result => '没有搜索结果。';

  @override
  String get text_purchase_vat_included => '*价格包含增值税。';

  @override
  String get text_vote_complete => '投票结束';

  @override
  String text_vote_gap_behind_leader(String gap) {
    return '落后第 1 名 $gap 票！';
  }

  @override
  String text_vote_rank(int rank) {
    return '排名 $rank';
  }

  @override
  String get text_vote_rank_in_reward => '奖励排名';

  @override
  String get text_vote_where_is_my_bias => '我的最爱在哪？';

  @override
  String get title_dialog_library_add => '添加新相册';

  @override
  String get title_select_language => '选择语言';

  @override
  String get toast_bookmark_added => '已添加到书签。';

  @override
  String get toast_bookmark_removed => '已从书签中移除。';

  @override
  String get toast_max_five_celeb => '您最多可以添加五位自己的艺术家。';

  @override
  String get update_button => '更新';

  @override
  String get update_cannot_open_appstore => '我无法打开应用程序商店。';

  @override
  String get update_required_title => '需要更新。';

  @override
  String get views => '意见';

  @override
  String get vote_item_request_can_apply => '可申请';

  @override
  String get vote_item_request_search_artist => '搜索艺术家';

  @override
  String get vote_item_request_status => '申请状态';

  @override
  String get vote_item_request_status_approved => '已批准';

  @override
  String get vote_item_request_status_pending => '待处理';

  @override
  String get vote_item_request_status_rejected => '已拒绝';

  @override
  String get vote_item_request_submit => '提交';

  @override
  String get vote_item_request_title => '投票艺术家请求';

  @override
  String get vote_share_message => '投了赞成票！';

  @override
  String get vote_completed_message => '我已投票！';

  @override
  String get voting_share_benefit_text => '每 100 次投票可获得 1 颗奖励星星糖果！';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get loading => 'Loading...';

  @override
  String get retry => '重试';

  @override
  String get update => 'Update';

  @override
  String get ban_title => '设备已被暂停使用';

  @override
  String get ban_message => '因违反政策，该设备的使用已被暂时停用。';

  @override
  String get ban_contact => '如认为为误判，请联系客户支持。';

  @override
  String get goonghap_empty_state_title => '暂无缘分信息';

  @override
  String get goonghap_empty_state_subtitle => '创建你的第一个缘分吧！';

  @override
  String get goonghap_login_required_title => '需要登录';

  @override
  String get goonghap_login_required_subtitle => '请登录查看您的配对结果';

  @override
  String get goonghap_login_button => '登录';

  @override
  String get network_error_title => '网络错误';

  @override
  String get network_error_message => '请检查您的网络连接。';

  @override
  String get notice_pinned => 'Pinned';

  @override
  String get title_dialog_error => '错误';

  @override
  String get vote_item_request_waiting => 'Waiting';

  @override
  String get capture_failed => '截图失败';

  @override
  String get qna_submit_success => '咨询已成功提交。';

  @override
  String get qna_list_title => '咨询列表';

  @override
  String get starCandy100 => '100个星星糖';

  @override
  String get starCandy200 => '200个星星糖';

  @override
  String get starCandy600 => '600个星星糖';

  @override
  String get starCandy1000 => '1000个星星糖';

  @override
  String get starCandy2000 => '2000个星星糖';

  @override
  String get starCandy3000 => '3000个星星糖';

  @override
  String get starCandy4000 => '4000个星星糖';

  @override
  String get starCandy5000 => '5000个星星糖';

  @override
  String get update_required_message => '需要更新应用';

  @override
  String get vote_item_request_no_search_results => '没有投票申请的搜索结果';

  @override
  String get jma_voting_my_star_candy => '我的星星糖';

  @override
  String get jma_voting_usable_jma_votes => '可用JMA投票券';

  @override
  String get jma_voting_use_all => '全部使用';

  @override
  String get jma_voting_input_amount => '请输入星星糖数量。';

  @override
  String get jma_voting_daily_limit_error => '每天最多可投票5次。';

  @override
  String get jma_voting_exchange_failed => '兑换星星糖时发生错误。请重试。';

  @override
  String get jma_voting_daily_limit_title => '投票限制';

  @override
  String get jma_voting_exchange_failed_title => '兑换失败';

  @override
  String get expiring_bonus_candy_guide => '即将失效糖果说明';

  @override
  String get qna_form_title_hint => '请输入至少5个字的标题。';

  @override
  String get qna_form_content_hint => '请输入至少10个字的内容。';

  @override
  String get qna_attach_media => '附加照片/视频';

  @override
  String file_too_large_message(String fileName, int maxSize) {
    return '$fileName 文件大小不能超过 ${maxSize}MB。';
  }

  @override
  String get qna_submit_fail => '提交查询失败';

  @override
  String qna_file_size_limit_notice(int maxSize) {
    return '最大可附加${maxSize}MB的文件。';
  }

  @override
  String get qna_cannot_send_message_closed => '此查询已关闭，您不能再发送消息。';

  @override
  String get qna_message_sent_success => '消息已成功发送。';

  @override
  String get qna_message_sent_fail => '发送消息失败';

  @override
  String get qna_no_answer_yet => '还没有答案。请稍等。';

  @override
  String get qna_add_media_tooltip => '添加媒体';

  @override
  String get qna_load_fail_title => '加载查询失败';

  @override
  String get qna_category_label => '分类';

  @override
  String get qna_category_required => '请选择分类';

  @override
  String get qna_message_hint => '输入消息';

  @override
  String get label_my_vote_history => '我的投票历史';

  @override
  String get bonus_candy_example_2_expire =>
      '__THE_MONTH_AFTER_NEXT__月15日 00:00(KST)';

  @override
  String get bonus_candy_example_earn_date => '获得日期';

  @override
  String get vote_item_request_status_unknown => '未知';

  @override
  String get bonus_candy_expiration_policy_load_fail => '加载即将失效的奖励信息失败。';

  @override
  String get bonus_candy_example_1_expire => '__NEXT_MONTH__月15日 00:00(KST)';

  @override
  String get vote_item_request_status_in_progress => '正在处理中';

  @override
  String get bonus_candy_policy_2 =>
      '- 使用糖果时，将按失效日期临近的顺序依次扣除。（棉花糖->奖励星星糖->星星糖）';

  @override
  String goonghap_purchase_message(String artistName) {
    return '想知道我和$artistName的缘分分数吗？';
  }

  @override
  String get label_mypage_charge_history => '收费 (Admin)';

  @override
  String get goonghap_time_slot_unknown => '不知道';

  @override
  String get label_popup_hide_7days => '不查看 7 天';

  @override
  String get expiring_soon_bonus_candy => '即将失效的奖励星星糖';

  @override
  String get bonus_candy_expiration_policy_earn_period => '获得期间';

  @override
  String get message_setting_remove_cache => '缓存删除完成。';

  @override
  String get error_loading_more_comments => '加载评论时出现错误。';

  @override
  String get purchase_timeout_message => '购买处理时间过长。\\n请稍后重试。';

  @override
  String get purchase_payment_accepted_message =>
      '已收到您的付款。处理完成后，星星糖将自动到账。\n请勿重复付款。';

  @override
  String get purchase_payment_unconfirmed_message =>
      '尚未确认您的付款。您可能尚未在商店的付款页面完成付款。\n如果您已完成付款，处理完成后星星糖将自动到账，请勿重复付款。';

  @override
  String get purchase_payment_pending_message =>
      '您的付款尚未完成。如果您选择了现金或银行转账等需要时间的付款方式，请到相应地点完成付款。\n付款成功后星星糖将自动到账，请勿重复付款。';

  @override
  String get label_tabbar_vote_upcoming => '即将推出';

  @override
  String get bonus_candy_example_1_earn => '__MONTH__月10日 14:00(KST)';

  @override
  String get error_receipt_verification_failed => '收据验证失败。';

  @override
  String get vote_item_request_status_cancelled => '已取消';

  @override
  String get post_write_board_post => '创建一个职位';

  @override
  String get bonus_candy_policy_3 => '- 已失效的糖果无法恢复，请务必在期限内使用。';

  @override
  String get message_update_nickname_fail => '昵称更改失败。\n请选择其他昵称。';

  @override
  String get bonus_candy_expiration_time_title => '失效时间说明';

  @override
  String get post_comment_action_show_translation => '查看翻译';

  @override
  String get fortune_lucky_direction => '财富的方向';

  @override
  String get error_message_login_failed => '登录时发生错误。';

  @override
  String get dialog_withdraw_button_ok => '退订';

  @override
  String get goonghap_birthtime_subtitle => '(可选)';

  @override
  String get title_dialog_success => '成功';

  @override
  String get bonus_candy_policy_title => 'Picnic! 糖果政策';

  @override
  String get bonus_candy_example_expiration_date => '失效日期';

  @override
  String get label_tab_free_charge_station => '免费充电站';

  @override
  String get error_user_not_authenticated => '需要登录。请重新登录。';

  @override
  String get text_dialog_vote_amount_should_not_zero => '票数不能为零。';

  @override
  String get message_agreement_success => '条款接受完毕。';

  @override
  String get bonus_candy_earn_period_1_to_14 =>
      '01日 00:00:00(KST) ~ 14日 23:59:59(KST)';

  @override
  String get goonghap_snackbar_need_birthday => '请输入您的出生日期。';

  @override
  String update_recommend_text(String version) {
    return '新版本 ($version) 已发布。';
  }

  @override
  String get error_product_not_found => '我们找不到已购买的产品。';

  @override
  String get label_popup_close => '关闭';

  @override
  String get jma_voting_info_text =>
      '-奖励星星糖每天最多可用于JMA投票5次。\n-所需星星糖会自动转换。（30星星糖 = 1 JMA投票）\n-参与投票时将自动报名雅加达演唱会。';

  @override
  String get vote_item_request_search_artist_hint => '搜索艺术家或乐队';

  @override
  String get bonus_candy_expiration_month_after_next => '下下个月15日 00:00:00(KST)';

  @override
  String get post_comment_action_show_original => '查看全文';

  @override
  String get goonghap_snackbar_need_profile_save_agree => '同意保存您的个人资料。';

  @override
  String get qna_content_min_length => '咨询内容至少需要10个字符';

  @override
  String get post_ask_go_to_temporary_save_list => '想进入草稿列表吗？';

  @override
  String get label_pic_pic_synthesizing_image => '合成图像...';

  @override
  String get label_tab_buy_star_candy => '购买星星糖';

  @override
  String jma_voting_max_votes_exceeded(int maxVotes) {
    return '当前最多可投票数为$maxVotes票。';
  }

  @override
  String jma_voting_daily_limit_remaining(int remaining, int max) {
    return '今天剩余奖励投票次数：$remaining次（最多$max次）';
  }

  @override
  String get post_temporary_save_complete => '草案完成。';

  @override
  String get bonus_candy_example_title => 'Example';

  @override
  String get label_pic_pic_initializing_camera => '初始化摄像机...';

  @override
  String get post_write_post_recommend_write => '请创建一个帖子。';

  @override
  String get jma_voting_daily_limit_exhausted => '今天的奖励投票次数已全部用完。';

  @override
  String get bonus_candy_policy_1 => '- 奖励星星糖和棉花糖均设有失效期限。';

  @override
  String get goonghap_perfect_score_exists_title => '已获胜比赛数据';

  @override
  String get goonghap_duplicate_data_message => '相同条件下的宫合数据已经存在。';

  @override
  String label_time_ago_minute(int minute) {
    return '$minute 分钟前';
  }

  @override
  String update_required_text(String version) {
    return '您需要更新到新版本 ($version)。';
  }

  @override
  String jma_voting_star_candy_shortage(int shortage) {
    return '还差$shortage个星星糖。';
  }

  @override
  String get bonus_candy_earn_period_15_to_end =>
      '15日 00:00:00(KST) ~ 月末 23:59:59(KST)';

  @override
  String get error_message_withdrawal => '已取消订阅的会员。';

  @override
  String text_achievement(int count) {
    return '到目前为止，您已实现 $count 目标！🎉';
  }

  @override
  String get withdrawal_success => '退订已成功处理。';

  @override
  String get withdrawal_failed => '账号注销失败，请稍后重试。';

  @override
  String get vote_item_request_already_applied_artist => '您已为该艺术家提交过申请。';

  @override
  String get bonus_candy_expiration_policy_expiration_date => '失效时间';

  @override
  String get bonus_candy_example_2_earn => '__MONTH__月20日 14:00(KST)';

  @override
  String get message_agreement_fail => '需要同意条款';

  @override
  String get vote_item_request_button => '推荐候选人';

  @override
  String get bonus_candy_expiration_next_month => '下个月15日 00:00:00(KST)';

  @override
  String get error_delete_post => '删除帖子时出现错误。';

  @override
  String get qna_title_min_length => '标题至少需要5个字符';

  @override
  String get message_update_nickname_success => '您的昵称已成功更改。';

  @override
  String get goonghap_new_ask => '想看看新的配对吗？';

  @override
  String post_replying_comment(String nickname) {
    return '回复 $nickname...';
  }

  @override
  String get button_pic_pic_save => '保存';

  @override
  String get goonghap_perfect_score_exists =>
      '请注意，此条件的宫合数据已获得奖励，因此我们无法再颁发额外奖励。';

  @override
  String get post_minor_board_create_request_message_input => '输入要求打开留言板的信息。';

  @override
  String get fortune_purchase_by_star_candy => '请向 Star Candy 查询';

  @override
  String get post_minor_board_create_request_message_condition =>
      '请在申请开设留言板的信息中至少包含 10 个字符。';

  @override
  String get post_board_create_request_reviewing => '审查开板申请';

  @override
  String get post_minor_board_create_request_message => '* 请求开设留言板的信息。';

  @override
  String get goonghap_purchase_confirm_title => '用星星糖果购买';

  @override
  String get post_board_create_request_label => '申请开设一个板块';

  @override
  String get qna_auto_close_after_14_days_notice => '14天内如无进一步交流，咨询将自动关闭。';

  @override
  String get qna_status_received => '已接收';

  @override
  String get qna_status_in_progress => '处理中';

  @override
  String get qna_status_resolved => '已解决';

  @override
  String get ad_close_confirm_title => '要关闭广告吗？';

  @override
  String get ad_close_confirm_message => '现在关闭将无法获得奖励。确定要关闭吗？';

  @override
  String get ad_more_info_button => '了解更多';

  @override
  String get ad_reward_success_message => '已发放奖励。';

  @override
  String get weekly_vote_info_title => '🎖️ 每周投票指南';

  @override
  String get weekly_vote_info_body =>
      'Picnic 的 Hall of Fame Award 每周开启！\n\n每周的获胜艺人将自动登记为年末 \'Hall of Fame Award\' 的候选人，\n\n全年共评选出50名每周优胜者。\n\n（※ 已获胜的艺人在当年将不再作为每周投票候选人。）';

  @override
  String get weekly_vote_info_link => '什么是周投票?';

  @override
  String get label_setting_patch_section_title => '补丁状态';

  @override
  String get label_setting_patch_check_button => '检查补丁';

  @override
  String get label_setting_patch_apply_button => '应用更新';

  @override
  String get label_setting_patch_checking => 'Checking...';

  @override
  String label_setting_patch_last_checked(String time) {
    return '上次检查：$time';
  }

  @override
  String get label_setting_patch_status_restart_required => '更新准备就绪（需要重启）';

  @override
  String get label_setting_patch_status_downloaded => '更新下载完成';

  @override
  String get label_setting_patch_status_available => '有可用更新';

  @override
  String label_setting_patch_status_current_patch(int patchNumber) {
    return '当前补丁：$patchNumber';
  }

  @override
  String get label_setting_patch_status_none => '未应用任何补丁';

  @override
  String get message_setting_patch_restart_hint => '新补丁已下载完成，点击重启以应用更新。';

  @override
  String get message_setting_patch_restart_hint_ios =>
      '新更新已下载完成，请关闭应用后重新打开以应用更新。';

  @override
  String get message_setting_patch_web_not_supported => '网页环境下无法使用补丁。';

  @override
  String get message_setting_patch_update_available => '有新补丁可用。';

  @override
  String get message_setting_patch_update_success =>
      'Patch update complete! Restart the app.';

  @override
  String get message_setting_patch_restarting => '正在重启应用...';

  @override
  String message_setting_patch_update_failed(String error) {
    return '补丁应用失败：$error';
  }

  @override
  String message_setting_patch_status_failed(String error) {
    return '补丁状态检查失败：$error';
  }

  @override
  String get message_setting_patch_status_unavailable => '无法确认补丁状态。请稍后再试。';

  @override
  String get message_setting_patch_up_to_date => '您已使用最新补丁。';

  @override
  String get message_patch_download_complete => '更新已准备就绪，切换应用时将自动应用。';

  @override
  String get message_patch_applied => '应用已更新到最新版本。';

  @override
  String get dialog_setting_restart_title => '重启应用';

  @override
  String get dialog_setting_restart_body => '新更新已准备就绪，将重启应用以应用更改。\n\n是否继续？';

  @override
  String get button_restart => '重启';

  @override
  String get button_update => '更新';

  @override
  String get notification_patch_update_ready_title => '更新准备就绪';

  @override
  String get notification_patch_update_ready_body => '请关闭并重新打开应用以应用更新。';

  @override
  String get notification_patch_downloaded_title => '更新下载完成';

  @override
  String get notification_patch_downloaded_body => '请重启应用以应用更新。';

  @override
  String label_setting_patch_number(int patchNumber) {
    return ' / 补丁：$patchNumber';
  }

  @override
  String get vote_item_request_search_initial_guide => '搜索要申请的艺术家';

  @override
  String get vote_item_request_search_try_other_keyword => '请尝试其他关键词搜索';

  @override
  String get goong_hap_what_is => '什么是宫合？';

  @override
  String get goong_hap_title => '宫合 (Goong-Hap)';

  @override
  String get goong_hap_subtitle => '你和偶像的命中注定是？';

  @override
  String get goong_hap_tradition_title => '韩国传统文化';

  @override
  String get goong_hap_tradition_desc =>
      '宫合是传承数百年的韩国传统文化。通过出生日期来了解两人之间命定缘分的特别方法！';

  @override
  String get goong_hap_kpop_title => '我和K-POP艺人的缘分';

  @override
  String get goong_hap_kpop_desc => '我和喜欢的偶像有多合适？快来看看你和偶像的命定缘分吧！';

  @override
  String get goong_hap_fun_title => '追星的新乐趣';

  @override
  String get goong_hap_fun_desc => '和朋友比较缘分分数，分享给大家！谁和偶像最有缘？';

  @override
  String get goong_hap_notice => '宫合结果仅供娱乐！和K-POP一起体验韩国传统文化吧';

  @override
  String get goong_hap_close_button => '关闭';

  @override
  String get goong_hap_zodiac_title => '十二地支与时辰';

  @override
  String get goong_hap_zodiac_desc => '宫合中出生时间也很重要！在韩国，有用12种动物来划分时间的传统。';

  @override
  String get goong_hap_zodiac_subtitle => '按出生时间的12种动物';

  @override
  String get goong_hap_zodiac_rat => '🐭 子时 (鼠) 23:00~01:00';

  @override
  String get goong_hap_zodiac_ox => '🐮 丑时 (牛) 01:00~03:00';

  @override
  String get goong_hap_zodiac_tiger => '🐯 寅时 (虎) 03:00~05:00';

  @override
  String get goong_hap_zodiac_rabbit => '🐰 卯时 (兔) 05:00~07:00';

  @override
  String get goong_hap_zodiac_dragon => '🐲 辰时 (龙) 07:00~09:00';

  @override
  String get goong_hap_zodiac_snake => '🐍 巳时 (蛇) 09:00~11:00';

  @override
  String get goong_hap_zodiac_horse => '🐴 午时 (马) 11:00~13:00';

  @override
  String get goong_hap_zodiac_sheep => '🐑 未时 (羊) 13:00~15:00';

  @override
  String get goong_hap_zodiac_monkey => '🐒 申时 (猴) 15:00~17:00';

  @override
  String get goong_hap_zodiac_rooster => '🐔 酉时 (鸡) 17:00~19:00';

  @override
  String get goong_hap_zodiac_dog => '🐶 戌时 (狗) 19:00~21:00';

  @override
  String get goong_hap_zodiac_pig => '🐷 亥时 (猪) 21:00~23:00';

  @override
  String get patch_update_ready_title => '更新准备就绪';

  @override
  String get patch_update_ios_message => '新更新已下载完成。请关闭并重新打开应用以应用更新。';

  @override
  String get patch_update_android_message => '新更新已下载完成。是否立即重启应用以应用更新？';

  @override
  String get patch_button_later => '稍后';

  @override
  String get patch_button_restart => '重启';

  @override
  String get patch_button_ok => '确定';

  @override
  String get patch_update_ios_message_detailed => '新更新已下载完成，准备就绪。请完全关闭应用后重新打开。';

  @override
  String patch_auto_restart_countdown(int seconds) {
    return '$seconds秒后自动重启...';
  }

  @override
  String get patch_ios_how_to_close_title => '如何关闭应用:';

  @override
  String get patch_ios_how_to_close_step1 => '1. 从屏幕底部向上滑动';

  @override
  String get patch_ios_how_to_close_step2 => '2. 在应用切换界面找到此应用';

  @override
  String get patch_ios_how_to_close_step3 => '3. 向上滑动关闭应用';

  @override
  String get patch_button_restart_now => '立即重启';

  @override
  String get patch_button_understood => '知道了';

  @override
  String get notifications_mark_all_read => '全部已读';

  @override
  String get error_anti_abuse_ad_title => '观看广告';

  @override
  String get error_anti_abuse_ad_message => '暂时无法观看广告，请稍后再试。';

  @override
  String get error_anti_abuse_signup_title => '注册受限';

  @override
  String get error_anti_abuse_signup_message =>
      '由于检测到可疑活动，注册暂时受限。如果是您本人，请联系客服。';

  @override
  String get error_anti_abuse_attendance_title => '签到';

  @override
  String get error_anti_abuse_attendance_message => '签到出现问题，请稍后再试。';

  @override
  String get error_anti_abuse_artist_request_title => '艺人申请';

  @override
  String get error_anti_abuse_artist_request_message => '暂时无法申请艺人，请稍后再试。';

  @override
  String get button_cs_inquiry => '联系客服';

  @override
  String get wallet_star_candy => '星星糖';

  @override
  String get wallet_bonus_star_candy => '奖励星星糖';

  @override
  String get bonus_star_candy_expiration_guide => '奖励星星糖失效时间说明';

  @override
  String get wallet_cotton_candy => '棉花糖';

  @override
  String wallet_cotton_expires_today(String amount) {
    return '今日失效 $amount';
  }

  @override
  String wallet_cotton_next_expiry(String date) {
    return '下次失效 $date';
  }

  @override
  String get wallet_load_failed => '无法加载钱包信息。';

  @override
  String get wallet_history_title => '糖果记录';

  @override
  String get wallet_history_empty => '暂无记录。';

  @override
  String get candy_boost_day => '糖果加倍日';

  @override
  String get candy_boost_exact_double => '基础发放 + 额外奖励100%';

  @override
  String get candy_boost_extra_bonus => '基础发放 + 额外奖励';

  @override
  String candy_boost_multiplier(String multiplier) {
    return '$multiplier倍奖励';
  }

  @override
  String get candy_boost_promotion_checking => '正在确认促销活动';

  @override
  String get candy_boost_purchase_pending => '同一商品的购买正在处理中。';

  @override
  String get candy_boost_late_purchase_explanation => '认证耗时比预期长，但购买已正常完成。';

  @override
  String candy_boost_total_multiplier(String multiplier) {
    return '活动奖励 +$multiplier%';
  }

  @override
  String get purchase_reward_base => '基础发放';

  @override
  String get purchase_reward_base_short => '基础';

  @override
  String get purchase_reward_event_short => '活动';

  @override
  String get purchase_reward_product_bonus => '基础奖励';

  @override
  String get purchase_reward_event_bonus => '活动奖励';

  @override
  String get purchase_reward_expected_total => '预计合计';

  @override
  String get purchase_reward_total_short => '合计';

  @override
  String purchase_current_balance(Object amount) {
    return '当前余额 $amount';
  }

  @override
  String purchase_expected_balance(Object amount) {
    return '购买后预计 $amount';
  }

  @override
  String purchase_reward_plus_amount(String amount) {
    return '+$amount';
  }

  @override
  String get purchase_reward_estimate_note => '此为预计数量。最终发放数量以支付完成时的服务器结果为准。';

  @override
  String candy_reward_receipt_total(String amount) {
    return '共获得$amount';
  }

  @override
  String get ad_reward_pending => '正在确认奖励';

  @override
  String get ad_reward_granted => '已获得棉花糖';

  @override
  String get ad_reward_not_granted => '奖励未发放';

  @override
  String get candy_reward_receipt_title => '糖果已到账！';

  @override
  String get candy_reward_receipt_confirm => '确认';

  @override
  String candy_reward_receipt_amount(String amount) {
    return '+$amount';
  }

  @override
  String candy_reward_receipt_balance(String amount) {
    return '当前持有 $amount';
  }

  @override
  String candy_reward_receipt_purchase_balance(Object amount) {
    return '购买后持有 $amount';
  }

  @override
  String get candy_reward_receipt_balance_unavailable => '余额稍后将自动更新';

  @override
  String candy_reward_receipt_expiry(String date) {
    return '$date 失效';
  }

  @override
  String candy_reward_receipt_semantics(
    String currency,
    String granted,
    String balance,
  ) {
    return '$currency，发放 $granted，当前持有 $balance';
  }

  @override
  String candy_reward_receipt_semantics_balance_unavailable(
    String currency,
    String granted,
  ) {
    return '$currency，发放 $granted，余额稍后更新';
  }

  @override
  String candy_reward_receipt_semantics_with_expiry(
    String receipt,
    String expiry,
  ) {
    return '$receipt，$expiry';
  }

  @override
  String expiring_today_cotton_only(String cotton) {
    return '今日失效：棉花糖 $cotton';
  }

  @override
  String expiring_today_cotton_and_bonus(String cotton, String bonus) {
    return '今日失效：棉花糖 $cotton + 奖励星星糖 $bonus';
  }

  @override
  String get cotton_candy_daily_expiry_notice => '每天 00:00:00（KST）失效。';

  @override
  String get expiry_quantity_currency => '货币';

  @override
  String get expiry_quantity_date => '到期日';

  @override
  String get expiry_quantity_amount => '数量';

  @override
  String get expiry_tonight_at_midnight => '今晚午夜';

  @override
  String get expiry_policy_guide => '到期政策';

  @override
  String get expiry_quantity_title => '我的即将到期糖果';

  @override
  String get expiry_quantity_description => '当前账户中预计到期的数量。';

  @override
  String get expiry_policy_description => '各货币的到期标准。';

  @override
  String get bonus_expiry_policy_summary =>
      '1～14日获得的部分于下月15日到期；15日至月底获得的部分于下下月15日00:00（KST）到期。';

  @override
  String get error_ad_device_account_restricted_message =>
      '此账号在此设备上的广告使用权限暂时受到限制。';

  @override
  String get profile_photo_change => '更换头像';

  @override
  String purchase_reward_blue_estimate(String amount) {
    return '蓝色认证预计 $amount';
  }

  @override
  String get wallet_blue_purchase_bonus => '蓝色认证购买奖励';

  @override
  String get shortform_playback_consent_title => '短视频观看分析（可选）';

  @override
  String get shortform_playback_consent_description =>
      'PICNIC会将应用内短视频广告的展示信息和实际播放时长关联到您的账户，用于按艺人、粉丝群体和地区统计观看情况。此选项仅适用于此设备上的当前账户，在应用重启或24小时后到期，以先发生者为准。关闭后将停止后续数据收集。广告奖励不受影响。';

  @override
  String get shortform_playback_consent_error =>
      '无法保存设置。分析已关闭，重启应用后也会保持关闭。请重试。';
}

/// The translations for Chinese, as used in Taiwan (`zh_TW`).
class AppLocalizationsZhTw extends AppLocalizationsZh {
  AppLocalizationsZhTw() : super('zh_TW');

  @override
  String get blue_check_title => '藍色認證';

  @override
  String get blue_check_phone_status => '手機驗證';

  @override
  String get blue_check_phone_complete => '已驗證';

  @override
  String get blue_check_phone_incomplete => '未驗證';

  @override
  String get blue_check_bonus_status => '購買獎勵';

  @override
  String get blue_check_bonus_eligible => '符合資格';

  @override
  String get blue_check_bonus_ineligible => '不符合資格';

  @override
  String get blue_check_bonus_setup_needed => '需補齊個人資料';

  @override
  String get blue_check_start_verification => '驗證手機';

  @override
  String get blue_check_enter_profile => '填寫個人資料';

  @override
  String get blue_check_verified => '手機號碼已驗證';

  @override
  String get blue_check_benefit_setup => '請補齊領取權益所需的個人資料。認證標記與權益資格分別判定。';

  @override
  String get blue_check_privacy => '手機號碼用於傳送驗證簡訊及防止濫用。';

  @override
  String get blue_check_region => '國家 / 地區';

  @override
  String get blue_check_phone => '手機號碼';

  @override
  String get blue_check_code => '驗證碼（4–10位數字）';

  @override
  String get blue_check_send => '傳送驗證碼';

  @override
  String get blue_check_confirm => '驗證';

  @override
  String get blue_check_resend => '重新傳送驗證碼';

  @override
  String get blue_check_restart => '重新開始 / 更換號碼';

  @override
  String get blue_check_save => '儲存個人資料';

  @override
  String blue_check_expires(int seconds) {
    return '驗證碼將於$seconds秒後失效';
  }

  @override
  String blue_check_wait(int seconds) {
    return '$seconds秒後可重新開始或重送';
  }

  @override
  String get blue_check_error_input => '請檢查輸入內容後重試。';

  @override
  String get blue_check_error_region => '請選擇支援的國家或地區。';

  @override
  String get blue_check_error_network => '無法驗證網路。請檢查連線後重試。';

  @override
  String get blue_check_error_disabled => '暫時無法驗證手機號碼。請稍後重試。';

  @override
  String get blue_check_error_conflict => '此請求與先前的請求衝突。請等待後重新開始。';

  @override
  String get blue_check_error_pending => '正在處理簡訊請求。重試可查詢同一個請求。';

  @override
  String get blue_check_error_expired => '驗證碼已過期。請重新開始以取得新驗證碼。';

  @override
  String get blue_check_error_code => '驗證碼不正確。請檢查簡訊後重試。';

  @override
  String get blue_check_error_limited => '嘗試次數過多。請稍後重試。';

  @override
  String get blue_check_error_phone_in_use => '此號碼已通過驗證。請使用其他手機號碼驗證。';

  @override
  String get blue_check_change_number => '使用其他號碼驗證';

  @override
  String get blue_check_error_unavailable => '無法確認結果。請重試同一請求，或等待後重新開始。';

  @override
  String get achieve => '成就';

  @override
  String get ads_available_time => '下次可觀看廣告時間';

  @override
  String get anonymous => '匿名';

  @override
  String get anonymous_mode => '匿名模式';

  @override
  String get block_user_label => '屏蔽用戶';

  @override
  String get button_cancel => '取消';

  @override
  String get button_complete => '完成';

  @override
  String get button_login => '登入';

  @override
  String get button_ok => '確認';

  @override
  String get comments => '評論';

  @override
  String get common_all => '全部';

  @override
  String get common_fail => '失敗';

  @override
  String get common_retry_label => '再次嘗試';

  @override
  String get common_success => '成功';

  @override
  String get common_text_no_data => '沒有相關資料。';

  @override
  String get common_text_no_search_result => '未找到搜尋結果。';

  @override
  String get common_text_search_error => '搜尋過程中出現錯誤。';

  @override
  String get common_text_search_recent_label => '最近的搜尋';

  @override
  String get common_text_search_result_label => '搜尋結果';

  @override
  String get goonghap_activities_title => '建議開展的活動';

  @override
  String get goonghap_artist_no_birthdate => '由於沒有該藝人的生日資訊，無法查看緣分。';

  @override
  String get goonghap_agree_checkbox => '我同意在個人檔案中儲存我的性別和生日資訊。';

  @override
  String get goonghap_analyze_start => '開始宮合分析';

  @override
  String get goonghap_analyzing => '分析宮合。';

  @override
  String get goonghap_analyzing_prepare => '準備工作';

  @override
  String get goonghap_birthday => '出生日期';

  @override
  String get goonghap_birthtime => '出生時間';

  @override
  String get goonghap_couple_style => '情侶款式';

  @override
  String get goonghap_duplicate_data_title => '已有的宮合資料';

  @override
  String get goonghap_gender => '性別';

  @override
  String get goonghap_gender_female => '女性';

  @override
  String get goonghap_gender_male => '男';

  @override
  String get goonghap_idol_style => '偶像風格';

  @override
  String get goonghap_new => '查看新宮合';

  @override
  String get goonghap_page_title => '宮合';

  @override
  String get goonghap_purchase_confirm_message => '使用100個星星糖果檢視宮合結果。';

  @override
  String get goonghap_remain_star_candy => '剩餘的糖果';

  @override
  String get goonghap_result_not_found => '這不是 宮合😔。';

  @override
  String get goonghap_share_hashtag =>
      '#Picnic #PICNIC #偶像宮合 #Goonghap #PICNIC宮合';

  @override
  String goonghap_share_message(String artistName) {
    return '我的閃亮化學宮合與 $artistName 的百分比是多少？?我的心在狂跳';
  }

  @override
  String get goonghap_snackbar_error => '出現錯誤。';

  @override
  String get goonghap_snackbar_need_gender => '請選擇性別。';

  @override
  String get goonghap_snackbar_start => '開始分析宮合。';

  @override
  String get goonghap_style_title => '宮合樣式';

  @override
  String get goonghap_time_slot1 => '老鼠的時刻|(23:00-01:00)|🐀';

  @override
  String get goonghap_time_slot10 => '雞鳴時刻|(17:00-19:00)|🐔';

  @override
  String get goonghap_time_slot11 => '狗的時刻|(19:00-21:00)|🐕';

  @override
  String get goonghap_time_slot12 => '野豬的時刻|(21:00-23:00)|🐖';

  @override
  String get goonghap_time_slot2 => '牛的時刻|(01:00-03:00)|🐂';

  @override
  String get goonghap_time_slot3 => '虎嘯龍吟|(03:00-05:00)|🐅';

  @override
  String get goonghap_time_slot4 => '兔子的時刻|(05:00-07:00)|🐇';

  @override
  String get goonghap_time_slot5 => '龍的時刻|(07:00-09:00)|🐉';

  @override
  String get goonghap_time_slot6 => '蛇的時刻|(09:00-11:00)|🐍';

  @override
  String get goonghap_time_slot7 => '馬的時刻|(11:00-13:00)|🐎';

  @override
  String get goonghap_time_slot8 => '羊的時刻|(13:00-15:00)|🐑';

  @override
  String get goonghap_time_slot9 => '猴年春節|(15:00-17:00)|🐒';

  @override
  String get goonghap_tips_title => '宮合提示';

  @override
  String get goonghap_user_style => '用戶風格';

  @override
  String get goonghap_waiting_message => '請稍候。';

  @override
  String get goonghap_warning_exit => '如果離開螢幕，則需要重新進行分析。';

  @override
  String get dialog_button_cancel => '取消';

  @override
  String get dialog_button_ok => '確認';

  @override
  String get dialog_caution => '注意事項 🚫';

  @override
  String get dialog_content_ads_exhausted => '所有廣告已用盡。請下次再試。';

  @override
  String get dialog_content_login_required => '需要登入';

  @override
  String get dialog_message_can_resignup => '如果現在取消會員資格，何時可以重新加入？';

  @override
  String get dialog_message_purchase_failed => '您的購買出現錯誤，請稍後再試。';

  @override
  String get dialog_message_purchase_success => '您的購買已成功完成。';

  @override
  String get dialog_title_ads_exhausted => '用盡所有廣告';

  @override
  String get dialog_title_vote_fail => '投票失敗';

  @override
  String get dialog_will_delete_star_candy => '將刪除的星星糖果';

  @override
  String get dialog_withdraw_message =>
      '如果您取消會員資格，您在 Picnic 上的星星糖果和賬戶資訊將被立即刪除，重新加入時將無法恢復您的現有資訊和資料。';

  @override
  String get dialog_withdraw_title => '你確定要離開嗎？';

  @override
  String get error_action_failed => '執行操作時發生錯誤。';

  @override
  String get error_content_parse => '解析內容時發生錯誤。';

  @override
  String get error_invalid_data => '資料無效。';

  @override
  String get error_network_connection => '檢查網路連線。';

  @override
  String get error_request_timeout => '請求超時。';

  @override
  String get error_title => '錯誤';

  @override
  String get error_unknown => '出現未知錯誤。';

  @override
  String get faq_category_all => '全部';

  @override
  String get fortune_advice => '建議';

  @override
  String get fortune_button_title => '我的藝術家算命先生';

  @override
  String get fortune_career => '商業財富';

  @override
  String get fortune_health => '健康運勢';

  @override
  String get fortune_honor => '榮譽';

  @override
  String get fortune_lack_of_star_candy_message => '獎勵星星糖果不能在此使用。😥';

  @override
  String get fortune_lack_of_star_candy_title => '您沒有足夠的星糖。進入商店介面。';

  @override
  String get fortune_lucky_color => '幸運顏色';

  @override
  String get fortune_lucky_days => '一週中的幸運日';

  @override
  String get fortune_lucky_keyword => '幸運關鍵詞';

  @override
  String get fortune_lucky_number => '幸運數字';

  @override
  String get fortune_money => '算命';

  @override
  String get fortune_month1 => '一月份的財富';

  @override
  String get fortune_month10 => '十月財富';

  @override
  String get fortune_month11 => '十一月的財富';

  @override
  String get fortune_month12 => '十二月財富';

  @override
  String get fortune_month2 => '二月財富';

  @override
  String get fortune_month3 => '三月財富';

  @override
  String get fortune_month4 => '四月財富';

  @override
  String get fortune_month5 => '五月財富';

  @override
  String get fortune_month6 => '六月財富';

  @override
  String get fortune_month7 => '七月財富';

  @override
  String get fortune_month8 => '八月財富';

  @override
  String get fortune_month9 => '九月財富';

  @override
  String get fortune_monthly => '財富》月刊';

  @override
  String get fortune_relationship => '人際關係';

  @override
  String get fortune_total_title => '綜合財富';

  @override
  String get fortune_with_me => '與我的宮合';

  @override
  String get hint_library_add => '專輯名稱';

  @override
  String get hint_nickname_input => '請輸入暱稱。';

  @override
  String get image_save_success => '影象已儲存。';

  @override
  String get label_ads_exceeded => '您已超過此按鈕的廣告觀看次數。';

  @override
  String get label_ads_get_star_candy => '從廣告中獲取星星糖果';

  @override
  String get label_ads_get_cotton_candy => '從廣告中獲取棉花糖';

  @override
  String free_charge_ads_reward(String reward) {
    return '+棉花糖 $reward 已獲得';
  }

  @override
  String label_ads_limits(int hourly, int daily) {
    return '$hourly 每小時， $daily 每天';
  }

  @override
  String label_ads_limit_reached_hourly(int used, int limit) {
    return '已達到每小時上限（$used/$limit次）';
  }

  @override
  String label_ads_limit_reached_daily(int used, int limit) {
    return '已達到每天上限（$used/$limit次）';
  }

  @override
  String get label_ads_load_fail => '廣告載入失敗。請重試。';

  @override
  String get label_ads_temporarily_unavailable => '此廣告暫時無法使用。請嘗試其他廣告。';

  @override
  String get label_ads_sdk_init_fail => 'SDK 初始化失敗。請重試。';

  @override
  String get label_ads_show_fail => '顯示廣告失敗。請重試。';

  @override
  String get label_agreement_privacy => '同意收集和使用個人資訊';

  @override
  String get label_agreement_terms => '接受使用條款';

  @override
  String get label_album_add => '新增新相簿';

  @override
  String get label_article_comment_empty => '成為第一個發表評論的人！';

  @override
  String get label_asia_recommendation => '亞洲精選';

  @override
  String get label_bonus => '獎金';

  @override
  String get label_button_agreement => '接受';

  @override
  String get label_button_close => '닫기';

  @override
  String get label_button_recharge => '充電';

  @override
  String get label_button_view_policy => '查看政策';

  @override
  String get label_button_vote => '投票';

  @override
  String get label_celeb_gallery => '藝術家畫廊';

  @override
  String get label_celeb_recommend => '藝術家推薦';

  @override
  String get label_checkbox_entire_use => '全面使用';

  @override
  String get label_draw_image => '贏取隨機圖片的機會';

  @override
  String get label_dropdown_oldest => '最老';

  @override
  String get label_dropdown_recent => '最新';

  @override
  String get label_global_recommendation => '全球精選';

  @override
  String get label_hint_comment => '發表評論。';

  @override
  String get label_home_current_vote => '目前進行中的投票';

  @override
  String get label_input_input => '輸入';

  @override
  String get label_korean_recommendation => '韓國精選';

  @override
  String get label_last_provider => '最近';

  @override
  String get label_library_save => '拯救圖書館';

  @override
  String get label_library_tab_ai_photo => '人工智能照片';

  @override
  String get label_library_tab_library => '圖書館';

  @override
  String get label_library_tab_pic => 'PIC';

  @override
  String get label_loading_ads => '載入廣告';

  @override
  String get label_mission_get_star_candy => '從任務中獲取星星糖果';

  @override
  String get label_mission_get_bonus_star_candy => '從任務中獲取獎勵星星糖果';

  @override
  String free_charge_mission_reward(String reward) {
    return '+獎勵星星糖果 $reward 已獲得';
  }

  @override
  String get label_mission_short => '使命';

  @override
  String get label_moveto_celeb_gallery => '前往藝術家畫廊';

  @override
  String get label_mypage_faq => '常見問答（FAQ）';

  @override
  String get label_mypage_logout => '退出登入';

  @override
  String get label_mypage_my_artist => '我的藝術家';

  @override
  String get label_mypage_no_artist => '無藝術家';

  @override
  String get label_mypage_notice => '公告';

  @override
  String get label_mypage_notifications => '通知箱';

  @override
  String get label_mypage_picnic_id => 'ID';

  @override
  String get label_mypage_privacy_policy => '隱私政策';

  @override
  String get label_mypage_setting => '設定';

  @override
  String get label_mypage_should_login => '請登入';

  @override
  String get label_mypage_terms_of_use => '使用條款';

  @override
  String get label_mypage_vote_history => '星星糖投票歷史';

  @override
  String get label_mypage_withdrawal => '退出';

  @override
  String get label_no_celeb => '您還沒有收藏任何藝術家！';

  @override
  String get label_pic_chart => 'PIC 圖表';

  @override
  String get label_pic_pic_save_gallery => '保存到相簿';

  @override
  String get label_read_more_comment => '更多評論';

  @override
  String get label_reply => '回覆';

  @override
  String get label_retry => '重試';

  @override
  String get label_setting_alarm => '通知';

  @override
  String get label_setting_appinfo => '應用程式資訊';

  @override
  String get label_setting_current_version => '當前版本';

  @override
  String get label_setting_event_alarm => '活動通知';

  @override
  String get label_setting_event_alarm_desc => '活動和事件。';

  @override
  String get label_setting_language => '語言設定';

  @override
  String get label_setting_push_alarm => '推送通知';

  @override
  String get label_setting_recent_version => '最新版本';

  @override
  String get label_setting_recent_version_up_to_date => '最新版本';

  @override
  String get label_setting_remove_cache => '刪除高速緩衝儲存器';

  @override
  String get label_setting_storage => '管理儲存';

  @override
  String get label_star_candy_pouch => '星形糖果袋';

  @override
  String get label_tabbar_vote_active => '進行中';

  @override
  String get label_tabbar_vote_end => '退出';

  @override
  String label_time_ago_day(int day) {
    return '$day 日前';
  }

  @override
  String label_time_ago_hour(int hour) {
    return '$hour 小時前';
  }

  @override
  String get label_time_ago_right_now => '就在剛才';

  @override
  String get label_title_report => '提交報告';

  @override
  String get label_unlimited_rewards => '無限獎勵';

  @override
  String get label_vote_end => '關閉投票';

  @override
  String get label_vote_reward_list => '獎勵清單';

  @override
  String get label_vote_screen_title => '投票';

  @override
  String get label_vote_upcoming => '投票開始前';

  @override
  String get label_watch_ads_short => '觀看';

  @override
  String get lable_my_celeb => '我的藝術家';

  @override
  String get message_error_occurred => '出現錯誤。';

  @override
  String get message_noitem_vote_active => '目前沒有正在進行的投票。';

  @override
  String get message_noitem_vote_end => '目前沒有已結束的投票。';

  @override
  String get message_noitem_vote_upcoming => '目前沒有即將進行的投票。';

  @override
  String get message_pic_pic_save_fail => '儲存影象失敗。';

  @override
  String get message_pic_pic_save_success => '影象已儲存。';

  @override
  String get message_store_products_load_failed => '無法載入商品清單，請稍後再試。';

  @override
  String get message_vote_is_ended => '投票結束';

  @override
  String get message_vote_is_upcoming => '這是一次即將進行的投票。';

  @override
  String get my_info => '我的信息';

  @override
  String get mypage_setting => '設定';

  @override
  String get nav_media => '媒體';

  @override
  String get nickname_validation_error => '20 個字元或更少，不包括特殊字元。';

  @override
  String get page_title_mypage => '我的頁面';

  @override
  String get page_title_post_write => '建立一個職位';

  @override
  String get page_title_vote_detail => '投票';

  @override
  String get popup_label_delete => '刪除';

  @override
  String get post_anonymous => '匿名張貼';

  @override
  String get post_board_already_exist => '一個已經存在的董事會。';

  @override
  String get post_board_create_request_complete => '您的開設留言板申請已完成。';

  @override
  String get post_board_create_request_condition => '*每個 ID 只能申請一個未成年人板。';

  @override
  String get post_board_request_label => '公開申請';

  @override
  String get post_comment_action_translate => '翻譯';

  @override
  String get post_comment_content_more => '更多信息';

  @override
  String get post_comment_delete_confirm => '您確定要刪除評論嗎？';

  @override
  String get post_comment_delete_fail => '評論刪除失敗。';

  @override
  String get post_comment_deleted_comment => '這是一條已刪除的評論。';

  @override
  String get post_comment_like_processing_fail => '處理失敗。';

  @override
  String get post_comment_loading_fail => '評論載入失敗。';

  @override
  String get post_comment_register_fail => '評論註冊失敗。';

  @override
  String get post_comment_registered_comment => '您的評論已被註冊。';

  @override
  String get post_comment_reported_comment => '這是據報道的評論。';

  @override
  String get post_comment_translate_fail => '翻譯失敗。';

  @override
  String get post_comment_translated => '已翻譯';

  @override
  String get post_comment_write_label => '寫評論';

  @override
  String get post_content_placeholder => '請輸入內容。';

  @override
  String get post_delete_scrap_confirm => '您想刪除廢料嗎？';

  @override
  String get post_delete_scrap_title => '刪除廢料';

  @override
  String get post_flagged => '包含不當內容';

  @override
  String get post_go_to_boards => '進入董事會';

  @override
  String get post_header_publish => '出版';

  @override
  String get post_header_temporary_save => '草稿';

  @override
  String get post_hint_title => '請輸入標題。';

  @override
  String get post_hyperlink => '超連結';

  @override
  String get post_insert_link => '插入連結';

  @override
  String get post_minor_board_condition => '請輸入至少 5 個字元、不超過 20 個字元的描述。';

  @override
  String get post_minor_board_description => '小公告欄說明';

  @override
  String get post_minor_board_description_input => '請為您的未成年人板輸入描述。';

  @override
  String get post_minor_board_name => '小板名稱';

  @override
  String get post_minor_board_name_input => '請輸入未成年人板的名稱。';

  @override
  String get post_my_compatibilities => '我的宮合';

  @override
  String get post_my_written_post => '我撰寫的文章';

  @override
  String get post_my_written_reply => '我寫的評論';

  @override
  String get post_my_written_scrap => '我的廢品';

  @override
  String get post_no_comment => '無評論。';

  @override
  String get post_not_found => '未找到任何帖子。';

  @override
  String get post_deleted_title => '已刪除的貼文';

  @override
  String get post_deleted_desc => '此貼文已被作者刪除。';

  @override
  String get post_report_fail => '報告沒有透過。';

  @override
  String get post_report_label => '提交報告';

  @override
  String get post_report_other_input => '請輸入任何其他原因。';

  @override
  String get post_report_reason_1 => '不雅帖子';

  @override
  String get post_report_reason_2 => '性別歧視和種族主義帖子';

  @override
  String get post_report_reason_3 => '包含冒犯性褻瀆語言的帖子';

  @override
  String get post_report_reason_4 => '廣告/宣傳職位';

  @override
  String get post_report_reason_5 => '其他';

  @override
  String get post_report_reason_input => '請選擇報告原因。';

  @override
  String get post_report_reason_label => '報告原因';

  @override
  String get post_report_success => '報告已完成。';

  @override
  String get post_title_placeholder => '請輸入標題。';

  @override
  String get post_youtube_link => 'YouTube 連結';

  @override
  String get purchase_confirm_button => '購買';

  @override
  String get purchase_confirm_message => '您要購買以下商品嗎？';

  @override
  String get purchase_confirm_title => '購買確認';

  @override
  String get previousTransactionPendingError => '您之前的付款仍在由商店處理。請稍後重試。';

  @override
  String get purchase_in_progress_message => '購買正在進行中。請稍等。';

  @override
  String get purchase_initializing_message => '購買正在進行中。請稍等。';

  @override
  String get purchase_cancelled_message => '購買已取消。';

  @override
  String get purchase_payment_amount => '支付金額';

  @override
  String get purchase_web_message =>
      '這是為無法使用應用程式付款的使用者提供的付款視窗。\n 請提前複製隨機 ID。\n 複製後，點選下面的按鈕進行支付。';

  @override
  String get qna_content => 'Content';

  @override
  String get qna_create_page_title => '建立諮詢';

  @override
  String get qna_no_inquiries => '沒有找到諮詢。按+按鈕建立一個新的。';

  @override
  String get qna_status_closed => '已關閉';

  @override
  String get qna_status_open => 'Open';

  @override
  String get qna_submit_button => '提交諮詢';

  @override
  String get qna_title => '標題';

  @override
  String get replies => '評論';

  @override
  String get reward => '獎勵';

  @override
  String get save => '保存';

  @override
  String get seconds => '秒鐘';

  @override
  String get share => '分享';

  @override
  String get text_community_board_search => '搜尋藝術家板';

  @override
  String get text_community_post_search => '搜尋';

  @override
  String get text_copied => '已複製。';

  @override
  String get ban_support_instruction => '請複製以下日誌並聯絡客服。';

  @override
  String get action_copy => '複製';

  @override
  String get text_draw_image => '確認整個相簿中 1 張圖片的所有權。';

  @override
  String get text_hint_search => '搜尋藝術家';

  @override
  String get text_moveto_celeb_gallery => '導航至所選藝術家的主頁。';

  @override
  String get text_need_recharge => '需要充電。';

  @override
  String get text_no_search_result => '沒有搜尋結果。';

  @override
  String get text_purchase_vat_included => '*價格包含增值稅。';

  @override
  String get text_vote_complete => '投票結束';

  @override
  String text_vote_gap_behind_leader(String gap) {
    return '落後第 1 名 $gap 票！';
  }

  @override
  String text_vote_rank(int rank) {
    return '排名 $rank';
  }

  @override
  String get text_vote_rank_in_reward => '獎勵排名';

  @override
  String get text_vote_where_is_my_bias => '我的最愛在哪？';

  @override
  String get title_dialog_library_add => '新增新相簿';

  @override
  String get title_select_language => '選擇語言';

  @override
  String get toast_bookmark_added => '已加入書籤。';

  @override
  String get toast_bookmark_removed => '已從書籤中移除。';

  @override
  String get toast_max_five_celeb => '您最多可以新增五位自己的藝術家。';

  @override
  String get update_button => '更新';

  @override
  String get update_cannot_open_appstore => '我無法開啟應用程式商店。';

  @override
  String get update_required_title => '需要更新。';

  @override
  String get views => '意見';

  @override
  String get vote_item_request_can_apply => '可申請';

  @override
  String get vote_item_request_search_artist => '搜尋藝術家';

  @override
  String get vote_item_request_status => '申請狀態';

  @override
  String get vote_item_request_status_approved => '已批准';

  @override
  String get vote_item_request_status_pending => '待處理';

  @override
  String get vote_item_request_status_rejected => '已拒絕';

  @override
  String get vote_item_request_submit => '提交';

  @override
  String get vote_item_request_title => '投票藝術家請求';

  @override
  String get vote_share_message => '投了贊成票！';

  @override
  String get vote_completed_message => '我已投票！';

  @override
  String get voting_share_benefit_text => '每 100 次投票可獲得 1 顆獎勵星星糖果！';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get loading => 'Loading...';

  @override
  String get retry => '重試';

  @override
  String get update => 'Update';

  @override
  String get ban_title => '帳號已被暫停';

  @override
  String get ban_message => '由於偵測到不當行為，您的帳號已被暫時停用。';

  @override
  String get ban_contact => '如有疑問，請聯絡客服支援。';

  @override
  String get goonghap_empty_state_title => '暫無緣分資訊';

  @override
  String get goonghap_empty_state_subtitle => '創建你的第一個緣分吧！';

  @override
  String get goonghap_login_required_title => '需要登入';

  @override
  String get goonghap_login_required_subtitle => '請登入查看您的配對結果';

  @override
  String get goonghap_login_button => '登入';

  @override
  String get network_error_title => '網路錯誤';

  @override
  String get network_error_message => '請檢查您的網路連線。';

  @override
  String get notice_pinned => 'Pinned';

  @override
  String get title_dialog_error => '錯誤';

  @override
  String get vote_item_request_waiting => 'Waiting';

  @override
  String get capture_failed => '截圖失敗';

  @override
  String get qna_submit_success => '諮詢已成功提交。';

  @override
  String get qna_list_title => '諮詢列表';

  @override
  String get starCandy100 => '100個星星糖';

  @override
  String get starCandy200 => '200個星星糖';

  @override
  String get starCandy600 => '600個星星糖';

  @override
  String get starCandy1000 => '1000個星星糖';

  @override
  String get starCandy2000 => '2000個星星糖';

  @override
  String get starCandy3000 => '3000個星星糖';

  @override
  String get starCandy4000 => '4000個星星糖';

  @override
  String get starCandy5000 => '5000個星星糖';

  @override
  String get update_required_message => '需要更新應用';

  @override
  String get vote_item_request_no_search_results => '沒有投票申請的搜尋結果';

  @override
  String get jma_voting_my_star_candy => '我的星星糖';

  @override
  String get jma_voting_usable_jma_votes => '可用JMA投票券';

  @override
  String get jma_voting_use_all => '全部使用';

  @override
  String get jma_voting_input_amount => '請輸入星星糖數量。';

  @override
  String get jma_voting_daily_limit_error => '每天最多可投票5次。';

  @override
  String get jma_voting_exchange_failed => '兌換星星糖時發生錯誤。請重試。';

  @override
  String get jma_voting_daily_limit_title => '投票限制';

  @override
  String get jma_voting_exchange_failed_title => '兌換失敗';

  @override
  String get expiring_bonus_candy_guide => '即將失效糖果說明';

  @override
  String get qna_form_title_hint => '請輸入至少5個字的標題。';

  @override
  String get qna_form_content_hint => '請輸入至少10個字的內容。';

  @override
  String get qna_attach_media => '附加照片/影片';

  @override
  String file_too_large_message(String fileName, int maxSize) {
    return '$fileName 檔案大小不能超過 ${maxSize}MB。';
  }

  @override
  String get qna_submit_fail => '提交查詢失敗';

  @override
  String qna_file_size_limit_notice(int maxSize) {
    return '最大可附加${maxSize}MB的文件。';
  }

  @override
  String get qna_cannot_send_message_closed => '此查詢已關閉，您不能再傳送訊息。';

  @override
  String get qna_message_sent_success => '訊息已成功傳送。';

  @override
  String get qna_message_sent_fail => '傳送訊息失敗';

  @override
  String get qna_no_answer_yet => '還沒有答案。請稍等。';

  @override
  String get qna_add_media_tooltip => '新增媒體';

  @override
  String get qna_load_fail_title => '載入查詢失敗';

  @override
  String get qna_category_label => '分類';

  @override
  String get qna_category_required => '請選擇分類';

  @override
  String get qna_message_hint => '輸入訊息';

  @override
  String get label_my_vote_history => '我的投票歷史';

  @override
  String get bonus_candy_example_2_expire =>
      '__THE_MONTH_AFTER_NEXT__月15日 00:00(KST)';

  @override
  String get bonus_candy_example_earn_date => '獲得日期';

  @override
  String get vote_item_request_status_unknown => '未知';

  @override
  String get bonus_candy_expiration_policy_load_fail => '載入即將失效的獎勵資訊失敗。';

  @override
  String get bonus_candy_example_1_expire => '__NEXT_MONTH__月15日 00:00(KST)';

  @override
  String get vote_item_request_status_in_progress => '正在處理中';

  @override
  String get bonus_candy_policy_2 =>
      '- 使用糖果時，將按失效日期臨近的順序依次扣除。（棉花糖->獎勵星星糖->星星糖）';

  @override
  String goonghap_purchase_message(String artistName) {
    return '想知道我和$artistName的緣分分數嗎？';
  }

  @override
  String get label_mypage_charge_history => '收費 (Admin)';

  @override
  String get goonghap_time_slot_unknown => '不知道';

  @override
  String get label_popup_hide_7days => '不查看 7 天';

  @override
  String get expiring_soon_bonus_candy => '即將失效的獎勵星星糖';

  @override
  String get bonus_candy_expiration_policy_earn_period => '獲得期間';

  @override
  String get message_setting_remove_cache => '快取刪除完成。';

  @override
  String get error_loading_more_comments => '載入評論時出現錯誤。';

  @override
  String get purchase_timeout_message => '購買處理時間過長。\\n請稍後重試。';

  @override
  String get purchase_payment_accepted_message =>
      '已收到您的付款。處理完成後，星星糖將自動入帳。\n請勿重複付款。';

  @override
  String get purchase_payment_unconfirmed_message =>
      '尚未確認您的付款。您可能尚未在商店的付款頁面完成付款。\n如果您已完成付款，處理完成後星星糖將自動入帳，請勿重複付款。';

  @override
  String get purchase_payment_pending_message =>
      '您的付款尚未完成。如果您選擇了現金或銀行轉帳等需要時間的付款方式，請至相應地點完成付款。\n付款成功後星星糖將自動入帳，請勿重複付款。';

  @override
  String get label_tabbar_vote_upcoming => '即將推出';

  @override
  String get bonus_candy_example_1_earn => '__MONTH__月10日 14:00(KST)';

  @override
  String get error_receipt_verification_failed => '收據驗證失敗。';

  @override
  String get vote_item_request_status_cancelled => '已取消';

  @override
  String get post_write_board_post => '建立一個職位';

  @override
  String get bonus_candy_policy_3 => '- 已失效的糖果無法恢復，請務必在期限內使用。';

  @override
  String get message_update_nickname_fail => '暱稱更改失敗。\n請選擇其他暱稱。';

  @override
  String get bonus_candy_expiration_time_title => '失效時間說明';

  @override
  String get post_comment_action_show_translation => '檢視翻譯';

  @override
  String get fortune_lucky_direction => '財富的方向';

  @override
  String get error_message_login_failed => '登入時發生錯誤。';

  @override
  String get dialog_withdraw_button_ok => '退訂';

  @override
  String get goonghap_birthtime_subtitle => '(可選)';

  @override
  String get title_dialog_success => '成功';

  @override
  String get bonus_candy_policy_title => 'Picnic! 糖果政策';

  @override
  String get bonus_candy_example_expiration_date => '失效日期';

  @override
  String get label_tab_free_charge_station => '免費充電站';

  @override
  String get error_user_not_authenticated => '需要登入。請重新登入。';

  @override
  String get text_dialog_vote_amount_should_not_zero => '票數不能為零。';

  @override
  String get message_agreement_success => '條款接受完畢。';

  @override
  String get bonus_candy_earn_period_1_to_14 =>
      '01日 00:00:00(KST) ~ 14日 23:59:59(KST)';

  @override
  String get goonghap_snackbar_need_birthday => '請輸入您的出生日期。';

  @override
  String update_recommend_text(String version) {
    return '新版本 ($version) 已釋出。';
  }

  @override
  String get error_product_not_found => '我們找不到已購買的產品。';

  @override
  String get label_popup_close => '關閉';

  @override
  String get jma_voting_info_text =>
      '-獎勵星星糖每天最多可用於JMA投票5次。\n-所需星星糖會自動轉換。（30星星糖 = 1 JMA投票）\n-參與投票時將自動報名雅加達演唱會。';

  @override
  String get vote_item_request_search_artist_hint => '搜尋藝術家或樂隊';

  @override
  String get bonus_candy_expiration_month_after_next => '下下個月15日 00:00:00(KST)';

  @override
  String get post_comment_action_show_original => '查看全文';

  @override
  String get goonghap_snackbar_need_profile_save_agree => '同意儲存您的個人資料。';

  @override
  String get qna_content_min_length => '諮詢內容至少需要10個字元';

  @override
  String get post_ask_go_to_temporary_save_list => '想進入草稿列表嗎？';

  @override
  String get label_pic_pic_synthesizing_image => '合成影象...';

  @override
  String get label_tab_buy_star_candy => '購買星星糖';

  @override
  String jma_voting_max_votes_exceeded(int maxVotes) {
    return '當前最多可投票數為$maxVotes票。';
  }

  @override
  String jma_voting_daily_limit_remaining(int remaining, int max) {
    return '今天剩餘獎勵投票次數：$remaining次（最多$max次）';
  }

  @override
  String get post_temporary_save_complete => '草案完成。';

  @override
  String get bonus_candy_example_title => 'Example';

  @override
  String get label_pic_pic_initializing_camera => '初始化攝像機...';

  @override
  String get post_write_post_recommend_write => '請建立一個帖子。';

  @override
  String get jma_voting_daily_limit_exhausted => '今天的獎勵投票次數已全部用完。';

  @override
  String get bonus_candy_policy_1 => '- 獎勵星星糖和棉花糖均設有失效期限。';

  @override
  String get goonghap_perfect_score_exists_title => '已獲勝比賽資料';

  @override
  String get goonghap_duplicate_data_message => '相同條件下的宮合資料已經存在。';

  @override
  String label_time_ago_minute(int minute) {
    return '$minute 分鐘前';
  }

  @override
  String update_required_text(String version) {
    return '您需要更新到新版本 ($version)。';
  }

  @override
  String jma_voting_star_candy_shortage(int shortage) {
    return '還差$shortage個星星糖。';
  }

  @override
  String get bonus_candy_earn_period_15_to_end =>
      '15日 00:00:00(KST) ~ 月末 23:59:59(KST)';

  @override
  String get error_message_withdrawal => '已取消訂閱的會員。';

  @override
  String text_achievement(int count) {
    return '到目前為止，您已實現 $count 目標！🎉';
  }

  @override
  String get withdrawal_success => '退訂已成功處理。';

  @override
  String get withdrawal_failed => '帳號註銷失敗，請稍後再試。';

  @override
  String get vote_item_request_already_applied_artist => '您已為該藝術家提交過申請。';

  @override
  String get bonus_candy_expiration_policy_expiration_date => '失效時間';

  @override
  String get bonus_candy_example_2_earn => '__MONTH__月20日 14:00(KST)';

  @override
  String get message_agreement_fail => '需要同意條款';

  @override
  String get vote_item_request_button => '推薦候選人';

  @override
  String get bonus_candy_expiration_next_month => '下個月15日 00:00:00(KST)';

  @override
  String get error_delete_post => '刪除帖子時出現錯誤。';

  @override
  String get qna_title_min_length => '標題至少需要5個字元';

  @override
  String get message_update_nickname_success => '您的暱稱已成功更改。';

  @override
  String get goonghap_new_ask => '想看看新的配對嗎？';

  @override
  String post_replying_comment(String nickname) {
    return '回覆 $nickname...';
  }

  @override
  String get button_pic_pic_save => '保存';

  @override
  String get goonghap_perfect_score_exists =>
      '請注意，此條件的宮合資料已獲得獎勵，因此我們無法再頒發額外獎勵。';

  @override
  String get post_minor_board_create_request_message_input => '輸入要求開啟留言板的資訊。';

  @override
  String get fortune_purchase_by_star_candy => '請向 Star Candy 查詢';

  @override
  String get post_minor_board_create_request_message_condition =>
      '請在申請開設留言板的資訊中至少包含 10 個字元。';

  @override
  String get post_board_create_request_reviewing => '審查開板申請';

  @override
  String get post_minor_board_create_request_message => '* 請求開設留言板的資訊。';

  @override
  String get goonghap_purchase_confirm_title => '用星星糖果購買';

  @override
  String get post_board_create_request_label => '申請開設一個板塊';

  @override
  String get qna_auto_close_after_14_days_notice => '若14日內無進一步對話，詢問將自動結束。';

  @override
  String get qna_status_received => '已受理';

  @override
  String get qna_status_in_progress => '處理中';

  @override
  String get qna_status_resolved => '已解決';

  @override
  String get ad_close_confirm_title => '要關閉廣告嗎？';

  @override
  String get ad_close_confirm_message => '現在關閉將無法獲得獎勵。確定要關閉嗎？';

  @override
  String get ad_more_info_button => '更多資訊';

  @override
  String get ad_reward_success_message => '已發放獎勵。';

  @override
  String get weekly_vote_info_title => '🎖️ 每週投票指南';

  @override
  String get weekly_vote_info_body =>
      'Picnic 的 Hall of Fame Award 每週開啟！\n\n每週的優勝藝人將自動登錄為年末 \'Hall of Fame Award\' 候選人，\n\n全年共選出50位每週優勝者。\n\n（※ 一旦藝人獲勝，該年度將不再列入每週投票候選。）';

  @override
  String get weekly_vote_info_link => '什麼是週投票?';

  @override
  String get label_setting_patch_section_title => '補丁狀態';

  @override
  String get label_setting_patch_check_button => '檢查補丁';

  @override
  String get label_setting_patch_apply_button => '應用更新';

  @override
  String get label_setting_patch_checking => 'Checking...';

  @override
  String label_setting_patch_last_checked(String time) {
    return '上次檢查：$time';
  }

  @override
  String get label_setting_patch_status_restart_required => '更新準備就緒（需要重新啟動）';

  @override
  String get label_setting_patch_status_downloaded => '更新下載完成';

  @override
  String get label_setting_patch_status_available => '有可用更新';

  @override
  String label_setting_patch_status_current_patch(int patchNumber) {
    return '當前補丁：$patchNumber';
  }

  @override
  String get label_setting_patch_status_none => '未應用任何補丁';

  @override
  String get message_setting_patch_restart_hint => '新補丁已下載完成，點擊重新啟動以套用更新。';

  @override
  String get message_setting_patch_restart_hint_ios =>
      '新更新已下載完成，請關閉應用程式後重新開啟以套用更新。';

  @override
  String get message_setting_patch_web_not_supported => '網頁環境下無法使用補丁。';

  @override
  String get message_setting_patch_update_available => '有新補丁可用。';

  @override
  String get message_setting_patch_update_success =>
      'Patch update complete! Restart the app.';

  @override
  String get message_setting_patch_restarting => '正在重新啟動應用程式...';

  @override
  String message_setting_patch_update_failed(String error) {
    return '補丁應用失敗：$error';
  }

  @override
  String message_setting_patch_status_failed(String error) {
    return '補丁狀態檢查失敗：$error';
  }

  @override
  String get message_setting_patch_status_unavailable => '無法確認補丁狀態。請稍後再試。';

  @override
  String get message_setting_patch_up_to_date => '您已使用最新補丁。';

  @override
  String get message_patch_download_complete => '更新已準備就緒，切換應用程式時將自動套用。';

  @override
  String get message_patch_applied => '應用程式已更新到最新版本。';

  @override
  String get dialog_setting_restart_title => '重新啟動應用程式';

  @override
  String get dialog_setting_restart_body => '新更新已準備就緒，將重新啟動應用程式以套用變更。\n\n是否繼續？';

  @override
  String get button_restart => '重新啟動';

  @override
  String get button_update => '更新';

  @override
  String get notification_patch_update_ready_title => '更新準備就緒';

  @override
  String get notification_patch_update_ready_body => '請關閉並重新開啟應用程式以套用更新。';

  @override
  String get notification_patch_downloaded_title => '更新下載完成';

  @override
  String get notification_patch_downloaded_body => '請重新啟動應用程式以套用更新。';

  @override
  String label_setting_patch_number(int patchNumber) {
    return ' / 補丁：$patchNumber';
  }

  @override
  String get vote_item_request_search_initial_guide => '搜尋要申請的藝術家';

  @override
  String get vote_item_request_search_try_other_keyword => '請嘗試其他關鍵詞搜尋';

  @override
  String get goong_hap_what_is => '什麼是宮合？';

  @override
  String get goong_hap_title => '宮合 (Goong-Hap)';

  @override
  String get goong_hap_subtitle => '你和偶像的命中註定是？';

  @override
  String get goong_hap_tradition_title => '韓國傳統文化';

  @override
  String get goong_hap_tradition_desc =>
      '宮合是傳承數百年的韓國傳統文化。透過出生日期來了解兩人之間命定緣分的特別方法！';

  @override
  String get goong_hap_kpop_title => '我和K-POP藝人的緣分';

  @override
  String get goong_hap_kpop_desc => '我和喜歡的偶像有多合適？快來看看你和偶像的命定緣分吧！';

  @override
  String get goong_hap_fun_title => '追星的新樂趣';

  @override
  String get goong_hap_fun_desc => '和朋友比較緣分分數，分享給大家！誰和偶像最有緣？';

  @override
  String get goong_hap_notice => '宮合結果僅供娛樂！和K-POP一起體驗韓國傳統文化吧';

  @override
  String get goong_hap_close_button => '關閉';

  @override
  String get goong_hap_zodiac_title => '十二地支與時辰';

  @override
  String get goong_hap_zodiac_desc => '宮閤中出生時間也很重要！在韓國，有用12種動物來劃分時間的傳統。';

  @override
  String get goong_hap_zodiac_subtitle => '按出生時間的12種動物';

  @override
  String get goong_hap_zodiac_rat => '🐭 子時 (鼠) 23:00~01:00';

  @override
  String get goong_hap_zodiac_ox => '🐮 丑時 (牛) 01:00~03:00';

  @override
  String get goong_hap_zodiac_tiger => '🐯 寅時 (虎) 03:00~05:00';

  @override
  String get goong_hap_zodiac_rabbit => '🐰 卯時 (兔) 05:00~07:00';

  @override
  String get goong_hap_zodiac_dragon => '🐲 辰時 (龍) 07:00~09:00';

  @override
  String get goong_hap_zodiac_snake => '🐍 巳時 (蛇) 09:00~11:00';

  @override
  String get goong_hap_zodiac_horse => '🐴 午時 (馬) 11:00~13:00';

  @override
  String get goong_hap_zodiac_sheep => '🐑 未時 (羊) 13:00~15:00';

  @override
  String get goong_hap_zodiac_monkey => '🐒 申時 (猴) 15:00~17:00';

  @override
  String get goong_hap_zodiac_rooster => '🐔 酉時 (雞) 17:00~19:00';

  @override
  String get goong_hap_zodiac_dog => '🐶 戌時 (狗) 19:00~21:00';

  @override
  String get goong_hap_zodiac_pig => '🐷 亥時 (豬) 21:00~23:00';

  @override
  String get patch_update_ready_title => '更新準備就緒';

  @override
  String get patch_update_ios_message => '新更新已下載完成。請關閉並重新開啟應用程式以套用更新。';

  @override
  String get patch_update_android_message => '新更新已下載完成。是否立即重新啟動應用程式以套用更新？';

  @override
  String get patch_button_later => '稍後';

  @override
  String get patch_button_restart => '重新啟動';

  @override
  String get patch_button_ok => '確定';

  @override
  String get patch_update_ios_message_detailed =>
      '新更新已下載完成，準備就緒。請完全關閉應用程式後重新開啟。';

  @override
  String patch_auto_restart_countdown(int seconds) {
    return '$seconds秒後自動重新啟動...';
  }

  @override
  String get patch_ios_how_to_close_title => '如何關閉應用程式:';

  @override
  String get patch_ios_how_to_close_step1 => '1. 從螢幕底部向上滑動';

  @override
  String get patch_ios_how_to_close_step2 => '2. 在應用程式切換畫面找到此應用程式';

  @override
  String get patch_ios_how_to_close_step3 => '3. 向上滑動關閉應用程式';

  @override
  String get patch_button_restart_now => '立即重新啟動';

  @override
  String get patch_button_understood => '知道了';

  @override
  String get notifications_mark_all_read => '全部已讀';

  @override
  String get error_anti_abuse_ad_title => '觀看廣告';

  @override
  String get error_anti_abuse_ad_message => '暫時無法觀看廣告，請稍後再試。';

  @override
  String get error_anti_abuse_signup_title => '註冊受限';

  @override
  String get error_anti_abuse_signup_message =>
      '由於偵測到可疑活動，註冊暫時受限。如果是您本人，請聯絡客服。';

  @override
  String get error_anti_abuse_attendance_title => '簽到';

  @override
  String get error_anti_abuse_attendance_message => '簽到出現問題，請稍後再試。';

  @override
  String get error_anti_abuse_artist_request_title => '藝人申請';

  @override
  String get error_anti_abuse_artist_request_message => '暫時無法申請藝人，請稍後再試。';

  @override
  String get button_cs_inquiry => '聯絡客服';

  @override
  String get wallet_star_candy => '星星糖';

  @override
  String get wallet_bonus_star_candy => '獎勵星星糖';

  @override
  String get bonus_star_candy_expiration_guide => '獎勵星星糖失效時間說明';

  @override
  String get wallet_cotton_candy => '棉花糖';

  @override
  String wallet_cotton_expires_today(String amount) {
    return '今日失效 $amount';
  }

  @override
  String wallet_cotton_next_expiry(String date) {
    return '下次失效 $date';
  }

  @override
  String get wallet_load_failed => '無法載入錢包資訊。';

  @override
  String get wallet_history_title => '糖果紀錄';

  @override
  String get wallet_history_empty => '尚無紀錄。';

  @override
  String get candy_boost_day => '糖果加倍日';

  @override
  String get candy_boost_exact_double => '基礎發放 + 額外獎勵100%';

  @override
  String get candy_boost_extra_bonus => '基礎發放 + 額外獎勵';

  @override
  String candy_boost_multiplier(String multiplier) {
    return '$multiplier倍獎勵';
  }

  @override
  String get candy_boost_promotion_checking => '正在確認促銷活動';

  @override
  String get candy_boost_purchase_pending => '同一商品的購買正在處理中。';

  @override
  String get candy_boost_late_purchase_explanation => '認證耗時比預期長，但購買已正常完成。';

  @override
  String candy_boost_total_multiplier(String multiplier) {
    return '活動獎勵 +$multiplier%';
  }

  @override
  String get purchase_reward_base => '基本發放';

  @override
  String get purchase_reward_base_short => '基本';

  @override
  String get purchase_reward_event_short => '活動';

  @override
  String get purchase_reward_product_bonus => '基本獎勵';

  @override
  String get purchase_reward_event_bonus => '活動獎勵';

  @override
  String get purchase_reward_expected_total => '預估合計';

  @override
  String get purchase_reward_total_short => '合計';

  @override
  String purchase_current_balance(Object amount) {
    return '目前餘額 $amount';
  }

  @override
  String purchase_expected_balance(Object amount) {
    return '購買後預計 $amount';
  }

  @override
  String purchase_reward_plus_amount(String amount) {
    return '+$amount';
  }

  @override
  String get purchase_reward_estimate_note => '此為預估數量。最終發放數量以付款完成時的伺服器結果為準。';

  @override
  String candy_reward_receipt_total(String amount) {
    return '共獲得$amount';
  }

  @override
  String get ad_reward_pending => '正在確認獎勵';

  @override
  String get ad_reward_granted => '已獲得棉花糖';

  @override
  String get ad_reward_not_granted => '獎勵未發放';

  @override
  String get candy_reward_receipt_title => '糖果已入帳！';

  @override
  String get candy_reward_receipt_confirm => '確認';

  @override
  String candy_reward_receipt_amount(String amount) {
    return '+$amount';
  }

  @override
  String candy_reward_receipt_balance(String amount) {
    return '目前持有 $amount';
  }

  @override
  String candy_reward_receipt_purchase_balance(Object amount) {
    return '購買後持有 $amount';
  }

  @override
  String get candy_reward_receipt_balance_unavailable => '餘額稍後將自動更新';

  @override
  String candy_reward_receipt_expiry(String date) {
    return '$date 失效';
  }

  @override
  String candy_reward_receipt_semantics(
    String currency,
    String granted,
    String balance,
  ) {
    return '$currency，發放 $granted，目前持有 $balance';
  }

  @override
  String candy_reward_receipt_semantics_balance_unavailable(
    String currency,
    String granted,
  ) {
    return '$currency，發放 $granted，餘額稍後更新';
  }

  @override
  String candy_reward_receipt_semantics_with_expiry(
    String receipt,
    String expiry,
  ) {
    return '$receipt，$expiry';
  }

  @override
  String expiring_today_cotton_only(String cotton) {
    return '今日失效：棉花糖 $cotton';
  }

  @override
  String expiring_today_cotton_and_bonus(String cotton, String bonus) {
    return '今日失效：棉花糖 $cotton + 獎勵星星糖 $bonus';
  }

  @override
  String get cotton_candy_daily_expiry_notice => '每天 00:00:00（KST）失效。';

  @override
  String get expiry_quantity_currency => '貨幣';

  @override
  String get expiry_quantity_date => '到期日';

  @override
  String get expiry_quantity_amount => '數量';

  @override
  String get expiry_tonight_at_midnight => '今晚午夜';

  @override
  String get expiry_policy_guide => '到期政策';

  @override
  String get expiry_quantity_title => '我的即將到期糖果';

  @override
  String get expiry_quantity_description => '目前帳戶中預計到期的數量。';

  @override
  String get expiry_policy_description => '各貨幣的到期標準。';

  @override
  String get bonus_expiry_policy_summary =>
      '1～14日獲得的部分於下月15日到期；15日至月底獲得的部分於下下月15日00:00（KST）到期。';

  @override
  String get error_ad_device_account_restricted_message =>
      '此帳號在此裝置上的廣告使用權限暫時受到限制。';

  @override
  String get profile_photo_change => '更換頭像';

  @override
  String purchase_reward_blue_estimate(String amount) {
    return '藍色認證預計 $amount';
  }

  @override
  String get wallet_blue_purchase_bonus => '藍色認證購買獎勵';

  @override
  String get shortform_playback_consent_title => '短影音觀看分析（選填）';

  @override
  String get shortform_playback_consent_description =>
      'PICNIC會將應用程式內短影音廣告的曝光資訊及實際播放時間連結至您的帳戶，用於依藝人、粉絲群體及地區統計觀看情況。此選項僅適用於此裝置上的目前帳戶，並在重新啟動應用程式或24小時後到期，以先發生者為準。關閉後將停止後續資料收集。廣告獎勵不受影響。';

  @override
  String get shortform_playback_consent_error =>
      '無法儲存設定。分析已關閉，重新啟動應用程式後也會保持關閉。請重試。';
}
