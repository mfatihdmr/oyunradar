// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'OyunRadar';

  @override
  String get navExplore => 'Explore';

  @override
  String get navSearch => 'Search';

  @override
  String get navBrowse => 'Browse';

  @override
  String get navLibrary => 'My Library';

  @override
  String get navSettings => 'Settings';

  @override
  String get exploreHero => 'Find your next game';

  @override
  String exploreHeroSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games, trailers, reviews and more',
      zero: 'No games indexed',
    );
    return '$_temp0';
  }

  @override
  String get exploreCatalogSubtitle =>
      'Explore thousands of games, trailers and community reviews.';

  @override
  String get exploreLocalLibraryTitle => 'Your library is here';

  @override
  String get exploreLocalLibraryBody =>
      'Favourites, wishlist and played games stay available without a connection.';

  @override
  String get exploreLocalGames => 'Your saved games';

  @override
  String get exploreNoLocalGames => 'No saved games yet';

  @override
  String get exploreNoLocalGamesHint =>
      'Games you save will appear here once the catalogue is connected.';

  @override
  String get exploreFirstRunTitle => 'Catalogue connection pending';

  @override
  String get exploreFirstRunBody =>
      'The game catalogue is not connected right now. Discovery will continue here once it is available; in the meantime, your library is ready to browse.';

  @override
  String get exploreFirstRunAction => 'Open my library';

  @override
  String get exploreLocalReady => 'Your saved games are available offline too.';

  @override
  String get exploreViewGame => 'Discover this game';

  @override
  String get sectionTrending => 'Trending now';

  @override
  String get sectionNewReleases => 'New releases';

  @override
  String get sectionUpcoming => 'Coming soon';

  @override
  String get sectionTopRated => 'Top rated';

  @override
  String get sectionMostAdded => 'Most wanted';

  @override
  String get sectionFreeToPlay => 'Free to play';

  @override
  String get sectionIndieGems => 'Indie gems';

  @override
  String get sectionMultiplayer => 'Best multiplayer';

  @override
  String get sectionStoryRich => 'Story rich';

  @override
  String get sectionMobile => 'Play on phone';

  @override
  String get sectionDeals => 'Where to buy';

  @override
  String get sectionNews => 'News';

  @override
  String get sectionSimilarGames => 'Games like this';

  @override
  String get sectionBecauseYouLiked => 'Because you liked';

  @override
  String get sectionForYou => 'For you';

  @override
  String get sectionRecentlyViewed => 'Recently viewed';

  @override
  String get sectionContinueBrowsing => 'Pick up where you left off';

  @override
  String get sectionPlatforms => 'Platforms';

  @override
  String get sectionGenres => 'Genres';

  @override
  String get sectionTags => 'Tags';

  @override
  String get sectionStores => 'Stores';

  @override
  String get sectionDevelopers => 'Developers';

  @override
  String get sectionPublishers => 'Publishers';

  @override
  String get sectionCollections => 'Collections';

  @override
  String get sectionAchievements => 'Achievements';

  @override
  String get sectionReviews => 'Reviews';

  @override
  String get sectionScreenshots => 'Screenshots';

  @override
  String get sectionVideos => 'Videos & trailers';

  @override
  String get sectionClips => 'Community clips';

  @override
  String get sectionFacts => 'Game facts';

  @override
  String get sectionMeta => 'More info';

  @override
  String get sectionAlternativeReleases => 'Alternative releases';

  @override
  String get sectionRelated => 'Related games';

  @override
  String get sectionGameSeries => 'Game series';

  @override
  String get sectionRedditPosts => 'Reddit posts';

  @override
  String get seeAll => 'See all';

  @override
  String get viewMore => 'Show more';

  @override
  String get viewLess => 'Show less';

  @override
  String get viewList => 'List view';

  @override
  String get viewGrid => 'Grid view';

  @override
  String get galleryZoomHint => 'Pinch with two fingers to zoom';

  @override
  String get retry => 'Try again';

  @override
  String get refresh => 'Refresh';

  @override
  String get cancel => 'Cancel';

  @override
  String get apply => 'Apply';

  @override
  String get clear => 'Clear';

  @override
  String get clearAll => 'Clear all';

  @override
  String get close => 'Close';

  @override
  String get save => 'Save';

  @override
  String get done => 'Done';

  @override
  String get share => 'Share';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied to clipboard';

  @override
  String get searchHint => 'Search games, platforms, genres…';

  @override
  String get filters => 'Filters';

  @override
  String get sort => 'Sort by';

  @override
  String results(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
      zero: 'No results',
    );
    return '$_temp0';
  }

  @override
  String get emptyTitle => 'Nothing here yet';

  @override
  String get emptySearch => 'No games matched your search';

  @override
  String get emptyFavorites => 'Your favourites are empty';

  @override
  String get emptyFavoritesHint => 'Tap the heart on any game to keep it here.';

  @override
  String get emptyWishlist => 'Your wishlist is empty';

  @override
  String get emptyWishlistHint =>
      'Bookmark games you like and find them here later.';

  @override
  String get emptyPlayed => 'No played games yet';

  @override
  String get emptyPlayedHint =>
      'Mark the games you finish to keep track of them.';

  @override
  String get emptyHistory => 'No history yet';

  @override
  String get emptyOffline => 'You are offline — showing cached results';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get errorNetwork =>
      'No internet connection. Check your connection and try again.';

  @override
  String get errorRateLimited =>
      'RAWG is limiting requests right now. Please wait a minute.';

  @override
  String get errorQuota =>
      'Daily data limit reached. The catalogue refreshes soon — your saved games still work.';

  @override
  String get errorTimeout => 'The request took too long.';

  @override
  String get errorNotFound => 'We could not find that.';

  @override
  String get errorAuth =>
      'The service key was rejected. Please contact support.';

  @override
  String get errorBackendMissing =>
      'The app is not connected to a data server yet.';

  @override
  String get errorBackendMissingHint =>
      'The catalogue will reload once the connection is available. Your saved games will keep working.';

  @override
  String get offlineMode => 'Offline';

  @override
  String get detailOverview => 'Overview';

  @override
  String get detailMedia => 'Media';

  @override
  String get detailCommunity => 'Community';

  @override
  String get detailWhereToPlay => 'Where to play';

  @override
  String get detailReleaseDate => 'Released';

  @override
  String detailUpcoming(String date) {
    return 'Expected $date';
  }

  @override
  String get detailTba => 'To be announced';

  @override
  String get detailPlaytime => 'Playtime';

  @override
  String detailPlaytimeValue(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String get detailPlatforms => 'Available on';

  @override
  String get detailRequirements => 'System requirements';

  @override
  String get detailRequirementMinimum => 'Minimum';

  @override
  String get detailRequirementRecommended => 'Recommended';

  @override
  String get detailRequirementNotes => 'Notes';

  @override
  String get detailGenres => 'Genres';

  @override
  String get detailTags => 'Tags';

  @override
  String get detailDevelopers => 'Developer';

  @override
  String get detailPublishers => 'Publisher';

  @override
  String get detailParentGame => 'Base game';

  @override
  String get detailDevTeam => 'Development team';

  @override
  String get detailRating => 'Rating';

  @override
  String detailVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count votes',
      one: '1 vote',
      zero: 'No votes',
    );
    return '$_temp0';
  }

  @override
  String get detailMetacritic => 'Metacritic';

  @override
  String get detailEsrb => 'Age rating';

  @override
  String get detailDescription => 'Description';

  @override
  String get detailNoDescription =>
      'RAWG has no description for this game yet.';

  @override
  String get detailSavedCopyTitle => 'Saved game details';

  @override
  String get detailSavedCopyBody =>
      'Live details could not be loaded right now. Showing the information saved on this device.';

  @override
  String detailAddedBy(int count) {
    return 'Added to $count libraries';
  }

  @override
  String detailClipLength(int count) {
    return 'Clips: $count';
  }

  @override
  String get detailStoreLinks => 'Buy';

  @override
  String get detailPriceLowest => 'Lowest price';

  @override
  String get detailPriceFree => 'Free';

  @override
  String get detailExternalLinks => 'Official links';

  @override
  String get detailReddit => 'Reddit';

  @override
  String get detailDiscord => 'Discord';

  @override
  String get detailTwitch => 'Twitch';

  @override
  String get detailYoutube => 'YouTube';

  @override
  String get detailWikipedia => 'Wikipedia';

  @override
  String get detailAwards => 'Awards';

  @override
  String detailAchievementCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count achievements',
      one: '1 achievement',
      zero: 'No achievements listed',
    );
    return '$_temp0';
  }

  @override
  String detailAchievementPercent(String percent) {
    return '$percent% of players';
  }

  @override
  String detailReviewBy(String name) {
    return 'by $name';
  }

  @override
  String detailReviewHelpful(int count) {
    return '$count helpful';
  }

  @override
  String get detailReadReview => 'Read review';

  @override
  String get detailOriginalNames => 'Also known as';

  @override
  String get detailBaseGame => 'Base game';

  @override
  String get detailDlc => 'Add-ons';

  @override
  String get detailVersions => 'Versions';

  @override
  String get detailSimilar => 'You may also like';

  @override
  String get detailOpenTrailer => 'Play trailer';

  @override
  String get detailNoTrailer => 'No trailer available';

  @override
  String get detailFullScreen => 'Full screen';

  @override
  String detailScreenshotOf(int index, int total) {
    return 'Screenshot $index of $total';
  }

  @override
  String get favAdd => 'Add to favourites';

  @override
  String get favRemove => 'Remove from favourites';

  @override
  String get favSaved => 'Saved to favourites';

  @override
  String get favRemoved => 'Removed from favourites';

  @override
  String get favTabAll => 'All';

  @override
  String get favTabWishlist => 'Wishlist';

  @override
  String get favTabPlayed => 'Played';

  @override
  String get favTabLiked => 'Loved';

  @override
  String get favMarkPlayed => 'Mark as played';

  @override
  String get favMarkWishlist => 'Add to wishlist';

  @override
  String get favMyRating => 'My rating';

  @override
  String favMyRatingSet(String value) {
    return 'You rated $value / 5';
  }

  @override
  String get favClearRating => 'Clear my rating';

  @override
  String get favNote => 'Personal note';

  @override
  String get favNoteHint => 'Write something only you will see';

  @override
  String get favNoteSaved => 'Note saved';

  @override
  String favCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games',
      one: '1 game',
    );
    return '$_temp0';
  }

  @override
  String get favSortAdded => 'Recently added';

  @override
  String get favSortTitle => 'Title A–Z';

  @override
  String get favSortRating => 'My rating';

  @override
  String get favSortRelease => 'Release date';

  @override
  String get filterSearchIn => 'Search within results';

  @override
  String get filterPlatforms => 'Platforms';

  @override
  String get reviewsAllPlatforms => 'All platforms';

  @override
  String get filterStores => 'Stores';

  @override
  String get filterGenres => 'Genres';

  @override
  String get filterTags => 'Tags';

  @override
  String get filterDevelopers => 'Developers';

  @override
  String get filterPublishers => 'Publishers';

  @override
  String get filterCreators => 'Creators & cast';

  @override
  String get filterEsrb => 'Age ratings';

  @override
  String get filterRatingRange => 'User rating';

  @override
  String get filterReleaseRange => 'Release years';

  @override
  String get filterPlaytime => 'Playtime';

  @override
  String get filterKeywords => 'Keywords';

  @override
  String get filterOnlyTba => 'Coming soon only';

  @override
  String get filterParentPlatforms => 'Platform families';

  @override
  String get filterHideMature => 'Hide mature games';

  @override
  String get filterMinVotes => 'Minimum votes';

  @override
  String get filterReset => 'Reset filters';

  @override
  String filterApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filters',
      one: '1 filter',
      zero: 'No filters',
    );
    return '$_temp0';
  }

  @override
  String get sortCreated => 'Recently added';

  @override
  String get sortRelease => 'Newest release';

  @override
  String get sortReleaseOldest => 'Oldest release';

  @override
  String get sortRating => 'Best rating';

  @override
  String get sortReviews => 'Most reviewed';

  @override
  String get sortNameAsc => 'Name A–Z';

  @override
  String get sortNameDesc => 'Name Z–A';

  @override
  String get sortAdded => 'Most added';

  @override
  String get sortPlaytime => 'Longest playtime';

  @override
  String get sortUpdated => 'Recently updated';

  @override
  String get sortMatches => 'Best match';

  @override
  String get sortSeeds => 'Most popular';

  @override
  String get browsePlatformsTitle => 'Browse by platform';

  @override
  String get browseFamiliesTitle => 'Browse by family';

  @override
  String get browseGenresTitle => 'Browse by genre';

  @override
  String get browseTagsTitle => 'Browse by tag';

  @override
  String get browseStoresTitle => 'Browse by store';

  @override
  String get browsePeopleTitle => 'Developers & publishers';

  @override
  String get browseCreatorsTitle => 'Creators & cast';

  @override
  String get browseFeatured => 'Featured';

  @override
  String get browseAZ => 'A–Z';

  @override
  String browseGameCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games',
      one: '1 game',
      zero: 'No games',
    );
    return '$_temp0';
  }

  @override
  String get browseAbout => 'About';

  @override
  String get browseFounded => 'Founded';

  @override
  String get browseWebsite => 'Website';

  @override
  String get browseParentPlatform => 'Family';

  @override
  String get searchRecent => 'Recent searches';

  @override
  String get searchSuggestions => 'Suggestions';

  @override
  String get searchClearHistory => 'Clear history';

  @override
  String searchNoResults(String term) {
    return 'No matches for “$term”';
  }

  @override
  String get searchTryThese => 'Try one of these';

  @override
  String get searchGames => 'Games';

  @override
  String get searchStores => 'Stores';

  @override
  String get searchDevelopers => 'Developers';

  @override
  String get searchPlatforms => 'Platforms';

  @override
  String get searchTags => 'Tags';

  @override
  String get searchTypeToStart => 'Type at least two letters';

  @override
  String get searchOfflineHint =>
      'Without a catalogue connection, search only covers saved games.';

  @override
  String get searchOfflineEmpty => 'No saved games match this search';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageTr => 'Türkçe';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsData => 'Data & privacy';

  @override
  String get settingsCache => 'Cache storage';

  @override
  String get settingsExportLibrary => 'Export library';

  @override
  String get settingsExportLibraryHint =>
      'Save favourites, ratings, notes and history as a JSON backup.';

  @override
  String get settingsImportLibrary => 'Import library';

  @override
  String get settingsImportLibraryHint =>
      'Merge a previously exported OyunRadar backup.';

  @override
  String get settingsImport => 'Import';

  @override
  String get settingsImportConfirmBody =>
      'Games, ratings, notes and history from the file will be merged into your current library. Nothing is deleted.';

  @override
  String get settingsImportInvalid =>
      'That file is not a valid OyunRadar backup.';

  @override
  String get settingsDataExported => 'Library exported';

  @override
  String get settingsDataImported => 'Library backup imported';

  @override
  String get settingsClearCache => 'Clear cache';

  @override
  String get settingsCacheCleared => 'Cache cleared';

  @override
  String get settingsLibraryCleared => 'Library cleared';

  @override
  String get settingsImageQuality => 'Image quality';

  @override
  String get settingsQualityAuto => 'Auto (saves data)';

  @override
  String get settingsQualityHigh => 'High';

  @override
  String get settingsRestrictData => 'Low-data mode';

  @override
  String get settingsRestrictDataHint =>
      'Smaller images and fewer background refreshes.';

  @override
  String get settingsAds => 'Ads';

  @override
  String get settingsAdsPolicy => 'How we show ads';

  @override
  String get settingsAdsPolicyBody =>
      'OyunRadar is free because it shows non-intrusive ads: a small banner in lists and occasional full-screen ads when you leave a game page. Ads never block content and are chosen to be appropriate for all ages.';

  @override
  String get settingsAdPrivacyOptions => 'Ad privacy options';

  @override
  String get settingsNotifications => 'Reminders';

  @override
  String get settingsComingSoonAlerts => 'Notify about my wishlist releases';

  @override
  String get settingsComingSoonAlertsHint =>
      'Turns on a local reminder when a wishlisted game gets close to release.';

  @override
  String get settingsHideMature => 'Hide mature games';

  @override
  String get settingsHideMatureHint =>
      'Hides games rated Mature or Adults Only from catalogue lists when the store provides a rating.';

  @override
  String get settingsNotificationsDenied =>
      'Notifications are off for OyunRadar. Enable them in Android settings to get release reminders.';

  @override
  String get reminderNotificationBody => 'A game on your wishlist is out now.';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsCredits => 'Data by RAWG.io';

  @override
  String get settingsPrivacy => 'Privacy policy';

  @override
  String get settingsTerms => 'Terms of use';

  @override
  String get settingsSupport => 'Contact support';

  @override
  String get settingsRate => 'Rate OyunRadar';

  @override
  String get settingsShareApp => 'Share the app';

  @override
  String get settingsLegalNote =>
      'Game data, images and trailers are provided by RAWG.io. OyunRadar is an independent client and is not affiliated with any game publisher.';

  @override
  String get adLabel => 'Advertisement';

  @override
  String get wrappedMenu => 'Yearly recap';

  @override
  String wrappedTitle(int year) {
    return 'Your $year recap';
  }

  @override
  String get wrappedSubtitle => 'Stats from your on-device library';

  @override
  String get wrappedShare => 'Share recap';

  @override
  String get wrappedEmptyTitle => 'Nothing here yet';

  @override
  String get wrappedEmptyHint =>
      'Games you save to your library this year will show up in your recap.';

  @override
  String get wrappedStatAdded => 'Added';

  @override
  String get wrappedStatPlayed => 'Played';

  @override
  String get wrappedStatWishlist => 'Wishlist';

  @override
  String get wrappedStatRated => 'Rated';

  @override
  String get wrappedAvgLength => 'Avg. game length';

  @override
  String wrappedHours(String hours) {
    return '$hours h';
  }

  @override
  String get wrappedTopGenres => 'Top genres';

  @override
  String get wrappedTopPlatforms => 'Top platforms';

  @override
  String get wrappedFavorite => 'Your highest rated';

  @override
  String get wrappedCritical => 'Highest rated';

  @override
  String wrappedShareHeading(int year) {
    return 'My $year OyunRadar recap';
  }

  @override
  String get commonError => 'Error';

  @override
  String get loading => 'Loading…';

  @override
  String get loadingMore => 'Loading more…';

  @override
  String get endOfList => 'That\'s everything we have';

  @override
  String pageOf(int page) {
    return 'Page $page';
  }

  @override
  String get networkBanner => 'You are offline. Cached data may be outdated.';

  @override
  String get updateAvailable => 'A new version is available';

  @override
  String get dismiss => 'Dismiss';
}
