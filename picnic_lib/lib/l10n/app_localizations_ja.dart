// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get blue_check_title => 'ブルーチェック';

  @override
  String get blue_check_phone_status => '携帯電話の認証';

  @override
  String get blue_check_phone_complete => '認証済み';

  @override
  String get blue_check_phone_incomplete => '未認証';

  @override
  String get blue_check_bonus_status => '購入ボーナス';

  @override
  String get blue_check_bonus_eligible => '対象';

  @override
  String get blue_check_bonus_ineligible => '対象外';

  @override
  String get blue_check_bonus_setup_needed => 'プロフィール設定が必要';

  @override
  String get blue_check_start_verification => '携帯電話を認証';

  @override
  String get blue_check_enter_profile => 'プロフィール情報を入力';

  @override
  String get blue_check_verified => '電話番号認証済み';

  @override
  String get blue_check_benefit_setup =>
      '特典に必要な未入力のプロフィール情報を入力してください。認証バッジと特典の対象条件は別です。';

  @override
  String get blue_check_privacy => '電話番号は認証SMSの送信と不正利用の防止に使用します。';

  @override
  String get blue_check_region => '国 / 地域';

  @override
  String get blue_check_phone => '電話番号';

  @override
  String get blue_check_code => '認証コード（4～10桁）';

  @override
  String get blue_check_send => 'コードを送信';

  @override
  String get blue_check_confirm => '認証する';

  @override
  String get blue_check_resend => 'コードを再送信';

  @override
  String get blue_check_restart => 'やり直す / 番号を変更';

  @override
  String get blue_check_save => 'プロフィール情報を保存';

  @override
  String blue_check_expires(int seconds) {
    return 'コードの有効期限まで$seconds秒';
  }

  @override
  String blue_check_wait(int seconds) {
    return '$seconds秒後にやり直し・再送信できます';
  }

  @override
  String get blue_check_error_input => '入力内容を確認して、もう一度お試しください。';

  @override
  String get blue_check_error_region => '対応している国または地域を選択してください。';

  @override
  String get blue_check_error_network => 'ネットワークを確認できません。接続を確認して再試行してください。';

  @override
  String get blue_check_error_disabled => '現在、電話番号認証は利用できません。後でもう一度お試しください。';

  @override
  String get blue_check_error_conflict => '以前のリクエストと競合しました。待機時間後にやり直してください。';

  @override
  String get blue_check_error_pending => 'SMSリクエストを処理中です。再試行すると同じリクエストを確認します。';

  @override
  String get blue_check_error_expired => 'コードの有効期限が切れました。やり直して新しいコードを取得してください。';

  @override
  String get blue_check_error_code => 'コードが正しくありません。SMSを確認して再入力してください。';

  @override
  String get blue_check_error_limited => '試行回数が多すぎます。しばらくしてから再試行してください。';

  @override
  String get blue_check_error_phone_in_use =>
      'この電話番号はすでに認証されています。別の電話番号で認証してください。';

  @override
  String get blue_check_change_number => '別の電話番号で認証する';

  @override
  String get blue_check_error_unavailable =>
      '結果を確認できませんでした。同じリクエストを再試行するか、待機時間後にやり直してください。';

  @override
  String get achieve => '達成';

  @override
  String get ads_available_time => '次の広告視聴可能時間';

  @override
  String get anonymous => '匿名';

  @override
  String get anonymous_mode => '匿名モード';

  @override
  String get block_user_label => 'ユーザーブロック';

  @override
  String get button_cancel => 'キャンセル';

  @override
  String get button_complete => '完了';

  @override
  String get button_login => 'ログイン\n';

  @override
  String get button_ok => '確認';

  @override
  String get comments => 'コメント';

  @override
  String get common_all => '全体';

  @override
  String get common_fail => '失敗';

  @override
  String get common_retry_label => '再試行';

  @override
  String get common_success => '成功';

  @override
  String get common_text_no_data => 'データがありません。';

  @override
  String get common_text_no_search_result => '検索結果がありません。';

  @override
  String get common_text_search_error => '検索中にエラーが発生しました。';

  @override
  String get common_text_search_recent_label => '最近の検索ワード';

  @override
  String get common_text_search_result_label => '検索結果';

  @override
  String get goonghap_activities_title => 'おすすめアクティビティ';

  @override
  String get goonghap_artist_no_birthdate =>
      'このアーティストの生年月日情報がないため、相性を見ることができません。';

  @override
  String get goonghap_agree_checkbox => '性別、誕生日情報をプロフィールに保存することに同意します。';

  @override
  String get goonghap_analyze_start => 'Goong-Hap分析開始';

  @override
  String get goonghap_analyzing => 'Goong-Hapを分析しています。';

  @override
  String get goonghap_analyzing_prepare => '準備中';

  @override
  String get goonghap_birthday => '生年月日';

  @override
  String get goonghap_birthtime => '出生時間';

  @override
  String get goonghap_couple_style => 'カップルスタイル';

  @override
  String get goonghap_duplicate_data_title => '既に存在するGoong-Hapデータ';

  @override
  String get goonghap_gender => '性別';

  @override
  String get goonghap_gender_female => '女性';

  @override
  String get goonghap_gender_male => '男性';

  @override
  String get goonghap_idol_style => 'アイドルスタイル';

  @override
  String get goonghap_new => '新しいGoong-Hapを確認する';

  @override
  String get goonghap_page_title => 'Goong-Hap';

  @override
  String get goonghap_purchase_confirm_message =>
      'スターキャンディ100個を使用してGoong-Hap結果を確認します。';

  @override
  String get goonghap_remain_star_candy => '残りの星飴';

  @override
  String get goonghap_result_not_found => 'Goong-Hapが悪いです😔。';

  @override
  String get goonghap_share_hashtag => 'ピクニック #피크닠 #아이돌궁합 #Goonghap #피크닠궁합 #궁합';

  @override
  String goonghap_share_message(String artistName) {
    return '私と$artistName の輝くケミは何％かな？ドキドキが止まらない！';
  }

  @override
  String get goonghap_snackbar_error => 'エラーが発生しました。';

  @override
  String get goonghap_snackbar_need_gender => '性別を選択してください。';

  @override
  String get goonghap_snackbar_start => 'Goong-Hapを分析し始めます。';

  @override
  String get goonghap_style_title => 'Goong-Hapスタイル';

  @override
  String get goonghap_time_slot1 => '子の刻(ね)|(23:00-01:00)|🐀';

  @override
  String get goonghap_time_slot10 => '酉の刻(とり)|(17:00-19:00)|🐔';

  @override
  String get goonghap_time_slot11 => '戌の刻(いぬ)|(19:00-21:00)|🐕';

  @override
  String get goonghap_time_slot12 => '亥の刻(い)|(21:00-23:00)|🐖';

  @override
  String get goonghap_time_slot2 => '丑の刻(うし)|(01:00-03:00)|🐂';

  @override
  String get goonghap_time_slot3 => '寅の刻(とら)|(03:00-05:00)|🐅';

  @override
  String get goonghap_time_slot4 => '卯の刻(う)|(05:00-07:00)|🐇';

  @override
  String get goonghap_time_slot5 => '辰の刻(たつ)|(07:00-09:00)|🐉';

  @override
  String get goonghap_time_slot6 => '巳の刻(み)|(09:00-11:00)|🐍';

  @override
  String get goonghap_time_slot7 => '午の刻(うま)|(11:00-13:00)|🐎';

  @override
  String get goonghap_time_slot8 => '未の刻(ひつじ)|(13:00-15:00)|🐑';

  @override
  String get goonghap_time_slot9 => '申の刻(さる)|(15:00-17:00)|🐒';

  @override
  String get goonghap_tips_title => 'Goong-Hapのヒント';

  @override
  String get goonghap_user_style => 'ユーザースタイル';

  @override
  String get goonghap_waiting_message => 'しばらくお待ちください。';

  @override
  String get goonghap_warning_exit => '画面を離れると、分析をやり直す必要があります。';

  @override
  String get dialog_button_cancel => 'キャンセル';

  @override
  String get dialog_button_ok => '確認';

  @override
  String get dialog_caution => '警告 🚫 🚫 注意事項';

  @override
  String get dialog_content_ads_exhausted => '広告がなくなりました。次回、もう一度お試しください。';

  @override
  String get dialog_content_login_required => 'ログインが必要です';

  @override
  String get dialog_message_can_resignup => '今すぐ退会した場合、再入会可能日';

  @override
  String get dialog_message_purchase_failed => '購入中にエラーが発生しました。 後ほど再試行してください。';

  @override
  String get dialog_message_purchase_success => '購入が正常に完了しました。';

  @override
  String get dialog_title_ads_exhausted => '広告完売しました';

  @override
  String get dialog_title_vote_fail => '投票失敗';

  @override
  String get dialog_will_delete_star_candy => '削除予定 星飴';

  @override
  String get dialog_withdraw_message =>
      '退会時、ピクニックで保有している星キャンディーとアカウント情報は即座に削除され、再入会時、既存の情報及びデータは復旧されません。';

  @override
  String get dialog_withdraw_title => '本当に退会しますか？';

  @override
  String get error_action_failed => '作業中にエラーが発生しました。';

  @override
  String get error_content_parse => 'コンテンツ解析中にエラーが発生しました。';

  @override
  String get error_invalid_data => '無効なデータです。';

  @override
  String get error_network_connection => 'ネットワーク接続を確認してください。';

  @override
  String get error_request_timeout => 'リクエストがタイムアウトしました。';

  @override
  String get error_title => 'エラー';

  @override
  String get error_unknown => '不明なエラーが発生しました。';

  @override
  String get faq_category_all => 'すべて';

  @override
  String get fortune_advice => 'アドバイス';

  @override
  String get fortune_button_title => '私のアーティスト占い師';

  @override
  String get fortune_career => 'ビジネス運';

  @override
  String get fortune_health => '健康運';

  @override
  String get fortune_honor => '名誉';

  @override
  String get fortune_lack_of_star_candy_message => 'リワードスターキャンディはここでは使えません。😥';

  @override
  String get fortune_lack_of_star_candy_title =>
      'スターキャンディが不足しています。ショップ画面に移動します。';

  @override
  String get fortune_lucky_color => 'ラッキーカラー';

  @override
  String get fortune_lucky_days => 'ラッキー曜日';

  @override
  String get fortune_lucky_keyword => '幸運のキーワード';

  @override
  String get fortune_lucky_number => 'ラッキーナンバー';

  @override
  String get fortune_money => '財運';

  @override
  String get fortune_month1 => '1月の運勢';

  @override
  String get fortune_month10 => '10月の運勢';

  @override
  String get fortune_month11 => '11月の運勢';

  @override
  String get fortune_month12 => '12月の運勢';

  @override
  String get fortune_month2 => '2月の運勢';

  @override
  String get fortune_month3 => '3月の運勢';

  @override
  String get fortune_month4 => '4月の運勢';

  @override
  String get fortune_month5 => '5月の運勢';

  @override
  String get fortune_month6 => '6月の運勢';

  @override
  String get fortune_month7 => '7月の運勢';

  @override
  String get fortune_month8 => '8月の運勢';

  @override
  String get fortune_month9 => '9月の運勢';

  @override
  String get fortune_monthly => '月別占い';

  @override
  String get fortune_relationship => '対人関係';

  @override
  String get fortune_total_title => '総合占い';

  @override
  String get fortune_with_me => 'アーティストと私のGoong-Hap';

  @override
  String get hint_library_add => 'アルバム名';

  @override
  String get hint_nickname_input => 'ニックネームを入力してください。';

  @override
  String get image_save_success => '画像が保存されました。';

  @override
  String get label_ads_exceeded => 'この広告ボタンの視聴可能回数を超えました。';

  @override
  String get label_ads_get_star_candy => '広告を見て星飴をもらう';

  @override
  String get label_ads_get_cotton_candy => '広告を見てわたあめをもらう';

  @override
  String free_charge_ads_reward(String reward) {
    return '+わたあめ $reward 獲得';
  }

  @override
  String label_ads_limits(int hourly, int daily) {
    return '1時間あたり$hourly回、1日$daily回';
  }

  @override
  String label_ads_limit_reached_hourly(int used, int limit) {
    return '1時間あたりの上限に達しました（$used/$limit回）';
  }

  @override
  String label_ads_limit_reached_daily(int used, int limit) {
    return '1日の上限に達しました（$used/$limit回）';
  }

  @override
  String get label_ads_load_fail => '広告の読み込みに失敗しました。もう一度お試しください。';

  @override
  String get label_ads_temporarily_unavailable =>
      'この広告は一時的にご利用いただけません。他の広告をお試しください。';

  @override
  String get label_ads_sdk_init_fail => 'SDK初期化に失敗しました。もう一度お試しください。';

  @override
  String get label_ads_show_fail => '広告の表示に失敗しました。もう一度お試しください。';

  @override
  String get label_agreement_privacy => '個人情報収集及び利用同意';

  @override
  String get label_agreement_terms => '利用規約に同意する';

  @override
  String get label_album_add => '新しいアルバムを追加';

  @override
  String get label_article_comment_empty => '最初のコメントの主人公になりましょう！';

  @override
  String get label_asia_recommendation => 'アジアおすすめ';

  @override
  String get label_bonus => 'ボーナス';

  @override
  String get label_button_agreement => '同意する';

  @override
  String get label_button_close => '閉じる';

  @override
  String get label_button_recharge => '充電する';

  @override
  String get label_button_view_policy => 'ポリシーを見る';

  @override
  String get label_button_vote => '投票';

  @override
  String get label_celeb_gallery => 'アーティストギャラリー';

  @override
  String get label_celeb_recommend => 'アーティスト推薦';

  @override
  String get label_checkbox_entire_use => '全体使用';

  @override
  String get label_draw_image => 'ランダム画像獲得チャンス';

  @override
  String get label_dropdown_oldest => '古い順';

  @override
  String get label_dropdown_recent => '最新順';

  @override
  String get label_global_recommendation => 'グローバルおすすめ';

  @override
  String get label_hint_comment => 'コメントを残してください。';

  @override
  String get label_home_current_vote => '開催中の投票';

  @override
  String get label_input_input => '入力';

  @override
  String get label_korean_recommendation => '韓国のおすすめ';

  @override
  String get label_last_provider => '最近';

  @override
  String get label_library_save => 'ライブラリ保存';

  @override
  String get label_library_tab_ai_photo => 'AIフォト';

  @override
  String get label_library_tab_library => 'ライブラリ';

  @override
  String get label_library_tab_pic => 'ピック';

  @override
  String get label_loading_ads => '広告読み込み中';

  @override
  String get label_mission_get_star_candy => 'ミッションで星飴をもらう';

  @override
  String get label_mission_get_bonus_star_candy => 'ミッションでボーナス星飴をもらう';

  @override
  String free_charge_mission_reward(String reward) {
    return '+ボーナス星飴 $reward 獲得';
  }

  @override
  String get label_mission_short => 'ミッション';

  @override
  String get label_moveto_celeb_gallery => 'アーティストギャラリーへ';

  @override
  String get label_mypage_faq => 'FAQ（よくある質問）';

  @override
  String get label_mypage_logout => 'ログアウト';

  @override
  String get label_mypage_my_artist => '私のアーティスト';

  @override
  String get label_mypage_no_artist => 'マイアーティストを登録してください。';

  @override
  String get label_mypage_notice => 'お知らせ';

  @override
  String get label_mypage_notifications => '通知ボックス';

  @override
  String get label_mypage_picnic_id => 'アイデンティティ';

  @override
  String get label_mypage_privacy_policy => '個人情報保護方針';

  @override
  String get label_mypage_setting => '設定';

  @override
  String get label_mypage_should_login => 'ログインしてください';

  @override
  String get label_mypage_terms_of_use => '利用規約';

  @override
  String get label_mypage_vote_history => 'スターキャンディーの投票履歴';

  @override
  String get label_mypage_withdrawal => '退会する';

  @override
  String get label_no_celeb => 'まだブックマークしたアーティストはいません！';

  @override
  String get label_pic_chart => 'PICチャート';

  @override
  String get label_pic_pic_save_gallery => 'ギャラリーに保存';

  @override
  String get label_read_more_comment => 'コメントをもっと見る';

  @override
  String get label_reply => '返信する';

  @override
  String get label_retry => '再試行する';

  @override
  String get label_setting_alarm => 'お知らせ';

  @override
  String get label_setting_appinfo => 'アプリ情報';

  @override
  String get label_setting_current_version => '現在のバージョン';

  @override
  String get label_setting_event_alarm => 'イベントお知らせ';

  @override
  String get label_setting_event_alarm_desc => '各種イベントや行事をご案内します。';

  @override
  String get label_setting_language => '言語設定';

  @override
  String get label_setting_push_alarm => 'プッシュ通知';

  @override
  String get label_setting_recent_version => '最新バージョン';

  @override
  String get label_setting_recent_version_up_to_date => '最新バージョン';

  @override
  String get label_setting_remove_cache => 'キャッシュメモリの削除';

  @override
  String get label_setting_storage => 'ストレージスペース管理';

  @override
  String get label_star_candy_pouch => 'スターキャンディーの袋';

  @override
  String get label_tabbar_vote_active => '進行中';

  @override
  String get label_tabbar_vote_end => '終了';

  @override
  String label_time_ago_day(int day) {
    return '$day日前';
  }

  @override
  String label_time_ago_hour(int hour) {
    return '$hour時間前';
  }

  @override
  String get label_time_ago_right_now => '先ほど';

  @override
  String get label_title_report => '報告する';

  @override
  String get label_unlimited_rewards => '無制限の報酬';

  @override
  String get label_vote_end => '投票終了';

  @override
  String get label_vote_reward_list => 'リワードリスト';

  @override
  String get label_vote_screen_title => '投票';

  @override
  String get label_vote_upcoming => '投票開始まで';

  @override
  String get label_watch_ads_short => '広告';

  @override
  String get lable_my_celeb => '私のアーティスト';

  @override
  String get message_error_occurred => 'エラーが発生しました。';

  @override
  String get message_noitem_vote_active => '現在進行中の投票はありません。';

  @override
  String get message_noitem_vote_end => '現在、終了した投票はありません。';

  @override
  String get message_noitem_vote_upcoming => '現在予定されている投票はありません。';

  @override
  String get message_pic_pic_save_fail => '画像の保存に失敗しました。';

  @override
  String get message_pic_pic_save_success => '画像が保存されました。';

  @override
  String get message_store_products_load_failed =>
      '商品リストを読み込めませんでした。しばらくしてからもう一度お試しください。';

  @override
  String get message_vote_is_ended => '投票は終了しました';

  @override
  String get message_vote_is_upcoming => '予定されている投票です';

  @override
  String get my_info => '私の情報';

  @override
  String get mypage_setting => '設定';

  @override
  String get nav_media => 'メディア';

  @override
  String get nickname_validation_error => '20文字以内、特殊文字を除くことができます。';

  @override
  String get page_title_mypage => 'マイページ';

  @override
  String get page_title_post_write => '投稿の作成';

  @override
  String get page_title_vote_detail => '投票する';

  @override
  String get popup_label_delete => '削除';

  @override
  String get post_anonymous => '匿名投稿';

  @override
  String get post_board_already_exist => 'すでに存在する掲示板です。';

  @override
  String get post_board_create_request_complete => '掲示板のオープンリクエストが完了しました。';

  @override
  String get post_board_create_request_condition =>
      '*1つのIDにつき1つのマイナー掲示板のみ申請が可能です。';

  @override
  String get post_board_request_label => 'オープンリクエスト';

  @override
  String get post_comment_action_translate => '翻訳';

  @override
  String get post_comment_content_more => 'もっと見る';

  @override
  String get post_comment_delete_confirm => 'コメントを削除しますか？';

  @override
  String get post_comment_delete_fail => 'コメントの削除に失敗しました。';

  @override
  String get post_comment_deleted_comment => '削除されたコメントです。';

  @override
  String get post_comment_like_processing_fail => 'いいね処理に失敗しました。';

  @override
  String get post_comment_loading_fail => 'コメントの読み込みに失敗しました。';

  @override
  String get post_comment_register_fail => 'コメント登録に失敗しました。';

  @override
  String get post_comment_registered_comment => 'コメントが登録されました。';

  @override
  String get post_comment_reported_comment => '報告されたコメントです。';

  @override
  String get post_comment_translate_fail => '翻訳に失敗しました。';

  @override
  String get post_comment_translated => '翻訳済み';

  @override
  String get post_comment_write_label => 'コメントを書く';

  @override
  String get post_content_placeholder => '内容を入力してください。';

  @override
  String get post_delete_scrap_confirm => 'スクラップを削除しますか？';

  @override
  String get post_delete_scrap_title => 'スクラップ削除';

  @override
  String get post_flagged => '不適切な内容が含まれています';

  @override
  String get post_go_to_boards => '掲示板に移動';

  @override
  String get post_header_publish => '投稿';

  @override
  String get post_header_temporary_save => '一時保存';

  @override
  String get post_hint_title => 'タイトルを入力してください。';

  @override
  String get post_hyperlink => 'ハイパーリンク';

  @override
  String get post_insert_link => 'リンク挿入';

  @override
  String get post_minor_board_condition => '説明は5文字以上20文字以内で入力してください。';

  @override
  String get post_minor_board_description => 'マイナー掲示板の説明';

  @override
  String get post_minor_board_description_input => 'マイナー掲示板の説明を入力してください。';

  @override
  String get post_minor_board_name => 'マイナー掲示板名';

  @override
  String get post_minor_board_name_input => 'マイナー掲示板名を入力してください。';

  @override
  String get post_my_compatibilities => '私のGoong-Hap';

  @override
  String get post_my_written_post => '私が書いた記事';

  @override
  String get post_my_written_reply => '私が書いたコメント';

  @override
  String get post_my_written_scrap => '私のスクラップ';

  @override
  String get post_no_comment => 'コメントはありません。';

  @override
  String get post_not_found => '投稿が見つかりません。';

  @override
  String get post_deleted_title => '削除された投稿';

  @override
  String get post_deleted_desc => 'この投稿は作成者によって削除されました。';

  @override
  String get post_report_fail => '申告に失敗しました。';

  @override
  String get post_report_label => '報告する';

  @override
  String get post_report_other_input => 'その他の理由を入力してください。';

  @override
  String get post_report_reason_1 => '公序良俗に反する投稿';

  @override
  String get post_report_reason_2 => '男女、人種差別的な投稿';

  @override
  String get post_report_reason_3 => '不愉快な罵詈雑言を含む投稿';

  @override
  String get post_report_reason_4 => '広告・宣伝性の投稿';

  @override
  String get post_report_reason_5 => 'その他';

  @override
  String get post_report_reason_input => '申告理由を選択してください。';

  @override
  String get post_report_reason_label => '申告理由';

  @override
  String get post_report_success => '申告が完了しました。';

  @override
  String get post_title_placeholder => 'タイトルを入力してください。';

  @override
  String get post_youtube_link => 'ユーチューブリンク';

  @override
  String get purchase_confirm_button => '購入する';

  @override
  String get purchase_confirm_message => '以下の商品を購入しますか？';

  @override
  String get purchase_confirm_title => '購入確認';

  @override
  String get previousTransactionPendingError =>
      '前回の決済がストアで処理中です。しばらくしてからもう一度お試しください。';

  @override
  String get purchase_in_progress_message => '決済処理中です。しばらくお待ちください。';

  @override
  String get purchase_initializing_message => '購入処理中です。しばらくお待ちください。';

  @override
  String get purchase_cancelled_message => '購入がキャンセルされました。';

  @override
  String get purchase_payment_amount => '支払い金額';

  @override
  String get purchase_web_message =>
      'アプリ決済ができない方のための決済画面です。\n あらかじめ乱数IDをコピーしてください。\n コピー後、下のボタンを押して支払いを行ってください。';

  @override
  String get qna_content => 'Content';

  @override
  String get qna_create_page_title => 'お問い合わせ作成';

  @override
  String get qna_no_inquiries => 'No inquiry history';

  @override
  String get qna_status_closed => '終了';

  @override
  String get qna_status_open => 'Open';

  @override
  String get qna_submit_button => 'お問い合わせ登録';

  @override
  String get qna_title => 'タイトル';

  @override
  String get replies => 'コメント';

  @override
  String get reward => 'リワード';

  @override
  String get save => '保存';

  @override
  String get seconds => '蝋燭';

  @override
  String get share => '共有';

  @override
  String get text_community_board_search => 'アーティスト掲示板検索';

  @override
  String get text_community_post_search => '検索';

  @override
  String get text_copied => 'コピーしました。';

  @override
  String get ban_support_instruction => '下のログをコピーしてサポートにお問い合わせください。';

  @override
  String get action_copy => 'コピー';

  @override
  String get text_draw_image => '全ギャラリーのうち、1枚の画像を確定的に所蔵';

  @override
  String get text_hint_search => 'アーティスト検索';

  @override
  String get text_moveto_celeb_gallery => '選択したアーティストの家に移動します。';

  @override
  String get text_need_recharge => '充電が必要です。';

  @override
  String get text_no_search_result => '検索結果がありません。';

  @override
  String get text_purchase_vat_included => '*価格はVAT込みの価格です。';

  @override
  String get text_vote_complete => '投票完了';

  @override
  String text_vote_gap_behind_leader(String gap) {
    return '1位と$gap票差！';
  }

  @override
  String text_vote_rank(int rank) {
    return '$rank位';
  }

  @override
  String get text_vote_rank_in_reward => 'ランクインリワード';

  @override
  String get text_vote_where_is_my_bias => '私のお気に入りはどこ？';

  @override
  String get title_dialog_library_add => '新しいアルバムを追加';

  @override
  String get title_select_language => '言語の選択';

  @override
  String get toast_bookmark_added => 'ブックマークに追加しました。';

  @override
  String get toast_bookmark_removed => 'ブックマークを解除しました。';

  @override
  String get toast_max_five_celeb => 'マイアーティストは最大5人まで追加できます。';

  @override
  String get update_button => '最新情報';

  @override
  String get update_cannot_open_appstore => 'アプリストアを開くことができません。';

  @override
  String get update_required_title => 'アップデートが必要です。';

  @override
  String get views => '再生回数';

  @override
  String get vote_item_request_can_apply => '適用可能';

  @override
  String get vote_item_request_search_artist => 'アーティスト検索';

  @override
  String get vote_item_request_status => 'リクエストのステータス';

  @override
  String get vote_item_request_status_approved => '承認済み';

  @override
  String get vote_item_request_status_pending => '保留中';

  @override
  String get vote_item_request_status_rejected => '却下されました';

  @override
  String get vote_item_request_submit => '送信';

  @override
  String get vote_item_request_title => 'アーティスト投票リクエスト';

  @override
  String get vote_share_message => '投票完了！';

  @override
  String get vote_completed_message => '投票しました！';

  @override
  String get voting_share_benefit_text => '100票ごとにボーナスキャンディ1個をプレゼント！';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get loading => 'Loading...';

  @override
  String get retry => '再試行';

  @override
  String get update => 'Update';

  @override
  String get ban_title => '端末の利用停止';

  @override
  String get ban_message => 'ポリシー違反が確認されたため、この端末の利用を一時的に停止しました。';

  @override
  String get ban_contact => '誤検知と思われる場合はカスタマーサポートへお問い合わせください。';

  @override
  String get goonghap_empty_state_title => '相性情報がありません';

  @override
  String get goonghap_empty_state_subtitle => '最初の相性を作ってみましょう！';

  @override
  String get goonghap_login_required_title => 'ログインが必要です';

  @override
  String get goonghap_login_required_subtitle => '相性結果を見るにはログインしてください';

  @override
  String get goonghap_login_button => 'ログイン';

  @override
  String get network_error_title => 'Network Error';

  @override
  String get network_error_message => 'Please check your internet connection.';

  @override
  String get notice_pinned => 'Pinned';

  @override
  String get title_dialog_error => 'エラー';

  @override
  String get vote_item_request_waiting => '待機中';

  @override
  String get capture_failed => 'キャプチャに失敗しました';

  @override
  String get qna_submit_success => 'お問い合わせが正常に送信されました';

  @override
  String get qna_list_title => 'Q&Aリスト';

  @override
  String get starCandy100 => 'スターキャンディ100個';

  @override
  String get starCandy200 => 'スターキャンディ200個';

  @override
  String get starCandy600 => 'スターキャンディ600個';

  @override
  String get starCandy1000 => 'スターキャンディ1,000個';

  @override
  String get starCandy2000 => 'スターキャンディ2,000個';

  @override
  String get starCandy3000 => 'スターキャンディ3,000個';

  @override
  String get starCandy4000 => 'スターキャンディ4,000個';

  @override
  String get starCandy5000 => 'スターキャンディ5,000個';

  @override
  String get update_required_message => 'アプリの更新が必要です';

  @override
  String get vote_item_request_no_search_results => '検索結果がありません';

  @override
  String get jma_voting_my_star_candy => '私のスターキャンディ';

  @override
  String get jma_voting_usable_jma_votes => '使用可能JMA投票権';

  @override
  String get jma_voting_use_all => 'すべて使用';

  @override
  String get jma_voting_input_amount => 'スターキャンディの数量を入力してください。';

  @override
  String get jma_voting_daily_limit_error => '1日最大5回まで投票できます。';

  @override
  String get jma_voting_exchange_failed => 'スターキャンディ交換中にエラーが発生しました。再試行してください。';

  @override
  String get jma_voting_daily_limit_title => '投票制限';

  @override
  String get jma_voting_exchange_failed_title => '交換失敗';

  @override
  String get expiring_bonus_candy_guide => '消滅予定キャンディのご案内';

  @override
  String get qna_form_title_hint => '5文字以上の件名を入力してください。';

  @override
  String get qna_form_content_hint => '10文字以上の内容を入力してください。';

  @override
  String get qna_attach_media => 'Attach Photo/Video';

  @override
  String file_too_large_message(String fileName, int maxSize) {
    return '$fileName exceeds the ${maxSize}MB size limit.';
  }

  @override
  String get qna_submit_fail => 'お問い合わせの送信に失敗しました';

  @override
  String qna_file_size_limit_notice(int maxSize) {
    return '最大 ${maxSize}MB までファイルを添付できます。';
  }

  @override
  String get qna_cannot_send_message_closed =>
      'このお問い合わせは終了しているため、メッセージを送信できません。';

  @override
  String get qna_message_sent_success => 'メッセージを送信しました。';

  @override
  String get qna_message_sent_fail => 'メッセージの送信に失敗しました';

  @override
  String get qna_no_answer_yet => 'まだ回答がありません';

  @override
  String get qna_add_media_tooltip => 'メディアを追加';

  @override
  String get qna_load_fail_title => 'お問い合わせの読み込みに失敗しました';

  @override
  String get qna_category_label => 'カテゴリー';

  @override
  String get qna_category_required => 'カテゴリーを選択してください';

  @override
  String get qna_message_hint => 'メッセージを入力';

  @override
  String get label_my_vote_history => '私の投票履歴';

  @override
  String get bonus_candy_example_2_expire =>
      '__THE_MONTH_AFTER_NEXT__月15日 00:00(KST)';

  @override
  String get bonus_candy_example_earn_date => '獲得日';

  @override
  String get vote_item_request_status_unknown => '不明';

  @override
  String get bonus_candy_expiration_policy_load_fail =>
      '失効予定のボーナス情報の読み込みに失敗しました。';

  @override
  String get bonus_candy_example_1_expire => '__NEXT_MONTH__月15日 00:00(KST)';

  @override
  String get vote_item_request_status_in_progress => '進行中';

  @override
  String get bonus_candy_policy_2 =>
      '- キャンディ使用時は、消滅日が近い順に消費されます。（コットンキャンディ->ボーナススターキャンディ->スターキャンディ）';

  @override
  String goonghap_purchase_message(String artistName) {
    return '私と「$artistName」のGoong-Hapスコアが気になる方は？';
  }

  @override
  String get label_mypage_charge_history => '料金内訳 (Admin)';

  @override
  String get goonghap_time_slot_unknown => '不明';

  @override
  String get label_popup_hide_7days => '7日間表示しない';

  @override
  String get expiring_soon_bonus_candy => '失効予定ボーナス';

  @override
  String get bonus_candy_expiration_policy_earn_period => '獲得期間';

  @override
  String get message_setting_remove_cache => 'キャッシュメモリの削除が完了しました';

  @override
  String get error_loading_more_comments => 'コメントの読み込み中にエラーが発生しました。';

  @override
  String get purchase_timeout_message =>
      '購入処理に時間がかかりすぎています。\\nしばらくしてから再度お試しください。';

  @override
  String get purchase_payment_accepted_message =>
      '決済を受け付けました。処理が完了すると、スターキャンディが自動的に付与されます。\nもう一度お支払いしないでください。';

  @override
  String get purchase_payment_unconfirmed_message =>
      'まだ決済が確認できていません。ストアの決済画面で決済が完了していない可能性があります。\nすでにお支払いを完了された場合は、処理が完了するとスターキャンディが自動的に付与されますので、もう一度お支払いしないでください。';

  @override
  String get purchase_payment_pending_message =>
      'お支払いはまだ完了していません。コンビニ現金払いや銀行振込など、時間のかかる支払い方法を選択された場合は、その場所でお支払いを完了してください。\nお支払いが完了するとスターキャンディが自動的に付与されますので、もう一度お支払いしないでください。';

  @override
  String get label_tabbar_vote_upcoming => '予定';

  @override
  String get bonus_candy_example_1_earn => '__MONTH__月10日 14:00(KST)';

  @override
  String get error_receipt_verification_failed => 'レシートの検証に失敗しました。';

  @override
  String get vote_item_request_status_cancelled => 'キャンセルされました';

  @override
  String get post_write_board_post => '投稿する';

  @override
  String get bonus_candy_policy_3 => '- 消滅したキャンディは復元できませんので、期間内にご使用ください。';

  @override
  String get message_update_nickname_fail =>
      'ニックネームの変更に失敗しました。\n別のニックネームを選択してください。';

  @override
  String get bonus_candy_expiration_time_title => '失効時点';

  @override
  String get post_comment_action_show_translation => '翻訳を見る';

  @override
  String get fortune_lucky_direction => '幸運の方位';

  @override
  String get error_message_login_failed => 'ログイン中にエラーが発生しました。';

  @override
  String get dialog_withdraw_button_ok => '退会する';

  @override
  String get goonghap_birthtime_subtitle => '(任意)';

  @override
  String get title_dialog_success => '成功';

  @override
  String get bonus_candy_policy_title => 'Picnic! キャンディポリシー';

  @override
  String get bonus_candy_example_expiration_date => '失効日';

  @override
  String get label_tab_free_charge_station => '無料充電ステーション';

  @override
  String get error_user_not_authenticated => 'サインインが必要です。もう一度ログインしてください。';

  @override
  String get text_dialog_vote_amount_should_not_zero => '投票数は0にすることはできません。';

  @override
  String get message_agreement_success => '規約の同意が完了しました。';

  @override
  String get bonus_candy_earn_period_1_to_14 => '1日 00:00:00 ～ 14日 23:59:59';

  @override
  String get goonghap_snackbar_need_birthday => '生年月日を入力してください。';

  @override
  String update_recommend_text(String version) {
    return '新しいバージョン($version)が利用可能です。';
  }

  @override
  String get error_product_not_found => '購入した商品が見つかりません。';

  @override
  String get label_popup_close => '閉じる';

  @override
  String get jma_voting_info_text =>
      '-ボーナススターキャンディーは1日最大5個までJMA投票に使用可能です。\n-必要なスターキャンディーは自動的に変換されます。(30スターキャンディー = 1 JMA投票)\n-投票に参加すると、ジャカルタコンサートに自動的に応募されます。';

  @override
  String get vote_item_request_search_artist_hint => 'アーティストまたはグループを検索';

  @override
  String get bonus_candy_expiration_month_after_next => '翌々月15日 00:00:00';

  @override
  String get post_comment_action_show_original => '原文を見る';

  @override
  String get goonghap_snackbar_need_profile_save_agree => 'プロフィール保存に同意してください。';

  @override
  String get qna_content_min_length => 'お問い合わせ内容は最低10文字以上入力してください';

  @override
  String get post_ask_go_to_temporary_save_list => '一時保存リストに移動しますか？';

  @override
  String get label_pic_pic_synthesizing_image => '画像合成中...';

  @override
  String get label_tab_buy_star_candy => 'スターキャンディーの購入';

  @override
  String jma_voting_max_votes_exceeded(int maxVotes) {
    return '現在の最大投票可能数は$maxVotes個です。';
  }

  @override
  String jma_voting_daily_limit_remaining(int remaining, int max) {
    return '今日の残りボーナス投票数: $remaining回 (最大$max回)';
  }

  @override
  String get post_temporary_save_complete => '一時保存完了。';

  @override
  String get bonus_candy_example_title => '例';

  @override
  String get label_pic_pic_initializing_camera => 'カメラの初期化中...';

  @override
  String get post_write_post_recommend_write => '投稿をお願いします。';

  @override
  String get jma_voting_daily_limit_exhausted => '今日のボーナス投票数をすべて使用しました。';

  @override
  String get bonus_candy_policy_1 => '- ボーナススターキャンディとコットンキャンディには消滅期限があります。';

  @override
  String get goonghap_perfect_score_exists_title => 'すでに当選したGoong-Hapデータ';

  @override
  String get goonghap_duplicate_data_message => '同じ条件のGoong-Hapデータが既に存在します。';

  @override
  String label_time_ago_minute(int minute) {
    return '$minute分前';
  }

  @override
  String update_required_text(String version) {
    return '新しいバージョン($version)へのアップデートが必要です。';
  }

  @override
  String jma_voting_star_candy_shortage(int shortage) {
    return 'スターキャンディが$shortage個不足しています。';
  }

  @override
  String get bonus_candy_earn_period_15_to_end => '15日 00:00:00 ～ 月末 23:59:59';

  @override
  String get error_message_withdrawal => '退会した会員です。';

  @override
  String text_achievement(int count) {
    return '🎉 これまでに$count個の目標達成！ 🎉';
  }

  @override
  String get withdrawal_success => '退会が正常に処理されました。';

  @override
  String get withdrawal_failed => '退会処理に失敗しました。しばらくしてからもう一度お試しください。';

  @override
  String get vote_item_request_already_applied_artist =>
      'このアーティストへの応募は既に完了しています。';

  @override
  String get bonus_candy_expiration_policy_expiration_date => '失効日時';

  @override
  String get bonus_candy_example_2_earn => '__MONTH__月20日 14:00(KST)';

  @override
  String get message_agreement_fail => 'Terms agreement required';

  @override
  String get vote_item_request_button => '候補を推薦する';

  @override
  String get bonus_candy_expiration_next_month => '翌月15日 00:00:00';

  @override
  String get error_delete_post => '投稿の削除中にエラーが発生しました。';

  @override
  String get qna_title_min_length => 'タイトルは最低5文字以上入力してください';

  @override
  String get message_update_nickname_success => 'ニックネームが正常に変更されました。';

  @override
  String get goonghap_new_ask => '新しいGoong-Hapを見ませんか？';

  @override
  String post_replying_comment(String nickname) {
    return '$nicknameさんへの返信中...';
  }

  @override
  String get button_pic_pic_save => '保存する';

  @override
  String get goonghap_perfect_score_exists =>
      '当該条件のGoong-Hapデータは既にリワード当選履歴があるため、追加のリワードの支給は難しいことをご了承ください。';

  @override
  String get post_minor_board_create_request_message_input =>
      '掲示板オープンリクエストメッセージを入力してください。';

  @override
  String get fortune_purchase_by_star_candy => 'スターキャンディで確認';

  @override
  String get post_minor_board_create_request_message_condition =>
      '掲示板オープンリクエストメッセージは10文字以上入力してください。';

  @override
  String get post_board_create_request_reviewing => '掲示板オープンリクエスト検討中';

  @override
  String get post_minor_board_create_request_message => '* 掲示板オープンリクエストのメッセージ。';

  @override
  String get goonghap_purchase_confirm_title => 'スターキャンディで購入';

  @override
  String get post_board_create_request_label => '掲示板オープンリクエスト';

  @override
  String get qna_auto_close_after_14_days_notice =>
      '14日間追加のやり取りがない場合、お問い合わせは自動的に終了します。';

  @override
  String get qna_status_received => '受付済み';

  @override
  String get qna_status_in_progress => '処理中';

  @override
  String get qna_status_resolved => '解決済み';

  @override
  String get ad_close_confirm_title => '広告を閉じますか？';

  @override
  String get ad_close_confirm_message => '今閉じるとボーナスが受け取れません。本当に閉じますか？';

  @override
  String get ad_more_info_button => '詳細を見る';

  @override
  String get ad_reward_success_message => '報酬が付与されました。';

  @override
  String get weekly_vote_info_title => '🎖️ ウィークリー投票のご案内';

  @override
  String get weekly_vote_info_body =>
      '毎週開催されるピクニックの Hall of Fame Award!\n\n毎週の優勝アーティストは年末の \'Hall of Fame Award\' 候補に自動登録され、\n\n年間合計50名のウィークリー優勝者が選出されます。\n\n（※一度優勝したアーティストは、その年のウィークリー投票候補から除外されます。）';

  @override
  String get weekly_vote_info_link => 'ウィークリー投票とは？';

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
      'アップデート準備完了（再起動が必要）';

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
      '新しいパッチがダウンロードされました。再起動をタップして適用してください。';

  @override
  String get message_setting_patch_restart_hint_ios =>
      '新しいアップデートがダウンロードされました。適用するにはアプリを終了して再度開いてください。';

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
  String get message_setting_patch_restarting => 'アプリを再起動中...';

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
  String get message_setting_patch_up_to_date => 'すでに最新のパッチを使用しています。';

  @override
  String get message_patch_download_complete =>
      'アップデートの準備ができました。アプリ切り替え時に自動適用されます。';

  @override
  String get message_patch_applied => 'アプリが最新バージョンに更新されました。';

  @override
  String get dialog_setting_restart_title => 'アプリを再起動';

  @override
  String get dialog_setting_restart_body =>
      '新しいアップデートの準備ができました。変更を適用するにはアプリを再起動します。\n\n続行しますか？';

  @override
  String get button_restart => '再起動';

  @override
  String get button_update => 'アップデート';

  @override
  String get notification_patch_update_ready_title => 'アップデート準備完了';

  @override
  String get notification_patch_update_ready_body =>
      'アプリを終了して再度開き、アップデートを適用してください。';

  @override
  String get notification_patch_downloaded_title => 'アップデートダウンロード完了';

  @override
  String get notification_patch_downloaded_body => 'アプリを再起動してアップデートを適用してください。';

  @override
  String label_setting_patch_number(int patchNumber) {
    return ' / Patch: $patchNumber';
  }

  @override
  String get vote_item_request_search_initial_guide => '申請するアーティストを検索してください';

  @override
  String get vote_item_request_search_try_other_keyword => '別のキーワードで検索してみてください';

  @override
  String get goong_hap_what_is => '宮合とは？';

  @override
  String get goong_hap_title => '宮合 (Goong-Hap)';

  @override
  String get goong_hap_subtitle => '推しとの運命的なケミは？';

  @override
  String get goong_hap_tradition_title => '韓国の伝統文化';

  @override
  String get goong_hap_tradition_desc =>
      '宮合は数百年にわたって受け継がれてきた韓国の伝統文化です。生年月日から二人の運命的なケミを知る特別な方法です！';

  @override
  String get goong_hap_kpop_title => 'K-POPアーティストと私の相性';

  @override
  String get goong_hap_kpop_desc =>
      '推しのアイドルと私はどれくらい合う？推しとの運命的な相性をチェックしてみてください！';

  @override
  String get goong_hap_fun_title => '推し活の新しい楽しみ方';

  @override
  String get goong_hap_fun_desc => '友達と相性スコアを比較してシェアしよう！誰が推しと一番相性がいい？';

  @override
  String get goong_hap_notice =>
      '宮合の結果はお楽しみとしてご覧ください！K-POPと一緒に韓国の伝統文化を体験してみてください';

  @override
  String get goong_hap_close_button => '閉じる';

  @override
  String get goong_hap_zodiac_title => '十二支と時間';

  @override
  String get goong_hap_zodiac_desc =>
      '宮合では生まれた時間も重要です！韓国では12種類の動物で時間を分ける伝統があります。';

  @override
  String get goong_hap_zodiac_subtitle => '生まれた時間による12種類の動物';

  @override
  String get goong_hap_zodiac_rat => '🐭 子の刻 (ねずみ) 23:00~01:00';

  @override
  String get goong_hap_zodiac_ox => '🐮 丑の刻 (うし) 01:00~03:00';

  @override
  String get goong_hap_zodiac_tiger => '🐯 寅の刻 (とら) 03:00~05:00';

  @override
  String get goong_hap_zodiac_rabbit => '🐰 卯の刻 (うさぎ) 05:00~07:00';

  @override
  String get goong_hap_zodiac_dragon => '🐲 辰の刻 (りゅう) 07:00~09:00';

  @override
  String get goong_hap_zodiac_snake => '🐍 巳の刻 (へび) 09:00~11:00';

  @override
  String get goong_hap_zodiac_horse => '🐴 午の刻 (うま) 11:00~13:00';

  @override
  String get goong_hap_zodiac_sheep => '🐑 未の刻 (ひつじ) 13:00~15:00';

  @override
  String get goong_hap_zodiac_monkey => '🐒 申の刻 (さる) 15:00~17:00';

  @override
  String get goong_hap_zodiac_rooster => '🐔 酉の刻 (とり) 17:00~19:00';

  @override
  String get goong_hap_zodiac_dog => '🐶 戌の刻 (いぬ) 19:00~21:00';

  @override
  String get goong_hap_zodiac_pig => '🐷 亥の刻 (いのしし) 21:00~23:00';

  @override
  String get patch_update_ready_title => 'アップデート準備完了';

  @override
  String get patch_update_ios_message =>
      '新しいアップデートがダウンロードされました。アプリを閉じて再度開いてアップデートを適用してください。';

  @override
  String get patch_update_android_message =>
      '新しいアップデートがダウンロードされました。今すぐアプリを再起動してアップデートを適用しますか？';

  @override
  String get patch_button_later => '後で';

  @override
  String get patch_button_restart => '再起動';

  @override
  String get patch_button_ok => 'OK';

  @override
  String get patch_update_ios_message_detailed =>
      '新しいアップデートがダウンロードされ、適用準備が完了しました。アプリを完全に終了してから再度開いてください。';

  @override
  String patch_auto_restart_countdown(int seconds) {
    return '$seconds秒後に自動再起動...';
  }

  @override
  String get patch_ios_how_to_close_title => 'アプリの終了方法:';

  @override
  String get patch_ios_how_to_close_step1 => '1. 画面下部から上にスワイプ';

  @override
  String get patch_ios_how_to_close_step2 => '2. アプリ切り替え画面でこのアプリを探す';

  @override
  String get patch_ios_how_to_close_step3 => '3. アプリを上にスワイプして終了';

  @override
  String get patch_button_restart_now => '今すぐ再起動';

  @override
  String get patch_button_understood => '了解';

  @override
  String get notifications_mark_all_read => '全て既読';

  @override
  String get error_anti_abuse_ad_title => '広告視聴';

  @override
  String get error_anti_abuse_ad_message => '現在広告を視聴できません。しばらくしてから再度お試しください。';

  @override
  String get error_anti_abuse_signup_title => '会員登録の制限';

  @override
  String get error_anti_abuse_signup_message =>
      '不審なアクティビティが検出されたため、登録が一時的に制限されました。ご本人の場合はサポートまでお問い合わせください。';

  @override
  String get error_anti_abuse_attendance_title => '出席';

  @override
  String get error_anti_abuse_attendance_message =>
      '出席チェックに問題が発生しました。しばらくしてから再度お試しください。';

  @override
  String get error_anti_abuse_artist_request_title => 'アーティストリクエスト';

  @override
  String get error_anti_abuse_artist_request_message =>
      '現在アーティスト追加リクエストができません。しばらくしてから再度お試しください。';

  @override
  String get button_cs_inquiry => 'サポートに問い合わせる';

  @override
  String get wallet_star_candy => 'スターキャンディ';

  @override
  String get wallet_bonus_star_candy => 'ボーナススターキャンディ';

  @override
  String get bonus_star_candy_expiration_guide => 'ボーナススターキャンディの有効期限案内';

  @override
  String get wallet_cotton_candy => 'コットンキャンディ';

  @override
  String wallet_cotton_expires_today(String amount) {
    return '本日消滅 $amount';
  }

  @override
  String wallet_cotton_next_expiry(String date) {
    return '次回消滅 $date';
  }

  @override
  String get wallet_load_failed => 'ウォレット情報を読み込めませんでした。';

  @override
  String get wallet_history_title => 'キャンディ履歴';

  @override
  String get wallet_history_empty => 'まだ履歴がありません。';

  @override
  String get candy_boost_day => 'キャンディブーストデー';

  @override
  String get candy_boost_exact_double => '基本付与 + 追加ボーナス100%';

  @override
  String get candy_boost_extra_bonus => '基本付与 + 追加ボーナス';

  @override
  String candy_boost_multiplier(String multiplier) {
    return '$multiplier倍';
  }

  @override
  String get candy_boost_promotion_checking => 'プロモーションを確認中';

  @override
  String get candy_boost_purchase_pending => '同じ商品の購入処理が進行中です。';

  @override
  String get candy_boost_late_purchase_explanation =>
      '認証に時間がかかりましたが、購入は正常に完了しました。';

  @override
  String candy_boost_total_multiplier(String multiplier) {
    return 'イベントボーナス +$multiplier%';
  }

  @override
  String get purchase_reward_base => '基本付与';

  @override
  String get purchase_reward_base_short => '基本';

  @override
  String get purchase_reward_event_short => 'イベント';

  @override
  String get purchase_reward_product_bonus => '基本ボーナス';

  @override
  String get purchase_reward_event_bonus => 'イベントボーナス';

  @override
  String get purchase_reward_expected_total => '予想合計';

  @override
  String get purchase_reward_total_short => '合計';

  @override
  String purchase_current_balance(Object amount) {
    return '現在の残高 $amount';
  }

  @override
  String purchase_expected_balance(Object amount) {
    return '購入後の予想 $amount';
  }

  @override
  String purchase_reward_plus_amount(String amount) {
    return '+$amount';
  }

  @override
  String get purchase_reward_estimate_note =>
      '予想数量です。最終的な付与数量は決済完了時にサーバー基準で確定します。';

  @override
  String candy_reward_receipt_total(String amount) {
    return '合計$amount獲得';
  }

  @override
  String get ad_reward_pending => '報酬を確認しています';

  @override
  String get ad_reward_granted => 'コットンキャンディを獲得しました';

  @override
  String get ad_reward_not_granted => '報酬は付与されませんでした';

  @override
  String get candy_reward_receipt_title => 'キャンディが付与されました！';

  @override
  String get candy_reward_receipt_confirm => '確認';

  @override
  String candy_reward_receipt_amount(String amount) {
    return '+$amount';
  }

  @override
  String candy_reward_receipt_balance(String amount) {
    return '現在の保有 $amount';
  }

  @override
  String candy_reward_receipt_purchase_balance(Object amount) {
    return '購入後の保有 $amount';
  }

  @override
  String get candy_reward_receipt_balance_unavailable => '残高はまもなく更新されます';

  @override
  String candy_reward_receipt_expiry(String date) {
    return '$date 消滅';
  }

  @override
  String candy_reward_receipt_semantics(
    String currency,
    String granted,
    String balance,
  ) {
    return '$currency、$granted 付与、現在の保有 $balance';
  }

  @override
  String candy_reward_receipt_semantics_balance_unavailable(
    String currency,
    String granted,
  ) {
    return '$currency、$granted 付与、残高はまもなく更新';
  }

  @override
  String candy_reward_receipt_semantics_with_expiry(
    String receipt,
    String expiry,
  ) {
    return '$receipt、$expiry';
  }

  @override
  String expiring_today_cotton_only(String cotton) {
    return '本日消滅：コットンキャンディ $cotton';
  }

  @override
  String expiring_today_cotton_and_bonus(String cotton, String bonus) {
    return '本日消滅：コットンキャンディ $cotton + ボーナススターキャンディ $bonus';
  }

  @override
  String get cotton_candy_daily_expiry_notice => '毎日 00:00:00（KST）に消滅します。';

  @override
  String get expiry_quantity_currency => '通貨';

  @override
  String get expiry_quantity_date => '失効予定日';

  @override
  String get expiry_quantity_amount => '数量';

  @override
  String get expiry_tonight_at_midnight => '今夜0時';

  @override
  String get expiry_policy_guide => '失効ポリシー';

  @override
  String get expiry_quantity_title => '失効予定のキャンディ';

  @override
  String get expiry_quantity_description => '現在のアカウントで失効予定の数量です。';

  @override
  String get expiry_policy_description => '通貨ごとの失効基準です。';

  @override
  String get bonus_expiry_policy_summary =>
      '1〜14日に獲得した分は翌月15日、15日〜月末に獲得した分は翌々月15日00:00（KST）に失効します。';

  @override
  String get error_ad_device_account_restricted_message =>
      'この端末での現在のアカウントによる広告の利用は、一時的に制限されています。';

  @override
  String get profile_photo_change => 'プロフィール写真を変更';

  @override
  String purchase_reward_blue_estimate(String amount) {
    return 'ブルーチェック $amount の見込み';
  }

  @override
  String get wallet_blue_purchase_bonus => 'ブルーチェック購入ボーナス';

  @override
  String get shortform_playback_consent_title => 'ショート動画の視聴分析（任意）';

  @override
  String get shortform_playback_consent_description =>
      'PICNICはアプリ内ショート動画広告の表示情報と実際の再生時間をアカウントに関連付け、アーティスト・ファンダム・地域別の視聴統計に使用します。この設定はこの端末の現在のアカウントにのみ適用され、アプリの再起動または24時間の経過のいずれか早い時点で同意が失効します。オフにすると以後の収集を停止します。広告報酬には影響しません。';

  @override
  String get shortform_playback_consent_error =>
      '設定を保存できませんでした。分析はオフで、アプリを再起動してもオフのままです。もう一度お試しください。';
}
