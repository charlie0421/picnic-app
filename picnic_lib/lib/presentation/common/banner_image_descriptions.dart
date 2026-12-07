// PICNIC-3062. The approved image-only artwork includes the offer in its pixels.
// Match the published image path so replacing an image also retires its description.
const bannerImageDescriptions = <String, String>{
  // 한국어
  'banner/0fa7b88c-d31a-4d15-ae25-e523053bd906.webp':
      '한국 시간(KST)으로 매주 월요일부터 수요일까지 대상 상품을 구매하면 기본 스타캔디와 기본 보너스를 합한 평소 적립량의 2배를 받습니다. 추가분은 보너스 스타캔디로 지급합니다.',
  // English
  'banner/1c8bfa4f-b28f-4a99-a11a-a62e49f3919a.webp':
      'Every Monday, Tuesday, and Wednesday, Korea Standard Time (KST), eligible purchases earn twice the usual total of base Star Candy plus the standard bonus. The extra amount is awarded as Bonus Star Candy.',
  // Español
  'banner/2fc05b8a-5f56-4498-a5c6-9c685a87377c.webp':
      'Cada semana, de lunes a miércoles, hora de Corea (KST), los productos participantes dan el doble de la suma habitual de Star Candy base y el bono estándar. Recibes el importe adicional en Star Candy de bonificación.',
  // 日本語
  'banner/bc6b6419-791c-4a3c-a502-4a78104216fe.webp':
      '韓国時間（KST）で毎週月曜から水曜に対象商品を購入すると、通常の星飴と通常のボーナス星飴の合計の2倍を獲得できます。追加分はボーナス星飴として付与されます。',
  // 简体中文
  'banner/94f975f1-f618-48ec-a662-2b98a0744ae1.webp':
      '每周一至周三（韩国时间 KST），购买指定商品可获得平时两倍的星糖。平时的总量为基础星糖加上常规奖励星糖，额外部分以奖励星糖发放。',
  // 繁體中文
  'banner/81acad6b-97f8-48a7-b89e-eddfd3f7d0e8.webp':
      '每週一至週三（韓國時間 KST），購買指定商品可獲得平常兩倍的星糖。平常的總量為基本星糖加上一般獎勵星糖，額外部分以獎勵星糖發放。',
  // Bahasa Indonesia
  'banner/4a3ab461-b601-48f2-b876-4e57d558d1f3.webp':
      'Setiap Senin hingga Rabu, waktu Korea (KST), pembelian produk tertentu menghasilkan dua kali jumlah normal, yaitu Permen Bintang dasar ditambah bonus standar. Tambahannya diberikan sebagai bonus Permen Bintang.',
  // বাংলা
  'banner/c6096cbd-db91-46aa-a765-4274dc8c18c2.webp':
      'কোরিয়ার সময় (KST) অনুযায়ী প্রতি সপ্তাহে সোমবার থেকে বুধবার নির্বাচিত পণ্য কিনলে সাধারণত যত স্টার ক্যান্ডি ও নিয়মিত বোনাস মেলে, তার যোগফলের দ্বিগুণ পাবেন। অতিরিক্ত অংশ বোনাস স্টার ক্যান্ডি হিসেবে দেওয়া হয়।',
  // Filipino
  'banner/059c923c-4960-4736-8381-154f7693b60c.webp':
      'Tuwing Lunes hanggang Miyerkules, ayon sa oras sa Korea (KST), doble ang Star Candy na makukuha sa pagbili ng mga piling produkto. Ang karaniwang kabuuan ay ang batayang Star Candy at ang regular na bonus. Ibinibigay ang dagdag bilang Bonus Star Candy.',
  // ไทย
  'banner/409e1c74-4413-435e-8ef6-393699e624b4.webp':
      'ทุกวันจันทร์ถึงพุธตามเวลาเกาหลี (KST) เมื่อซื้อสินค้าที่ร่วมรายการ จะได้รับสตาร์แคนดี้ 2 เท่าของยอดปกติ ซึ่งรวมสตาร์แคนดี้พื้นฐานและโบนัสปกติไว้แล้ว โดยส่วนที่เพิ่มจะได้รับเป็นโบนัสสตาร์แคนดี้',
  // Tiếng Việt
  'banner/4feea42e-6ba1-4f62-90fe-6547577fcf91.webp':
      'Từ thứ Hai đến thứ Tư hằng tuần theo giờ Hàn Quốc (KST), mua sản phẩm áp dụng để nhận gấp đôi tổng số Star Candy cơ bản và phần thưởng thông thường. Phần tăng thêm được cấp dưới dạng Star Candy thưởng.',
  // မြန်မာ
  'banner/2acb6e5c-6f53-4e39-b077-27ecee2ccfe0.webp':
      'ကိုရီးယားစံတော်ချိန် (KST) အရ အပတ်စဉ် တနင်္လာနေ့မှ ဗုဒ္ဓဟူးနေ့အထိ အကျုံးဝင်သောပစ္စည်းများကို ဝယ်ယူလျှင် အခြေခံကြယ်ပွင့်သကြားလုံးနှင့် ပုံမှန်အပိုဆုတို့၏ စုစုပေါင်းပမာဏ၏ နှစ်ဆကို ရရှိမည်။ ထပ်ဆောင်းပမာဏကို အပိုဆုကြယ်ပွင့်သကြားလုံးအဖြစ် ပေးအပ်သည်။',
};
