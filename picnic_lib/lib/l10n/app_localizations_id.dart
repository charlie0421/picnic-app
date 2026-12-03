// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get blue_check_title => 'Blue Check';

  @override
  String get blue_check_phone_status => 'Verifikasi nomor ponsel';

  @override
  String get blue_check_phone_complete => 'Terverifikasi';

  @override
  String get blue_check_phone_incomplete => 'Belum terverifikasi';

  @override
  String get blue_check_bonus_status => 'Bonus pembelian';

  @override
  String get blue_check_bonus_eligible => 'Memenuhi syarat';

  @override
  String get blue_check_bonus_ineligible => 'Tidak memenuhi syarat';

  @override
  String get blue_check_bonus_setup_needed => 'Profil perlu dilengkapi';

  @override
  String get blue_check_start_verification => 'Verifikasi nomor ponsel';

  @override
  String get blue_check_enter_profile => 'Lengkapi profil';

  @override
  String get blue_check_verified => 'Nomor telepon terverifikasi';

  @override
  String get blue_check_benefit_setup =>
      'Lengkapi informasi profil untuk manfaat. Lencana verifikasi dan kelayakan manfaat dinilai secara terpisah.';

  @override
  String get blue_check_privacy =>
      'Nomor telepon digunakan untuk mengirim SMS verifikasi dan mencegah penyalahgunaan.';

  @override
  String get blue_check_region => 'Negara / wilayah';

  @override
  String get blue_check_phone => 'Nomor telepon';

  @override
  String get blue_check_code => 'Kode verifikasi (4–10 digit)';

  @override
  String get blue_check_send => 'Kirim kode';

  @override
  String get blue_check_confirm => 'Verifikasi kode';

  @override
  String get blue_check_resend => 'Kirim ulang kode';

  @override
  String get blue_check_restart => 'Mulai ulang / ganti nomor';

  @override
  String get blue_check_save => 'Simpan informasi profil';

  @override
  String blue_check_expires(int seconds) {
    return 'Kode kedaluwarsa dalam $seconds detik';
  }

  @override
  String blue_check_wait(int seconds) {
    return 'Dapat mulai ulang atau kirim ulang dalam $seconds detik';
  }

  @override
  String get blue_check_error_input => 'Periksa isian Anda lalu coba lagi.';

  @override
  String get blue_check_error_region =>
      'Pilih negara atau wilayah yang didukung.';

  @override
  String get blue_check_error_network =>
      'Jaringan tidak dapat diverifikasi. Periksa koneksi lalu coba lagi.';

  @override
  String get blue_check_error_disabled =>
      'Verifikasi telepon belum tersedia. Coba lagi nanti.';

  @override
  String get blue_check_error_conflict =>
      'Permintaan bertentangan dengan permintaan sebelumnya. Mulai ulang setelah waktu tunggu.';

  @override
  String get blue_check_error_pending =>
      'Permintaan SMS sedang diproses. Coba lagi untuk memeriksa permintaan yang sama.';

  @override
  String get blue_check_error_expired =>
      'Kode telah kedaluwarsa. Mulai ulang untuk meminta kode baru.';

  @override
  String get blue_check_error_code => 'Kode salah. Periksa SMS lalu coba lagi.';

  @override
  String get blue_check_error_limited =>
      'Terlalu banyak percobaan. Tunggu sebelum mencoba lagi.';

  @override
  String get blue_check_error_phone_in_use =>
      'Nomor ini sudah terverifikasi. Gunakan nomor telepon lain.';

  @override
  String get blue_check_change_number => 'Verifikasi dengan nomor lain';

  @override
  String get blue_check_error_unavailable =>
      'Hasil belum dapat dikonfirmasi. Coba lagi permintaan yang sama atau mulai ulang setelah waktu tunggu.';

  @override
  String get achieve => 'Tercapai';

  @override
  String get ads_available_time => 'Waktu berikutnya untuk menonton iklan';

  @override
  String get anonymous => 'Anonim';

  @override
  String get anonymous_mode => 'Mode Anonim';

  @override
  String get block_user_label => 'Memblokir pengguna';

  @override
  String get button_cancel => 'Batalkan';

  @override
  String get button_complete => 'Selesai';

  @override
  String get button_login => 'Masuk';

  @override
  String get button_ok => 'Konfirmasi';

  @override
  String get comments => 'Komentar';

  @override
  String get common_all => 'Semua';

  @override
  String get common_fail => 'Gagal';

  @override
  String get common_retry_label => 'Coba lagi';

  @override
  String get common_success => 'Sukses';

  @override
  String get common_text_no_data => 'Tidak ada data yang tersedia.';

  @override
  String get common_text_no_search_result => 'Hasil pencarian tidak ditemukan.';

  @override
  String get common_text_search_error => 'Terjadi kesalahan selama pencarian.';

  @override
  String get common_text_search_recent_label => 'Pencarian terbaru';

  @override
  String get common_text_search_result_label => 'Hasil pencarian';

  @override
  String get goonghap_activities_title => 'Kegiatan yang disarankan';

  @override
  String get goonghap_artist_no_birthdate =>
      'Tidak bisa melihat kecocokan karena tidak ada informasi tanggal lahir artis ini.';

  @override
  String get goonghap_agree_checkbox =>
      'Saya setuju untuk menyimpan informasi jenis kelamin dan ulang tahun saya di profil saya.';

  @override
  String get goonghap_analyze_start => 'Mulai analisis Goong-Hap';

  @override
  String get goonghap_analyzing => 'Menganalisis Goong-Hap.';

  @override
  String get goonghap_analyzing_prepare => 'Mempersiapkan';

  @override
  String get goonghap_birthday => 'Tanggal lahir';

  @override
  String get goonghap_birthtime => 'Waktu kelahiran';

  @override
  String get goonghap_couple_style => 'Gaya pasangan';

  @override
  String get goonghap_duplicate_data_title => 'Data Goong-Hap yang sudah ada';

  @override
  String get goonghap_gender => 'Jenis Kelamin';

  @override
  String get goonghap_gender_female => 'Perempuan';

  @override
  String get goonghap_gender_male => 'Laki-laki';

  @override
  String get goonghap_idol_style => 'Gaya Idola';

  @override
  String get goonghap_new => 'Lihat Goong-Hap Baru';

  @override
  String get goonghap_page_title => 'Goong-Hap';

  @override
  String get goonghap_purchase_confirm_message =>
      'Gunakan 100 Star Candy untuk melihat hasil Goong-Hap.';

  @override
  String get goonghap_remain_star_candy => 'Sisa Permen Bintang';

  @override
  String get goonghap_result_not_found => 'Itu bukan Goong-Hap 😔.';

  @override
  String get goonghap_share_hashtag => 'ピクニック #피크닠 #아이돌궁 #Goonghap #피크닠합 #궁합';

  @override
  String goonghap_share_message(String artistName) {
    return 'Berapa persen Goong-Hap kimia bersinar saya dengan $artistName ? Jantungku berdegup kencang!';
  }

  @override
  String get goonghap_snackbar_error => 'Terjadi kesalahan.';

  @override
  String get goonghap_snackbar_need_gender => 'Pilih jenis kelamin.';

  @override
  String get goonghap_snackbar_start => 'Mulai menganalisis Goong-Hap.';

  @override
  String get goonghap_style_title => 'Gaya Goong-Hap';

  @override
  String get goonghap_time_slot1 => 'Jam Tikus|(23:00-01:00)|🐀';

  @override
  String get goonghap_time_slot10 => 'Jam Ayam Jantan|(17:00-19:00)|🐔';

  @override
  String get goonghap_time_slot11 => 'Jam Anjing|(19:00-21:00)|🐕';

  @override
  String get goonghap_time_slot12 => 'Jam Babi Hutan|(21:00-23:00)|🐖';

  @override
  String get goonghap_time_slot2 => 'Jam Kerbau|(01:00-03:00)|🐂';

  @override
  String get goonghap_time_slot3 => 'Jam Harimau|(03:00-05:00)|🐅';

  @override
  String get goonghap_time_slot4 => 'Jam Kelinci|(05:00-07:00)|🐇';

  @override
  String get goonghap_time_slot5 => 'Jam Naga|(07:00-09:00)|🐉';

  @override
  String get goonghap_time_slot6 => 'Jam Ular|(09:00-11:00)|🐍';

  @override
  String get goonghap_time_slot7 => 'Jam Kuda|(11:00-13:00)|🐎';

  @override
  String get goonghap_time_slot8 => 'Jam Domba|(13:00-15:00)|🐑';

  @override
  String get goonghap_time_slot9 => 'Jam Monyet|(15:00-17:00)|🐒';

  @override
  String get goonghap_tips_title => 'Tips Goong-Hap';

  @override
  String get goonghap_user_style => 'Gaya Pengguna';

  @override
  String get goonghap_waiting_message => 'Mohon tunggu sebentar.';

  @override
  String get goonghap_warning_exit =>
      'Jika Anda meninggalkan layar, Anda harus melakukan analisis lagi.';

  @override
  String get dialog_button_cancel => 'Batal';

  @override
  String get dialog_button_ok => 'Konfirmasi';

  @override
  String get dialog_caution => '🚫 Perhatian 🚫';

  @override
  String get dialog_content_ads_exhausted =>
      'Semua iklan telah habis. Silakan coba lagi lain kali.';

  @override
  String get dialog_content_login_required => 'Diperlukan login';

  @override
  String get dialog_message_can_resignup =>
      'Kapan Anda dapat bergabung kembali jika Anda membatalkan keanggotaan Anda sekarang?';

  @override
  String get dialog_message_purchase_failed =>
      'Terjadi kesalahan pada pembelian Anda, silakan coba lagi nanti.';

  @override
  String get dialog_message_purchase_success =>
      'Pembelian Anda telah berhasil diselesaikan.';

  @override
  String get dialog_title_ads_exhausted => 'Habis semua iklan';

  @override
  String get dialog_title_vote_fail => 'Vote Gagal';

  @override
  String get dialog_will_delete_star_candy => 'Star Candy yang akan dihapus';

  @override
  String get dialog_withdraw_message =>
      'Jika Anda menghapus akun, Star Candy dan informasi akun Anda di Picnic akan segera dihapus, dan informasi serta data yang ada tidak dapat dipulihkan saat Anda mendaftar kembali.';

  @override
  String get dialog_withdraw_title => 'Apakah Anda yakin ingin pergi?';

  @override
  String get error_action_failed => 'Terjadi kesalahan saat melakukan operasi.';

  @override
  String get error_content_parse => 'Terjadi kesalahan saat mengurai konten.';

  @override
  String get error_invalid_data => 'Data tidak valid.';

  @override
  String get error_network_connection => 'Periksa koneksi jaringan Anda.';

  @override
  String get error_request_timeout => 'Permintaan telah habis masa berlakunya.';

  @override
  String get error_title => 'Kesalahan';

  @override
  String get error_unknown => 'Terjadi kesalahan yang tidak diketahui.';

  @override
  String get faq_category_all => 'Semua';

  @override
  String get fortune_advice => 'Saran';

  @override
  String get fortune_button_title => 'Peramal Keberuntungan Artis Saya';

  @override
  String get fortune_career => 'Kekayaan bisnis';

  @override
  String get fortune_health => 'Kekayaan kesehatan';

  @override
  String get fortune_honor => 'Kehormatan';

  @override
  String get fortune_lack_of_star_candy_message =>
      'Permen Bintang Hadiah tidak dapat digunakan di sini. 😥';

  @override
  String get fortune_lack_of_star_candy_title =>
      'Anda tidak memiliki cukup Permen Bintang. Pindah ke layar toko.';

  @override
  String get fortune_lucky_color => 'Warna keberuntungan';

  @override
  String get fortune_lucky_days => 'Hari-hari keberuntungan dalam seminggu';

  @override
  String get fortune_lucky_keyword => 'Kata kunci keberuntungan';

  @override
  String get fortune_lucky_number => 'Angka keberuntungan';

  @override
  String get fortune_money => 'Meramal';

  @override
  String get fortune_month1 => 'Peruntungan untuk bulan Januari';

  @override
  String get fortune_month10 => 'Peruntungan untuk bulan Oktober';

  @override
  String get fortune_month11 => 'Peruntungan untuk bulan November';

  @override
  String get fortune_month12 => 'Peruntungan untuk bulan Desember';

  @override
  String get fortune_month2 => 'Peruntungan untuk bulan Februari';

  @override
  String get fortune_month3 => 'Peruntungan untuk bulan Maret';

  @override
  String get fortune_month4 => 'Peruntungan untuk bulan April';

  @override
  String get fortune_month5 => 'Keberuntungan untuk bulan Mei';

  @override
  String get fortune_month6 => 'Peruntungan untuk bulan Juni';

  @override
  String get fortune_month7 => 'Keberuntungan untuk bulan Juli';

  @override
  String get fortune_month8 => 'Peruntungan untuk bulan Agustus';

  @override
  String get fortune_month9 => 'Peruntungan untuk bulan September';

  @override
  String get fortune_monthly => 'Kekayaan Bulanan';

  @override
  String get fortune_relationship => 'Interpersonal';

  @override
  String get fortune_total_title => 'Kekayaan yang Komprehensif';

  @override
  String get fortune_with_me => 'Goong-Hap dengan saya';

  @override
  String get hint_library_add => 'Nama album';

  @override
  String get hint_nickname_input => 'Masukkan nama panggilan.';

  @override
  String get image_save_success => 'Gambar sudah disimpan.';

  @override
  String get label_ads_exceeded =>
      'Anda telah melampaui jumlah kali Anda dapat menonton iklan untuk tombol ini.';

  @override
  String get label_ads_get_star_candy => 'Dapatkan Permen Bintang dari Iklan';

  @override
  String get label_ads_get_cotton_candy => 'Dapatkan Cotton Candy dari Iklan';

  @override
  String free_charge_ads_reward(String reward) {
    return '+Cotton Candy $reward diperoleh';
  }

  @override
  String label_ads_limits(int hourly, int daily) {
    return '$hourly per jam, $daily per hari';
  }

  @override
  String label_ads_limit_reached_hourly(int used, int limit) {
    return 'Batas per jam tercapai ($used/$limit)';
  }

  @override
  String label_ads_limit_reached_daily(int used, int limit) {
    return 'Batas harian tercapai ($used/$limit)';
  }

  @override
  String get label_ads_load_fail => 'Gagal memuat iklan. Silakan coba lagi.';

  @override
  String get label_ads_temporarily_unavailable =>
      'Iklan ini sementara tidak tersedia. Silakan coba iklan lain.';

  @override
  String get label_ads_sdk_init_fail =>
      'Inisialisasi SDK gagal. Silakan coba lagi.';

  @override
  String get label_ads_show_fail =>
      'Gagal menampilkan iklan. Silakan coba lagi.';

  @override
  String get label_agreement_privacy =>
      'Persetujuan terhadap pengumpulan dan penggunaan informasi pribadi';

  @override
  String get label_agreement_terms => 'Menerima Ketentuan Penggunaan';

  @override
  String get label_album_add => 'Menambahkan album baru';

  @override
  String get label_article_comment_empty => 'Jadilah yang pertama berkomentar!';

  @override
  String get label_asia_recommendation => 'Pilihan Asia';

  @override
  String get label_bonus => 'Bonus';

  @override
  String get label_button_agreement => 'Menerima';

  @override
  String get label_button_close => 'Tutup';

  @override
  String get label_button_recharge => 'Isi ulang';

  @override
  String get label_button_view_policy => 'Lihat Kebijakan';

  @override
  String get label_button_vote => 'Vote';

  @override
  String get label_celeb_gallery => 'Galeri Artis';

  @override
  String get label_celeb_recommend => 'Rekomendasi artis';

  @override
  String get label_checkbox_entire_use => 'Gunakan Semua';

  @override
  String get label_draw_image => 'Kesempatan untuk memenangkan gambar acak';

  @override
  String get label_dropdown_oldest => 'Tertua';

  @override
  String get label_dropdown_recent => 'Terbaru';

  @override
  String get label_global_recommendation => 'Pilihan Global';

  @override
  String get label_hint_comment => 'Tinggalkan komentar.';

  @override
  String get label_home_current_vote => 'Vote yang Sedang Berlangsung';

  @override
  String get label_input_input => 'Masukkan';

  @override
  String get label_korean_recommendation => 'Pilihan Korea';

  @override
  String get label_last_provider => 'Terbaru';

  @override
  String get label_library_save => 'Menyimpan perpustakaan';

  @override
  String get label_library_tab_ai_photo => 'Foto AI';

  @override
  String get label_library_tab_library => 'Perpustakaan';

  @override
  String get label_library_tab_pic => 'PIC';

  @override
  String get label_loading_ads => 'Memuat iklan';

  @override
  String get label_mission_get_star_candy =>
      'Dapatkan Permen Bintang dari Misi';

  @override
  String get label_mission_get_bonus_star_candy =>
      'Dapatkan Bonus Star Candy dari Misi';

  @override
  String free_charge_mission_reward(String reward) {
    return '+Bonus Star Candy $reward diperoleh';
  }

  @override
  String get label_mission_short => 'Misi';

  @override
  String get label_moveto_celeb_gallery => 'Pergi ke Galeri Artis';

  @override
  String get label_mypage_faq => 'Pertanyaan Umum (FAQ)';

  @override
  String get label_mypage_logout => 'Keluar';

  @override
  String get label_mypage_my_artist => 'Artis Saya';

  @override
  String get label_mypage_no_artist => 'Tidak ada artis';

  @override
  String get label_mypage_notice => 'Pengumuman';

  @override
  String get label_mypage_notifications => 'Kotak Notifikasi';

  @override
  String get label_mypage_picnic_id => 'ID Picnic';

  @override
  String get label_mypage_privacy_policy => 'Kebijakan Privasi';

  @override
  String get label_mypage_setting => 'Pengaturan';

  @override
  String get label_mypage_should_login => 'Silakan masuk';

  @override
  String get label_mypage_terms_of_use => 'Ketentuan Penggunaan';

  @override
  String get label_mypage_vote_history => 'Riwayat Vote Star Candy';

  @override
  String get label_mypage_withdrawal => 'Hapus akun';

  @override
  String get label_no_celeb => 'Anda belum memiliki artis yang ditandai!';

  @override
  String get label_pic_chart => 'Grafik Pic';

  @override
  String get label_pic_pic_save_gallery => 'Simpan ke Galeri';

  @override
  String get label_read_more_comment => 'Lebih banyak komentar';

  @override
  String get label_reply => 'Membalas balasan';

  @override
  String get label_retry => 'Coba lagi';

  @override
  String get label_setting_alarm => 'Pemberitahuan';

  @override
  String get label_setting_appinfo => 'Info aplikasi';

  @override
  String get label_setting_current_version => 'Versi saat ini';

  @override
  String get label_setting_event_alarm => 'Pemberitahuan acara';

  @override
  String get label_setting_event_alarm_desc => 'Event dan kabar terbaru.';

  @override
  String get label_setting_language => 'Pengaturan bahasa';

  @override
  String get label_setting_push_alarm => 'Pemberitahuan push';

  @override
  String get label_setting_recent_version => 'Versi terbaru';

  @override
  String get label_setting_recent_version_up_to_date => 'Versi terbaru';

  @override
  String get label_setting_remove_cache => 'Menghapus memori cache';

  @override
  String get label_setting_storage => 'Mengelola penyimpanan';

  @override
  String get label_star_candy_pouch => 'Kantong Star Candy';

  @override
  String get label_tabbar_vote_active => 'Sedang Berlangsung';

  @override
  String get label_tabbar_vote_end => 'Berakhir';

  @override
  String label_time_ago_day(int day) {
    return '$day hari yang lalu';
  }

  @override
  String label_time_ago_hour(int hour) {
    return '$hour jam yang lalu';
  }

  @override
  String get label_time_ago_right_now => 'Beberapa saat yang lalu';

  @override
  String get label_title_report => 'Membuat laporan';

  @override
  String get label_unlimited_rewards => 'Hadiah tak terbatas';

  @override
  String get label_vote_end => 'Vote Ditutup';

  @override
  String get label_vote_reward_list => 'Daftar hadiah';

  @override
  String get label_vote_screen_title => 'Vote';

  @override
  String get label_vote_upcoming => 'Sampai vote dimulai';

  @override
  String get label_watch_ads_short => 'Menonton';

  @override
  String get lable_my_celeb => 'Seniman Saya';

  @override
  String get message_error_occurred => 'Terjadi kesalahan.';

  @override
  String get message_noitem_vote_active =>
      'Saat ini tidak ada vote yang sedang berlangsung.';

  @override
  String get message_noitem_vote_end =>
      'Saat ini tidak ada vote yang telah berakhir.';

  @override
  String get message_noitem_vote_upcoming =>
      'Saat ini tidak ada vote yang akan datang.';

  @override
  String get message_pic_pic_save_fail => 'Menyimpan gambar gagal.';

  @override
  String get message_pic_pic_save_success => 'Gambar sudah disimpan.';

  @override
  String get message_store_products_load_failed =>
      'Tidak dapat memuat daftar produk. Silakan coba lagi nanti.';

  @override
  String get message_vote_is_ended => 'Vote Ditutup';

  @override
  String get message_vote_is_upcoming => 'Ini adalah vote yang akan datang.';

  @override
  String get my_info => 'Informasi Saya';

  @override
  String get mypage_setting => 'Pengaturan';

  @override
  String get nav_media => 'Media';

  @override
  String get nickname_validation_error =>
      '20 karakter atau kurang, tidak termasuk karakter khusus.';

  @override
  String get page_title_mypage => 'Halaman Saya';

  @override
  String get page_title_post_write => 'Membuat postingan';

  @override
  String get page_title_vote_detail => 'Vote';

  @override
  String get popup_label_delete => 'Menghapus';

  @override
  String get post_anonymous => 'Posting anonim';

  @override
  String get post_board_already_exist => 'Sebuah papan yang sudah ada.';

  @override
  String get post_board_create_request_complete =>
      'Permintaan Anda untuk membuka papan selesai.';

  @override
  String get post_board_create_request_condition =>
      '*Hanya satu papan minor yang dapat diterapkan per ID.';

  @override
  String get post_board_request_label => 'Permintaan terbuka';

  @override
  String get post_comment_action_translate => 'Terjemahan';

  @override
  String get post_comment_content_more => 'Lebih lanjut';

  @override
  String get post_comment_delete_confirm =>
      'Apakah Anda yakin ingin menghapus komentar tersebut?';

  @override
  String get post_comment_delete_fail => 'Penghapusan komentar gagal.';

  @override
  String get post_comment_deleted_comment =>
      'Ini adalah komentar yang telah dihapus.';

  @override
  String get post_comment_like_processing_fail => 'Gagal memproses seperti.';

  @override
  String get post_comment_loading_fail => 'Komentar gagal dimuat.';

  @override
  String get post_comment_register_fail => 'Pendaftaran komentar gagal.';

  @override
  String get post_comment_registered_comment =>
      'Komentar Anda telah terdaftar.';

  @override
  String get post_comment_reported_comment =>
      'Ini adalah komentar yang dilaporkan.';

  @override
  String get post_comment_translate_fail => 'Terjemahan gagal.';

  @override
  String get post_comment_translated => 'Diterjemahkan';

  @override
  String get post_comment_write_label => 'Tulis komentar';

  @override
  String get post_content_placeholder => 'Silakan masukkan sesuatu.';

  @override
  String get post_delete_scrap_confirm => 'Apakah Anda ingin menghapus memo?';

  @override
  String get post_delete_scrap_title => 'Menghapus memo';

  @override
  String get post_flagged => 'Berisi konten yang tidak pantas';

  @override
  String get post_go_to_boards => 'Pergi ke papan tulis';

  @override
  String get post_header_publish => 'Penerbitan';

  @override
  String get post_header_temporary_save => 'Draft';

  @override
  String get post_hint_title => 'Silakan masukkan judul.';

  @override
  String get post_hyperlink => 'Hyperlink';

  @override
  String get post_insert_link => 'Memasukkan tautan';

  @override
  String get post_minor_board_condition =>
      'Masukkan deskripsi minimal 5 karakter dan maksimal 20 karakter.';

  @override
  String get post_minor_board_description => 'Deskripsi papan buletin kecil';

  @override
  String get post_minor_board_description_input =>
      'Masukkan deskripsi untuk papan minor Anda.';

  @override
  String get post_minor_board_name => 'Nama papan kecil';

  @override
  String get post_minor_board_name_input =>
      'Silakan masukkan nama untuk papan minor Anda.';

  @override
  String get post_my_compatibilities => 'Goong-Hap saya';

  @override
  String get post_my_written_post => 'Posting yang telah saya tulis';

  @override
  String get post_my_written_reply => 'Komentar yang saya tulis';

  @override
  String get post_my_written_scrap => 'Sisa-sisa saya';

  @override
  String get post_no_comment => 'Tidak ada komentar.';

  @override
  String get post_not_found => 'Tidak ada tulisan yang ditemukan.';

  @override
  String get post_deleted_title => 'Postingan Dihapus';

  @override
  String get post_deleted_desc => 'Postingan ini telah dihapus oleh penulis.';

  @override
  String get post_report_fail => 'Laporan tersebut gagal.';

  @override
  String get post_report_label => 'Membuat laporan';

  @override
  String get post_report_other_input => 'Silakan masukkan alasan lainnya.';

  @override
  String get post_report_reason_1 => 'Posting yang tidak menyenangkan';

  @override
  String get post_report_reason_2 => 'Postingan yang bersifat seksis dan rasis';

  @override
  String get post_report_reason_3 =>
      'Postingan yang mengandung kata-kata kotor yang menyinggung';

  @override
  String get post_report_reason_4 => 'Posting Iklan/Promosi';

  @override
  String get post_report_reason_5 => 'Lainnya';

  @override
  String get post_report_reason_input => 'Pilih alasan untuk laporan Anda.';

  @override
  String get post_report_reason_label => 'Alasan pelaporan';

  @override
  String get post_report_success => 'Laporan sudah selesai.';

  @override
  String get post_title_placeholder => 'Silakan masukkan judul.';

  @override
  String get post_youtube_link => 'Tautan YouTube';

  @override
  String get purchase_confirm_button => 'Beli';

  @override
  String get purchase_confirm_message =>
      'Apakah Anda ingin membeli item berikut?';

  @override
  String get purchase_confirm_title => 'Konfirmasi Pembelian';

  @override
  String get previousTransactionPendingError =>
      'Pembayaran Anda sebelumnya masih diproses oleh Store. Silakan coba lagi nanti.';

  @override
  String get purchase_in_progress_message =>
      'Pembelian sedang berlangsung. Mohon tunggu sebentar.';

  @override
  String get purchase_initializing_message =>
      'Sedang menginisialisasi. Silakan coba lagi sebentar lagi.';

  @override
  String get purchase_cancelled_message => 'Pembelian telah dibatalkan.';

  @override
  String get purchase_payment_amount => 'Jumlah Pembayaran';

  @override
  String get purchase_web_message =>
      'Ini adalah jendela pembayaran bagi mereka yang tidak dapat membayar dengan aplikasi.\\n Harap salin ID acak terlebih dahulu.\\n Setelah menyalinnya, klik tombol di bawah ini untuk melanjutkan pembayaran.';

  @override
  String get qna_content => 'Isi';

  @override
  String get qna_create_page_title => 'Buat Pertanyaan';

  @override
  String get qna_no_inquiries => 'Tidak ada riwayat pertanyaan';

  @override
  String get qna_status_closed => 'Ditutup';

  @override
  String get qna_status_open => 'Open';

  @override
  String get qna_submit_button => 'Kirim Pertanyaan';

  @override
  String get qna_title => 'Judul';

  @override
  String get replies => 'Komentar';

  @override
  String get reward => 'Hadiah';

  @override
  String get save => 'Simpan';

  @override
  String get seconds => 'detik';

  @override
  String get share => 'Bagikan';

  @override
  String get text_community_board_search => 'Mencari Papan Artis';

  @override
  String get text_community_post_search => 'Pencarian';

  @override
  String get text_copied => 'Disalin.';

  @override
  String get ban_support_instruction =>
      'Silakan salin log di bawah ini dan hubungi dukungan.';

  @override
  String get action_copy => 'Salin';

  @override
  String get text_draw_image =>
      'Kepemilikan yang dikonfirmasi atas 1 gambar dari seluruh galeri.';

  @override
  String get text_hint_search => 'Cari artis';

  @override
  String get text_moveto_celeb_gallery =>
      'Arahkan ke rumah artis yang dipilih.';

  @override
  String get text_need_recharge => 'Perlu isi ulang.';

  @override
  String get text_no_search_result => 'Tidak ada hasil pencarian.';

  @override
  String get text_purchase_vat_included => '*Harga sudah termasuk PPN.';

  @override
  String get text_vote_complete => 'Vote selesai';

  @override
  String text_vote_gap_behind_leader(String gap) {
    return '$gap suara di belakang #1';
  }

  @override
  String text_vote_rank(int rank) {
    return 'Rank $rank';
  }

  @override
  String get text_vote_rank_in_reward => 'Peringkat dalam Penghargaan';

  @override
  String get text_vote_where_is_my_bias => 'Di mana Favorit Saya?';

  @override
  String get title_dialog_library_add => 'Menambahkan album baru';

  @override
  String get title_select_language => 'Pilih bahasa';

  @override
  String get toast_bookmark_added => 'Ditambahkan ke bookmark.';

  @override
  String get toast_bookmark_removed => 'Dihapus dari bookmark.';

  @override
  String get toast_max_five_celeb =>
      'Anda dapat menambahkan hingga lima artis.';

  @override
  String get update_button => 'Memperbarui';

  @override
  String get update_cannot_open_appstore =>
      'Saya tidak bisa membuka toko aplikasi.';

  @override
  String get update_required_title => 'Diperlukan pembaruan.';

  @override
  String get views => 'Tampilan';

  @override
  String get vote_item_request_can_apply => 'Dapat diajukan';

  @override
  String get vote_item_request_search_artist => 'Cari Artis';

  @override
  String get vote_item_request_status => 'Status permintaan';

  @override
  String get vote_item_request_status_approved => 'Disetujui';

  @override
  String get vote_item_request_status_pending => 'Menunggu persetujuan';

  @override
  String get vote_item_request_status_rejected => 'Ditolak';

  @override
  String get vote_item_request_submit => 'Ajukan';

  @override
  String get vote_item_request_title => 'Ajukan Kandidat Vote';

  @override
  String get vote_share_message => 'Sudah vote!';

  @override
  String get vote_completed_message => 'Aku sudah vote!';

  @override
  String get voting_share_benefit_text =>
      'Dapatkan 1 Bonus Star Candy untuk setiap 100 suara!';

  @override
  String get cancel => 'Batal';

  @override
  String get confirm => 'Konfirmasi';

  @override
  String get loading => 'Memuat...';

  @override
  String get retry => 'Coba lagi';

  @override
  String get update => 'Update';

  @override
  String get ban_title => 'Penggunaan perangkat ditangguhkan sementara';

  @override
  String get ban_message =>
      'Penggunaan perangkat ini ditangguhkan sementara karena terdeteksi pelanggaran kebijakan.';

  @override
  String get ban_contact =>
      'Jika Anda yakin ini adalah kesalahan, silakan hubungi layanan pelanggan.';

  @override
  String get goonghap_empty_state_title => 'Belum ada informasi Goong-Hap';

  @override
  String get goonghap_empty_state_subtitle => 'Buat Goong-Hap pertamamu!';

  @override
  String get goonghap_login_required_title => 'Diperlukan login';

  @override
  String get goonghap_login_required_subtitle =>
      'Silakan masuk untuk melihat hasil kecocokan Anda';

  @override
  String get goonghap_login_button => 'Masuk';

  @override
  String get network_error_title => 'Kesalahan jaringan';

  @override
  String get network_error_message => 'Silakan periksa koneksi internet Anda.';

  @override
  String get notice_pinned => 'Disematkan';

  @override
  String get title_dialog_error => 'Kesalahan';

  @override
  String get vote_item_request_waiting => 'Menunggu';

  @override
  String get capture_failed => 'Gagal menangkap';

  @override
  String get qna_submit_success => 'Pertanyaan Anda berhasil dikirim';

  @override
  String get qna_list_title => 'Daftar Q&A';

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
  String get update_required_message => 'Pembaruan aplikasi diperlukan';

  @override
  String get vote_item_request_no_search_results => 'Tidak ada hasil pencarian';

  @override
  String get jma_voting_my_star_candy => 'Star Candy Saya';

  @override
  String get jma_voting_usable_jma_votes => 'Vote JMA Tersedia';

  @override
  String get jma_voting_use_all => 'Gunakan Semua';

  @override
  String get jma_voting_input_amount => 'Silakan masukkan jumlah Star Candy.';

  @override
  String get jma_voting_daily_limit_error =>
      'Anda dapat melakukan vote hingga 5 kali per hari.';

  @override
  String get jma_voting_exchange_failed =>
      'Terjadi kesalahan saat menukar Star Candy. Silakan coba lagi.';

  @override
  String get jma_voting_daily_limit_title => 'Batas Voting';

  @override
  String get jma_voting_exchange_failed_title => 'Gagal Menukar';

  @override
  String get expiring_bonus_candy_guide =>
      'Panduan Candy yang Akan Kedaluwarsa';

  @override
  String get qna_form_title_hint =>
      'Silakan masukkan judul minimal 5 karakter.';

  @override
  String get qna_form_content_hint =>
      'Silakan masukkan konten minimal 10 karakter.';

  @override
  String get qna_attach_media => 'Lampirkan Foto/Video';

  @override
  String file_too_large_message(String fileName, int maxSize) {
    return 'Ukuran file $fileName tidak boleh melebihi ${maxSize}MB.';
  }

  @override
  String get qna_submit_fail => 'Gagal mengirim pertanyaan';

  @override
  String qna_file_size_limit_notice(int maxSize) {
    return 'Anda dapat melampirkan berkas hingga ${maxSize}MB.';
  }

  @override
  String get qna_cannot_send_message_closed =>
      'Pertanyaan ini telah ditutup dan Anda tidak dapat lagi mengirim pesan.';

  @override
  String get qna_message_sent_success => 'Pesan berhasil dikirim.';

  @override
  String get qna_message_sent_fail => 'Gagal mengirim pesan';

  @override
  String get qna_no_answer_yet => 'Belum ada jawaban';

  @override
  String get qna_add_media_tooltip => 'Tambahkan Media';

  @override
  String get qna_load_fail_title => 'Gagal memuat riwayat pertanyaan';

  @override
  String get qna_category_label => 'Kategori';

  @override
  String get qna_category_required => 'Silakan pilih kategori';

  @override
  String get qna_message_hint => 'Masukkan pesan';

  @override
  String get label_my_vote_history => 'Riwayat Vote Saya';

  @override
  String get bonus_candy_example_2_expire =>
      'Bulan __THE_MONTH_AFTER_NEXT__ tgl 15, 00:00 (KST)';

  @override
  String get bonus_candy_example_earn_date => 'Tanggal Perolehan';

  @override
  String get vote_item_request_status_unknown => 'Tidak diketahui';

  @override
  String get bonus_candy_expiration_policy_load_fail =>
      'Gagal memuat info bonus kedaluwarsa.';

  @override
  String get bonus_candy_example_1_expire =>
      'Bulan __NEXT_MONTH__ tgl 15, 00:00 (KST)';

  @override
  String get vote_item_request_status_in_progress => 'Sedang diproses';

  @override
  String get bonus_candy_policy_2 =>
      '- Candy digunakan berurutan mulai dari tanggal kedaluwarsa terdekat. (Cotton Candy -> Bonus Star Candy -> Star Candy)';

  @override
  String goonghap_purchase_message(String artistName) {
    return 'Ingin tahu skor Goong-Hap antara aku dan $artistName?';
  }

  @override
  String get label_mypage_charge_history => 'Biaya (Admin)';

  @override
  String get goonghap_time_slot_unknown => 'Tidak tahu';

  @override
  String get label_popup_hide_7days => 'Jangan tampilkan selama 7 hari';

  @override
  String get expiring_soon_bonus_candy => 'Bonus Kedaluwarsa';

  @override
  String get bonus_candy_expiration_policy_earn_period => 'Periode Perolehan';

  @override
  String get message_setting_remove_cache =>
      'Penghapusan memori cache sudah selesai.';

  @override
  String get error_loading_more_comments =>
      'Terjadi kesalahan saat memuat komentar.';

  @override
  String get purchase_timeout_message =>
      'Proses pembelian memakan waktu terlalu lama.\\nSilakan coba lagi nanti.';

  @override
  String get purchase_payment_accepted_message =>
      'Pembayaran Anda telah diterima. Star Candy akan masuk secara otomatis setelah proses selesai.\nMohon jangan membayar lagi.';

  @override
  String get purchase_payment_unconfirmed_message =>
      'Pembayaran Anda belum terkonfirmasi. Pembayaran mungkin belum selesai di layar pembayaran toko.\nJika Anda sudah membayar, Star Candy akan masuk secara otomatis setelah proses selesai. Mohon jangan membayar lagi.';

  @override
  String get purchase_payment_pending_message =>
      'Pembayaran Anda belum selesai. Jika Anda memilih metode pembayaran yang lambat seperti tunai atau transfer bank, mohon selesaikan pembayaran di toko atau bank.\nStar Candy akan masuk secara otomatis setelah pembayaran berhasil. Mohon jangan membayar lagi.';

  @override
  String get label_tabbar_vote_upcoming => 'Mendatang';

  @override
  String get bonus_candy_example_1_earn =>
      'Bulan __MONTH__ tgl 10, 14:00 (KST)';

  @override
  String get error_receipt_verification_failed =>
      'Verifikasi tanda terima gagal.';

  @override
  String get vote_item_request_status_cancelled => 'Dibatalkan';

  @override
  String get post_write_board_post => 'Membuat postingan';

  @override
  String get bonus_candy_policy_3 =>
      '- Candy yang sudah kedaluwarsa tidak dapat dikembalikan, jadi gunakanlah dalam periode yang berlaku.';

  @override
  String get message_update_nickname_fail =>
      'Perubahan nama panggilan gagal.\\nPilih nama panggilan yang berbeda.';

  @override
  String get bonus_candy_expiration_time_title => 'Waktu Kedaluwarsa';

  @override
  String get post_comment_action_show_translation => 'Lihat terjemahan';

  @override
  String get fortune_lucky_direction => 'Arah Keberuntungan';

  @override
  String get error_message_login_failed => 'Terjadi kesalahan saat login.';

  @override
  String get dialog_withdraw_button_ok => 'Hapus akun';

  @override
  String get goonghap_birthtime_subtitle => '(Opsional)';

  @override
  String get title_dialog_success => 'Sukses';

  @override
  String get bonus_candy_policy_title => 'Kebijakan Candy Picnic!';

  @override
  String get bonus_candy_example_expiration_date => 'Tanggal Kedaluwarsa';

  @override
  String get label_tab_free_charge_station => 'Stasiun isi ulang gratis';

  @override
  String get error_user_not_authenticated =>
      'Anda perlu masuk. Silakan masuk kembali.';

  @override
  String get text_dialog_vote_amount_should_not_zero =>
      'Jumlah suara tidak boleh nol.';

  @override
  String get message_agreement_success =>
      'Persetujuan atas persyaratan telah selesai.';

  @override
  String get bonus_candy_earn_period_1_to_14 =>
      '01 00:00:00 ~ 14 23:59:59 (KST)';

  @override
  String get goonghap_snackbar_need_birthday => 'Masukkan tanggal lahir Anda.';

  @override
  String update_recommend_text(String version) {
    return 'Versi baru ($version) tersedia.';
  }

  @override
  String get error_product_not_found =>
      'Kami tidak dapat menemukan produk yang dibeli.';

  @override
  String get label_popup_close => 'Tutup';

  @override
  String get jma_voting_info_text =>
      '-Permen bintang bonus dapat digunakan untuk voting JMA hingga 5 kali sehari.\n-Permen bintang yang diperlukan akan dikonversi secara otomatis. (30 Permen Bintang = 1 Suara JMA)\n-Partisipasi dalam voting akan secara otomatis memasukkan Anda ke dalam konser Jakarta.';

  @override
  String get vote_item_request_search_artist_hint => 'Cari artis atau grup';

  @override
  String get bonus_candy_expiration_month_after_next =>
      '2 bulan lagi tgl 15, 00:00 (KST)';

  @override
  String get post_comment_action_show_original => 'Lihat teks lengkap';

  @override
  String get goonghap_snackbar_need_profile_save_agree =>
      'Berikan persetujuan Anda untuk menyimpan profil Anda.';

  @override
  String get qna_content_min_length => 'Isi pertanyaan minimal 10 karakter';

  @override
  String get post_ask_go_to_temporary_save_list => 'Ingin membuka daftar Draf?';

  @override
  String get label_pic_pic_synthesizing_image => 'Mengkomposisikan gambar...';

  @override
  String get label_tab_buy_star_candy => 'Beli Star Candy';

  @override
  String jma_voting_max_votes_exceeded(int maxVotes) {
    return 'Jumlah maksimum vote yang dapat dilakukan saat ini adalah $maxVotes.';
  }

  @override
  String jma_voting_daily_limit_remaining(int remaining, int max) {
    return 'Sisa vote bonus hari ini: $remaining kali (maksimal $max kali)';
  }

  @override
  String get post_temporary_save_complete => 'Draf selesai.';

  @override
  String get bonus_candy_example_title => 'Contoh';

  @override
  String get label_pic_pic_initializing_camera => 'Menginisialisasi kamera...';

  @override
  String get post_write_post_recommend_write => 'Silakan buat postingan.';

  @override
  String get jma_voting_daily_limit_exhausted =>
      'Anda telah menggunakan semua vote bonus untuk hari ini.';

  @override
  String get bonus_candy_policy_1 =>
      '- Bonus Star Candy dan Cotton Candy memiliki tanggal kedaluwarsa.';

  @override
  String get goonghap_perfect_score_exists_title =>
      'Data Pertandingan yang Sudah Menang';

  @override
  String get goonghap_duplicate_data_message =>
      'Data Goong-Hap dengan kondisi yang sama sudah ada.';

  @override
  String label_time_ago_minute(int minute) {
    return '$minute menit yang lalu';
  }

  @override
  String update_required_text(String version) {
    return 'Anda perlu memperbarui ke versi baru ($version).';
  }

  @override
  String jma_voting_star_candy_shortage(int shortage) {
    return 'Anda kekurangan $shortage permen bintang.';
  }

  @override
  String get bonus_candy_earn_period_15_to_end =>
      '15 00:00:00 ~ Akhir bulan 23:59:59 (KST)';

  @override
  String get error_message_withdrawal => 'Akun telah dihapus.';

  @override
  String text_achievement(int count) {
    return '🎉 Anda telah mencapai $count target sejauh ini! 🎉';
  }

  @override
  String get withdrawal_success => 'Penghapusan akun berhasil diproses.';

  @override
  String get withdrawal_failed =>
      'Penghapusan akun gagal. Silakan coba lagi beberapa saat lagi.';

  @override
  String get vote_item_request_already_applied_artist =>
      'Anda telah mengajukan permohonan untuk artis ini.';

  @override
  String get bonus_candy_expiration_policy_expiration_date =>
      'Tanggal Kedaluwarsa';

  @override
  String get bonus_candy_example_2_earn =>
      'Bulan __MONTH__ tgl 20, 14:00 (KST)';

  @override
  String get message_agreement_fail =>
      'Persetujuan terhadap ketentuan diperlukan';

  @override
  String get vote_item_request_button => 'Rekomendasikan Kandidat';

  @override
  String get bonus_candy_expiration_next_month =>
      'Bulan depan tgl 15, 00:00 (KST)';

  @override
  String get error_delete_post => 'Terjadi kesalahan saat menghapus postingan.';

  @override
  String get qna_title_min_length => 'Judul minimal 5 karakter';

  @override
  String get message_update_nickname_success =>
      'Nama panggilan Anda telah berhasil diubah.';

  @override
  String get goonghap_new_ask => 'Ingin melihat pasangan baru?';

  @override
  String post_replying_comment(String nickname) {
    return 'Membalas ke $nickname...';
  }

  @override
  String get button_pic_pic_save => 'Simpan';

  @override
  String get goonghap_perfect_score_exists =>
      'Harap diperhatikan bahwa data Goong-Hap untuk kondisi ini telah mendapatkan hadiah, sehingga kami tidak dapat memberikan hadiah tambahan.';

  @override
  String get post_minor_board_create_request_message_input =>
      'Masukkan pesan yang meminta untuk membuka papan.';

  @override
  String get fortune_purchase_by_star_candy => 'Periksa dengan StarCandy';

  @override
  String get post_minor_board_create_request_message_condition =>
      'Harap sertakan setidaknya 10 karakter dalam pesan Anda yang meminta untuk membuka papan.';

  @override
  String get post_board_create_request_reviewing =>
      'Meninjau permintaan untuk membuka papan';

  @override
  String get post_minor_board_create_request_message =>
      '* Pesan yang meminta untuk membuka papan.';

  @override
  String get goonghap_purchase_confirm_title => 'Beli dengan Star Candy';

  @override
  String get post_board_create_request_label =>
      'Permintaan untuk membuka papan';

  @override
  String get qna_auto_close_after_14_days_notice =>
      'Jika tidak ada percakapan tambahan selama 14 hari, pertanyaan akan ditutup secara otomatis.';

  @override
  String get qna_status_received => 'Diterima';

  @override
  String get qna_status_in_progress => 'Sedang diproses';

  @override
  String get qna_status_resolved => 'Selesai';

  @override
  String get ad_close_confirm_title => 'Tutup iklan?';

  @override
  String get ad_close_confirm_message =>
      'Jika ditutup sekarang, bonus tidak akan diberikan. Tetap tutup?';

  @override
  String get ad_more_info_button => 'Selengkapnya';

  @override
  String get ad_reward_success_message => 'Hadiah telah dikreditkan.';

  @override
  String get weekly_vote_info_title => '🎖️ Panduan Vote Mingguan';

  @override
  String get weekly_vote_info_body =>
      'Hall of Fame Picnic yang diadakan setiap minggu!\n\nSetiap artis pemenang mingguan akan otomatis terdaftar sebagai kandidat \'Hall of Fame\' akhir tahun,\n\ndan total 50 pemenang mingguan dipilih setiap tahun.\n\n(※ Artis yang sudah menang sekali tidak akan menjadi kandidat Vote Mingguan pada tahun tersebut.)';

  @override
  String get weekly_vote_info_link => 'Apa itu Vote Mingguan?';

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
      'Pembaruan siap (perlu restart)';

  @override
  String get label_setting_patch_status_downloaded => 'Update downloaded';

  @override
  String get label_setting_patch_status_available => 'Update available';

  @override
  String label_setting_patch_status_current_patch(int patchNumber) {
    return 'Patch saat ini: $patchNumber';
  }

  @override
  String get label_setting_patch_status_none =>
      'Tidak ada patch yang diterapkan';

  @override
  String get message_setting_patch_restart_hint =>
      'Patch baru telah diunduh. Ketuk Restart untuk menerapkan.';

  @override
  String get message_setting_patch_restart_hint_ios =>
      'Pembaruan baru telah diunduh. Silakan tutup dan buka kembali aplikasi untuk menerapkan.';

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
  String get message_setting_patch_restarting => 'Memulai ulang aplikasi...';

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
      'Anda sudah menggunakan patch terbaru.';

  @override
  String get message_patch_download_complete =>
      'Pembaruan siap. Akan diterapkan saat beralih aplikasi.';

  @override
  String get message_patch_applied =>
      'Aplikasi telah diperbarui ke versi terbaru.';

  @override
  String get dialog_setting_restart_title => 'Restart Aplikasi';

  @override
  String get dialog_setting_restart_body =>
      'Pembaruan baru sudah siap. Restart aplikasi untuk menerapkan perubahan.\n\nLanjutkan?';

  @override
  String get button_restart => 'Restart';

  @override
  String get button_update => 'Perbarui';

  @override
  String get notification_patch_update_ready_title => 'Pembaruan Siap';

  @override
  String get notification_patch_update_ready_body =>
      'Silakan tutup dan buka kembali aplikasi untuk menerapkan pembaruan.';

  @override
  String get notification_patch_downloaded_title => 'Pembaruan Diunduh';

  @override
  String get notification_patch_downloaded_body =>
      'Silakan restart aplikasi untuk menerapkan pembaruan.';

  @override
  String label_setting_patch_number(int patchNumber) {
    return ' / Patch: $patchNumber';
  }

  @override
  String get vote_item_request_search_initial_guide =>
      'Cari artis yang ingin diajukan';

  @override
  String get vote_item_request_search_try_other_keyword =>
      'Coba cari dengan kata kunci lain';

  @override
  String get goong_hap_what_is => 'Apa itu Goong-Hap?';

  @override
  String get goong_hap_title => 'Goong-Hap';

  @override
  String get goong_hap_subtitle => 'Apa takdirmu dengan bias favoritmu?';

  @override
  String get goong_hap_tradition_title => 'Budaya Tradisional Korea';

  @override
  String get goong_hap_tradition_desc =>
      'Goong-Hap adalah budaya tradisional Korea yang telah diturunkan selama ratusan tahun. Ini adalah cara khusus untuk menemukan chemistry takdir antara dua orang berdasarkan tanggal lahir mereka!';

  @override
  String get goong_hap_kpop_title => 'Kecocokanku dengan Artis K-POP';

  @override
  String get goong_hap_kpop_desc =>
      'Seberapa cocok kamu dengan idol favoritmu? Cek kecocokan takdirmu dengan biasmu!';

  @override
  String get goong_hap_fun_title => 'Cara Baru Menikmati Fandom';

  @override
  String get goong_hap_fun_desc =>
      'Bandingkan dan bagikan skor kecocokanmu dengan teman! Siapa yang paling cocok dengan bias mereka?';

  @override
  String get goong_hap_notice =>
      'Nikmati hasil Goong-Hap hanya untuk kesenangan! Rasakan budaya tradisional Korea bersama K-POP';

  @override
  String get goong_hap_close_button => 'Tutup';

  @override
  String get goong_hap_zodiac_title => '12 Shio & Waktu Lahir';

  @override
  String get goong_hap_zodiac_desc =>
      'Waktu lahir penting dalam Goong-Hap! Di Korea, ada tradisi membagi waktu menjadi 12 hewan.';

  @override
  String get goong_hap_zodiac_subtitle => '12 Shio berdasarkan Waktu Lahir';

  @override
  String get goong_hap_zodiac_rat => '🐭 Jam Tikus 23:00~01:00';

  @override
  String get goong_hap_zodiac_ox => '🐮 Jam Kerbau 01:00~03:00';

  @override
  String get goong_hap_zodiac_tiger => '🐯 Jam Macan 03:00~05:00';

  @override
  String get goong_hap_zodiac_rabbit => '🐰 Jam Kelinci 05:00~07:00';

  @override
  String get goong_hap_zodiac_dragon => '🐲 Jam Naga 07:00~09:00';

  @override
  String get goong_hap_zodiac_snake => '🐍 Jam Ular 09:00~11:00';

  @override
  String get goong_hap_zodiac_horse => '🐴 Jam Kuda 11:00~13:00';

  @override
  String get goong_hap_zodiac_sheep => '🐑 Jam Kambing 13:00~15:00';

  @override
  String get goong_hap_zodiac_monkey => '🐒 Jam Monyet 15:00~17:00';

  @override
  String get goong_hap_zodiac_rooster => '🐔 Jam Ayam 17:00~19:00';

  @override
  String get goong_hap_zodiac_dog => '🐶 Jam Anjing 19:00~21:00';

  @override
  String get goong_hap_zodiac_pig => '🐷 Jam Babi 21:00~23:00';

  @override
  String get patch_update_ready_title => 'Pembaruan Siap';

  @override
  String get patch_update_ios_message =>
      'Pembaruan baru telah diunduh. Silakan tutup dan buka kembali aplikasi untuk menerapkan pembaruan.';

  @override
  String get patch_update_android_message =>
      'Pembaruan baru telah diunduh. Restart aplikasi sekarang untuk menerapkan pembaruan?';

  @override
  String get patch_button_later => 'Nanti';

  @override
  String get patch_button_restart => 'Restart';

  @override
  String get patch_button_ok => 'OK';

  @override
  String get patch_update_ios_message_detailed =>
      'Pembaruan baru telah diunduh dan siap diterapkan. Silakan tutup aplikasi sepenuhnya lalu buka kembali.';

  @override
  String patch_auto_restart_countdown(int seconds) {
    return 'Restart otomatis dalam $seconds detik...';
  }

  @override
  String get patch_ios_how_to_close_title => 'Cara menutup aplikasi:';

  @override
  String get patch_ios_how_to_close_step1 =>
      '1. Geser ke atas dari bawah layar';

  @override
  String get patch_ios_how_to_close_step2 =>
      '2. Temukan aplikasi ini di pengalih aplikasi';

  @override
  String get patch_ios_how_to_close_step3 =>
      '3. Geser ke atas pada aplikasi untuk menutup';

  @override
  String get patch_button_restart_now => 'Restart Sekarang';

  @override
  String get patch_button_understood => 'Mengerti';

  @override
  String get notifications_mark_all_read => 'Baca Semua';

  @override
  String get error_anti_abuse_ad_title => 'Tonton iklan';

  @override
  String get error_anti_abuse_ad_message =>
      'Saat ini tidak bisa menonton iklan. Silakan coba lagi nanti.';

  @override
  String get error_anti_abuse_signup_title => 'Pendaftaran dibatasi';

  @override
  String get error_anti_abuse_signup_message =>
      'Pendaftaran sementara dibatasi karena aktivitas mencurigakan. Jika ini Anda, silakan hubungi layanan pelanggan.';

  @override
  String get error_anti_abuse_attendance_title => 'Absensi';

  @override
  String get error_anti_abuse_attendance_message =>
      'Ada masalah dengan absensi. Silakan coba lagi nanti.';

  @override
  String get error_anti_abuse_artist_request_title => 'Permintaan artis';

  @override
  String get error_anti_abuse_artist_request_message =>
      'Saat ini tidak dapat mengajukan permintaan penambahan artis. Silakan coba lagi nanti.';

  @override
  String get button_cs_inquiry => 'Hubungi Layanan Pelanggan';

  @override
  String get wallet_star_candy => 'Star Candy';

  @override
  String get wallet_bonus_star_candy => 'Bonus Star Candy';

  @override
  String get bonus_star_candy_expiration_guide =>
      'Panduan Kedaluwarsa Bonus Star Candy';

  @override
  String get wallet_cotton_candy => 'Cotton Candy';

  @override
  String wallet_cotton_expires_today(String amount) {
    return 'Kedaluwarsa hari ini $amount';
  }

  @override
  String wallet_cotton_next_expiry(String date) {
    return 'Kedaluwarsa berikutnya $date';
  }

  @override
  String get wallet_load_failed => 'Tidak dapat memuat informasi dompet.';

  @override
  String get wallet_history_title => 'Riwayat Candy';

  @override
  String get wallet_history_empty => 'Belum ada riwayat.';

  @override
  String get candy_boost_day => 'Candy Boost Day';

  @override
  String get candy_boost_exact_double => 'Hadiah dasar + bonus ekstra 100%';

  @override
  String get candy_boost_extra_bonus => 'Hadiah dasar + bonus ekstra';

  @override
  String candy_boost_multiplier(String multiplier) {
    return 'Bonus $multiplier×';
  }

  @override
  String get candy_boost_promotion_checking => 'Sedang memeriksa promosi';

  @override
  String get candy_boost_purchase_pending =>
      'Pembelian untuk produk ini sedang diproses.';

  @override
  String get candy_boost_late_purchase_explanation =>
      'Autentikasi memakan waktu lebih lama dari perkiraan, tetapi pembelian berhasil diselesaikan.';

  @override
  String candy_boost_total_multiplier(String multiplier) {
    return 'Bonus event +$multiplier%';
  }

  @override
  String get purchase_reward_base => 'Hadiah dasar';

  @override
  String get purchase_reward_base_short => 'Dasar';

  @override
  String get purchase_reward_event_short => 'Event';

  @override
  String get purchase_reward_product_bonus => 'Bonus dasar';

  @override
  String get purchase_reward_event_bonus => 'Bonus event';

  @override
  String get purchase_reward_expected_total => 'Perkiraan total';

  @override
  String get purchase_reward_total_short => 'Total';

  @override
  String purchase_current_balance(Object amount) {
    return 'Saldo saat ini $amount';
  }

  @override
  String purchase_expected_balance(Object amount) {
    return 'Perkiraan setelah pembelian $amount';
  }

  @override
  String purchase_reward_plus_amount(String amount) {
    return '+$amount';
  }

  @override
  String get purchase_reward_estimate_note =>
      'Ini perkiraan. Jumlah akhir dipastikan oleh server saat pembayaran selesai.';

  @override
  String candy_reward_receipt_total(String amount) {
    return 'Total diterima $amount';
  }

  @override
  String get ad_reward_pending => 'Sedang memeriksa hadiah Anda';

  @override
  String get ad_reward_granted => 'Cotton Candy diterima';

  @override
  String get ad_reward_not_granted => 'Hadiah tidak diberikan';

  @override
  String get candy_reward_receipt_title => 'Candy telah ditambahkan!';

  @override
  String get candy_reward_receipt_confirm => 'Konfirmasi';

  @override
  String candy_reward_receipt_amount(String amount) {
    return '+$amount';
  }

  @override
  String candy_reward_receipt_balance(String amount) {
    return 'Saldo saat ini $amount';
  }

  @override
  String candy_reward_receipt_purchase_balance(Object amount) {
    return 'Saldo baru $amount';
  }

  @override
  String get candy_reward_receipt_balance_unavailable =>
      'Saldo akan segera diperbarui';

  @override
  String candy_reward_receipt_expiry(String date) {
    return 'Kedaluwarsa $date';
  }

  @override
  String candy_reward_receipt_semantics(
    String currency,
    String granted,
    String balance,
  ) {
    return '$currency, ditambahkan $granted, saldo saat ini $balance';
  }

  @override
  String candy_reward_receipt_semantics_balance_unavailable(
    String currency,
    String granted,
  ) {
    return '$currency, ditambahkan $granted, saldo akan segera diperbarui';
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
    return 'Kedaluwarsa hari ini: Cotton Candy $cotton';
  }

  @override
  String expiring_today_cotton_and_bonus(String cotton, String bonus) {
    return 'Kedaluwarsa hari ini: Cotton Candy $cotton + Bonus Star Candy $bonus';
  }

  @override
  String get cotton_candy_daily_expiry_notice =>
      'Kedaluwarsa setiap hari pukul 00:00:00 (KST).';

  @override
  String get expiry_quantity_currency => 'Mata uang';

  @override
  String get expiry_quantity_date => 'Tanggal kedaluwarsa';

  @override
  String get expiry_quantity_amount => 'Jumlah';

  @override
  String get expiry_tonight_at_midnight => 'Tengah malam ini';

  @override
  String get expiry_policy_guide => 'Kebijakan kedaluwarsa';

  @override
  String get expiry_quantity_title => 'Candy yang akan kedaluwarsa';

  @override
  String get expiry_quantity_description =>
      'Jumlah yang dijadwalkan kedaluwarsa pada akun saat ini.';

  @override
  String get expiry_policy_description =>
      'Ketentuan kedaluwarsa menurut mata uang.';

  @override
  String get bonus_expiry_policy_summary =>
      'Perolehan tanggal 1–14 kedaluwarsa tanggal 15 bulan berikutnya; perolehan tanggal 15–akhir bulan kedaluwarsa pukul 00.00 (KST) tanggal 15 dua bulan berikutnya.';

  @override
  String get error_ad_device_account_restricted_message =>
      'Akses iklan untuk akun ini di perangkat ini dibatasi sementara.';

  @override
  String get profile_photo_change => 'Ubah foto profil';

  @override
  String purchase_reward_blue_estimate(String amount) {
    return 'Perkiraan Blue Check $amount';
  }

  @override
  String get wallet_blue_purchase_bonus => 'Bonus pembelian Blue Check';

  @override
  String get shortform_playback_consent_title =>
      'Analisis tontonan video pendek (opsional)';

  @override
  String get shortform_playback_consent_description =>
      'PICNIC menghubungkan tayangan iklan video pendek internal dan waktu pemutaran sebenarnya ke akun Anda untuk statistik tontonan berdasarkan artis, fandom, dan wilayah. Pilihan ini hanya berlaku untuk akun ini di perangkat ini sampai aplikasi dimulai ulang atau selama 24 jam, mana yang lebih dulu. Menonaktifkannya menghentikan pengumpulan berikutnya. Hadiah iklan tidak terpengaruh.';

  @override
  String get shortform_playback_consent_error =>
      'Pengaturan tidak dapat disimpan. Analisis nonaktif dan tetap nonaktif setelah aplikasi dimulai ulang. Silakan coba lagi.';
}
