/// Admin panelindeki "Örnek kataloğu yükle" / "Kataloğu güncelle"
/// butonlarının verisi. Udemy benzeri geniş kapsam: akademik dersler tek
/// kategoride ayrı beceriler; dil, sınav, teknoloji, sanat, iş, yaşam ayrı.
/// aliases: eski katalogdaki adı (güncellemede yeniden adlandırılır).
const List<({String name, String icon, List<String> aliases, List<String> skills})>
    defaultCatalog = [
  // Udemy'deki "Öğretim ve Akademik" gibi: tek kategori, her ders ayrı beceri.
  // aliases: önceki sürümdeki ayrı ders kategorileri buraya birleşir.
  (name: 'Akademik Dersler', icon: 'school', aliases: ['Matematik'], skills: [
    'Matematik', 'Geometri', 'İstatistik', 'Fizik', 'Kimya', 'Biyoloji', 'Türkçe',
    'Edebiyat', 'Tarih', 'Coğrafya', 'Felsefe', 'Psikoloji', 'Sosyoloji', 'Ekonomi',
    'Din kültürü', 'Fen bilimleri (ortaokul)', 'Üniversite dersleri',
  ]),
  (name: 'Yabancı Dil', icon: 'translate', aliases: ['Dil'], skills: [
    'İngilizce', 'İngilizce konuşma pratiği', 'IELTS ve TOEFL hazırlık', 'Almanca',
    'Fransızca', 'İspanyolca', 'İtalyanca', 'Rusça', 'Arapça', 'Japonca', 'Korece',
    'Çince', 'Türk işaret dili', 'Çeviri',
  ]),
  (name: 'Sınav Hazırlık', icon: 'exam', aliases: ['Eğitim & Ders'], skills: [
    'YKS (TYT/AYT)', 'LGS', 'KPSS', 'ALES', 'DGS', 'YDS ve YÖKDİL',
    'Ders çalışma koçluğu',
  ]),
  (name: 'Yazılım Geliştirme', icon: 'code', aliases: ['Yazılım'], skills: [
    'Python', 'Java', 'JavaScript', 'C#', 'C ve C++', 'Flutter', 'Android (Kotlin)',
    'iOS (Swift)', 'Web geliştirme', 'React', 'Node.js', 'Oyun geliştirme (Unity)',
    'Git ve GitHub', 'Algoritma ve veri yapıları',
  ]),
  (name: 'Veri ve Yapay Zekâ', icon: 'data', aliases: [], skills: [
    'Veri analizi', 'SQL ve veritabanı', 'Veritabanı', 'Makine öğrenmesi',
    'Yapay zekâ araçları', 'Power BI ve Tableau',
  ]),
  (name: 'Bilgisayar ve Donanım', icon: 'it', aliases: [], skills: [
    'Bilgisayar tamiri', 'Bilgisayar toplama', 'Ağ ve modem kurulumu', 'Siber güvenlik',
    'Linux', 'Telefon ve tablet sorunları',
  ]),
  (name: 'Ofis ve Verimlilik', icon: 'office', aliases: [], skills: [
    'Excel', 'Word', 'PowerPoint', 'Google E-Tablolar', 'Notion', 'Sunum hazırlama',
  ]),
  (name: 'Tasarım', icon: 'palette', aliases: [], skills: [
    'Grafik tasarım', 'Logo ve marka tasarımı', 'UI/UX tasarım', 'Figma', 'Photoshop',
    'Illustrator', '3D modelleme (Blender)', 'İç mimari ve dekorasyon',
  ]),
  (name: 'Fotoğraf ve Video', icon: 'camera', aliases: [], skills: [
    'Fotoğrafçılık', 'Telefonla fotoğraf', 'Fotoğraf düzenleme', 'Video çekimi',
    'Video düzenleme', 'Drone çekimi', 'Podcast ve ses kaydı',
  ]),
  (name: 'Müzik', icon: 'music', aliases: [], skills: [
    'Gitar', 'Piyano', 'Keman', 'Bağlama', 'Ud', 'Davul', 'Şan', 'Müzik teorisi',
    'Müzik prodüksiyonu',
  ]),
  (name: 'Sanat ve El İşi', icon: 'art', aliases: [], skills: [
    'Karakalem', 'Yağlı boya', 'Suluboya', 'Dijital illüstrasyon', 'Seramik', 'Örgü',
    'Dikiş', 'Takı tasarımı', 'Hat ve ebru',
  ]),
  (name: 'İş ve Kariyer', icon: 'career', aliases: [], skills: [
    'CV hazırlama', 'Mülakat hazırlığı', 'LinkedIn profili', 'Girişimcilik',
    'Proje yönetimi', 'Hitabet ve sunum',
  ]),
  (name: 'Pazarlama', icon: 'marketing', aliases: [], skills: [
    'Sosyal medya yönetimi', 'Dijital pazarlama', 'SEO', 'İçerik yazarlığı',
    'Reklam yönetimi', 'E-ticaret',
  ]),
  (name: 'Finans ve Muhasebe', icon: 'finance', aliases: [], skills: [
    'Kişisel bütçe', 'Muhasebe', 'Yatırım temelleri', 'Vergi beyannamesi',
  ]),
  (name: 'Kişisel Gelişim', icon: 'growth', aliases: [], skills: [
    'Zaman yönetimi', 'Hızlı okuma', 'Ders çalışma teknikleri', 'Meditasyon',
    'Liderlik', 'Topluluk önünde konuşma',
  ]),
  (name: 'Sağlık ve Spor', icon: 'fitness', aliases: ['Spor & Sağlık'], skills: [
    'Fitness koçluğu', 'Yoga', 'Pilates', 'Koşu', 'Yüzme', 'Dans', 'Satranç',
    'Beslenme düzeni',
  ]),
  (name: 'Yemek ve Mutfak', icon: 'food', aliases: [], skills: [
    'Yemek', 'Ev yemekleri', 'Hamur işi ve pasta', 'Ekmek yapımı', 'Dünya mutfağı',
    'Vegan mutfak', 'Kahve demleme',
  ]),
  (name: 'Ev, Bahçe ve Tamir', icon: 'home_repair', aliases: ['Ev & Tamir'], skills: [
    'Mobilya montajı', 'Küçük elektrik işleri', 'Tesisat', 'Boya badana',
    'Bitki bakımı', 'Bahçe düzenleme',
  ]),
  (name: 'Araç ve Ulaşım', icon: 'car', aliases: [], skills: [
    'Araç bakımı', 'Bisiklet tamiri', 'Ehliyet sınavına hazırlık',
  ]),
  (name: 'Resmi İşler', icon: 'paperwork', aliases: [], skills: [
    'Dilekçe yazma', 'e-Devlet işlemleri', 'Burs ve başvuru dosyası',
    'Yurt dışı başvuruları',
  ]),
  (name: 'Bakım ve Destek', icon: 'care', aliases: [], skills: [
    'Evcil hayvan bakımı', 'Çocuklara ödev desteği', 'Yaşlılara teknoloji desteği',
    'Taşınma yardımı',
  ]),
  (name: 'Diğer', icon: 'other', aliases: [], skills: ['Diğer']),
];

/// Her kategorinin "listede yok" seçeneği: "Diğer müzik", "Diğer akademik
/// dersler"... Formlarda en sonda gösterilir; ayrıntı ilan/hizmet başlığına
/// yazılır. "Diğer" kategorisinin kendi "Diğer" becerisi zaten var.
String otherSkillName(String categoryName) {
  // Türkçe küçük harf: İ → i, I → ı
  final lower = categoryName.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();
  return 'Diğer $lower';
}

/// Bir kategorinin örnek becerileri + "Diğer ..." seçeneği.
List<String> skillsWithOther(({String name, String icon, List<String> aliases, List<String> skills}) item) =>
    item.name == 'Diğer' ? item.skills : [...item.skills, otherSkillName(item.name)];
