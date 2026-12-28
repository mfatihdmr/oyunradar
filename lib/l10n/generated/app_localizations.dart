import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// Application name shown in the launcher and app bars
  ///
  /// In en, this message translates to:
  /// **'OyunRadar'**
  String get appTitle;

  /// No description provided for @navExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get navExplore;

  /// No description provided for @navSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// No description provided for @navBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse'**
  String get navBrowse;

  /// No description provided for @navLibrary.
  ///
  /// In en, this message translates to:
  /// **'My Library'**
  String get navLibrary;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @exploreHero.
  ///
  /// In en, this message translates to:
  /// **'Find your next game'**
  String get exploreHero;

  /// No description provided for @exploreHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No games indexed} other{{count} games, trailers, reviews and more}}'**
  String exploreHeroSubtitle(int count);

  /// No description provided for @exploreCatalogSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Explore thousands of games, trailers and community reviews.'**
  String get exploreCatalogSubtitle;

  /// No description provided for @exploreLocalLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Your library is here'**
  String get exploreLocalLibraryTitle;

  /// No description provided for @exploreLocalLibraryBody.
  ///
  /// In en, this message translates to:
  /// **'Favourites, wishlist and played games stay available without a connection.'**
  String get exploreLocalLibraryBody;

  /// No description provided for @exploreLocalGames.
  ///
  /// In en, this message translates to:
  /// **'Your saved games'**
  String get exploreLocalGames;

  /// No description provided for @exploreNoLocalGames.
  ///
  /// In en, this message translates to:
  /// **'No saved games yet'**
  String get exploreNoLocalGames;

  /// No description provided for @exploreNoLocalGamesHint.
  ///
  /// In en, this message translates to:
  /// **'Games you save will appear here once the catalogue is connected.'**
  String get exploreNoLocalGamesHint;

  /// No description provided for @exploreFirstRunTitle.
  ///
  /// In en, this message translates to:
  /// **'Catalogue connection pending'**
  String get exploreFirstRunTitle;

  /// No description provided for @exploreFirstRunBody.
  ///
  /// In en, this message translates to:
  /// **'The game catalogue is not connected right now. Discovery will continue here once it is available; in the meantime, your library is ready to browse.'**
  String get exploreFirstRunBody;

  /// No description provided for @exploreFirstRunAction.
  ///
  /// In en, this message translates to:
  /// **'Open my library'**
  String get exploreFirstRunAction;

  /// No description provided for @exploreLocalReady.
  ///
  /// In en, this message translates to:
  /// **'Your saved games are available offline too.'**
  String get exploreLocalReady;

  /// No description provided for @exploreViewGame.
  ///
  /// In en, this message translates to:
  /// **'Discover this game'**
  String get exploreViewGame;

  /// No description provided for @sectionTrending.
  ///
  /// In en, this message translates to:
  /// **'Trending now'**
  String get sectionTrending;

  /// No description provided for @sectionNewReleases.
  ///
  /// In en, this message translates to:
  /// **'New releases'**
  String get sectionNewReleases;

  /// No description provided for @sectionUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get sectionUpcoming;

  /// No description provided for @sectionTopRated.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get sectionTopRated;

  /// No description provided for @sectionMostAdded.
  ///
  /// In en, this message translates to:
  /// **'Most wanted'**
  String get sectionMostAdded;

  /// No description provided for @sectionFreeToPlay.
  ///
  /// In en, this message translates to:
  /// **'Free to play'**
  String get sectionFreeToPlay;

  /// No description provided for @sectionIndieGems.
  ///
  /// In en, this message translates to:
  /// **'Indie gems'**
  String get sectionIndieGems;

  /// No description provided for @sectionMultiplayer.
  ///
  /// In en, this message translates to:
  /// **'Best multiplayer'**
  String get sectionMultiplayer;

  /// No description provided for @sectionStoryRich.
  ///
  /// In en, this message translates to:
  /// **'Story rich'**
  String get sectionStoryRich;

  /// No description provided for @sectionMobile.
  ///
  /// In en, this message translates to:
  /// **'Play on phone'**
  String get sectionMobile;

  /// No description provided for @sectionDeals.
  ///
  /// In en, this message translates to:
  /// **'Where to buy'**
  String get sectionDeals;

  /// No description provided for @sectionNews.
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get sectionNews;

  /// No description provided for @sectionSimilarGames.
  ///
  /// In en, this message translates to:
  /// **'Games like this'**
  String get sectionSimilarGames;

  /// No description provided for @sectionBecauseYouLiked.
  ///
  /// In en, this message translates to:
  /// **'Because you liked'**
  String get sectionBecauseYouLiked;

  /// No description provided for @sectionForYou.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get sectionForYou;

  /// No description provided for @sectionRecentlyViewed.
  ///
  /// In en, this message translates to:
  /// **'Recently viewed'**
  String get sectionRecentlyViewed;

  /// No description provided for @sectionContinueBrowsing.
  ///
  /// In en, this message translates to:
  /// **'Pick up where you left off'**
  String get sectionContinueBrowsing;

  /// No description provided for @sectionPlatforms.
  ///
  /// In en, this message translates to:
  /// **'Platforms'**
  String get sectionPlatforms;

  /// No description provided for @sectionGenres.
  ///
  /// In en, this message translates to:
  /// **'Genres'**
  String get sectionGenres;

  /// No description provided for @sectionTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get sectionTags;

  /// No description provided for @sectionStores.
  ///
  /// In en, this message translates to:
  /// **'Stores'**
  String get sectionStores;

  /// No description provided for @sectionDevelopers.
  ///
  /// In en, this message translates to:
  /// **'Developers'**
  String get sectionDevelopers;

  /// No description provided for @sectionPublishers.
  ///
  /// In en, this message translates to:
  /// **'Publishers'**
  String get sectionPublishers;

  /// No description provided for @sectionCollections.
  ///
  /// In en, this message translates to:
  /// **'Collections'**
  String get sectionCollections;

  /// No description provided for @sectionAchievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get sectionAchievements;

  /// No description provided for @sectionReviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get sectionReviews;

  /// No description provided for @sectionScreenshots.
  ///
  /// In en, this message translates to:
  /// **'Screenshots'**
  String get sectionScreenshots;

  /// No description provided for @sectionVideos.
  ///
  /// In en, this message translates to:
  /// **'Videos & trailers'**
  String get sectionVideos;

  /// No description provided for @sectionClips.
  ///
  /// In en, this message translates to:
  /// **'Community clips'**
  String get sectionClips;

  /// No description provided for @sectionFacts.
  ///
  /// In en, this message translates to:
  /// **'Game facts'**
  String get sectionFacts;

  /// No description provided for @sectionMeta.
  ///
  /// In en, this message translates to:
  /// **'More info'**
  String get sectionMeta;

  /// No description provided for @sectionAlternativeReleases.
  ///
  /// In en, this message translates to:
  /// **'Alternative releases'**
  String get sectionAlternativeReleases;

  /// No description provided for @sectionRelated.
  ///
  /// In en, this message translates to:
  /// **'Related games'**
  String get sectionRelated;

  /// No description provided for @sectionGameSeries.
  ///
  /// In en, this message translates to:
  /// **'Game series'**
  String get sectionGameSeries;

  /// No description provided for @sectionRedditPosts.
  ///
  /// In en, this message translates to:
  /// **'Reddit posts'**
  String get sectionRedditPosts;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @viewMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get viewMore;

  /// No description provided for @viewLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get viewLess;

  /// No description provided for @viewList.
  ///
  /// In en, this message translates to:
  /// **'List view'**
  String get viewList;

  /// No description provided for @viewGrid.
  ///
  /// In en, this message translates to:
  /// **'Grid view'**
  String get viewGrid;

  /// No description provided for @galleryZoomHint.
  ///
  /// In en, this message translates to:
  /// **'Pinch with two fingers to zoom'**
  String get galleryZoomHint;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAll;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copied;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search games, platforms, genres…'**
  String get searchHint;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sort;

  /// No description provided for @results.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No results} one{1 result} other{{count} results}}'**
  String results(int count);

  /// No description provided for @emptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get emptyTitle;

  /// No description provided for @emptySearch.
  ///
  /// In en, this message translates to:
  /// **'No games matched your search'**
  String get emptySearch;

  /// No description provided for @emptyFavorites.
  ///
  /// In en, this message translates to:
  /// **'Your favourites are empty'**
  String get emptyFavorites;

  /// No description provided for @emptyFavoritesHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on any game to keep it here.'**
  String get emptyFavoritesHint;

  /// No description provided for @emptyWishlist.
  ///
  /// In en, this message translates to:
  /// **'Your wishlist is empty'**
  String get emptyWishlist;

  /// No description provided for @emptyWishlistHint.
  ///
  /// In en, this message translates to:
  /// **'Bookmark games you like and find them here later.'**
  String get emptyWishlistHint;

  /// No description provided for @emptyPlayed.
  ///
  /// In en, this message translates to:
  /// **'No played games yet'**
  String get emptyPlayed;

  /// No description provided for @emptyPlayedHint.
  ///
  /// In en, this message translates to:
  /// **'Mark the games you finish to keep track of them.'**
  String get emptyPlayedHint;

  /// No description provided for @emptyHistory.
  ///
  /// In en, this message translates to:
  /// **'No history yet'**
  String get emptyHistory;

  /// No description provided for @emptyOffline.
  ///
  /// In en, this message translates to:
  /// **'You are offline — showing cached results'**
  String get emptyOffline;

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorTitle;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your connection and try again.'**
  String get errorNetwork;

  /// No description provided for @errorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'RAWG is limiting requests right now. Please wait a minute.'**
  String get errorRateLimited;

  /// No description provided for @errorQuota.
  ///
  /// In en, this message translates to:
  /// **'Daily data limit reached. The catalogue refreshes soon — your saved games still work.'**
  String get errorQuota;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The request took too long.'**
  String get errorTimeout;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'We could not find that.'**
  String get errorNotFound;

  /// No description provided for @errorAuth.
  ///
  /// In en, this message translates to:
  /// **'The service key was rejected. Please contact support.'**
  String get errorAuth;

  /// No description provided for @errorBackendMissing.
  ///
  /// In en, this message translates to:
  /// **'The app is not connected to a data server yet.'**
  String get errorBackendMissing;

  /// No description provided for @errorBackendMissingHint.
  ///
  /// In en, this message translates to:
  /// **'The catalogue will reload once the connection is available. Your saved games will keep working.'**
  String get errorBackendMissingHint;

  /// No description provided for @offlineMode.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offlineMode;

  /// No description provided for @detailOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get detailOverview;

  /// No description provided for @detailMedia.
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get detailMedia;

  /// No description provided for @detailCommunity.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get detailCommunity;

  /// No description provided for @detailWhereToPlay.
  ///
  /// In en, this message translates to:
  /// **'Where to play'**
  String get detailWhereToPlay;

  /// No description provided for @detailReleaseDate.
  ///
  /// In en, this message translates to:
  /// **'Released'**
  String get detailReleaseDate;

  /// No description provided for @detailUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Expected {date}'**
  String detailUpcoming(String date);

  /// No description provided for @detailTba.
  ///
  /// In en, this message translates to:
  /// **'To be announced'**
  String get detailTba;

  /// No description provided for @detailPlaytime.
  ///
  /// In en, this message translates to:
  /// **'Playtime'**
  String get detailPlaytime;

  /// No description provided for @detailPlaytimeValue.
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, one{1 hour} other{{hours} hours}}'**
  String detailPlaytimeValue(int hours);

  /// No description provided for @detailPlatforms.
  ///
  /// In en, this message translates to:
  /// **'Available on'**
  String get detailPlatforms;

  /// No description provided for @detailRequirements.
  ///
  /// In en, this message translates to:
  /// **'System requirements'**
  String get detailRequirements;

  /// No description provided for @detailRequirementMinimum.
  ///
  /// In en, this message translates to:
  /// **'Minimum'**
  String get detailRequirementMinimum;

  /// No description provided for @detailRequirementRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get detailRequirementRecommended;

  /// No description provided for @detailRequirementNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get detailRequirementNotes;

  /// No description provided for @detailGenres.
  ///
  /// In en, this message translates to:
  /// **'Genres'**
  String get detailGenres;

  /// No description provided for @detailTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get detailTags;

  /// No description provided for @detailDevelopers.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get detailDevelopers;

  /// No description provided for @detailPublishers.
  ///
  /// In en, this message translates to:
  /// **'Publisher'**
  String get detailPublishers;

  /// No description provided for @detailParentGame.
  ///
  /// In en, this message translates to:
  /// **'Base game'**
  String get detailParentGame;

  /// No description provided for @detailDevTeam.
  ///
  /// In en, this message translates to:
  /// **'Development team'**
  String get detailDevTeam;

  /// No description provided for @detailRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get detailRating;

  /// No description provided for @detailVotes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No votes} one{1 vote} other{{count} votes}}'**
  String detailVotes(int count);

  /// No description provided for @detailMetacritic.
  ///
  /// In en, this message translates to:
  /// **'Metacritic'**
  String get detailMetacritic;

  /// No description provided for @detailEsrb.
  ///
  /// In en, this message translates to:
  /// **'Age rating'**
  String get detailEsrb;

  /// No description provided for @detailDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get detailDescription;

  /// No description provided for @detailNoDescription.
  ///
  /// In en, this message translates to:
  /// **'RAWG has no description for this game yet.'**
  String get detailNoDescription;

  /// No description provided for @detailSavedCopyTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved game details'**
  String get detailSavedCopyTitle;

  /// No description provided for @detailSavedCopyBody.
  ///
  /// In en, this message translates to:
  /// **'Live details could not be loaded right now. Showing the information saved on this device.'**
  String get detailSavedCopyBody;

  /// No description provided for @detailAddedBy.
  ///
  /// In en, this message translates to:
  /// **'Added to {count} libraries'**
  String detailAddedBy(int count);

  /// No description provided for @detailClipLength.
  ///
  /// In en, this message translates to:
  /// **'Clips: {count}'**
  String detailClipLength(int count);

  /// No description provided for @detailStoreLinks.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get detailStoreLinks;

  /// No description provided for @detailPriceLowest.
  ///
  /// In en, this message translates to:
  /// **'Lowest price'**
  String get detailPriceLowest;

  /// No description provided for @detailPriceFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get detailPriceFree;

  /// No description provided for @detailExternalLinks.
  ///
  /// In en, this message translates to:
  /// **'Official links'**
  String get detailExternalLinks;

  /// No description provided for @detailReddit.
  ///
  /// In en, this message translates to:
  /// **'Reddit'**
  String get detailReddit;

  /// No description provided for @detailDiscord.
  ///
  /// In en, this message translates to:
  /// **'Discord'**
  String get detailDiscord;

  /// No description provided for @detailTwitch.
  ///
  /// In en, this message translates to:
  /// **'Twitch'**
  String get detailTwitch;

  /// No description provided for @detailYoutube.
  ///
  /// In en, this message translates to:
  /// **'YouTube'**
  String get detailYoutube;

  /// No description provided for @detailWikipedia.
  ///
  /// In en, this message translates to:
  /// **'Wikipedia'**
  String get detailWikipedia;

  /// No description provided for @detailAwards.
  ///
  /// In en, this message translates to:
  /// **'Awards'**
  String get detailAwards;

  /// No description provided for @detailAchievementCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No achievements listed} one{1 achievement} other{{count} achievements}}'**
  String detailAchievementCount(int count);

  /// No description provided for @detailAchievementPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of players'**
  String detailAchievementPercent(String percent);

  /// No description provided for @detailReviewBy.
  ///
  /// In en, this message translates to:
  /// **'by {name}'**
  String detailReviewBy(String name);

  /// No description provided for @detailReviewHelpful.
  ///
  /// In en, this message translates to:
  /// **'{count} helpful'**
  String detailReviewHelpful(int count);

  /// No description provided for @detailReadReview.
  ///
  /// In en, this message translates to:
  /// **'Read review'**
  String get detailReadReview;

  /// No description provided for @detailOriginalNames.
  ///
  /// In en, this message translates to:
  /// **'Also known as'**
  String get detailOriginalNames;

  /// No description provided for @detailBaseGame.
  ///
  /// In en, this message translates to:
  /// **'Base game'**
  String get detailBaseGame;

  /// No description provided for @detailDlc.
  ///
  /// In en, this message translates to:
  /// **'Add-ons'**
  String get detailDlc;

  /// No description provided for @detailVersions.
  ///
  /// In en, this message translates to:
  /// **'Versions'**
  String get detailVersions;

  /// No description provided for @detailSimilar.
  ///
  /// In en, this message translates to:
  /// **'You may also like'**
  String get detailSimilar;

  /// No description provided for @detailOpenTrailer.
  ///
  /// In en, this message translates to:
  /// **'Play trailer'**
  String get detailOpenTrailer;

  /// No description provided for @detailNoTrailer.
  ///
  /// In en, this message translates to:
  /// **'No trailer available'**
  String get detailNoTrailer;

  /// No description provided for @detailFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get detailFullScreen;

  /// No description provided for @detailScreenshotOf.
  ///
  /// In en, this message translates to:
  /// **'Screenshot {index} of {total}'**
  String detailScreenshotOf(int index, int total);

  /// No description provided for @favAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to favourites'**
  String get favAdd;

  /// No description provided for @favRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from favourites'**
  String get favRemove;

  /// No description provided for @favSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to favourites'**
  String get favSaved;

  /// No description provided for @favRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed from favourites'**
  String get favRemoved;

  /// No description provided for @favTabAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get favTabAll;

  /// No description provided for @favTabWishlist.
  ///
  /// In en, this message translates to:
  /// **'Wishlist'**
  String get favTabWishlist;

  /// No description provided for @favTabPlayed.
  ///
  /// In en, this message translates to:
  /// **'Played'**
  String get favTabPlayed;

  /// No description provided for @favTabLiked.
  ///
  /// In en, this message translates to:
  /// **'Loved'**
  String get favTabLiked;

  /// No description provided for @favMarkPlayed.
  ///
  /// In en, this message translates to:
  /// **'Mark as played'**
  String get favMarkPlayed;

  /// No description provided for @favMarkWishlist.
  ///
  /// In en, this message translates to:
  /// **'Add to wishlist'**
  String get favMarkWishlist;

  /// No description provided for @favMyRating.
  ///
  /// In en, this message translates to:
  /// **'My rating'**
  String get favMyRating;

  /// No description provided for @favMyRatingSet.
  ///
  /// In en, this message translates to:
  /// **'You rated {value} / 5'**
  String favMyRatingSet(String value);

  /// No description provided for @favClearRating.
  ///
  /// In en, this message translates to:
  /// **'Clear my rating'**
  String get favClearRating;

  /// No description provided for @favNote.
  ///
  /// In en, this message translates to:
  /// **'Personal note'**
  String get favNote;

  /// No description provided for @favNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Write something only you will see'**
  String get favNoteHint;

  /// No description provided for @favNoteSaved.
  ///
  /// In en, this message translates to:
  /// **'Note saved'**
  String get favNoteSaved;

  /// No description provided for @favCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 game} other{{count} games}}'**
  String favCount(int count);

  /// No description provided for @favSortAdded.
  ///
  /// In en, this message translates to:
  /// **'Recently added'**
  String get favSortAdded;

  /// No description provided for @favSortTitle.
  ///
  /// In en, this message translates to:
  /// **'Title A–Z'**
  String get favSortTitle;

  /// No description provided for @favSortRating.
  ///
  /// In en, this message translates to:
  /// **'My rating'**
  String get favSortRating;

  /// No description provided for @favSortRelease.
  ///
  /// In en, this message translates to:
  /// **'Release date'**
  String get favSortRelease;

  /// No description provided for @filterSearchIn.
  ///
  /// In en, this message translates to:
  /// **'Search within results'**
  String get filterSearchIn;

  /// No description provided for @filterPlatforms.
  ///
  /// In en, this message translates to:
  /// **'Platforms'**
  String get filterPlatforms;

  /// No description provided for @reviewsAllPlatforms.
  ///
  /// In en, this message translates to:
  /// **'All platforms'**
  String get reviewsAllPlatforms;

  /// No description provided for @filterStores.
  ///
  /// In en, this message translates to:
  /// **'Stores'**
  String get filterStores;

  /// No description provided for @filterGenres.
  ///
  /// In en, this message translates to:
  /// **'Genres'**
  String get filterGenres;

  /// No description provided for @filterTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get filterTags;

  /// No description provided for @filterDevelopers.
  ///
  /// In en, this message translates to:
  /// **'Developers'**
  String get filterDevelopers;

  /// No description provided for @filterPublishers.
  ///
  /// In en, this message translates to:
  /// **'Publishers'**
  String get filterPublishers;

  /// No description provided for @filterCreators.
  ///
  /// In en, this message translates to:
  /// **'Creators & cast'**
  String get filterCreators;

  /// No description provided for @filterEsrb.
  ///
  /// In en, this message translates to:
  /// **'Age ratings'**
  String get filterEsrb;

  /// No description provided for @filterRatingRange.
  ///
  /// In en, this message translates to:
  /// **'User rating'**
  String get filterRatingRange;

  /// No description provided for @filterReleaseRange.
  ///
  /// In en, this message translates to:
  /// **'Release years'**
  String get filterReleaseRange;

  /// No description provided for @filterPlaytime.
  ///
  /// In en, this message translates to:
  /// **'Playtime'**
  String get filterPlaytime;

  /// No description provided for @filterKeywords.
  ///
  /// In en, this message translates to:
  /// **'Keywords'**
  String get filterKeywords;

  /// No description provided for @filterOnlyTba.
  ///
  /// In en, this message translates to:
  /// **'Coming soon only'**
  String get filterOnlyTba;

  /// No description provided for @filterParentPlatforms.
  ///
  /// In en, this message translates to:
  /// **'Platform families'**
  String get filterParentPlatforms;

  /// No description provided for @filterHideMature.
  ///
  /// In en, this message translates to:
  /// **'Hide mature games'**
  String get filterHideMature;

  /// No description provided for @filterMinVotes.
  ///
  /// In en, this message translates to:
  /// **'Minimum votes'**
  String get filterMinVotes;

  /// No description provided for @filterReset.
  ///
  /// In en, this message translates to:
  /// **'Reset filters'**
  String get filterReset;

  /// No description provided for @filterApplied.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No filters} one{1 filter} other{{count} filters}}'**
  String filterApplied(int count);

  /// No description provided for @sortCreated.
  ///
  /// In en, this message translates to:
  /// **'Recently added'**
  String get sortCreated;

  /// No description provided for @sortRelease.
  ///
  /// In en, this message translates to:
  /// **'Newest release'**
  String get sortRelease;

  /// No description provided for @sortReleaseOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest release'**
  String get sortReleaseOldest;

  /// No description provided for @sortRating.
  ///
  /// In en, this message translates to:
  /// **'Best rating'**
  String get sortRating;

  /// No description provided for @sortReviews.
  ///
  /// In en, this message translates to:
  /// **'Most reviewed'**
  String get sortReviews;

  /// No description provided for @sortNameAsc.
  ///
  /// In en, this message translates to:
  /// **'Name A–Z'**
  String get sortNameAsc;

  /// No description provided for @sortNameDesc.
  ///
  /// In en, this message translates to:
  /// **'Name Z–A'**
  String get sortNameDesc;

  /// No description provided for @sortAdded.
  ///
  /// In en, this message translates to:
  /// **'Most added'**
  String get sortAdded;

  /// No description provided for @sortPlaytime.
  ///
  /// In en, this message translates to:
  /// **'Longest playtime'**
  String get sortPlaytime;

  /// No description provided for @sortUpdated.
  ///
  /// In en, this message translates to:
  /// **'Recently updated'**
  String get sortUpdated;

  /// No description provided for @sortMatches.
  ///
  /// In en, this message translates to:
  /// **'Best match'**
  String get sortMatches;

  /// No description provided for @sortSeeds.
  ///
  /// In en, this message translates to:
  /// **'Most popular'**
  String get sortSeeds;

  /// No description provided for @browsePlatformsTitle.
  ///
  /// In en, this message translates to:
  /// **'Browse by platform'**
  String get browsePlatformsTitle;

  /// No description provided for @browseFamiliesTitle.
  ///
  /// In en, this message translates to:
  /// **'Browse by family'**
  String get browseFamiliesTitle;

  /// No description provided for @browseGenresTitle.
  ///
  /// In en, this message translates to:
  /// **'Browse by genre'**
  String get browseGenresTitle;

  /// No description provided for @browseTagsTitle.
  ///
  /// In en, this message translates to:
  /// **'Browse by tag'**
  String get browseTagsTitle;

  /// No description provided for @browseStoresTitle.
  ///
  /// In en, this message translates to:
  /// **'Browse by store'**
  String get browseStoresTitle;

  /// No description provided for @browsePeopleTitle.
  ///
  /// In en, this message translates to:
  /// **'Developers & publishers'**
  String get browsePeopleTitle;

  /// No description provided for @browseCreatorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Creators & cast'**
  String get browseCreatorsTitle;

  /// No description provided for @browseFeatured.
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get browseFeatured;

  /// No description provided for @browseAZ.
  ///
  /// In en, this message translates to:
  /// **'A–Z'**
  String get browseAZ;

  /// No description provided for @browseGameCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No games} one{1 game} other{{count} games}}'**
  String browseGameCount(int count);

  /// No description provided for @browseAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get browseAbout;

  /// No description provided for @browseFounded.
  ///
  /// In en, this message translates to:
  /// **'Founded'**
  String get browseFounded;

  /// No description provided for @browseWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get browseWebsite;

  /// No description provided for @browseParentPlatform.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get browseParentPlatform;

  /// No description provided for @searchRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get searchRecent;

  /// No description provided for @searchSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get searchSuggestions;

  /// No description provided for @searchClearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get searchClearHistory;

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matches for “{term}”'**
  String searchNoResults(String term);

  /// No description provided for @searchTryThese.
  ///
  /// In en, this message translates to:
  /// **'Try one of these'**
  String get searchTryThese;

  /// No description provided for @searchGames.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get searchGames;

  /// No description provided for @searchStores.
  ///
  /// In en, this message translates to:
  /// **'Stores'**
  String get searchStores;

  /// No description provided for @searchDevelopers.
  ///
  /// In en, this message translates to:
  /// **'Developers'**
  String get searchDevelopers;

  /// No description provided for @searchPlatforms.
  ///
  /// In en, this message translates to:
  /// **'Platforms'**
  String get searchPlatforms;

  /// No description provided for @searchTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get searchTags;

  /// No description provided for @searchTypeToStart.
  ///
  /// In en, this message translates to:
  /// **'Type at least two letters'**
  String get searchTypeToStart;

  /// No description provided for @searchOfflineHint.
  ///
  /// In en, this message translates to:
  /// **'Without a catalogue connection, search only covers saved games.'**
  String get searchOfflineHint;

  /// No description provided for @searchOfflineEmpty.
  ///
  /// In en, this message translates to:
  /// **'No saved games match this search'**
  String get searchOfflineEmpty;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageTr.
  ///
  /// In en, this message translates to:
  /// **'Türkçe'**
  String get settingsLanguageTr;

  /// No description provided for @settingsLanguageEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEn;

  /// No description provided for @settingsData.
  ///
  /// In en, this message translates to:
  /// **'Data & privacy'**
  String get settingsData;

  /// No description provided for @settingsCache.
  ///
  /// In en, this message translates to:
  /// **'Cache storage'**
  String get settingsCache;

  /// No description provided for @settingsExportLibrary.
  ///
  /// In en, this message translates to:
  /// **'Export library'**
  String get settingsExportLibrary;

  /// No description provided for @settingsExportLibraryHint.
  ///
  /// In en, this message translates to:
  /// **'Save favourites, ratings, notes and history as a JSON backup.'**
  String get settingsExportLibraryHint;

  /// No description provided for @settingsImportLibrary.
  ///
  /// In en, this message translates to:
  /// **'Import library'**
  String get settingsImportLibrary;

  /// No description provided for @settingsImportLibraryHint.
  ///
  /// In en, this message translates to:
  /// **'Merge a previously exported OyunRadar backup.'**
  String get settingsImportLibraryHint;

  /// No description provided for @settingsImport.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get settingsImport;

  /// No description provided for @settingsImportConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Games, ratings, notes and history from the file will be merged into your current library. Nothing is deleted.'**
  String get settingsImportConfirmBody;

  /// No description provided for @settingsImportInvalid.
  ///
  /// In en, this message translates to:
  /// **'That file is not a valid OyunRadar backup.'**
  String get settingsImportInvalid;

  /// No description provided for @settingsDataExported.
  ///
  /// In en, this message translates to:
  /// **'Library exported'**
  String get settingsDataExported;

  /// No description provided for @settingsDataImported.
  ///
  /// In en, this message translates to:
  /// **'Library backup imported'**
  String get settingsDataImported;

  /// No description provided for @settingsClearCache.
  ///
  /// In en, this message translates to:
  /// **'Clear cache'**
  String get settingsClearCache;

  /// No description provided for @settingsCacheCleared.
  ///
  /// In en, this message translates to:
  /// **'Cache cleared'**
  String get settingsCacheCleared;

  /// No description provided for @settingsLibraryCleared.
  ///
  /// In en, this message translates to:
  /// **'Library cleared'**
  String get settingsLibraryCleared;

  /// No description provided for @settingsImageQuality.
  ///
  /// In en, this message translates to:
  /// **'Image quality'**
  String get settingsImageQuality;

  /// No description provided for @settingsQualityAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto (saves data)'**
  String get settingsQualityAuto;

  /// No description provided for @settingsQualityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get settingsQualityHigh;

  /// No description provided for @settingsRestrictData.
  ///
  /// In en, this message translates to:
  /// **'Low-data mode'**
  String get settingsRestrictData;

  /// No description provided for @settingsRestrictDataHint.
  ///
  /// In en, this message translates to:
  /// **'Smaller images and fewer background refreshes.'**
  String get settingsRestrictDataHint;

  /// No description provided for @settingsAds.
  ///
  /// In en, this message translates to:
  /// **'Ads'**
  String get settingsAds;

  /// No description provided for @settingsAdsPolicy.
  ///
  /// In en, this message translates to:
  /// **'How we show ads'**
  String get settingsAdsPolicy;

  /// No description provided for @settingsAdsPolicyBody.
  ///
  /// In en, this message translates to:
  /// **'OyunRadar is free because it shows non-intrusive ads: a small banner in lists and occasional full-screen ads when you leave a game page. Ads never block content and are chosen to be appropriate for all ages.'**
  String get settingsAdsPolicyBody;

  /// No description provided for @settingsAdPrivacyOptions.
  ///
  /// In en, this message translates to:
  /// **'Ad privacy options'**
  String get settingsAdPrivacyOptions;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get settingsNotifications;

  /// No description provided for @settingsComingSoonAlerts.
  ///
  /// In en, this message translates to:
  /// **'Notify about my wishlist releases'**
  String get settingsComingSoonAlerts;

  /// No description provided for @settingsComingSoonAlertsHint.
  ///
  /// In en, this message translates to:
  /// **'Turns on a local reminder when a wishlisted game gets close to release.'**
  String get settingsComingSoonAlertsHint;

  /// No description provided for @settingsHideMature.
  ///
  /// In en, this message translates to:
  /// **'Hide mature games'**
  String get settingsHideMature;

  /// No description provided for @settingsHideMatureHint.
  ///
  /// In en, this message translates to:
  /// **'Hides games rated Mature or Adults Only from catalogue lists when the store provides a rating.'**
  String get settingsHideMatureHint;

  /// No description provided for @settingsNotificationsDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for OyunRadar. Enable them in Android settings to get release reminders.'**
  String get settingsNotificationsDenied;

  /// No description provided for @reminderNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'A game on your wishlist is out now.'**
  String get reminderNotificationBody;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// No description provided for @settingsCredits.
  ///
  /// In en, this message translates to:
  /// **'Data by RAWG.io'**
  String get settingsCredits;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacy;

  /// No description provided for @settingsTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get settingsTerms;

  /// No description provided for @settingsSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get settingsSupport;

  /// No description provided for @settingsRate.
  ///
  /// In en, this message translates to:
  /// **'Rate OyunRadar'**
  String get settingsRate;

  /// No description provided for @settingsShareApp.
  ///
  /// In en, this message translates to:
  /// **'Share the app'**
  String get settingsShareApp;

  /// No description provided for @settingsLegalNote.
  ///
  /// In en, this message translates to:
  /// **'Game data, images and trailers are provided by RAWG.io. OyunRadar is an independent client and is not affiliated with any game publisher.'**
  String get settingsLegalNote;

  /// No description provided for @adLabel.
  ///
  /// In en, this message translates to:
  /// **'Advertisement'**
  String get adLabel;

  /// No description provided for @wrappedMenu.
  ///
  /// In en, this message translates to:
  /// **'Yearly recap'**
  String get wrappedMenu;

  /// No description provided for @wrappedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your {year} recap'**
  String wrappedTitle(int year);

  /// No description provided for @wrappedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Stats from your on-device library'**
  String get wrappedSubtitle;

  /// No description provided for @wrappedShare.
  ///
  /// In en, this message translates to:
  /// **'Share recap'**
  String get wrappedShare;

  /// No description provided for @wrappedEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get wrappedEmptyTitle;

  /// No description provided for @wrappedEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Games you save to your library this year will show up in your recap.'**
  String get wrappedEmptyHint;

  /// No description provided for @wrappedStatAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get wrappedStatAdded;

  /// No description provided for @wrappedStatPlayed.
  ///
  /// In en, this message translates to:
  /// **'Played'**
  String get wrappedStatPlayed;

  /// No description provided for @wrappedStatWishlist.
  ///
  /// In en, this message translates to:
  /// **'Wishlist'**
  String get wrappedStatWishlist;

  /// No description provided for @wrappedStatRated.
  ///
  /// In en, this message translates to:
  /// **'Rated'**
  String get wrappedStatRated;

  /// No description provided for @wrappedAvgLength.
  ///
  /// In en, this message translates to:
  /// **'Avg. game length'**
  String get wrappedAvgLength;

  /// No description provided for @wrappedHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String wrappedHours(String hours);

  /// No description provided for @wrappedTopGenres.
  ///
  /// In en, this message translates to:
  /// **'Top genres'**
  String get wrappedTopGenres;

  /// No description provided for @wrappedTopPlatforms.
  ///
  /// In en, this message translates to:
  /// **'Top platforms'**
  String get wrappedTopPlatforms;

  /// No description provided for @wrappedFavorite.
  ///
  /// In en, this message translates to:
  /// **'Your highest rated'**
  String get wrappedFavorite;

  /// No description provided for @wrappedCritical.
  ///
  /// In en, this message translates to:
  /// **'Highest rated'**
  String get wrappedCritical;

  /// No description provided for @wrappedShareHeading.
  ///
  /// In en, this message translates to:
  /// **'My {year} OyunRadar recap'**
  String wrappedShareHeading(int year);

  /// No description provided for @commonError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get commonError;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @loadingMore.
  ///
  /// In en, this message translates to:
  /// **'Loading more…'**
  String get loadingMore;

  /// No description provided for @endOfList.
  ///
  /// In en, this message translates to:
  /// **'That\'s everything we have'**
  String get endOfList;

  /// No description provided for @pageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String pageOf(int page);

  /// No description provided for @networkBanner.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Cached data may be outdated.'**
  String get networkBanner;

  /// No description provided for @updateAvailable.
  ///
  /// In en, this message translates to:
  /// **'A new version is available'**
  String get updateAvailable;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
