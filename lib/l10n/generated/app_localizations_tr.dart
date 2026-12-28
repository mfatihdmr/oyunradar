// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'OyunRadar';

  @override
  String get navExplore => 'Keşfet';

  @override
  String get navSearch => 'Ara';

  @override
  String get navBrowse => 'Gözat';

  @override
  String get navLibrary => 'Kütüphanem';

  @override
  String get navSettings => 'Ayarlar';

  @override
  String get exploreHero => 'Sıradaki oyununu bul';

  @override
  String exploreHeroSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oyun; fragman, inceleme ve daha fazlası',
      zero: 'Henüz oyun yok',
    );
    return '$_temp0';
  }

  @override
  String get exploreCatalogSubtitle =>
      'Binlerce oyun, fragman ve topluluk yorumu arasından keşfet.';

  @override
  String get exploreLocalLibraryTitle => 'Kütüphanen burada';

  @override
  String get exploreLocalLibraryBody =>
      'Favorilerin, istek listen ve oynadığın oyunlar bağlantı olmadan da yanında.';

  @override
  String get exploreLocalGames => 'Kayıtlı oyunların';

  @override
  String get exploreNoLocalGames => 'Henüz kayıtlı oyun yok';

  @override
  String get exploreNoLocalGamesHint =>
      'Katalog bağlantısı kurulduğunda kaydettiğin oyunlar burada görünecek.';

  @override
  String get exploreFirstRunTitle => 'Katalog bağlantısı bekleniyor';

  @override
  String get exploreFirstRunBody =>
      'Oyun kataloğu şu anda bağlı değil. Bağlantı kurulduğunda keşfet burada devam edecek; bu sırada kütüphaneni inceleyebilirsin.';

  @override
  String get exploreFirstRunAction => 'Kütüphanemi aç';

  @override
  String get exploreLocalReady => 'Kayıtlı oyunların çevrimdışı da yanında.';

  @override
  String get exploreViewGame => 'Oyunu keşfet';

  @override
  String get sectionTrending => 'Şimdi trend';

  @override
  String get sectionNewReleases => 'Yeni çıkanlar';

  @override
  String get sectionUpcoming => 'Yakında';

  @override
  String get sectionTopRated => 'En yüksek puanlı';

  @override
  String get sectionMostAdded => 'En çok istenen';

  @override
  String get sectionFreeToPlay => 'Ücretsiz oyunlar';

  @override
  String get sectionIndieGems => 'İnci gibi bağımsızlar';

  @override
  String get sectionMultiplayer => 'En iyi çok oyunculu';

  @override
  String get sectionStoryRich => 'Hikâyesi güçlü';

  @override
  String get sectionMobile => 'Telefonda oyna';

  @override
  String get sectionDeals => 'Nereden alınır';

  @override
  String get sectionNews => 'Haberler';

  @override
  String get sectionSimilarGames => 'Benzer oyunlar';

  @override
  String get sectionBecauseYouLiked => 'Sevdiklerin için';

  @override
  String get sectionForYou => 'Sana özel';

  @override
  String get sectionRecentlyViewed => 'Son bakılanlar';

  @override
  String get sectionContinueBrowsing => 'Kaldığın yerden devam et';

  @override
  String get sectionPlatforms => 'Platformlar';

  @override
  String get sectionGenres => 'Türler';

  @override
  String get sectionTags => 'Etiketler';

  @override
  String get sectionStores => 'Mağazalar';

  @override
  String get sectionDevelopers => 'Geliştiriciler';

  @override
  String get sectionPublishers => 'Yayıncılar';

  @override
  String get sectionCollections => 'Koleksiyonlar';

  @override
  String get sectionAchievements => 'Başarımlar';

  @override
  String get sectionReviews => 'İncelemeler';

  @override
  String get sectionScreenshots => 'Ekran görüntüleri';

  @override
  String get sectionVideos => 'Videolar & fragmanlar';

  @override
  String get sectionClips => 'Kullanıcı klipleri';

  @override
  String get sectionFacts => 'Oyun künyesi';

  @override
  String get sectionMeta => 'Diğer bilgiler';

  @override
  String get sectionAlternativeReleases => 'Diğer sürümler';

  @override
  String get sectionRelated => 'İlgili oyunlar';

  @override
  String get sectionGameSeries => 'Oyun serisi';

  @override
  String get sectionRedditPosts => 'Reddit gönderileri';

  @override
  String get seeAll => 'Tümünü gör';

  @override
  String get viewMore => 'Daha fazla göster';

  @override
  String get viewLess => 'Daha az göster';

  @override
  String get viewList => 'Liste görünümü';

  @override
  String get viewGrid => 'Izgara görünümü';

  @override
  String get galleryZoomHint => 'Yakınlaştırmak için iki parmağını kullan';

  @override
  String get retry => 'Tekrar dene';

  @override
  String get refresh => 'Yenile';

  @override
  String get cancel => 'Vazgeç';

  @override
  String get apply => 'Uygula';

  @override
  String get clear => 'Temizle';

  @override
  String get clearAll => 'Tümünü temizle';

  @override
  String get close => 'Kapat';

  @override
  String get save => 'Kaydet';

  @override
  String get done => 'Bitti';

  @override
  String get share => 'Paylaş';

  @override
  String get copy => 'Kopyala';

  @override
  String get copied => 'Panoya kopyalandı';

  @override
  String get searchHint => 'Oyun, platform, tür ara…';

  @override
  String get filters => 'Filtreler';

  @override
  String get sort => 'Sıralama';

  @override
  String results(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sonuç',
      one: '1 sonuç',
      zero: 'Sonuç yok',
    );
    return '$_temp0';
  }

  @override
  String get emptyTitle => 'Burası şimdilik boş';

  @override
  String get emptySearch => 'Aramanla eşleşen oyun bulunamadı';

  @override
  String get emptyFavorites => 'Favorilerin henüz boş';

  @override
  String get emptyFavoritesHint =>
      'Herhangi bir oyunda kalbe dokun, burada dursun.';

  @override
  String get emptyWishlist => 'İstek listen henüz boş';

  @override
  String get emptyWishlistHint =>
      'Beğendiğin oyunları yer imiyle ekle, daha sonra burada bul.';

  @override
  String get emptyPlayed => 'Henüz oynanan oyun yok';

  @override
  String get emptyPlayedHint =>
      'Bitirdiğin oyunları işaretle, kütüphanende takip et.';

  @override
  String get emptyHistory => 'Henüz geçmiş yok';

  @override
  String get emptyOffline => 'Çevrimdışısın — kayıtlı sonuçlar gösteriliyor';

  @override
  String get errorTitle => 'Bir şeyler ters gitti';

  @override
  String get errorNetwork =>
      'İnternet bağlantısı yok. Bağlantını kontrol edip tekrar dene.';

  @override
  String get errorRateLimited =>
      'RAWG şu anda istekleri sınırlıyor. Bir dakika bekleyin.';

  @override
  String get errorQuota =>
      'Günlük veri limiti doldu. Katalog kısa süre içinde yenilenir — kayıtlı oyunların çalışmaya devam eder.';

  @override
  String get errorTimeout => 'İstek çok uzun sürdü.';

  @override
  String get errorNotFound => 'Bunu bulamadık.';

  @override
  String get errorAuth =>
      'Servis anahtarı reddedildi. Lütfen destekle iletişime geç.';

  @override
  String get errorBackendMissing =>
      'Uygulama henüz veri sunucusuna bağlı değil.';

  @override
  String get errorBackendMissingHint =>
      'Bağlantı sağlandığında katalog yeniden yüklenecek. Kayıtlı oyunların kullanmaya devam edebilirsin.';

  @override
  String get offlineMode => 'Çevrimdışı';

  @override
  String get detailOverview => 'Genel';

  @override
  String get detailMedia => 'Medya';

  @override
  String get detailCommunity => 'Topluluk';

  @override
  String get detailWhereToPlay => 'Nerede oynanır';

  @override
  String get detailReleaseDate => 'Çıkış tarihi';

  @override
  String detailUpcoming(String date) {
    return 'Beklenen: $date';
  }

  @override
  String get detailTba => 'Tarih açıklanmadı';

  @override
  String get detailPlaytime => 'Oyun süresi';

  @override
  String detailPlaytimeValue(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours saat',
      one: '1 saat',
    );
    return '$_temp0';
  }

  @override
  String get detailPlatforms => 'Mevcut platformlar';

  @override
  String get detailRequirements => 'Sistem gereksinimleri';

  @override
  String get detailRequirementMinimum => 'Asgari';

  @override
  String get detailRequirementRecommended => 'Önerilen';

  @override
  String get detailRequirementNotes => 'Notlar';

  @override
  String get detailGenres => 'Türler';

  @override
  String get detailTags => 'Etiketler';

  @override
  String get detailDevelopers => 'Geliştirici';

  @override
  String get detailPublishers => 'Yayıncı';

  @override
  String get detailParentGame => 'Ana oyun';

  @override
  String get detailDevTeam => 'Geliştirme ekibi';

  @override
  String get detailRating => 'Puan';

  @override
  String detailVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oy',
      one: '1 oy',
      zero: 'Oy yok',
    );
    return '$_temp0';
  }

  @override
  String get detailMetacritic => 'Metacritic';

  @override
  String get detailEsrb => 'Yaş sınırı';

  @override
  String get detailDescription => 'Açıklama';

  @override
  String get detailNoDescription => 'RAWG\'te bu oyun için henüz açıklama yok.';

  @override
  String get detailSavedCopyTitle => 'Kayıtlı oyun bilgileri';

  @override
  String get detailSavedCopyBody =>
      'Canlı detay şu anda yüklenemedi. Cihazında kayıtlı bilgiler gösteriliyor.';

  @override
  String detailAddedBy(int count) {
    return '$count listenin koleksiyonunda';
  }

  @override
  String detailClipLength(int count) {
    return 'Klipler: $count';
  }

  @override
  String get detailStoreLinks => 'Satın al';

  @override
  String get detailPriceLowest => 'En ucuz';

  @override
  String get detailPriceFree => 'Ücretsiz';

  @override
  String get detailExternalLinks => 'Resmî bağlantılar';

  @override
  String get detailReddit => 'Reddit';

  @override
  String get detailDiscord => 'Discord';

  @override
  String get detailTwitch => 'Twitch';

  @override
  String get detailYoutube => 'YouTube';

  @override
  String get detailWikipedia => 'Vikipedi';

  @override
  String get detailAwards => 'Ödüller';

  @override
  String detailAchievementCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count başarım',
      one: '1 başarım',
      zero: 'Başarım listelenmemiş',
    );
    return '$_temp0';
  }

  @override
  String detailAchievementPercent(String percent) {
    return 'Oyuncuların $percent%\'i açtı';
  }

  @override
  String detailReviewBy(String name) {
    return 'İnceleyen: $name';
  }

  @override
  String detailReviewHelpful(int count) {
    return '$count kişi faydalı buldu';
  }

  @override
  String get detailReadReview => 'İncelemeyi oku';

  @override
  String get detailOriginalNames => 'Diğer adları';

  @override
  String get detailBaseGame => 'Ana oyun';

  @override
  String get detailDlc => 'Ek paketler';

  @override
  String get detailVersions => 'Sürümler';

  @override
  String get detailSimilar => 'Bunları da sevebilirsin';

  @override
  String get detailOpenTrailer => 'Fragmanı oynat';

  @override
  String get detailNoTrailer => 'Fragman bulunamadı';

  @override
  String get detailFullScreen => 'Tam ekran';

  @override
  String detailScreenshotOf(int index, int total) {
    return 'Ekran görüntüsü $index/$total';
  }

  @override
  String get favAdd => 'Favorilere ekle';

  @override
  String get favRemove => 'Favorilerden çıkar';

  @override
  String get favSaved => 'Favorilere eklendi';

  @override
  String get favRemoved => 'Favorilerden çıkarıldı';

  @override
  String get favTabAll => 'Tümü';

  @override
  String get favTabWishlist => 'İstek listesi';

  @override
  String get favTabPlayed => 'Oynadıklarım';

  @override
  String get favTabLiked => 'Sevdiklerim';

  @override
  String get favMarkPlayed => 'Oynadım olarak işaretle';

  @override
  String get favMarkWishlist => 'İstek listesine ekle';

  @override
  String get favMyRating => 'Benim puanım';

  @override
  String favMyRatingSet(String value) {
    return 'Puanın: $value / 5';
  }

  @override
  String get favClearRating => 'Puanımı kaldır';

  @override
  String get favNote => 'Kişisel not';

  @override
  String get favNoteHint => 'Yalnızca senin görebileceğin bir not';

  @override
  String get favNoteSaved => 'Not kaydedildi';

  @override
  String favCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oyun',
      one: '1 oyun',
    );
    return '$_temp0';
  }

  @override
  String get favSortAdded => 'Son eklenen';

  @override
  String get favSortTitle => 'Ada göre (A–Z)';

  @override
  String get favSortRating => 'Benim puanım';

  @override
  String get favSortRelease => 'Çıkış tarihi';

  @override
  String get filterSearchIn => 'Sonuçlar içinde ara';

  @override
  String get filterPlatforms => 'Platformlar';

  @override
  String get reviewsAllPlatforms => 'Tüm platformlar';

  @override
  String get filterStores => 'Mağazalar';

  @override
  String get filterGenres => 'Türler';

  @override
  String get filterTags => 'Etiketler';

  @override
  String get filterDevelopers => 'Geliştiriciler';

  @override
  String get filterPublishers => 'Yayıncılar';

  @override
  String get filterCreators => 'Seslendirenler & ekip';

  @override
  String get filterEsrb => 'Yaş sınırları';

  @override
  String get filterRatingRange => 'Kullanıcı puanı';

  @override
  String get filterReleaseRange => 'Çıkış yılları';

  @override
  String get filterPlaytime => 'Oyun süresi';

  @override
  String get filterKeywords => 'Anahtar kelimeler';

  @override
  String get filterOnlyTba => 'Yalnızca yakında çıkanlar';

  @override
  String get filterParentPlatforms => 'Platform aileleri';

  @override
  String get filterHideMature => 'Yetişkin oyunları gizle';

  @override
  String get filterMinVotes => 'En az oy sayısı';

  @override
  String get filterReset => 'Filtreleri sıfırla';

  @override
  String filterApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filtre',
      one: '1 filtre',
      zero: 'Filtre yok',
    );
    return '$_temp0';
  }

  @override
  String get sortCreated => 'Son eklenen';

  @override
  String get sortRelease => 'Yeni çıkan';

  @override
  String get sortReleaseOldest => 'Eski çıkan';

  @override
  String get sortRating => 'En yüksek puan';

  @override
  String get sortReviews => 'En çok incelenen';

  @override
  String get sortNameAsc => 'Ada göre A–Z';

  @override
  String get sortNameDesc => 'Ada göre Z–A';

  @override
  String get sortAdded => 'En çok eklenen';

  @override
  String get sortPlaytime => 'En uzun oyun süresi';

  @override
  String get sortUpdated => 'Son güncellenen';

  @override
  String get sortMatches => 'En ilgili';

  @override
  String get sortSeeds => 'En popüler';

  @override
  String get browsePlatformsTitle => 'Platforma göre';

  @override
  String get browseFamiliesTitle => 'Aileye göre';

  @override
  String get browseGenresTitle => 'Türe göre';

  @override
  String get browseTagsTitle => 'Etikete göre';

  @override
  String get browseStoresTitle => 'Mağazaya göre';

  @override
  String get browsePeopleTitle => 'Geliştiriciler & yayıncılar';

  @override
  String get browseCreatorsTitle => 'Seslendirenler & ekip';

  @override
  String get browseFeatured => 'Öne çıkan';

  @override
  String get browseAZ => 'A–Z';

  @override
  String browseGameCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oyun',
      one: '1 oyun',
      zero: 'Oyun yok',
    );
    return '$_temp0';
  }

  @override
  String get browseAbout => 'Hakkında';

  @override
  String get browseFounded => 'Kuruluş';

  @override
  String get browseWebsite => 'Web sitesi';

  @override
  String get browseParentPlatform => 'Aile';

  @override
  String get searchRecent => 'Son aramalar';

  @override
  String get searchSuggestions => 'Öneriler';

  @override
  String get searchClearHistory => 'Geçmişi temizle';

  @override
  String searchNoResults(String term) {
    return '“$term” için eşleşme yok';
  }

  @override
  String get searchTryThese => 'Bunlardan birini dene';

  @override
  String get searchGames => 'Oyunlar';

  @override
  String get searchStores => 'Mağazalar';

  @override
  String get searchDevelopers => 'Geliştiriciler';

  @override
  String get searchPlatforms => 'Platformlar';

  @override
  String get searchTags => 'Etiketler';

  @override
  String get searchTypeToStart => 'En az iki harf yaz';

  @override
  String get searchOfflineHint =>
      'Katalog bağlantısı olmadan yalnızca kayıtlı oyunlarda arama yapılır.';

  @override
  String get searchOfflineEmpty => 'Kayıtlı oyunlar bu aramayla eşleşmiyor';

  @override
  String get settingsAppearance => 'Görünüm';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeSystem => 'Sistem';

  @override
  String get settingsThemeLight => 'Açık';

  @override
  String get settingsThemeDark => 'Koyu';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get settingsLanguageTr => 'Türkçe';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsData => 'Veri ve gizlilik';

  @override
  String get settingsCache => 'Önbellek boyutu';

  @override
  String get settingsExportLibrary => 'Kütüphaneyi dışa aktar';

  @override
  String get settingsExportLibraryHint =>
      'Favorileri, puanları, notları ve geçmişi JSON yedeği olarak kaydet.';

  @override
  String get settingsImportLibrary => 'Kütüphaneyi içe aktar';

  @override
  String get settingsImportLibraryHint =>
      'Daha önce dışa aktarılmış bir OyunRadar yedeğini birleştir.';

  @override
  String get settingsImport => 'İçe aktar';

  @override
  String get settingsImportConfirmBody =>
      'Dosyadaki oyunlar, puanlar, notlar ve geçmiş mevcut kütüphanenle birleştirilecek. Hiçbir veri silinmez.';

  @override
  String get settingsImportInvalid =>
      'Bu dosya geçerli bir OyunRadar yedeği değil.';

  @override
  String get settingsDataExported => 'Kütüphane dışa aktarıldı';

  @override
  String get settingsDataImported => 'Kütüphane yedeği içe aktarıldı';

  @override
  String get settingsClearCache => 'Önbelleği temizle';

  @override
  String get settingsCacheCleared => 'Önbellek temizlendi';

  @override
  String get settingsLibraryCleared => 'Kütüphane temizlendi';

  @override
  String get settingsImageQuality => 'Görsel kalitesi';

  @override
  String get settingsQualityAuto => 'Otomatik (veri tasarrufu)';

  @override
  String get settingsQualityHigh => 'Yüksek';

  @override
  String get settingsRestrictData => 'Az veri modu';

  @override
  String get settingsRestrictDataHint =>
      'Daha küçük görseller, daha az arka plan yenileme.';

  @override
  String get settingsAds => 'Reklamlar';

  @override
  String get settingsAdsPolicy => 'Reklamları nasıl gösteriyoruz';

  @override
  String get settingsAdsPolicyBody =>
      'OyunRadar ücretsizdir çünkü rahatsız etmeyen reklamlar gösterir: listelerde küçük bir banner, oyun sayfasından ayrılırken zaman zaman tam ekran reklam. Reklamlar içeriği hiç kapatmaz ve her yaşa uygun olacak şekilde seçilir.';

  @override
  String get settingsAdPrivacyOptions => 'Reklam gizlilik seçenekleri';

  @override
  String get settingsNotifications => 'Hatırlatmalar';

  @override
  String get settingsComingSoonAlerts =>
      'İstek listemdeki oyunlar çıkınca hatırlat';

  @override
  String get settingsComingSoonAlertsHint =>
      'İstek listendeki bir oyunun çıkış tarihi yaklaşınca yerel hatırlatma kurar.';

  @override
  String get settingsHideMature => 'Yetişkin oyunları gizle';

  @override
  String get settingsHideMatureHint =>
      'Mağazanın derecelendirme sağladığı Mature veya +18 oyunları katalog listelerinde gizler.';

  @override
  String get settingsNotificationsDenied =>
      'OyunRadar için bildirimler kapalı. Çıkış hatırlatmaları için Android ayarlarından bildirimleri açın.';

  @override
  String get reminderNotificationBody => 'İstek listendeki bir oyun yayında.';

  @override
  String get settingsAbout => 'Hakkında';

  @override
  String get settingsVersion => 'Sürüm';

  @override
  String get settingsCredits => 'Veri: RAWG.io';

  @override
  String get settingsPrivacy => 'Gizlilik politikası';

  @override
  String get settingsTerms => 'Kullanım koşulları';

  @override
  String get settingsSupport => 'Destekle iletişime geç';

  @override
  String get settingsRate => 'OyunRadar\'ı puanla';

  @override
  String get settingsShareApp => 'Uygulamayı paylaş';

  @override
  String get settingsLegalNote =>
      'Oyun verileri, görseller ve fragmanlar RAWG.io tarafından sağlanır. OyunRadar bağımsız bir istemcidir ve hiçbir oyun yayıncısıyla ilişkili değildir.';

  @override
  String get adLabel => 'Reklam';

  @override
  String get wrappedMenu => 'Yıllık özet';

  @override
  String wrappedTitle(int year) {
    return '$year yılının özeti';
  }

  @override
  String get wrappedSubtitle => 'Cihazındaki kütüphaneden istatistikler';

  @override
  String get wrappedShare => 'Özeti paylaş';

  @override
  String get wrappedEmptyTitle => 'Burada henüz bir şey yok';

  @override
  String get wrappedEmptyHint =>
      'Bu yıl kütüphanene eklediğin oyunlar özetinde görünür.';

  @override
  String get wrappedStatAdded => 'Eklenen';

  @override
  String get wrappedStatPlayed => 'Oynanan';

  @override
  String get wrappedStatWishlist => 'İstek listesi';

  @override
  String get wrappedStatRated => 'Puanlanan';

  @override
  String get wrappedAvgLength => 'Ort. oyun süresi';

  @override
  String wrappedHours(String hours) {
    return '$hours sa';
  }

  @override
  String get wrappedTopGenres => 'En çok tür';

  @override
  String get wrappedTopPlatforms => 'En çok platform';

  @override
  String get wrappedFavorite => 'En yüksek puanladığın';

  @override
  String get wrappedCritical => 'En yüksek puanlı';

  @override
  String wrappedShareHeading(int year) {
    return '$year OyunRadar özetim';
  }

  @override
  String get commonError => 'Hata';

  @override
  String get loading => 'Yükleniyor…';

  @override
  String get loadingMore => 'Daha fazla yükleniyor…';

  @override
  String get endOfList => 'Elimizdeki her şey bu';

  @override
  String pageOf(int page) {
    return 'Sayfa $page';
  }

  @override
  String get networkBanner => 'Çevrimdışısın. Kayıtlı veriler eski olabilir.';

  @override
  String get updateAvailable => 'Yeni sürüm yayınlandı';

  @override
  String get dismiss => 'Kapat';
}
