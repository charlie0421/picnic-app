import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picnic_lib/l10n/app_localizations.dart';

/// The vote share sheet asks how to share: as an image or as a link. Each
/// option has a title and one line that says what it sends.
void main() {
  // image title, image description, link title, link description
  final expected = <Locale, List<String>>{
    const Locale('bn'): [
      'ছবি হিসেবে শেয়ার করুন',
      'ছবি ও লেখা একসাথে পাঠায়',
      'লিঙ্ক হিসেবে শেয়ার করুন',
      'ভোট খোলার লিঙ্ক পাঠায়',
    ],
    const Locale('bn', 'BD'): [
      'ছবি হিসেবে ভাগ করুন',
      'ছবি ও লেখা একসাথে পাঠায়',
      'লিঙ্ক হিসেবে ভাগ করুন',
      'ভোট খোলার লিঙ্ক পাঠায়',
    ],
    const Locale('en'): [
      'Share as image',
      'Sends the image with the text',
      'Share as link',
      'Sends a link that opens the vote',
    ],
    const Locale('es'): [
      'Compartir como imagen',
      'Envía la imagen junto con el texto',
      'Compartir como enlace',
      'Envía un enlace que abre la votación',
    ],
    const Locale('fil'): [
      'Ibahagi bilang larawan',
      'Ipinapadala ang larawan kasama ang teksto',
      'Ibahagi bilang link',
      'Nagpapadala ng link na magbubukas sa boto',
    ],
    const Locale('id'): [
      'Bagikan sebagai gambar',
      'Mengirim gambar beserta teks',
      'Bagikan sebagai tautan',
      'Mengirim tautan yang membuka vote',
    ],
    const Locale('ja'): [
      '画像で共有',
      '画像とテキストを一緒に送ります',
      'リンクで共有',
      '投票を直接開くリンクを送ります',
    ],
    const Locale('ko'): [
      '이미지로 공유',
      '이미지와 글을 함께 보냅니다',
      '링크로 공유',
      '투표로 바로 가는 링크를 보냅니다',
    ],
    const Locale('my'): [
      'ပုံအဖြစ် မျှဝေရန်',
      'ပုံနှင့် စာသားကို အတူတကွ ပို့ပါသည်',
      'လင့်အဖြစ် မျှဝေရန်',
      'မဲပေးမှုကို တိုက်ရိုက်ဖွင့်မည့် လင့်ကို ပို့ပါသည်',
    ],
    const Locale('th'): [
      'แบ่งปันเป็นรูปภาพ',
      'ส่งรูปภาพพร้อมข้อความ',
      'แบ่งปันเป็นลิงค์',
      'ส่งลิงค์ที่เปิดโหวตได้ทันที',
    ],
    const Locale('vi'): [
      'Chia sẻ bằng hình ảnh',
      'Gửi hình ảnh kèm nội dung',
      'Chia sẻ bằng liên kết',
      'Gửi liên kết mở thẳng cuộc bình chọn',
    ],
    const Locale('zh'): ['以图片分享', '同时发送图片和文字', '以链接分享', '发送可直接打开投票的链接'],
    const Locale('zh', 'CN'): [
      '以图片分享',
      '同时发送图片和文字',
      '以链接分享',
      '发送可直接打开投票的链接',
    ],
    const Locale('zh', 'TW'): [
      '以圖片分享',
      '同時傳送圖片和文字',
      '以連結分享',
      '傳送可直接開啟投票的連結',
    ],
  };

  test('every supported locale has the four share mode texts', () async {
    expect(expected.keys.toSet(), AppLocalizations.supportedLocales.toSet());
    for (final entry in expected.entries) {
      final l10n = await AppLocalizations.delegate.load(entry.key);
      expect(
        [
          l10n.share_mode_image_title,
          l10n.share_mode_image_description,
          l10n.share_mode_link_title,
          l10n.share_mode_link_description,
        ],
        entry.value,
        reason: entry.key.toLanguageTag(),
      );
    }
  });

  // The two options must not read the same in any language.
  test('the two option titles differ in every locale', () async {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = await AppLocalizations.delegate.load(locale);
      expect(
        l10n.share_mode_image_title,
        isNot(l10n.share_mode_link_title),
        reason: locale.toLanguageTag(),
      );
    }
  });
}
