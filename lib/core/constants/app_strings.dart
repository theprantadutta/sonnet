/// App-wide string constants.
///
/// Centralizes all user-facing text for easy localization support.
class AppStrings {
  AppStrings._();

  // App Info
  static const String appName = 'Sonnet';
  static const String appTagline = 'Music is poetry';

  // Onboarding
  static const String onboardingTitle1 = 'Welcome to Sonnet';
  static const String onboardingDesc1 =
      'Discover a new way to experience music with beautiful design and seamless playback.';
  static const String onboardingTitle2 = 'Your Music, Your Way';
  static const String onboardingDesc2 =
      'Access your Spotify library, playlists, and discover new favorites all in one place.';
  static const String onboardingTitle3 = 'Start Listening';
  static const String onboardingDesc3 =
      'Connect your Spotify account and let the music begin.';

  // Auth
  static const String loginTitle = 'Welcome Back';
  static const String loginSubtitle = 'Sign in to continue your music journey';
  static const String connectWithSpotify = 'Connect with Spotify';
  static const String logout = 'Log out';
  static const String loggingIn = 'Connecting...';

  // Navigation
  static const String home = 'Home';
  static const String search = 'Search';
  static const String library = 'Library';
  static const String profile = 'Profile';

  // Home
  static const String goodMorning = 'Good morning';
  static const String goodAfternoon = 'Good afternoon';
  static const String goodEvening = 'Good evening';
  static const String recentlyPlayed = 'Recently Played';
  static const String topTracks = 'Your Top Tracks';
  static const String madeForYou = 'Made For You';
  static const String featuredPlaylists = 'Featured Playlists';

  // Search
  static const String searchHint = 'What do you want to listen to?';
  static const String browseAll = 'Browse All';
  static const String songs = 'Songs';
  static const String artists = 'Artists';
  static const String albums = 'Albums';
  static const String playlists = 'Playlists';
  static const String noResults = 'No results found';

  // Library
  static const String yourLibrary = 'Your Library';
  static const String likedSongs = 'Liked Songs';
  static const String yourPlaylists = 'Your Playlists';
  static const String followedArtists = 'Followed Artists';
  static const String savedAlbums = 'Saved Albums';

  // Player
  static const String nowPlaying = 'Now Playing';
  static const String queue = 'Queue';
  static const String lyrics = 'Lyrics';
  static const String shuffle = 'Shuffle';
  static const String repeat = 'Repeat';
  static const String addToPlaylist = 'Add to Playlist';
  static const String goToArtist = 'Go to Artist';
  static const String goToAlbum = 'Go to Album';
  static const String share = 'Share';

  // Profile
  static const String settings = 'Settings';
  static const String about = 'About';
  static const String privacyPolicy = 'Privacy Policy';
  static const String termsOfService = 'Terms of Service';
  static const String version = 'Version';

  // Common
  static const String play = 'Play';
  static const String pause = 'Pause';
  static const String skip = 'Skip';
  static const String previous = 'Previous';
  static const String like = 'Like';
  static const String unlike = 'Unlike';
  static const String follow = 'Follow';
  static const String following = 'Following';
  static const String loading = 'Loading...';
  static const String retry = 'Retry';
  static const String cancel = 'Cancel';
  static const String save = 'Save';
  static const String done = 'Done';
  static const String next = 'Next';
  static const String skip_ = 'Skip';
  static const String getStarted = 'Get Started';

  // Errors
  static const String errorGeneric = 'Something went wrong. Please try again.';
  static const String errorNetwork =
      'No internet connection. Please check your network.';
  static const String errorAuth =
      'Authentication failed. Please try logging in again.';
  static const String errorNotFound = 'Content not found.';
  static const String errorServer = 'Server error. Please try again later.';
}
