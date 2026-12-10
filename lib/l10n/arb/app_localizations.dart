import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'arb/app_localizations.dart';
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
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('pt'),
  ];

  /// The name of this application
  ///
  /// In en, this message translates to:
  /// **'Meeting Notes'**
  String get appName;

  /// Text displayed when an unexpected error occurs
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred. Please try again.'**
  String get unexpectedFailure;

  /// Text displayed when a share error occurs
  ///
  /// In en, this message translates to:
  /// **'Problem sharing your content. Please try again.'**
  String get shareFailure;

  /// Text displayed when loading an ad fails
  ///
  /// In en, this message translates to:
  /// **'Failed to load this ad.'**
  String get adLoadFailure;

  /// Title shown on the TOS modal
  ///
  /// In en, this message translates to:
  /// **'Terms of Use &\nPrivacy Policy'**
  String get termsOfServiceModalTitle;

  /// The option to use system-wide theme in the theme selector menu
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get systemOption;

  /// The option for light mode in the theme selector menu
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightModeOption;

  /// The option for dark mode in the theme selector menu
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkModeOption;

  /// Text shown as title on the onboarding page
  ///
  /// In en, this message translates to:
  /// **'Welcome to\nThe Daily Globe!'**
  String get onboardingWelcomeTitle;

  /// Text shown as subtitle on the onboarding page
  ///
  /// In en, this message translates to:
  /// **'Please set your preferences to\nget the app up and running.'**
  String get onboardingSubtitle;

  /// Text of the first number page in the onboarding.
  ///
  /// In en, this message translates to:
  /// **'1 OF 2'**
  String get onboardingItemFirstNumberTitle;

  /// Text of the second number page in the onboarding.
  ///
  /// In en, this message translates to:
  /// **'2 OF 2'**
  String get onboardingItemSecondNumberTitle;

  /// Text of the first page title of the onboarding.
  ///
  /// In en, this message translates to:
  /// **'ADD YOUR TITLE FOR\nAD TRACKING PERMISSIONS'**
  String get onboardingItemFirstTitle;

  /// Text of the first page subtitle of the onboarding.
  ///
  /// In en, this message translates to:
  /// **'ADD YOUR DESCRIPTION FOR\nAD TRACKING PERMISSIONS'**
  String get onboardingItemFirstSubtitleTitle;

  /// Text of the primary button on the first page of the onboarding.
  ///
  /// In en, this message translates to:
  /// **'ADD YOUR CALL TO ACTION'**
  String get onboardingItemFirstButtonTitle;

  /// Text of the primary title on the second page of the onboarding.
  ///
  /// In en, this message translates to:
  /// **'ADD YOUR TITLE FOR\nNOTIFICATION PERMISSIONS'**
  String get onboardingItemSecondTitle;

  /// Text of the second page subtitle of the onboarding.
  ///
  /// In en, this message translates to:
  /// **'ADD YOUR DESCRIPTION FOR\nNOTIFICATION PERMISSIONS'**
  String get onboardingItemSecondSubtitleTitle;

  /// Text of the primary button on the second page of the onboarding.
  ///
  /// In en, this message translates to:
  /// **'ADD YOUR CALL TO ACTION'**
  String get onboardingItemSecondButtonTitle;

  /// Text of the secondary button of the onboarding.
  ///
  /// In en, this message translates to:
  /// **'ADD YOUR DECLINE TEXT'**
  String get onboardingItemSecondaryButtonTitle;

  /// Page indicator for the first onboarding screen
  ///
  /// In en, this message translates to:
  /// **'1 OF 2'**
  String get onboardingStepOneNumber;

  /// Title for the privacy onboarding screen
  ///
  /// In en, this message translates to:
  /// **'Your Data, Your Device'**
  String get onboardingPrivacyTitle;

  /// Subtitle explaining the zero-cost edge infrastructure privacy model
  ///
  /// In en, this message translates to:
  /// **'We believe in absolute privacy. Your data never leaves your phone, meaning no cloud tracking, no accounts, and lightning-fast speeds.'**
  String get onboardingPrivacySubtitle;

  /// Text for the continue button on the first onboarding screen
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinueButton;

  /// Page indicator for the second onboarding screen
  ///
  /// In en, this message translates to:
  /// **'2 OF 2'**
  String get onboardingStepTwoNumber;

  /// Title for the ads consent onboarding screen
  ///
  /// In en, this message translates to:
  /// **'Keep it Free'**
  String get onboardingAdsTitle;

  /// Subtitle explaining why ads are necessary for the free app
  ///
  /// In en, this message translates to:
  /// **'To keep this app 100% free forever, we show non-intrusive ads. Please allow ad tracking to provide relevant content.'**
  String get onboardingAdsSubtitle;

  /// Primary button text to accept ad tracking and complete onboarding
  ///
  /// In en, this message translates to:
  /// **'Allow Ads & Start'**
  String get onboardingAllowAdsButton;

  /// Secondary button text to decline ad tracking and complete onboarding
  ///
  /// In en, this message translates to:
  /// **'Continue without tracking'**
  String get onboardingDeclineAdsButton;

  /// Tooltip shown on the open profile button
  ///
  /// In en, this message translates to:
  /// **'Open profile'**
  String get openProfileTooltip;

  /// Subscribe button text
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get subscribeButtonText;

  /// User profile page title
  ///
  /// In en, this message translates to:
  /// **'Your Info'**
  String get userProfileTitle;

  /// User profile settings section subtitle
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get userProfileSettingsSubtitle;

  /// User profile subscription details section subtitle
  ///
  /// In en, this message translates to:
  /// **'Subscription Details'**
  String get userProfileSubscriptionDetailsSubtitle;

  /// User profile not a subscriber subtitle
  ///
  /// In en, this message translates to:
  /// **'You are not currently a subscriber.'**
  String get userProfileSubscribeBoxSubtitle;

  /// User profile not a subscriber message
  ///
  /// In en, this message translates to:
  /// **'Become a subscriber to access premium content and exclusive online events.'**
  String get userProfileSubscribeBoxMessage;

  /// User profile settings subscribe button text
  ///
  /// In en, this message translates to:
  /// **'Subscribe Now'**
  String get userProfileSubscribeNowButtonText;

  /// Manage subscription section - subscription item title
  ///
  /// In en, this message translates to:
  /// **'Manage Subscription'**
  String get manageSubscriptionTile;

  /// Manage subscription section - subscription body text
  ///
  /// In en, this message translates to:
  /// **'Manage your subscription through the Subscriptions manager on your device.'**
  String get manageSubscriptionBodyText;

  /// Manage subscription link text
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get manageSubscriptionLinkText;

  /// User profile settings section - notifications item title
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get userProfileSettingsNotificationsTitle;

  /// User profile settings section - notification preferences item title
  ///
  /// In en, this message translates to:
  /// **'Notification Preferences'**
  String get notificationPreferencesTitle;

  /// User profile settings categories notifications subtitle
  ///
  /// In en, this message translates to:
  /// **'Notifications will be sent for all active categories below.'**
  String get notificationPreferencesCategoriesSubtitle;

  /// User profile legal section subtitle
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get userProfileLegalSubtitle;

  /// User profile legal section - terms of use and privacy policy item title
  ///
  /// In en, this message translates to:
  /// **'Terms of Use & Privacy Policy'**
  String get userProfileLegalTermsOfUseAndPrivacyPolicyTitle;

  /// User profile legal section - about item title
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get userProfileLegalAboutTitle;

  /// User profile checkbox on title
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get checkboxOnTitle;

  /// User profile checkbox off title
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get userProfileCheckboxOffTitle;

  /// Header title shown in the magic link prompt UI
  ///
  /// In en, this message translates to:
  /// **'Check your email!'**
  String get magicLinkPromptHeader;

  /// Title shown in the magic link prompt UI
  ///
  /// In en, this message translates to:
  /// **'We sent an email to'**
  String get magicLinkPromptTitle;

  /// Subtitle shown in the magic link prompt UI
  ///
  /// In en, this message translates to:
  /// **'It contains a special link. Click it to\ncomplete the log in process.'**
  String get magicLinkPromptSubtitle;

  /// Open mail app button text shown in the magic link prompt UI
  ///
  /// In en, this message translates to:
  /// **'Open Mail App'**
  String get openMailAppButtonText;

  /// Share text shown on the news block widgets and article page
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareText;

  /// Title text shown in the subscribe modal widget.
  ///
  /// In en, this message translates to:
  /// **'ADD YOUR SUBSCRIPTION\nPROMPT TITLE'**
  String get subscribeModalTitle;

  /// Subtitle text shown in the subscribe modal widget.
  ///
  /// In en, this message translates to:
  /// **'ADD YOUR SUBSCRIPTION\nPROMPT DESCRIPTION'**
  String get subscribeModalSubtitle;

  /// Text shown in log in button on the subscribe modal widget.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get subscribeModalLogInButton;

  /// Title text shown in the subscribe limit modal widget.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached your\n4 article limit.'**
  String get subscribeWithFeatureLimitModalTitle;

  /// Subtitle text shown in the subscribe limit modal modal widget.
  ///
  /// In en, this message translates to:
  /// **'ADD YOUR SUBSCRIPTION\nPROMPT DESCRIPTION'**
  String get subscribeWithFeatureLimitModalSubtitle;

  /// Text shown in log in button on the subscribe limit modal widget.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get subscribeWithFeatureLimitModalLogInButton;

  /// Text shown in watch video button on the subscribe limit modal widget.
  ///
  /// In en, this message translates to:
  /// **'Watch a video to use this feature'**
  String get subscribeWithFeatureLimitModalWatchVideoButton;

  /// Text shown bellow the title of the subscription purchase overlay.
  ///
  /// In en, this message translates to:
  /// **'Become a subscriber to access premium content and exclusive online events.'**
  String get subscriptionPurchaseSubtitle;

  /// Text shown as a header for subscription benefits.
  ///
  /// In en, this message translates to:
  /// **'Benefits'**
  String get subscriptionPurchaseBenefits;

  /// Text shown bellow the subscription benefits.
  ///
  /// In en, this message translates to:
  /// **'Cancel Anytime'**
  String get subscriptionPurchaseCancelAnytime;

  /// Text shown in button on subscription purchase overlay.
  ///
  /// In en, this message translates to:
  /// **'Subscribe Now'**
  String get subscriptionPurchaseButton;

  /// Text shown in button on subscription purchase overlay when user is unauthenticated.
  ///
  /// In en, this message translates to:
  /// **'Log in to subscribe'**
  String get subscriptionUnauthenticatedPurchaseButton;

  /// Text shown in unimplemented button on subscription purchase overlay.
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get subscriptionViewDetailsButton;

  /// Text shown when clicked on view details button.
  ///
  /// In en, this message translates to:
  /// **'Configure additional subscription packages.'**
  String get subscriptionViewDetailsButtonSnackBar;

  /// Text shown subscription purchase was completed.
  ///
  /// In en, this message translates to:
  /// **'Purchase completed!'**
  String get subscriptionPurchaseCompleted;

  /// Text displayed where month abbreviation is used.
  ///
  /// In en, this message translates to:
  /// **'mo'**
  String get monthAbbreviation;

  /// Text displayed where year abbreviation is used.
  ///
  /// In en, this message translates to:
  /// **'yr'**
  String get yearAbbreviation;

  /// Text displayed when a network error occurs.
  ///
  /// In en, this message translates to:
  /// **'A network error has occured.\nCheck your connection and try again.'**
  String get networkError;

  /// Text displayed on the refresh button when a network error occurs.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get networkErrorButton;

  /// Subscription lifetime label
  ///
  /// In en, this message translates to:
  /// **'Lifetime'**
  String get subscriptionLifetimeLabel;

  /// Theme label for the theme selector in the user profile page
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// Title shown on the subscription purchase overlay.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get subscriptionPurchaseTitle;

  /// Title shown on the contact support item in the user profile page
  ///
  /// In en, this message translates to:
  /// **'Contact Support'**
  String get contactSupport;

  /// Title shown on the backup data item in the user profile page
  ///
  /// In en, this message translates to:
  /// **'Backup Data'**
  String get backupDataTitle;

  /// Subtitle shown on the data management section in the user profile page
  ///
  /// In en, this message translates to:
  /// **'Data Management'**
  String get dataManagementSubtitle;

  /// Text shown in snackbar when backup fails
  ///
  /// In en, this message translates to:
  /// **'Failed to export data'**
  String get userProfileBackupFailedSnackbar;

  /// Title shown on the restore data item in the user profile page
  ///
  /// In en, this message translates to:
  /// **'Restore Data'**
  String get restoreDataTitle;

  /// Title shown in the backup reminder dialog
  ///
  /// In en, this message translates to:
  /// **'Protect Your Data'**
  String get backupReminderTitle;

  /// Message shown in the backup reminder dialog
  ///
  /// In en, this message translates to:
  /// **'It looks like you haven\'t backed up your data recently. Since this app respects your privacy by keeping all data locally on your device, we highly recommend exporting a backup file to keep your data safe!'**
  String get backupReminderMessage;

  /// Label for the dismiss button in the backup reminder dialog
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get backupReminderDismissButtonLabel;

  /// Label for the go to backup button in the backup reminder dialog
  ///
  /// In en, this message translates to:
  /// **'Go to Backup'**
  String get backupReminderGoToBackupButtonLabel;

  /// No description provided for @maintenanceTitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll be right back'**
  String get maintenanceTitle;

  /// No description provided for @maintenanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Our app is currently undergoing scheduled maintenance to improve your experience. Please check back soon.'**
  String get maintenanceSubtitle;

  /// No description provided for @checkStatusButtonText.
  ///
  /// In en, this message translates to:
  /// **'Check Status'**
  String get checkStatusButtonText;

  /// No description provided for @updateRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Update Required'**
  String get updateRequiredTitle;

  /// No description provided for @updateRequiredSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A new version of the app is available. Please update to continue using the app securely.'**
  String get updateRequiredSubtitle;

  /// No description provided for @updateButtonText.
  ///
  /// In en, this message translates to:
  /// **'Update Now'**
  String get updateButtonText;

  /// Message shown in a sticky banner when the device goes offline
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Some features may be unavailable.'**
  String get offlineBannerMessage;

  /// No description provided for @navigationDrawerSubscribeButton.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get navigationDrawerSubscribeButton;

  /// No description provided for @navigationDrawerSubscribeTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscribe to access premium content and exclusive online events.'**
  String get navigationDrawerSubscribeTitle;

  /// No description provided for @navigationDrawerSubscribeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Become a subscriber to enjoy an ad-free experience and support our app.'**
  String get navigationDrawerSubscribeSubtitle;

  /// No description provided for @subscriptionHideDetailsButton.
  ///
  /// In en, this message translates to:
  /// **'Hide Details'**
  String get subscriptionHideDetailsButton;

  /// Message displayed when the external application update page cannot be opened
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t open the update page. Please try again.'**
  String get updateLaunchFailedMessage;

  /// No description provided for @userProfileBackupInProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Creating backup…'**
  String get userProfileBackupInProgressTitle;

  /// No description provided for @userProfileRestoreInProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Restoring backup…'**
  String get userProfileRestoreInProgressTitle;

  /// No description provided for @userProfileBackupSucceededSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Your backup was created successfully.'**
  String get userProfileBackupSucceededSnackbar;

  /// No description provided for @userProfileBackupSucceededDetailsSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Backup created successfully with {recordCount} records.'**
  String userProfileBackupSucceededDetailsSnackbar(int recordCount);

  /// No description provided for @userProfileBackupDismissedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Backup sharing was cancelled.'**
  String get userProfileBackupDismissedSnackbar;

  /// No description provided for @userProfileBackupUnavailableSnackbar.
  ///
  /// In en, this message translates to:
  /// **'The backup file was created, but the device could not confirm whether it was shared.'**
  String get userProfileBackupUnavailableSnackbar;

  /// No description provided for @userProfileRestoreSucceededSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Your data was restored successfully.'**
  String get userProfileRestoreSucceededSnackbar;

  /// No description provided for @userProfileRestoreSucceededDetailsSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Restore completed. {insertedCount} records added and {updatedCount} records updated.'**
  String userProfileRestoreSucceededDetailsSnackbar(
    int insertedCount,
    int updatedCount,
  );

  /// No description provided for @userProfileRestoreCancelledSnackbar.
  ///
  /// In en, this message translates to:
  /// **'No backup file was selected.'**
  String get userProfileRestoreCancelledSnackbar;

  /// No description provided for @userProfileRestoreFailedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'The backup could not be restored. Check the file and passphrase, then try again.'**
  String get userProfileRestoreFailedSnackbar;

  /// No description provided for @userProfileRestoreWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore data?'**
  String get userProfileRestoreWarningTitle;

  /// No description provided for @userProfileRestoreWarningDescription.
  ///
  /// In en, this message translates to:
  /// **'Records in the selected backup will be added to your local data. Existing records with matching IDs will be replaced. Other local records will be kept.'**
  String get userProfileRestoreWarningDescription;

  /// No description provided for @userProfileDataManagementCancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get userProfileDataManagementCancelButton;

  /// No description provided for @userProfileDataManagementContinueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get userProfileDataManagementContinueButton;

  /// No description provided for @userProfileCreateBackupPassphraseTitle.
  ///
  /// In en, this message translates to:
  /// **'Protect your backup'**
  String get userProfileCreateBackupPassphraseTitle;

  /// No description provided for @userProfileCreateBackupPassphraseDescription.
  ///
  /// In en, this message translates to:
  /// **'Create a passphrase to encrypt this backup. You will need the same passphrase whenever you restore it.'**
  String get userProfileCreateBackupPassphraseDescription;

  /// No description provided for @userProfileEnterBackupPassphraseTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock your backup'**
  String get userProfileEnterBackupPassphraseTitle;

  /// No description provided for @userProfileEnterBackupPassphraseDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter the passphrase that was used when this backup was created.'**
  String get userProfileEnterBackupPassphraseDescription;

  /// No description provided for @userProfileBackupPassphraseLabel.
  ///
  /// In en, this message translates to:
  /// **'Backup passphrase'**
  String get userProfileBackupPassphraseLabel;

  /// No description provided for @userProfileBackupPassphraseHelper.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get userProfileBackupPassphraseHelper;

  /// No description provided for @userProfileConfirmBackupPassphraseLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm passphrase'**
  String get userProfileConfirmBackupPassphraseLabel;

  /// No description provided for @userProfileBackupPassphraseWarning.
  ///
  /// In en, this message translates to:
  /// **'This passphrase is not stored or recoverable. If you forget it, the backup cannot be restored.'**
  String get userProfileBackupPassphraseWarning;

  /// No description provided for @userProfileShowPassphraseTooltip.
  ///
  /// In en, this message translates to:
  /// **'Show passphrase'**
  String get userProfileShowPassphraseTooltip;

  /// No description provided for @userProfileHidePassphraseTooltip.
  ///
  /// In en, this message translates to:
  /// **'Hide passphrase'**
  String get userProfileHidePassphraseTooltip;

  /// No description provided for @userProfileBackupPassphraseRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a backup passphrase.'**
  String get userProfileBackupPassphraseRequired;

  /// No description provided for @userProfileBackupPassphraseTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use a passphrase containing at least 8 characters.'**
  String get userProfileBackupPassphraseTooShort;

  /// No description provided for @userProfileBackupPassphraseTooLong.
  ///
  /// In en, this message translates to:
  /// **'The passphrase is too long.'**
  String get userProfileBackupPassphraseTooLong;

  /// No description provided for @userProfileBackupPassphraseConfirmationRequired.
  ///
  /// In en, this message translates to:
  /// **'Confirm the backup passphrase.'**
  String get userProfileBackupPassphraseConfirmationRequired;

  /// No description provided for @userProfileBackupPassphrasesDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'The passphrases do not match.'**
  String get userProfileBackupPassphrasesDoNotMatch;

  /// No description provided for @userProfileCreateBackupButton.
  ///
  /// In en, this message translates to:
  /// **'Create backup'**
  String get userProfileCreateBackupButton;

  /// No description provided for @userProfileRestoreBackupButton.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get userProfileRestoreBackupButton;

  /// Label identifying the web mock banner as sponsored content
  ///
  /// In en, this message translates to:
  /// **'Sponsored'**
  String get webMockBannerAdLabel;

  /// Headline displayed in the web mock banner advertisement
  ///
  /// In en, this message translates to:
  /// **'Discover something useful'**
  String get webMockBannerAdTitle;

  /// Description displayed in expanded web mock banner advertisements
  ///
  /// In en, this message translates to:
  /// **'A sponsored preview displayed during web development and store asset generation.'**
  String get webMockBannerAdDescription;

  /// Call-to-action displayed in expanded web mock banner advertisements
  ///
  /// In en, this message translates to:
  /// **'Learn more'**
  String get webMockBannerAdAction;

  /// No description provided for @meetingApp.
  ///
  /// In en, this message translates to:
  /// **'Meeting Notes'**
  String get meetingApp;

  /// No description provided for @meetingLibrary.
  ///
  /// In en, this message translates to:
  /// **'Meeting library'**
  String get meetingLibrary;

  /// No description provided for @meetingSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get meetingSettings;

  /// No description provided for @meetingPro.
  ///
  /// In en, this message translates to:
  /// **'Pro workspace'**
  String get meetingPro;

  /// No description provided for @meetingPrivate.
  ///
  /// In en, this message translates to:
  /// **'ON-DEVICE WORKSPACE'**
  String get meetingPrivate;

  /// No description provided for @meetingHero.
  ///
  /// In en, this message translates to:
  /// **'Make every meeting count.'**
  String get meetingHero;

  /// No description provided for @meetingIntro.
  ///
  /// In en, this message translates to:
  /// **'Record, review and capture decisions. Your meeting content stays on this device until you share it.'**
  String get meetingIntro;

  /// No description provided for @meetingNewMeeting.
  ///
  /// In en, this message translates to:
  /// **'New meeting'**
  String get meetingNewMeeting;

  /// No description provided for @meetingSearch.
  ///
  /// In en, this message translates to:
  /// **'Search titles, people or transcript'**
  String get meetingSearch;

  /// No description provided for @meetingEmpty.
  ///
  /// In en, this message translates to:
  /// **'No meetings yet'**
  String get meetingEmpty;

  /// No description provided for @meetingEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Start a recording or create written notes.'**
  String get meetingEmptyHint;

  /// No description provided for @meetingNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matching meetings'**
  String get meetingNoResults;

  /// No description provided for @meetingAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get meetingAll;

  /// No description provided for @meetingDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get meetingDraft;

  /// No description provided for @meetingComplete.
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get meetingComplete;

  /// No description provided for @meetingToday.
  ///
  /// In en, this message translates to:
  /// **'Today\'s allowance'**
  String get meetingToday;

  /// No description provided for @meetingRecordings.
  ///
  /// In en, this message translates to:
  /// **'Recordings'**
  String get meetingRecordings;

  /// No description provided for @meetingMinutes.
  ///
  /// In en, this message translates to:
  /// **'Transcription minutes'**
  String get meetingMinutes;

  /// No description provided for @meetingPdfs.
  ///
  /// In en, this message translates to:
  /// **'PDF exports'**
  String get meetingPdfs;

  /// No description provided for @meetingUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get meetingUnlimited;

  /// No description provided for @meetingReset.
  ///
  /// In en, this message translates to:
  /// **'Resets at local midnight'**
  String get meetingReset;

  /// No description provided for @meetingTitle.
  ///
  /// In en, this message translates to:
  /// **'Meeting title'**
  String get meetingTitle;

  /// No description provided for @meetingPeople.
  ///
  /// In en, this message translates to:
  /// **'Participants (comma separated)'**
  String get meetingPeople;

  /// No description provided for @meetingLanguage.
  ///
  /// In en, this message translates to:
  /// **'Speech language'**
  String get meetingLanguage;

  /// No description provided for @meetingConsent.
  ///
  /// In en, this message translates to:
  /// **'Everyone has agreed to recording.'**
  String get meetingConsent;

  /// No description provided for @meetingManual.
  ///
  /// In en, this message translates to:
  /// **'Write notes instead'**
  String get meetingManual;

  /// No description provided for @meetingStart.
  ///
  /// In en, this message translates to:
  /// **'Start recording'**
  String get meetingStart;

  /// No description provided for @meetingCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get meetingCancel;

  /// No description provided for @meetingSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get meetingSave;

  /// No description provided for @meetingClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get meetingClose;

  /// No description provided for @meetingRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get meetingRecording;

  /// No description provided for @meetingPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get meetingPaused;

  /// No description provided for @meetingPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get meetingPause;

  /// No description provided for @meetingResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get meetingResume;

  /// No description provided for @meetingStop.
  ///
  /// In en, this message translates to:
  /// **'Stop & save'**
  String get meetingStop;

  /// No description provided for @meetingRecordHint.
  ///
  /// In en, this message translates to:
  /// **'Keep this screen open. The microphone is active only during recording.'**
  String get meetingRecordHint;

  /// No description provided for @meetingPermission.
  ///
  /// In en, this message translates to:
  /// **'Microphone unavailable. Check permissions or write notes instead.'**
  String get meetingPermission;

  /// No description provided for @meetingWebAudio.
  ///
  /// In en, this message translates to:
  /// **'Recording and automatic transcription are available on Android and iOS. You can edit and import notes here.'**
  String get meetingWebAudio;

  /// No description provided for @meetingLimit.
  ///
  /// In en, this message translates to:
  /// **'Daily limit reached. Existing meetings remain available.'**
  String get meetingLimit;

  /// No description provided for @meetingError.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the action. Your saved notes remain available.'**
  String get meetingError;

  /// No description provided for @meetingTranscript.
  ///
  /// In en, this message translates to:
  /// **'Transcript'**
  String get meetingTranscript;

  /// No description provided for @meetingDecision.
  ///
  /// In en, this message translates to:
  /// **'Decision'**
  String get meetingDecision;

  /// No description provided for @meetingAction.
  ///
  /// In en, this message translates to:
  /// **'Action item'**
  String get meetingAction;

  /// No description provided for @meetingAdd.
  ///
  /// In en, this message translates to:
  /// **'Add entry'**
  String get meetingAdd;

  /// No description provided for @meetingSpeaker.
  ///
  /// In en, this message translates to:
  /// **'Speaker'**
  String get meetingSpeaker;

  /// No description provided for @meetingText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get meetingText;

  /// No description provided for @meetingTime.
  ///
  /// In en, this message translates to:
  /// **'Timestamp (seconds)'**
  String get meetingTime;

  /// No description provided for @meetingEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get meetingEdit;

  /// No description provided for @meetingDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get meetingDelete;

  /// No description provided for @meetingRemoveMeeting.
  ///
  /// In en, this message translates to:
  /// **'Delete this meeting and its audio?'**
  String get meetingRemoveMeeting;

  /// No description provided for @meetingRemoveEntry.
  ///
  /// In en, this message translates to:
  /// **'Delete this entry?'**
  String get meetingRemoveEntry;

  /// No description provided for @meetingReviewDone.
  ///
  /// In en, this message translates to:
  /// **'Finish review'**
  String get meetingReviewDone;

  /// No description provided for @meetingReviewHint.
  ///
  /// In en, this message translates to:
  /// **'Review the text and assign speakers yourself. Automatic text can contain errors.'**
  String get meetingReviewHint;

  /// No description provided for @meetingPlay.
  ///
  /// In en, this message translates to:
  /// **'Play audio'**
  String get meetingPlay;

  /// No description provided for @meetingStopPlay.
  ///
  /// In en, this message translates to:
  /// **'Stop playback'**
  String get meetingStopPlay;

  /// No description provided for @meetingTranscribe.
  ///
  /// In en, this message translates to:
  /// **'Transcribe on device'**
  String get meetingTranscribe;

  /// No description provided for @meetingModelTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline speech model'**
  String get meetingModelTitle;

  /// No description provided for @meetingModelHint.
  ///
  /// In en, this message translates to:
  /// **'The first setup downloads about 75 MB. Later transcription runs locally. Audio is not uploaded.'**
  String get meetingModelHint;

  /// No description provided for @meetingDownload.
  ///
  /// In en, this message translates to:
  /// **'Prepare model'**
  String get meetingDownload;

  /// No description provided for @meetingProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing locally…'**
  String get meetingProcessing;

  /// No description provided for @meetingDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard result'**
  String get meetingDiscard;

  /// No description provided for @meetingDiscarding.
  ///
  /// In en, this message translates to:
  /// **'Result will be discarded when processing ends.'**
  String get meetingDiscarding;

  /// No description provided for @meetingAppendHint.
  ///
  /// In en, this message translates to:
  /// **'New text will be appended to existing entries.'**
  String get meetingAppendHint;

  /// No description provided for @meetingNoSpeech.
  ///
  /// In en, this message translates to:
  /// **'No speech was detected. Try manual notes.'**
  String get meetingNoSpeech;

  /// No description provided for @meetingExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get meetingExport;

  /// No description provided for @meetingPreview.
  ///
  /// In en, this message translates to:
  /// **'Export preview'**
  String get meetingPreview;

  /// No description provided for @meetingPdf.
  ///
  /// In en, this message translates to:
  /// **'Save formatted PDF'**
  String get meetingPdf;

  /// No description provided for @meetingPlain.
  ///
  /// In en, this message translates to:
  /// **'Save plain text (free)'**
  String get meetingPlain;

  /// No description provided for @meetingAudio.
  ///
  /// In en, this message translates to:
  /// **'Save audio (free)'**
  String get meetingAudio;

  /// No description provided for @meetingExportWarning.
  ///
  /// In en, this message translates to:
  /// **'Exports are unencrypted. Share only with people you trust.'**
  String get meetingExportWarning;

  /// No description provided for @meetingSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get meetingSaved;

  /// No description provided for @meetingAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get meetingAppearance;

  /// No description provided for @meetingSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get meetingSystem;

  /// No description provided for @meetingLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get meetingLight;

  /// No description provided for @meetingDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get meetingDark;

  /// No description provided for @meetingAppLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get meetingAppLanguage;

  /// No description provided for @meetingData.
  ///
  /// In en, this message translates to:
  /// **'Local data'**
  String get meetingData;

  /// No description provided for @meetingBackup.
  ///
  /// In en, this message translates to:
  /// **'Encrypted notes backup'**
  String get meetingBackup;

  /// No description provided for @meetingRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore notes backup'**
  String get meetingRestore;

  /// No description provided for @meetingBackupHint.
  ///
  /// In en, this message translates to:
  /// **'Backups contain notes and metadata, not audio. Export audio separately. Browser storage can be cleared.'**
  String get meetingBackupHint;

  /// No description provided for @meetingPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Passphrase (at least 8 characters)'**
  String get meetingPassphrase;

  /// No description provided for @meetingConfirmPass.
  ///
  /// In en, this message translates to:
  /// **'Confirm passphrase'**
  String get meetingConfirmPass;

  /// No description provided for @meetingPassHint.
  ///
  /// In en, this message translates to:
  /// **'Keep your passphrase safe; it cannot be recovered.'**
  String get meetingPassHint;

  /// No description provided for @meetingRestoreHint.
  ///
  /// In en, this message translates to:
  /// **'Import these meetings as new copies? Existing meetings will not be replaced.'**
  String get meetingRestoreHint;

  /// No description provided for @meetingImportText.
  ///
  /// In en, this message translates to:
  /// **'Import plain text'**
  String get meetingImportText;

  /// No description provided for @meetingClear.
  ///
  /// In en, this message translates to:
  /// **'Delete all meetings'**
  String get meetingClear;

  /// No description provided for @meetingClearHint.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete all meetings and recordings? This cannot be undone.'**
  String get meetingClearHint;

  /// No description provided for @meetingPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy & data'**
  String get meetingPrivacy;

  /// No description provided for @meetingPrivacyHint.
  ///
  /// In en, this message translates to:
  /// **'No account or app server is required. Audio and notes are stored locally, not encrypted at rest. Stores and consented ads may use their own services. Export before uninstalling.'**
  String get meetingPrivacyHint;

  /// No description provided for @meetingUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Explore Pro'**
  String get meetingUpgrade;

  /// No description provided for @meetingBenefits.
  ///
  /// In en, this message translates to:
  /// **'Unlimited recordings, transcription minutes and PDF exports. No ads.'**
  String get meetingBenefits;

  /// No description provided for @meetingActive.
  ///
  /// In en, this message translates to:
  /// **'Pro is active'**
  String get meetingActive;

  /// No description provided for @meetingPlans.
  ///
  /// In en, this message translates to:
  /// **'Available plans'**
  String get meetingPlans;

  /// No description provided for @meetingMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get meetingMonthly;

  /// No description provided for @meetingAnnual.
  ///
  /// In en, this message translates to:
  /// **'Annual'**
  String get meetingAnnual;

  /// No description provided for @meetingLifetime.
  ///
  /// In en, this message translates to:
  /// **'Lifetime'**
  String get meetingLifetime;

  /// No description provided for @meetingRenew.
  ///
  /// In en, this message translates to:
  /// **'Renews automatically until cancelled in your store.'**
  String get meetingRenew;

  /// No description provided for @meetingOneTime.
  ///
  /// In en, this message translates to:
  /// **'One-time purchase'**
  String get meetingOneTime;

  /// No description provided for @meetingBuy.
  ///
  /// In en, this message translates to:
  /// **'Continue to store'**
  String get meetingBuy;

  /// No description provided for @meetingStoreUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Plans are unavailable. Check connectivity and store configuration.'**
  String get meetingStoreUnavailable;

  /// No description provided for @meetingRestorePurchase.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get meetingRestorePurchase;

  /// No description provided for @meetingManagePurchase.
  ///
  /// In en, this message translates to:
  /// **'Manage subscriptions'**
  String get meetingManagePurchase;

  /// No description provided for @meetingPurchaseHint.
  ///
  /// In en, this message translates to:
  /// **'Purchases require a supported mobile store and internet.'**
  String get meetingPurchaseHint;

  /// No description provided for @meetingChecked.
  ///
  /// In en, this message translates to:
  /// **'Purchase status refreshed. Check your current plan.'**
  String get meetingChecked;

  /// No description provided for @meetingAdsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Advertising privacy choices'**
  String get meetingAdsPrivacy;

  /// No description provided for @meetingRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get meetingRetry;

  /// No description provided for @meetingExample.
  ///
  /// In en, this message translates to:
  /// **'Try a fictional example'**
  String get meetingExample;

  /// No description provided for @meetingExampleTitle.
  ///
  /// In en, this message translates to:
  /// **'Example: project kickoff'**
  String get meetingExampleTitle;

  /// No description provided for @meetingExampleText.
  ///
  /// In en, this message translates to:
  /// **'Agree on the first milestone and review it next week.'**
  String get meetingExampleText;

  /// No description provided for @meetingDevPreviewMode.
  ///
  /// In en, this message translates to:
  /// **'Mobile preview · simulated services'**
  String get meetingDevPreviewMode;

  /// No description provided for @meetingDevPreviewAd.
  ///
  /// In en, this message translates to:
  /// **'TEST BANNER · AdMob placement'**
  String get meetingDevPreviewAd;

  /// No description provided for @meetingDevPreviewAdHint.
  ///
  /// In en, this message translates to:
  /// **'No live ad request'**
  String get meetingDevPreviewAdHint;

  /// No description provided for @meetingDevPreviewToggle.
  ///
  /// In en, this message translates to:
  /// **'Show test banner'**
  String get meetingDevPreviewToggle;

  /// No description provided for @meetingDevPreviewManage.
  ///
  /// In en, this message translates to:
  /// **'Test mode: no real subscription to manage.'**
  String get meetingDevPreviewManage;

  /// No description provided for @meetingDevPurchaseHint.
  ///
  /// In en, this message translates to:
  /// **'Simulated store. No payment or real subscription.'**
  String get meetingDevPurchaseHint;

  /// No description provided for @meetingDevModelHint.
  ///
  /// In en, this message translates to:
  /// **'Preview only: model preparation and transcription are simulated. No download or microphone access.'**
  String get meetingDevModelHint;

  /// No description provided for @meetingDevRecordHint.
  ///
  /// In en, this message translates to:
  /// **'Simulated recording. No microphone access.'**
  String get meetingDevRecordHint;

  /// No description provided for @meetingDevPlay.
  ///
  /// In en, this message translates to:
  /// **'Simulate playback'**
  String get meetingDevPlay;

  /// No description provided for @meetingDevAudio.
  ///
  /// In en, this message translates to:
  /// **'Save sample WAV (test)'**
  String get meetingDevAudio;

  /// No description provided for @meetingDevPreviewRestore.
  ///
  /// In en, this message translates to:
  /// **'Simulate restore purchases'**
  String get meetingDevPreviewRestore;

  /// No description provided for @meetingDevSampleTranscript.
  ///
  /// In en, this message translates to:
  /// **'[TEST] We agreed to review the project progress and confirm the next steps.'**
  String get meetingDevSampleTranscript;

  /// No description provided for @meetingOnboarding0.
  ///
  /// In en, this message translates to:
  /// **'WELCOME TO MEETING NOTES'**
  String get meetingOnboarding0;

  /// No description provided for @meetingOnboarding1.
  ///
  /// In en, this message translates to:
  /// **'Make every meeting count.'**
  String get meetingOnboarding1;

  /// No description provided for @meetingOnboarding2.
  ///
  /// In en, this message translates to:
  /// **'Record conversations, review transcripts and keep important decisions in one organized workspace.'**
  String get meetingOnboarding2;

  /// No description provided for @meetingOnboarding3.
  ///
  /// In en, this message translates to:
  /// **'CAPTURE WITH CONFIDENCE'**
  String get meetingOnboarding3;

  /// No description provided for @meetingOnboarding4.
  ///
  /// In en, this message translates to:
  /// **'From conversation to clarity.'**
  String get meetingOnboarding4;

  /// No description provided for @meetingOnboarding5.
  ///
  /// In en, this message translates to:
  /// **'Record with everyone’s permission. Prepare the speech model once, then transcribe on your device. You can also write notes manually.'**
  String get meetingOnboarding5;

  /// No description provided for @meetingOnboarding6.
  ///
  /// In en, this message translates to:
  /// **'YOUR NOTES, YOUR CONTROL'**
  String get meetingOnboarding6;

  /// No description provided for @meetingOnboarding7.
  ///
  /// In en, this message translates to:
  /// **'Keep the important things.'**
  String get meetingOnboarding7;

  /// No description provided for @meetingOnboarding8.
  ///
  /// In en, this message translates to:
  /// **'Edit speakers and timestamps, mark action items and export your notes. Your meeting content stays on your device until you choose to share it.'**
  String get meetingOnboarding8;

  /// No description provided for @meetingOnboarding9.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get meetingOnboarding9;

  /// No description provided for @meetingOnboarding10.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get meetingOnboarding10;

  /// No description provided for @meetingOnboarding11.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get meetingOnboarding11;

  /// No description provided for @meetingOnboarding12.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get meetingOnboarding12;

  /// No description provided for @meetingOnboarding13.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get meetingOnboarding13;

  /// No description provided for @meetingOnboarding14.
  ///
  /// In en, this message translates to:
  /// **'Could not save your choice. Please try again.'**
  String get meetingOnboarding14;

  /// No description provided for @meetingOnboarding15.
  ///
  /// In en, this message translates to:
  /// **'Show introduction'**
  String get meetingOnboarding15;

  /// No description provided for @meetingOnboarding16.
  ///
  /// In en, this message translates to:
  /// **'Step'**
  String get meetingOnboarding16;

  /// No description provided for @meetingOnboarding17.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get meetingOnboarding17;

  /// No description provided for @meetingOnboarding18.
  ///
  /// In en, this message translates to:
  /// **'Transcript'**
  String get meetingOnboarding18;

  /// No description provided for @meetingOnboarding19.
  ///
  /// In en, this message translates to:
  /// **'Decisions'**
  String get meetingOnboarding19;

  /// No description provided for @meetingOnboarding20.
  ///
  /// In en, this message translates to:
  /// **'Action items'**
  String get meetingOnboarding20;

  /// No description provided for @meetingOnboarding21.
  ///
  /// In en, this message translates to:
  /// **'PDF export'**
  String get meetingOnboarding21;

  /// No description provided for @meetingOnboarding22.
  ///
  /// In en, this message translates to:
  /// **'On-device workspace'**
  String get meetingOnboarding22;

  /// No description provided for @meetingSpeechAuto.
  ///
  /// In en, this message translates to:
  /// **'Detect automatically'**
  String get meetingSpeechAuto;

  /// No description provided for @meetingSpeechSearch.
  ///
  /// In en, this message translates to:
  /// **'Search languages'**
  String get meetingSpeechSearch;

  /// No description provided for @meetingSpeechChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose speech language'**
  String get meetingSpeechChoose;

  /// No description provided for @meetingSpeechEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching languages'**
  String get meetingSpeechEmpty;

  /// No description provided for @meetingSpeechQuality.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition quality varies by language. If your language is not supported, use manual notes.'**
  String get meetingSpeechQuality;

  /// No description provided for @meetingSpeechChange.
  ///
  /// In en, this message translates to:
  /// **'Change speech language'**
  String get meetingSpeechChange;

  /// No description provided for @meetingTestPrice.
  ///
  /// In en, this message translates to:
  /// **'Test price'**
  String get meetingTestPrice;

  /// No description provided for @meetingSimulationResult.
  ///
  /// In en, this message translates to:
  /// **'[TEST] Simulated transcription. No speech was recognized.'**
  String get meetingSimulationResult;

  /// No description provided for @meetingTodoEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit task'**
  String get meetingTodoEdit;

  /// No description provided for @meetingTodoNew.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get meetingTodoNew;

  /// No description provided for @meetingTodoTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get meetingTodoTitle;

  /// No description provided for @meetingTodoDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get meetingTodoDescription;

  /// No description provided for @meetingTodoError.
  ///
  /// In en, this message translates to:
  /// **'Could not load tasks.'**
  String get meetingTodoError;

  /// No description provided for @meetingTodoEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tasks yet. Add one!'**
  String get meetingTodoEmpty;

  /// No description provided for @meetingMicPermission.
  ///
  /// In en, this message translates to:
  /// **'Record meetings after everyone agrees.'**
  String get meetingMicPermission;

  /// No description provided for @meetingSpeechIndependent.
  ///
  /// In en, this message translates to:
  /// **'Speech language is independent of app language.'**
  String get meetingSpeechIndependent;

  /// No description provided for @meetingSpeechEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get meetingSpeechEn;

  /// No description provided for @meetingSpeechZh.
  ///
  /// In en, this message translates to:
  /// **'Chinese'**
  String get meetingSpeechZh;

  /// No description provided for @meetingSpeechDe.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get meetingSpeechDe;

  /// No description provided for @meetingSpeechEs.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get meetingSpeechEs;

  /// No description provided for @meetingSpeechRu.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get meetingSpeechRu;

  /// No description provided for @meetingSpeechKo.
  ///
  /// In en, this message translates to:
  /// **'Korean'**
  String get meetingSpeechKo;

  /// No description provided for @meetingSpeechFr.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get meetingSpeechFr;

  /// No description provided for @meetingSpeechJa.
  ///
  /// In en, this message translates to:
  /// **'Japanese'**
  String get meetingSpeechJa;

  /// No description provided for @meetingSpeechPt.
  ///
  /// In en, this message translates to:
  /// **'Portuguese'**
  String get meetingSpeechPt;

  /// No description provided for @meetingSpeechTr.
  ///
  /// In en, this message translates to:
  /// **'Turkish'**
  String get meetingSpeechTr;

  /// No description provided for @meetingSpeechPl.
  ///
  /// In en, this message translates to:
  /// **'Polish'**
  String get meetingSpeechPl;

  /// No description provided for @meetingSpeechCa.
  ///
  /// In en, this message translates to:
  /// **'Catalan'**
  String get meetingSpeechCa;

  /// No description provided for @meetingSpeechNl.
  ///
  /// In en, this message translates to:
  /// **'Dutch'**
  String get meetingSpeechNl;

  /// No description provided for @meetingSpeechAr.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get meetingSpeechAr;

  /// No description provided for @meetingSpeechSv.
  ///
  /// In en, this message translates to:
  /// **'Swedish'**
  String get meetingSpeechSv;

  /// No description provided for @meetingSpeechIt.
  ///
  /// In en, this message translates to:
  /// **'Italian'**
  String get meetingSpeechIt;

  /// No description provided for @meetingSpeechId.
  ///
  /// In en, this message translates to:
  /// **'Indonesian'**
  String get meetingSpeechId;

  /// No description provided for @meetingSpeechHi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get meetingSpeechHi;

  /// No description provided for @meetingSpeechFi.
  ///
  /// In en, this message translates to:
  /// **'Finnish'**
  String get meetingSpeechFi;

  /// No description provided for @meetingSpeechVi.
  ///
  /// In en, this message translates to:
  /// **'Vietnamese'**
  String get meetingSpeechVi;

  /// No description provided for @meetingSpeechHe.
  ///
  /// In en, this message translates to:
  /// **'Hebrew'**
  String get meetingSpeechHe;

  /// No description provided for @meetingSpeechUk.
  ///
  /// In en, this message translates to:
  /// **'Ukrainian'**
  String get meetingSpeechUk;

  /// No description provided for @meetingSpeechEl.
  ///
  /// In en, this message translates to:
  /// **'Greek'**
  String get meetingSpeechEl;

  /// No description provided for @meetingSpeechMs.
  ///
  /// In en, this message translates to:
  /// **'Malay'**
  String get meetingSpeechMs;

  /// No description provided for @meetingSpeechCs.
  ///
  /// In en, this message translates to:
  /// **'Czech'**
  String get meetingSpeechCs;

  /// No description provided for @meetingSpeechRo.
  ///
  /// In en, this message translates to:
  /// **'Romanian'**
  String get meetingSpeechRo;

  /// No description provided for @meetingSpeechDa.
  ///
  /// In en, this message translates to:
  /// **'Danish'**
  String get meetingSpeechDa;

  /// No description provided for @meetingSpeechHu.
  ///
  /// In en, this message translates to:
  /// **'Hungarian'**
  String get meetingSpeechHu;

  /// No description provided for @meetingSpeechTa.
  ///
  /// In en, this message translates to:
  /// **'Tamil'**
  String get meetingSpeechTa;

  /// No description provided for @meetingSpeechNo.
  ///
  /// In en, this message translates to:
  /// **'Norwegian'**
  String get meetingSpeechNo;

  /// No description provided for @meetingSpeechTh.
  ///
  /// In en, this message translates to:
  /// **'Thai'**
  String get meetingSpeechTh;

  /// No description provided for @meetingSpeechUr.
  ///
  /// In en, this message translates to:
  /// **'Urdu'**
  String get meetingSpeechUr;

  /// No description provided for @meetingSpeechHr.
  ///
  /// In en, this message translates to:
  /// **'Croatian'**
  String get meetingSpeechHr;

  /// No description provided for @meetingSpeechBg.
  ///
  /// In en, this message translates to:
  /// **'Bulgarian'**
  String get meetingSpeechBg;

  /// No description provided for @meetingSpeechLt.
  ///
  /// In en, this message translates to:
  /// **'Lithuanian'**
  String get meetingSpeechLt;

  /// No description provided for @meetingSpeechLa.
  ///
  /// In en, this message translates to:
  /// **'Latin'**
  String get meetingSpeechLa;

  /// No description provided for @meetingSpeechMi.
  ///
  /// In en, this message translates to:
  /// **'Māori'**
  String get meetingSpeechMi;

  /// No description provided for @meetingSpeechMl.
  ///
  /// In en, this message translates to:
  /// **'Malayalam'**
  String get meetingSpeechMl;

  /// No description provided for @meetingSpeechCy.
  ///
  /// In en, this message translates to:
  /// **'Welsh'**
  String get meetingSpeechCy;

  /// No description provided for @meetingSpeechSk.
  ///
  /// In en, this message translates to:
  /// **'Slovak'**
  String get meetingSpeechSk;

  /// No description provided for @meetingSpeechTe.
  ///
  /// In en, this message translates to:
  /// **'Telugu'**
  String get meetingSpeechTe;

  /// No description provided for @meetingSpeechFa.
  ///
  /// In en, this message translates to:
  /// **'Persian'**
  String get meetingSpeechFa;

  /// No description provided for @meetingSpeechLv.
  ///
  /// In en, this message translates to:
  /// **'Latvian'**
  String get meetingSpeechLv;

  /// No description provided for @meetingSpeechBn.
  ///
  /// In en, this message translates to:
  /// **'Bangla'**
  String get meetingSpeechBn;

  /// No description provided for @meetingSpeechSr.
  ///
  /// In en, this message translates to:
  /// **'Serbian'**
  String get meetingSpeechSr;

  /// No description provided for @meetingSpeechAz.
  ///
  /// In en, this message translates to:
  /// **'Azerbaijani'**
  String get meetingSpeechAz;

  /// No description provided for @meetingSpeechSl.
  ///
  /// In en, this message translates to:
  /// **'Slovenian'**
  String get meetingSpeechSl;

  /// No description provided for @meetingSpeechKn.
  ///
  /// In en, this message translates to:
  /// **'Kannada'**
  String get meetingSpeechKn;

  /// No description provided for @meetingSpeechEt.
  ///
  /// In en, this message translates to:
  /// **'Estonian'**
  String get meetingSpeechEt;

  /// No description provided for @meetingSpeechMk.
  ///
  /// In en, this message translates to:
  /// **'Macedonian'**
  String get meetingSpeechMk;

  /// No description provided for @meetingSpeechBr.
  ///
  /// In en, this message translates to:
  /// **'Breton'**
  String get meetingSpeechBr;

  /// No description provided for @meetingSpeechEu.
  ///
  /// In en, this message translates to:
  /// **'Basque'**
  String get meetingSpeechEu;

  /// No description provided for @meetingSpeechIs.
  ///
  /// In en, this message translates to:
  /// **'Icelandic'**
  String get meetingSpeechIs;

  /// No description provided for @meetingSpeechHy.
  ///
  /// In en, this message translates to:
  /// **'Armenian'**
  String get meetingSpeechHy;

  /// No description provided for @meetingSpeechNe.
  ///
  /// In en, this message translates to:
  /// **'Nepali'**
  String get meetingSpeechNe;

  /// No description provided for @meetingSpeechMn.
  ///
  /// In en, this message translates to:
  /// **'Mongolian'**
  String get meetingSpeechMn;

  /// No description provided for @meetingSpeechBs.
  ///
  /// In en, this message translates to:
  /// **'Bosnian'**
  String get meetingSpeechBs;

  /// No description provided for @meetingSpeechKk.
  ///
  /// In en, this message translates to:
  /// **'Kazakh'**
  String get meetingSpeechKk;

  /// No description provided for @meetingSpeechSq.
  ///
  /// In en, this message translates to:
  /// **'Albanian'**
  String get meetingSpeechSq;

  /// No description provided for @meetingSpeechSw.
  ///
  /// In en, this message translates to:
  /// **'Swahili'**
  String get meetingSpeechSw;

  /// No description provided for @meetingSpeechGl.
  ///
  /// In en, this message translates to:
  /// **'Galician'**
  String get meetingSpeechGl;

  /// No description provided for @meetingSpeechMr.
  ///
  /// In en, this message translates to:
  /// **'Marathi'**
  String get meetingSpeechMr;

  /// No description provided for @meetingSpeechPa.
  ///
  /// In en, this message translates to:
  /// **'Punjabi'**
  String get meetingSpeechPa;

  /// No description provided for @meetingSpeechSi.
  ///
  /// In en, this message translates to:
  /// **'Sinhala'**
  String get meetingSpeechSi;

  /// No description provided for @meetingSpeechKm.
  ///
  /// In en, this message translates to:
  /// **'Khmer'**
  String get meetingSpeechKm;

  /// No description provided for @meetingSpeechSn.
  ///
  /// In en, this message translates to:
  /// **'Shona'**
  String get meetingSpeechSn;

  /// No description provided for @meetingSpeechYo.
  ///
  /// In en, this message translates to:
  /// **'Yoruba'**
  String get meetingSpeechYo;

  /// No description provided for @meetingSpeechSo.
  ///
  /// In en, this message translates to:
  /// **'Somali'**
  String get meetingSpeechSo;

  /// No description provided for @meetingSpeechAf.
  ///
  /// In en, this message translates to:
  /// **'Afrikaans'**
  String get meetingSpeechAf;

  /// No description provided for @meetingSpeechOc.
  ///
  /// In en, this message translates to:
  /// **'Occitan'**
  String get meetingSpeechOc;

  /// No description provided for @meetingSpeechKa.
  ///
  /// In en, this message translates to:
  /// **'Georgian'**
  String get meetingSpeechKa;

  /// No description provided for @meetingSpeechBe.
  ///
  /// In en, this message translates to:
  /// **'Belarusian'**
  String get meetingSpeechBe;

  /// No description provided for @meetingSpeechTg.
  ///
  /// In en, this message translates to:
  /// **'Tajik'**
  String get meetingSpeechTg;

  /// No description provided for @meetingSpeechSd.
  ///
  /// In en, this message translates to:
  /// **'Sindhi'**
  String get meetingSpeechSd;

  /// No description provided for @meetingSpeechGu.
  ///
  /// In en, this message translates to:
  /// **'Gujarati'**
  String get meetingSpeechGu;

  /// No description provided for @meetingSpeechAm.
  ///
  /// In en, this message translates to:
  /// **'Amharic'**
  String get meetingSpeechAm;

  /// No description provided for @meetingSpeechYi.
  ///
  /// In en, this message translates to:
  /// **'Yiddish'**
  String get meetingSpeechYi;

  /// No description provided for @meetingSpeechLo.
  ///
  /// In en, this message translates to:
  /// **'Lao'**
  String get meetingSpeechLo;

  /// No description provided for @meetingSpeechUz.
  ///
  /// In en, this message translates to:
  /// **'Uzbek'**
  String get meetingSpeechUz;

  /// No description provided for @meetingSpeechFo.
  ///
  /// In en, this message translates to:
  /// **'Faroese'**
  String get meetingSpeechFo;

  /// No description provided for @meetingSpeechHt.
  ///
  /// In en, this message translates to:
  /// **'Haitian Creole'**
  String get meetingSpeechHt;

  /// No description provided for @meetingSpeechPs.
  ///
  /// In en, this message translates to:
  /// **'Pashto'**
  String get meetingSpeechPs;

  /// No description provided for @meetingSpeechTk.
  ///
  /// In en, this message translates to:
  /// **'Turkmen'**
  String get meetingSpeechTk;

  /// No description provided for @meetingSpeechNn.
  ///
  /// In en, this message translates to:
  /// **'Norwegian Nynorsk'**
  String get meetingSpeechNn;

  /// No description provided for @meetingSpeechMt.
  ///
  /// In en, this message translates to:
  /// **'Maltese'**
  String get meetingSpeechMt;

  /// No description provided for @meetingSpeechSa.
  ///
  /// In en, this message translates to:
  /// **'Sanskrit'**
  String get meetingSpeechSa;

  /// No description provided for @meetingSpeechLb.
  ///
  /// In en, this message translates to:
  /// **'Luxembourgish'**
  String get meetingSpeechLb;

  /// No description provided for @meetingSpeechMy.
  ///
  /// In en, this message translates to:
  /// **'Burmese'**
  String get meetingSpeechMy;

  /// No description provided for @meetingSpeechBo.
  ///
  /// In en, this message translates to:
  /// **'Tibetan'**
  String get meetingSpeechBo;

  /// No description provided for @meetingSpeechTl.
  ///
  /// In en, this message translates to:
  /// **'Tagalog'**
  String get meetingSpeechTl;

  /// No description provided for @meetingSpeechMg.
  ///
  /// In en, this message translates to:
  /// **'Malagasy'**
  String get meetingSpeechMg;

  /// No description provided for @meetingSpeechAs.
  ///
  /// In en, this message translates to:
  /// **'Assamese'**
  String get meetingSpeechAs;

  /// No description provided for @meetingSpeechTt.
  ///
  /// In en, this message translates to:
  /// **'Tatar'**
  String get meetingSpeechTt;

  /// No description provided for @meetingSpeechHaw.
  ///
  /// In en, this message translates to:
  /// **'Hawaiian'**
  String get meetingSpeechHaw;

  /// No description provided for @meetingSpeechLn.
  ///
  /// In en, this message translates to:
  /// **'Lingala'**
  String get meetingSpeechLn;

  /// No description provided for @meetingSpeechHa.
  ///
  /// In en, this message translates to:
  /// **'Hausa'**
  String get meetingSpeechHa;

  /// No description provided for @meetingSpeechBa.
  ///
  /// In en, this message translates to:
  /// **'Bashkir'**
  String get meetingSpeechBa;

  /// No description provided for @meetingSpeechJw.
  ///
  /// In en, this message translates to:
  /// **'Javanese'**
  String get meetingSpeechJw;

  /// No description provided for @meetingSpeechSu.
  ///
  /// In en, this message translates to:
  /// **'Sundanese'**
  String get meetingSpeechSu;

  /// No description provided for @meetingUiEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get meetingUiEn;

  /// No description provided for @meetingUiDe.
  ///
  /// In en, this message translates to:
  /// **'Deutsch'**
  String get meetingUiDe;

  /// No description provided for @meetingUiEs.
  ///
  /// In en, this message translates to:
  /// **'español'**
  String get meetingUiEs;

  /// No description provided for @meetingUiFr.
  ///
  /// In en, this message translates to:
  /// **'français'**
  String get meetingUiFr;

  /// No description provided for @meetingUiPt.
  ///
  /// In en, this message translates to:
  /// **'português'**
  String get meetingUiPt;

  /// No description provided for @meetingNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Meeting Notes'**
  String get meetingNotificationTitle;

  /// No description provided for @meetingNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Return to your meeting notes whenever you are ready.'**
  String get meetingNotificationBody;

  /// No description provided for @meetingNotificationChannel.
  ///
  /// In en, this message translates to:
  /// **'Meeting reminders'**
  String get meetingNotificationChannel;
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
      <String>['de', 'en', 'es', 'fr', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
