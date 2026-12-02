// Налаштування Supabase. Тут ЛИШЕ публічні значення (Project URL і publishable/anon key).
// Supabase → Project Settings → API. Можна взяти ті самі, що в «QR-подарунку».
// НІКОЛИ не вставляйте сюди service_role key або паролі.
window.ADVENT_CONFIG = {
  SUPABASE_URL: 'https://rheeoeeewtucppooyvcb.supabase.co',
  SUPABASE_KEY: 'sb_publishable_Gy3mozuUgyHtSlBqUVHejw_pCmEL60G',
  BUCKET: 'advent',
  LOGIN_DOMAIN: 'advent.local',      // логін «olena» → olena@advent.local
  MAX_FILE_MB: 50,                   // ліміт Supabase Free на файл
  PROJECT_QUOTA_MB: 1024,            // ліміт Supabase Free на всі файли
  MAX_VIDEO_MIN: 15,
  TIMEZONE: 'Europe/Kyiv',
  MAX_CALENDARS: 3,                  // скільки календарів може створити один акаунт
  // Бренд студії — логотип і посилання на сайт (реклама на кожному календарі).
  // Щоб замінити логотип — покладіть свій файл у assets/brand/ і вкажіть шлях.
  BRAND_NAME: 'Pixel Hata',
  BRAND_LOGO: 'assets/brand/logo-hata.png',
  BRAND_URL: 'https://pixel-hata.github.io/news-intelligence-hub-legacy/index.html#estimate',
};
