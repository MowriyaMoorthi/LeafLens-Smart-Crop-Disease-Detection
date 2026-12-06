import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_te.dart';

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
    Locale('hi'),
    Locale('ta'),
    Locale('te'),
  ];

  /// Application title
  ///
  /// In en, this message translates to:
  /// **'LeafLens'**
  String get appTitle;

  /// Application subtitle
  ///
  /// In en, this message translates to:
  /// **'AI-Powered Smart Crop Farming Assistant'**
  String get appSubtitle;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get viewDetails;

  /// No description provided for @learnMore.
  ///
  /// In en, this message translates to:
  /// **'Learn More'**
  String get learnMore;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get somethingWentWrong;

  /// No description provided for @noInternetConnection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Please check your network.'**
  String get noInternetConnection;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please log in again.'**
  String get sessionExpired;

  /// No description provided for @serverError.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect to server. Please check the backend.'**
  String get serverError;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @tamil.
  ///
  /// In en, this message translates to:
  /// **'தமிழ் (Tamil)'**
  String get tamil;

  /// No description provided for @hindi.
  ///
  /// In en, this message translates to:
  /// **'हिंदी (Hindi)'**
  String get hindi;

  /// No description provided for @telugu.
  ///
  /// In en, this message translates to:
  /// **'తెలుగు (Telugu)'**
  String get telugu;

  /// No description provided for @languageChangedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Language changed successfully.'**
  String get languageChangedSuccess;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue using AI-Powered Smart Crop Disease Detection and Treatment Recommendation'**
  String get signInSubtitle;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @continueWithEmailCode.
  ///
  /// In en, this message translates to:
  /// **'Continue with email code'**
  String get continueWithEmailCode;

  /// No description provided for @orLoginWithEmail.
  ///
  /// In en, this message translates to:
  /// **'OR LOGIN WITH EMAIL'**
  String get orLoginWithEmail;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @enterYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get enterYourEmail;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @enterYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get enterYourPassword;

  /// No description provided for @pleaseEnterEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get pleaseEnterEmail;

  /// No description provided for @pleaseEnterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get pleaseEnterValidEmail;

  /// No description provided for @pleaseEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get pleaseEnterPassword;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordTooShort;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dontHaveAccount;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create an account to protect your crops with AI-driven diagnostics'**
  String get registerSubtitle;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @enterFullName.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get enterFullName;

  /// No description provided for @pleaseEnterFullName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name'**
  String get pleaseEnterFullName;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @pleaseConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get pleaseConfirmPassword;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send Code'**
  String get sendCode;

  /// No description provided for @enterVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Enter verification code'**
  String get enterVerificationCode;

  /// No description provided for @verifyCode.
  ///
  /// In en, this message translates to:
  /// **'Verify Code'**
  String get verifyCode;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend Code'**
  String get resendCode;

  /// No description provided for @codeSent.
  ///
  /// In en, this message translates to:
  /// **'Verification code has been sent.'**
  String get codeSent;

  /// No description provided for @onboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'AI Crop Disease Detection'**
  String get onboardingTitle1;

  /// No description provided for @onboardingDesc1.
  ///
  /// In en, this message translates to:
  /// **'Snap a photo of any crop leaf to instantly identify diseases and severity with explainable AI.'**
  String get onboardingDesc1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In en, this message translates to:
  /// **'Smart Weather & Irrigation'**
  String get onboardingTitle2;

  /// No description provided for @onboardingDesc2.
  ///
  /// In en, this message translates to:
  /// **'Receive real-time weather advisories and irrigation recommendations tailored to your farm.'**
  String get onboardingDesc2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In en, this message translates to:
  /// **'Expert Farming Guidance'**
  String get onboardingTitle3;

  /// No description provided for @onboardingDesc3.
  ///
  /// In en, this message translates to:
  /// **'Chat with our multilingual agricultural assistant for customized crop health solutions.'**
  String get onboardingDesc3;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, Farmer'**
  String get homeGreeting;

  /// No description provided for @homeOverview.
  ///
  /// In en, this message translates to:
  /// **'Farm Health Overview'**
  String get homeOverview;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @diseaseDetection.
  ///
  /// In en, this message translates to:
  /// **'Disease Detection'**
  String get diseaseDetection;

  /// No description provided for @diseaseHistory.
  ///
  /// In en, this message translates to:
  /// **'Disease History'**
  String get diseaseHistory;

  /// No description provided for @weatherAndRisk.
  ///
  /// In en, this message translates to:
  /// **'Weather & Risk'**
  String get weatherAndRisk;

  /// No description provided for @smartIrrigation.
  ///
  /// In en, this message translates to:
  /// **'Smart Irrigation'**
  String get smartIrrigation;

  /// No description provided for @nutrientAdvisory.
  ///
  /// In en, this message translates to:
  /// **'Nutrient Advisory'**
  String get nutrientAdvisory;

  /// No description provided for @cropGrowth.
  ///
  /// In en, this message translates to:
  /// **'Crop Growth'**
  String get cropGrowth;

  /// No description provided for @cropGrowthMonitoring.
  ///
  /// In en, this message translates to:
  /// **'Crop Growth Monitoring'**
  String get cropGrowthMonitoring;

  /// No description provided for @yieldPrediction.
  ///
  /// In en, this message translates to:
  /// **'Yield Prediction'**
  String get yieldPrediction;

  /// No description provided for @aiYieldPrediction.
  ///
  /// In en, this message translates to:
  /// **'AI Yield Prediction'**
  String get aiYieldPrediction;

  /// No description provided for @cropRecommendation.
  ///
  /// In en, this message translates to:
  /// **'Crop Recommendation'**
  String get cropRecommendation;

  /// No description provided for @treatmentCost.
  ///
  /// In en, this message translates to:
  /// **'Treatment Cost'**
  String get treatmentCost;

  /// No description provided for @chatAssistant.
  ///
  /// In en, this message translates to:
  /// **'Chatbot Assistant'**
  String get chatAssistant;

  /// No description provided for @myFarms.
  ///
  /// In en, this message translates to:
  /// **'My Farms'**
  String get myFarms;

  /// No description provided for @recentDiagnoses.
  ///
  /// In en, this message translates to:
  /// **'Recent Disease Detections'**
  String get recentDiagnoses;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @scanCropLeaf.
  ///
  /// In en, this message translates to:
  /// **'Scan Crop Leaf'**
  String get scanCropLeaf;

  /// No description provided for @scanLeafSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Capture or upload a clear photo of the affected leaf'**
  String get scanLeafSubtitle;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get chooseFromGallery;

  /// No description provided for @analyzingLeaf.
  ///
  /// In en, this message translates to:
  /// **'Analyzing leaf image with AI…'**
  String get analyzingLeaf;

  /// No description provided for @leafValidationFailed.
  ///
  /// In en, this message translates to:
  /// **'Please capture a clear, single crop leaf image.'**
  String get leafValidationFailed;

  /// No description provided for @uploadGuidelines.
  ///
  /// In en, this message translates to:
  /// **'Tips for accurate diagnosis: ensure good lighting, focus closely on symptoms, and avoid blurry leaves.'**
  String get uploadGuidelines;

  /// No description provided for @diagnosisResults.
  ///
  /// In en, this message translates to:
  /// **'Diagnosis Results'**
  String get diagnosisResults;

  /// No description provided for @detectedDisease.
  ///
  /// In en, this message translates to:
  /// **'Detected Disease'**
  String get detectedDisease;

  /// No description provided for @healthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy'**
  String get healthy;

  /// No description provided for @confidence.
  ///
  /// In en, this message translates to:
  /// **'Confidence'**
  String get confidence;

  /// No description provided for @severityLevel.
  ///
  /// In en, this message translates to:
  /// **'Severity Level'**
  String get severityLevel;

  /// No description provided for @severityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get severityLow;

  /// No description provided for @severityModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get severityModerate;

  /// No description provided for @severityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get severityHigh;

  /// No description provided for @severitySevere.
  ///
  /// In en, this message translates to:
  /// **'Severe'**
  String get severitySevere;

  /// No description provided for @aiExplanation.
  ///
  /// In en, this message translates to:
  /// **'Explainable AI (Grad-CAM Heatmap)'**
  String get aiExplanation;

  /// No description provided for @aiExplanationDesc.
  ///
  /// In en, this message translates to:
  /// **'The highlighted regions show the leaf areas the AI focused on to detect disease symptoms.'**
  String get aiExplanationDesc;

  /// No description provided for @symptoms.
  ///
  /// In en, this message translates to:
  /// **'Symptoms'**
  String get symptoms;

  /// No description provided for @causes.
  ///
  /// In en, this message translates to:
  /// **'Causes'**
  String get causes;

  /// No description provided for @affectedCrops.
  ///
  /// In en, this message translates to:
  /// **'Affected Crops'**
  String get affectedCrops;

  /// No description provided for @treatmentRecommendations.
  ///
  /// In en, this message translates to:
  /// **'Treatment Recommendations'**
  String get treatmentRecommendations;

  /// No description provided for @organicTreatment.
  ///
  /// In en, this message translates to:
  /// **'Organic Treatment'**
  String get organicTreatment;

  /// No description provided for @chemicalTreatment.
  ///
  /// In en, this message translates to:
  /// **'Chemical Treatment'**
  String get chemicalTreatment;

  /// No description provided for @prevention.
  ///
  /// In en, this message translates to:
  /// **'Prevention & Management'**
  String get prevention;

  /// No description provided for @safetyPrecautions.
  ///
  /// In en, this message translates to:
  /// **'Safety Precautions'**
  String get safetyPrecautions;

  /// No description provided for @askAiAboutDisease.
  ///
  /// In en, this message translates to:
  /// **'Ask Assistant About This Disease'**
  String get askAiAboutDisease;

  /// No description provided for @saveDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Save Diagnosis'**
  String get saveDiagnosis;

  /// No description provided for @diagnosisSaved.
  ///
  /// In en, this message translates to:
  /// **'Diagnosis saved to history.'**
  String get diagnosisSaved;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'Diagnosis History'**
  String get historyTitle;

  /// No description provided for @noHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'No Diagnoses Yet'**
  String get noHistoryTitle;

  /// No description provided for @noHistorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your past crop health scans and AI predictions will appear here.'**
  String get noHistorySubtitle;

  /// No description provided for @deleteDiagnosisConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this diagnosis?'**
  String get deleteDiagnosisConfirm;

  /// No description provided for @weatherTitle.
  ///
  /// In en, this message translates to:
  /// **'Weather & Crop Risk'**
  String get weatherTitle;

  /// No description provided for @currentTemperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get currentTemperature;

  /// No description provided for @humidity.
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get humidity;

  /// No description provided for @rainForecast.
  ///
  /// In en, this message translates to:
  /// **'Rain Forecast'**
  String get rainForecast;

  /// No description provided for @diseaseRiskIndicator.
  ///
  /// In en, this message translates to:
  /// **'Weather-Based Disease Risk'**
  String get diseaseRiskIndicator;

  /// No description provided for @riskLevel.
  ///
  /// In en, this message translates to:
  /// **'Risk Level'**
  String get riskLevel;

  /// No description provided for @riskLow.
  ///
  /// In en, this message translates to:
  /// **'Low Risk'**
  String get riskLow;

  /// No description provided for @riskModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate Risk'**
  String get riskModerate;

  /// No description provided for @riskHigh.
  ///
  /// In en, this message translates to:
  /// **'High Risk'**
  String get riskHigh;

  /// No description provided for @weatherAdvice.
  ///
  /// In en, this message translates to:
  /// **'Weather Advisory'**
  String get weatherAdvice;

  /// No description provided for @irrigationTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart Irrigation'**
  String get irrigationTitle;

  /// No description provided for @recommendedAction.
  ///
  /// In en, this message translates to:
  /// **'Recommended Action'**
  String get recommendedAction;

  /// No description provided for @irrigationStatus.
  ///
  /// In en, this message translates to:
  /// **'Irrigation Status'**
  String get irrigationStatus;

  /// No description provided for @nextIrrigationTime.
  ///
  /// In en, this message translates to:
  /// **'Next Recommended Time'**
  String get nextIrrigationTime;

  /// No description provided for @cropWaterDemand.
  ///
  /// In en, this message translates to:
  /// **'Crop Water Demand'**
  String get cropWaterDemand;

  /// No description provided for @weatherSummary.
  ///
  /// In en, this message translates to:
  /// **'Weather Summary'**
  String get weatherSummary;

  /// No description provided for @nutrientTitle.
  ///
  /// In en, this message translates to:
  /// **'Nutrient Advisory'**
  String get nutrientTitle;

  /// No description provided for @selectSymptomsPrompt.
  ///
  /// In en, this message translates to:
  /// **'Select the visible leaf symptoms you observe on your crop:'**
  String get selectSymptomsPrompt;

  /// No description provided for @analyzeNutrients.
  ///
  /// In en, this message translates to:
  /// **'Analyze Symptoms'**
  String get analyzeNutrients;

  /// No description provided for @possibleDeficiency.
  ///
  /// In en, this message translates to:
  /// **'Possible Nutrient Deficiency'**
  String get possibleDeficiency;

  /// No description provided for @symptomMatch.
  ///
  /// In en, this message translates to:
  /// **'Symptom Match'**
  String get symptomMatch;

  /// No description provided for @recommendedAmendments.
  ///
  /// In en, this message translates to:
  /// **'Recommended Sources & Amendments'**
  String get recommendedAmendments;

  /// No description provided for @nutrientDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'This is a symptom-based advisory. Verify with local soil or leaf testing before large fertilizer applications.'**
  String get nutrientDisclaimer;

  /// No description provided for @farmsTitle.
  ///
  /// In en, this message translates to:
  /// **'My Farms'**
  String get farmsTitle;

  /// No description provided for @farmsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No Farms Yet'**
  String get farmsEmptyTitle;

  /// No description provided for @farmsEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add your first farm to start tracking crop health.'**
  String get farmsEmptySubtitle;

  /// No description provided for @addFarm.
  ///
  /// In en, this message translates to:
  /// **'Add Farm'**
  String get addFarm;

  /// No description provided for @editFarm.
  ///
  /// In en, this message translates to:
  /// **'Edit Farm'**
  String get editFarm;

  /// No description provided for @farmDetails.
  ///
  /// In en, this message translates to:
  /// **'Farm Details'**
  String get farmDetails;

  /// No description provided for @farmName.
  ///
  /// In en, this message translates to:
  /// **'Farm Name'**
  String get farmName;

  /// No description provided for @farmLocation.
  ///
  /// In en, this message translates to:
  /// **'Farm Location'**
  String get farmLocation;

  /// No description provided for @farmArea.
  ///
  /// In en, this message translates to:
  /// **'Area (hectares)'**
  String get farmArea;

  /// No description provided for @farmCropType.
  ///
  /// In en, this message translates to:
  /// **'Crop Type'**
  String get farmCropType;

  /// No description provided for @farmCropVariety.
  ///
  /// In en, this message translates to:
  /// **'Crop Variety'**
  String get farmCropVariety;

  /// No description provided for @farmDescription.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get farmDescription;

  /// No description provided for @farmSoilType.
  ///
  /// In en, this message translates to:
  /// **'Soil Type (optional)'**
  String get farmSoilType;

  /// No description provided for @farmIrrigationType.
  ///
  /// In en, this message translates to:
  /// **'Irrigation Type (optional)'**
  String get farmIrrigationType;

  /// No description provided for @farmPlantingDate.
  ///
  /// In en, this message translates to:
  /// **'Planting Date (optional)'**
  String get farmPlantingDate;

  /// No description provided for @farmHarvestDate.
  ///
  /// In en, this message translates to:
  /// **'Expected Harvest Date (optional)'**
  String get farmHarvestDate;

  /// No description provided for @farmNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Farm name is required.'**
  String get farmNameRequired;

  /// No description provided for @farmLocationRequired.
  ///
  /// In en, this message translates to:
  /// **'Location is required.'**
  String get farmLocationRequired;

  /// No description provided for @farmAreaRequired.
  ///
  /// In en, this message translates to:
  /// **'Area is required.'**
  String get farmAreaRequired;

  /// No description provided for @farmAreaInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid area > 0.'**
  String get farmAreaInvalid;

  /// No description provided for @farmCropTypeRequired.
  ///
  /// In en, this message translates to:
  /// **'Crop type is required.'**
  String get farmCropTypeRequired;

  /// No description provided for @deleteFarmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Farm?'**
  String get deleteFarmTitle;

  /// No description provided for @deleteFarmMessage.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete this farm and all its data. This cannot be undone.'**
  String get deleteFarmMessage;

  /// No description provided for @farmDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Farm deleted successfully.'**
  String get farmDeletedSuccess;

  /// No description provided for @farmSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Farm saved successfully.'**
  String get farmSavedSuccess;

  /// No description provided for @farmLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load farms.'**
  String get farmLoadError;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'All Clear!'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'You have no notifications at this time.'**
  String get notificationsEmptySubtitle;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark All as Read'**
  String get markAllRead;

  /// No description provided for @notificationLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load notifications.'**
  String get notificationLoadError;

  /// No description provided for @notificationMarkReadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to mark notification as read.'**
  String get notificationMarkReadError;

  /// No description provided for @reportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Crop Reports'**
  String get reportsTitle;

  /// No description provided for @reportsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No Diagnoses Yet'**
  String get reportsEmptyTitle;

  /// No description provided for @reportsEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Diagnose a crop disease first to generate reports.'**
  String get reportsEmptySubtitle;

  /// No description provided for @generateReport.
  ///
  /// In en, this message translates to:
  /// **'Generate PDF Report'**
  String get generateReport;

  /// No description provided for @generatingReport.
  ///
  /// In en, this message translates to:
  /// **'Generating report…'**
  String get generatingReport;

  /// No description provided for @reportGeneratedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Report generated and ready to share.'**
  String get reportGeneratedSuccess;

  /// No description provided for @reportLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load diagnosis history.'**
  String get reportLoadError;

  /// No description provided for @selectDiagnosisHint.
  ///
  /// In en, this message translates to:
  /// **'Select a diagnosis below to generate a report.'**
  String get selectDiagnosisHint;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @cropFarmer.
  ///
  /// In en, this message translates to:
  /// **'Crop Farmer'**
  String get cropFarmer;

  /// No description provided for @smartFarmingUser.
  ///
  /// In en, this message translates to:
  /// **'Smart Farming User'**
  String get smartFarmingUser;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @accountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your farming application account'**
  String get accountSubtitle;

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'About Application'**
  String get aboutApp;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @logoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get logoutConfirm;

  /// No description provided for @chatbotTitle.
  ///
  /// In en, this message translates to:
  /// **'Farming Assistant'**
  String get chatbotTitle;

  /// No description provided for @chatbotWelcome.
  ///
  /// In en, this message translates to:
  /// **'Hello! I am your Smart Farming Assistant. How can I help you today with your crops?'**
  String get chatbotWelcome;

  /// No description provided for @chatbotHint.
  ///
  /// In en, this message translates to:
  /// **'Ask about crop diseases, watering, nutrients…'**
  String get chatbotHint;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @growthStage.
  ///
  /// In en, this message translates to:
  /// **'Growth stage'**
  String get growthStage;

  /// No description provided for @daysToHarvest.
  ///
  /// In en, this message translates to:
  /// **'Days to Harvest'**
  String get daysToHarvest;

  /// No description provided for @costEstimation.
  ///
  /// In en, this message translates to:
  /// **'Treatment Cost Estimation'**
  String get costEstimation;

  /// No description provided for @estimatedCost.
  ///
  /// In en, this message translates to:
  /// **'Estimated Treatment Cost'**
  String get estimatedCost;

  /// No description provided for @suitableCrops.
  ///
  /// In en, this message translates to:
  /// **'Suitable Crops for Your Area'**
  String get suitableCrops;

  /// No description provided for @yieldForecast.
  ///
  /// In en, this message translates to:
  /// **'Yield Prediction'**
  String get yieldForecast;

  /// No description provided for @selectLeafImage.
  ///
  /// In en, this message translates to:
  /// **'Select Leaf Image'**
  String get selectLeafImage;

  /// No description provided for @changeImage.
  ///
  /// In en, this message translates to:
  /// **'Change Image'**
  String get changeImage;

  /// No description provided for @analyzeDisease.
  ///
  /// In en, this message translates to:
  /// **'Analyze Disease'**
  String get analyzeDisease;

  /// No description provided for @noLeafImageSelected.
  ///
  /// In en, this message translates to:
  /// **'No leaf image selected'**
  String get noLeafImageSelected;

  /// No description provided for @cropHealthAssessment.
  ///
  /// In en, this message translates to:
  /// **'Crop Health Assessment'**
  String get cropHealthAssessment;

  /// No description provided for @cropHealthScore.
  ///
  /// In en, this message translates to:
  /// **'Crop Health Score'**
  String get cropHealthScore;

  /// No description provided for @aiFocusArea.
  ///
  /// In en, this message translates to:
  /// **'AI Focus Area'**
  String get aiFocusArea;

  /// No description provided for @aiFocusAreaDesc.
  ///
  /// In en, this message translates to:
  /// **'Grad-CAM highlights the areas of the leaf that contributed most to the AI disease prediction.'**
  String get aiFocusAreaDesc;

  /// No description provided for @unableToLoadAiFocusImage.
  ///
  /// In en, this message translates to:
  /// **'Unable to load AI focus image.'**
  String get unableToLoadAiFocusImage;

  /// No description provided for @noInformationAvailable.
  ///
  /// In en, this message translates to:
  /// **'No information available.'**
  String get noInformationAvailable;

  /// No description provided for @diagnosisAnalyzedAndSaved.
  ///
  /// In en, this message translates to:
  /// **'Diagnosis analyzed and saved to history.'**
  String get diagnosisAnalyzedAndSaved;

  /// No description provided for @aiPredictionFailed.
  ///
  /// In en, this message translates to:
  /// **'AI prediction failed.'**
  String get aiPredictionFailed;

  /// No description provided for @unknownDisease.
  ///
  /// In en, this message translates to:
  /// **'Unknown disease'**
  String get unknownDisease;

  /// No description provided for @unknownDate.
  ///
  /// In en, this message translates to:
  /// **'Unknown date'**
  String get unknownDate;

  /// No description provided for @mild.
  ///
  /// In en, this message translates to:
  /// **'Mild'**
  String get mild;

  /// No description provided for @riskScore.
  ///
  /// In en, this message translates to:
  /// **'Risk Score'**
  String get riskScore;

  /// No description provided for @selectFarmPrompt.
  ///
  /// In en, this message translates to:
  /// **'Select a farm to view irrigation advice'**
  String get selectFarmPrompt;

  /// No description provided for @selectFarm.
  ///
  /// In en, this message translates to:
  /// **'Select Farm'**
  String get selectFarm;

  /// No description provided for @noFarmsFound.
  ///
  /// In en, this message translates to:
  /// **'No farms found. Please add a farm first.'**
  String get noFarmsFound;

  /// No description provided for @voiceNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Voice playback is not available.'**
  String get voiceNotAvailable;

  /// No description provided for @listening.
  ///
  /// In en, this message translates to:
  /// **'Listening...'**
  String get listening;

  /// No description provided for @tapToSpeak.
  ///
  /// In en, this message translates to:
  /// **'Tap microphone to speak'**
  String get tapToSpeak;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @enterPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number'**
  String get enterPhoneNumber;

  /// No description provided for @sendOtp.
  ///
  /// In en, this message translates to:
  /// **'Send OTP'**
  String get sendOtp;

  /// No description provided for @verifyOtp.
  ///
  /// In en, this message translates to:
  /// **'Verify OTP'**
  String get verifyOtp;

  /// No description provided for @loginSuccess.
  ///
  /// In en, this message translates to:
  /// **'Login successful!'**
  String get loginSuccess;

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login failed. Please try again.'**
  String get loginFailed;

  /// No description provided for @serverConnectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect to the server. Please try again.'**
  String get serverConnectionFailed;

  /// No description provided for @googleSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in failed.'**
  String get googleSignInFailed;

  /// No description provided for @acceptTermsRequired.
  ///
  /// In en, this message translates to:
  /// **'Please accept the Terms & Privacy Policy to continue.'**
  String get acceptTermsRequired;

  /// No description provided for @registrationSuccess.
  ///
  /// In en, this message translates to:
  /// **'Registration successful! Please log in.'**
  String get registrationSuccess;

  /// No description provided for @registrationFailed.
  ///
  /// In en, this message translates to:
  /// **'Registration failed. Please try again.'**
  String get registrationFailed;

  /// No description provided for @emailCodeLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Email Code Login'**
  String get emailCodeLoginTitle;

  /// No description provided for @emailCode.
  ///
  /// In en, this message translates to:
  /// **'Email code'**
  String get emailCode;

  /// No description provided for @emailExampleHint.
  ///
  /// In en, this message translates to:
  /// **'name@example.com'**
  String get emailExampleHint;

  /// No description provided for @enterEmailCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the code from your email'**
  String get enterEmailCodeHint;

  /// No description provided for @useEmailCodeInstead.
  ///
  /// In en, this message translates to:
  /// **'Use email code instead'**
  String get useEmailCodeInstead;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password'**
  String get forgotPasswordTitle;

  /// No description provided for @backToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to Login'**
  String get backToLogin;

  /// No description provided for @phoneLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Phone Number Login'**
  String get phoneLoginTitle;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number'**
  String get mobileNumber;

  /// No description provided for @otpSmsHint.
  ///
  /// In en, this message translates to:
  /// **'Enter OTP received by SMS'**
  String get otpSmsHint;

  /// No description provided for @otpSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send OTP.'**
  String get otpSendFailed;

  /// No description provided for @otpVerificationFailed.
  ///
  /// In en, this message translates to:
  /// **'OTP verification failed.'**
  String get otpVerificationFailed;

  /// No description provided for @verificationFailed.
  ///
  /// In en, this message translates to:
  /// **'Verification failed. Please try again.'**
  String get verificationFailed;

  /// No description provided for @invalidBackendToken.
  ///
  /// In en, this message translates to:
  /// **'Backend did not return an access token.'**
  String get invalidBackendToken;

  /// No description provided for @nameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Name must be at least 2 characters.'**
  String get nameTooShort;

  /// No description provided for @createPassword.
  ///
  /// In en, this message translates to:
  /// **'Create a password'**
  String get createPassword;

  /// No description provided for @reenterPassword.
  ///
  /// In en, this message translates to:
  /// **'Re-enter your password'**
  String get reenterPassword;

  /// No description provided for @pleaseEnterPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter your phone number.'**
  String get pleaseEnterPhoneNumber;

  /// No description provided for @invalidPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number.'**
  String get invalidPhoneNumber;

  /// No description provided for @termsAgreement.
  ///
  /// In en, this message translates to:
  /// **'I agree to the Terms & Conditions and Privacy Policy'**
  String get termsAgreement;

  /// No description provided for @resendConfirmationEmail.
  ///
  /// In en, this message translates to:
  /// **'Resend confirmation email'**
  String get resendConfirmationEmail;

  /// No description provided for @sendEmail.
  ///
  /// In en, this message translates to:
  /// **'Send email'**
  String get sendEmail;

  /// No description provided for @confirmEmailInstructions.
  ///
  /// In en, this message translates to:
  /// **'Open the confirmation email and tap its link. You will return here and be signed in automatically.'**
  String get confirmEmailInstructions;

  /// No description provided for @enterSixDigitOtp.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit OTP'**
  String get enterSixDigitOtp;

  /// No description provided for @loginWithPhone.
  ///
  /// In en, this message translates to:
  /// **'Login with your phone'**
  String get loginWithPhone;

  /// No description provided for @farmNameExample.
  ///
  /// In en, this message translates to:
  /// **'e.g. Greenfield Farm'**
  String get farmNameExample;

  /// No description provided for @farmLocationExample.
  ///
  /// In en, this message translates to:
  /// **'Village, district, or coordinates'**
  String get farmLocationExample;

  /// No description provided for @cropName.
  ///
  /// In en, this message translates to:
  /// **'Crop name'**
  String get cropName;

  /// No description provided for @farmAreaAcres.
  ///
  /// In en, this message translates to:
  /// **'Farm area (acres)'**
  String get farmAreaAcres;

  /// No description provided for @enterFarmAreaAcres.
  ///
  /// In en, this message translates to:
  /// **'Enter area in acres'**
  String get enterFarmAreaAcres;

  /// No description provided for @cropNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a crop name.'**
  String get cropNameRequired;

  /// No description provided for @cropVarietyRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a crop variety.'**
  String get cropVarietyRequired;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @createFarm.
  ///
  /// In en, this message translates to:
  /// **'Create Farm'**
  String get createFarm;

  /// No description provided for @farmNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get farmNotes;

  /// No description provided for @farmNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Soil, irrigation, or crop notes'**
  String get farmNotesHint;

  /// No description provided for @plantedOn.
  ///
  /// In en, this message translates to:
  /// **'Planted {date}'**
  String plantedOn(String date);

  /// No description provided for @acresUnit.
  ///
  /// In en, this message translates to:
  /// **'{area} acres'**
  String acresUnit(String area);

  /// No description provided for @cropInformation.
  ///
  /// In en, this message translates to:
  /// **'Crop Information'**
  String get cropInformation;

  /// No description provided for @growingSchedule.
  ///
  /// In en, this message translates to:
  /// **'Growing Schedule'**
  String get growingSchedule;

  /// No description provided for @deleteFarmAction.
  ///
  /// In en, this message translates to:
  /// **'Delete Farm'**
  String get deleteFarmAction;

  /// No description provided for @farmUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unable to load farm.'**
  String get farmUnavailable;

  /// No description provided for @notificationDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification Details'**
  String get notificationDetailTitle;

  /// No description provided for @farmNameRequiredPrompt.
  ///
  /// In en, this message translates to:
  /// **'Please enter a farm name.'**
  String get farmNameRequiredPrompt;

  /// No description provided for @locationRequiredPrompt.
  ///
  /// In en, this message translates to:
  /// **'Please enter a location.'**
  String get locationRequiredPrompt;

  /// No description provided for @farmAreaMustBePositive.
  ///
  /// In en, this message translates to:
  /// **'Farm area must be greater than zero.'**
  String get farmAreaMustBePositive;

  /// No description provided for @growthTimeline.
  ///
  /// In en, this message translates to:
  /// **'Growth timeline'**
  String get growthTimeline;

  /// No description provided for @cropNameExample.
  ///
  /// In en, this message translates to:
  /// **'e.g. Rice'**
  String get cropNameExample;

  /// No description provided for @cropVarietyExample.
  ///
  /// In en, this message translates to:
  /// **'e.g. Basmati 370'**
  String get cropVarietyExample;

  /// No description provided for @plantingDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a planting date.'**
  String get plantingDateRequired;

  /// No description provided for @expectedHarvestDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select an expected harvest date.'**
  String get expectedHarvestDateRequired;

  /// No description provided for @positiveFarmAreaRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a farm area greater than zero.'**
  String get positiveFarmAreaRequired;

  /// No description provided for @harvestDateBeforePlanting.
  ///
  /// In en, this message translates to:
  /// **'Expected harvest date cannot precede planting date.'**
  String get harvestDateBeforePlanting;

  /// No description provided for @selectPlantingDate.
  ///
  /// In en, this message translates to:
  /// **'Select planting date'**
  String get selectPlantingDate;

  /// No description provided for @selectExpectedHarvestDate.
  ///
  /// In en, this message translates to:
  /// **'Select expected harvest date'**
  String get selectExpectedHarvestDate;

  /// No description provided for @noFarmsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No farms available'**
  String get noFarmsAvailable;

  /// No description provided for @addFarmForGrowth.
  ///
  /// In en, this message translates to:
  /// **'Add a farm to view its estimated crop growth timeline.'**
  String get addFarmForGrowth;

  /// No description provided for @openFarmManagement.
  ///
  /// In en, this message translates to:
  /// **'Open Farm Management'**
  String get openFarmManagement;

  /// No description provided for @unableToLoadCropGrowth.
  ///
  /// In en, this message translates to:
  /// **'Unable to load crop growth information.'**
  String get unableToLoadCropGrowth;

  /// No description provided for @growthStageUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Growth stage unavailable'**
  String get growthStageUnavailable;

  /// No description provided for @progressUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Progress unavailable'**
  String get progressUnavailable;

  /// No description provided for @estimatedProgress.
  ///
  /// In en, this message translates to:
  /// **'{progress}% estimated progress'**
  String estimatedProgress(String progress);

  /// No description provided for @fromDay.
  ///
  /// In en, this message translates to:
  /// **'From day {day}'**
  String fromDay(String day);

  /// No description provided for @farmLabel.
  ///
  /// In en, this message translates to:
  /// **'Farm'**
  String get farmLabel;

  /// No description provided for @plantingDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Planting date'**
  String get plantingDateLabel;

  /// No description provided for @expectedHarvestLabel.
  ///
  /// In en, this message translates to:
  /// **'Expected harvest'**
  String get expectedHarvestLabel;

  /// No description provided for @daysSincePlanting.
  ///
  /// In en, this message translates to:
  /// **'Days since planting'**
  String get daysSincePlanting;

  /// No description provided for @totalCropDuration.
  ///
  /// In en, this message translates to:
  /// **'Total crop duration'**
  String get totalCropDuration;

  /// No description provided for @estimatedDaysRemaining.
  ///
  /// In en, this message translates to:
  /// **'Estimated days remaining'**
  String get estimatedDaysRemaining;

  /// No description provided for @farmNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Farm name'**
  String get farmNameLabel;

  /// No description provided for @currentGrowthStage.
  ///
  /// In en, this message translates to:
  /// **'Current growth stage'**
  String get currentGrowthStage;

  /// No description provided for @expectedHarvestPeriod.
  ///
  /// In en, this message translates to:
  /// **'Expected harvest period'**
  String get expectedHarvestPeriod;

  /// No description provided for @notProvided.
  ///
  /// In en, this message translates to:
  /// **'Not provided'**
  String get notProvided;

  /// No description provided for @unavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get unavailable;

  /// No description provided for @daysUnit.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String daysUnit(int count);

  /// No description provided for @selectFarmLocation.
  ///
  /// In en, this message translates to:
  /// **'Select farm location'**
  String get selectFarmLocation;

  /// No description provided for @recommendationLocationNote.
  ///
  /// In en, this message translates to:
  /// **'Uses the stored farm location; continuous GPS tracking is not required.'**
  String get recommendationLocationNote;

  /// No description provided for @recommendedCropsTitle.
  ///
  /// In en, this message translates to:
  /// **'Recommended crops'**
  String get recommendedCropsTitle;

  /// No description provided for @farmStoredLocation.
  ///
  /// In en, this message translates to:
  /// **'Stored location'**
  String get farmStoredLocation;

  /// No description provided for @treatmentCostTitle.
  ///
  /// In en, this message translates to:
  /// **'Treatment Cost Estimation'**
  String get treatmentCostTitle;

  /// No description provided for @selectDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Diagnosis (latest selected by default)'**
  String get selectDiagnosis;

  /// No description provided for @noFarmForCostTitle.
  ///
  /// In en, this message translates to:
  /// **'No farms available'**
  String get noFarmForCostTitle;

  /// No description provided for @addFarmForCost.
  ///
  /// In en, this message translates to:
  /// **'Add a farm to estimate treatment cost.'**
  String get addFarmForCost;

  /// No description provided for @unableToEstimateTreatmentCost.
  ///
  /// In en, this message translates to:
  /// **'Unable to estimate treatment cost.'**
  String get unableToEstimateTreatmentCost;

  /// No description provided for @baselineYieldNotice.
  ///
  /// In en, this message translates to:
  /// **'Baseline prediction — not a validated ML forecast.'**
  String get baselineYieldNotice;

  /// No description provided for @baselinePredictionStatus.
  ///
  /// In en, this message translates to:
  /// **'Baseline prediction'**
  String get baselinePredictionStatus;

  /// No description provided for @baselinePredictionLimitedStatus.
  ///
  /// In en, this message translates to:
  /// **'Baseline prediction with limited data'**
  String get baselinePredictionLimitedStatus;

  /// No description provided for @addFarmForYield.
  ///
  /// In en, this message translates to:
  /// **'Add a farm to receive an estimated yield baseline.'**
  String get addFarmForYield;

  /// No description provided for @unableToEstimateYield.
  ///
  /// In en, this message translates to:
  /// **'Unable to estimate yield.'**
  String get unableToEstimateYield;

  /// No description provided for @estimatedYield.
  ///
  /// In en, this message translates to:
  /// **'Estimated Yield'**
  String get estimatedYield;

  /// No description provided for @farmAndCropDetails.
  ///
  /// In en, this message translates to:
  /// **'Farm and crop details'**
  String get farmAndCropDetails;

  /// No description provided for @factorsAffectingEstimate.
  ///
  /// In en, this message translates to:
  /// **'Factors affecting this estimate'**
  String get factorsAffectingEstimate;

  /// No description provided for @scheduledGrowthProgress.
  ///
  /// In en, this message translates to:
  /// **'{progress}% scheduled growth progress'**
  String scheduledGrowthProgress(String progress);

  /// No description provided for @growthProgressUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Growth progress unavailable'**
  String get growthProgressUnavailable;

  /// No description provided for @suitable.
  ///
  /// In en, this message translates to:
  /// **'Suitable'**
  String get suitable;

  /// No description provided for @lowerSuitability.
  ///
  /// In en, this message translates to:
  /// **'Lower suitability'**
  String get lowerSuitability;

  /// No description provided for @locationBasedCropNote.
  ///
  /// In en, this message translates to:
  /// **'Uses the stored farm location; continuous GPS tracking is not required.'**
  String get locationBasedCropNote;

  /// No description provided for @diagnosisAndFarm.
  ///
  /// In en, this message translates to:
  /// **'Diagnosis and farm'**
  String get diagnosisAndFarm;

  /// No description provided for @recommendedTreatment.
  ///
  /// In en, this message translates to:
  /// **'Recommended treatment'**
  String get recommendedTreatment;

  /// No description provided for @estimatedQuantity.
  ///
  /// In en, this message translates to:
  /// **'Estimated quantity'**
  String get estimatedQuantity;

  /// No description provided for @estimatedUnitCost.
  ///
  /// In en, this message translates to:
  /// **'Estimated unit cost'**
  String get estimatedUnitCost;

  /// No description provided for @costBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Cost breakdown'**
  String get costBreakdown;

  /// No description provided for @totalEstimatedTreatmentCost.
  ///
  /// In en, this message translates to:
  /// **'Total estimated treatment cost'**
  String get totalEstimatedTreatmentCost;

  /// No description provided for @suitableSeason.
  ///
  /// In en, this message translates to:
  /// **'Suitable season'**
  String get suitableSeason;

  /// No description provided for @waterRequirement.
  ///
  /// In en, this message translates to:
  /// **'Water requirement'**
  String get waterRequirement;

  /// No description provided for @growingDuration.
  ///
  /// In en, this message translates to:
  /// **'Growing duration'**
  String get growingDuration;

  /// No description provided for @whyRecommended.
  ///
  /// In en, this message translates to:
  /// **'Why recommended'**
  String get whyRecommended;

  /// No description provided for @treatmentUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Treatment unavailable.'**
  String get treatmentUnavailable;

  /// No description provided for @nutrientSymptom1.
  ///
  /// In en, this message translates to:
  /// **'Older leaves are turning yellow'**
  String get nutrientSymptom1;

  /// No description provided for @nutrientSymptom2.
  ///
  /// In en, this message translates to:
  /// **'Overall plant growth appears slow'**
  String get nutrientSymptom2;

  /// No description provided for @nutrientSymptom3.
  ///
  /// In en, this message translates to:
  /// **'Leaves look pale green'**
  String get nutrientSymptom3;

  /// No description provided for @nutrientSymptom4.
  ///
  /// In en, this message translates to:
  /// **'Plant growth is stunted'**
  String get nutrientSymptom4;

  /// No description provided for @nutrientSymptom5.
  ///
  /// In en, this message translates to:
  /// **'Older leaves may develop dark green or purplish coloration'**
  String get nutrientSymptom5;

  /// No description provided for @nutrientSymptom6.
  ///
  /// In en, this message translates to:
  /// **'Root development appears weak'**
  String get nutrientSymptom6;

  /// No description provided for @nutrientSymptom7.
  ///
  /// In en, this message translates to:
  /// **'Older leaf edges are yellow or brown'**
  String get nutrientSymptom7;

  /// No description provided for @nutrientSymptom8.
  ///
  /// In en, this message translates to:
  /// **'Leaf margins may appear scorched'**
  String get nutrientSymptom8;

  /// No description provided for @nutrientSymptom9.
  ///
  /// In en, this message translates to:
  /// **'Plant may have weak stems'**
  String get nutrientSymptom9;

  /// No description provided for @nutrientSymptom10.
  ///
  /// In en, this message translates to:
  /// **'Young leaves become yellow'**
  String get nutrientSymptom10;

  /// No description provided for @nutrientSymptom11.
  ///
  /// In en, this message translates to:
  /// **'Leaf veins may remain greener than the leaf tissue'**
  String get nutrientSymptom11;

  /// No description provided for @nutrientSymptom12.
  ///
  /// In en, this message translates to:
  /// **'New growth appears pale'**
  String get nutrientSymptom12;

  /// No description provided for @nutrientSymptom13.
  ///
  /// In en, this message translates to:
  /// **'Older leaves show yellowing between veins'**
  String get nutrientSymptom13;

  /// No description provided for @nutrientSymptom14.
  ///
  /// In en, this message translates to:
  /// **'Leaf veins may remain green'**
  String get nutrientSymptom14;

  /// No description provided for @nutrientSymptom15.
  ///
  /// In en, this message translates to:
  /// **'Yellowing begins on older foliage'**
  String get nutrientSymptom15;

  /// No description provided for @weatherRiskDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Weather-based risk is an estimate, not a disease diagnosis. Check crops regularly and seek local expert guidance when symptoms appear.'**
  String get weatherRiskDisclaimer;

  /// No description provided for @nutrientAdvice.
  ///
  /// In en, this message translates to:
  /// **'Nutrient Advice'**
  String get nutrientAdvice;

  /// No description provided for @deleteFarmConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete farm?'**
  String get deleteFarmConfirmTitle;

  /// No description provided for @deleteNotificationConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete notification?'**
  String get deleteNotificationConfirmTitle;

  /// No description provided for @deleteNotificationConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This notification will be permanently deleted.'**
  String get deleteNotificationConfirmMessage;

  /// No description provided for @clearNotificationsConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear all notifications?'**
  String get clearNotificationsConfirmTitle;

  /// No description provided for @clearNotificationsConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'All notifications will be permanently deleted.'**
  String get clearNotificationsConfirmMessage;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get clearAll;

  /// No description provided for @clearAllNotifications.
  ///
  /// In en, this message translates to:
  /// **'Clear All Notifications'**
  String get clearAllNotifications;

  /// No description provided for @markAllReadAction.
  ///
  /// In en, this message translates to:
  /// **'Mark All Read'**
  String get markAllReadAction;

  /// No description provided for @deleteNotification.
  ///
  /// In en, this message translates to:
  /// **'Delete notification'**
  String get deleteNotification;

  /// No description provided for @notificationDeleteError.
  ///
  /// In en, this message translates to:
  /// **'Unable to delete this notification.'**
  String get notificationDeleteError;

  /// No description provided for @notificationClearError.
  ///
  /// In en, this message translates to:
  /// **'Unable to clear notifications.'**
  String get notificationClearError;

  /// No description provided for @notificationUpdateError.
  ///
  /// In en, this message translates to:
  /// **'Unable to update this notification.'**
  String get notificationUpdateError;

  /// No description provided for @deleteFarmTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit farm'**
  String get deleteFarmTooltip;

  /// No description provided for @refreshFarmsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Refresh farms'**
  String get refreshFarmsTooltip;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get noNotifications;

  /// No description provided for @allCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'You are all caught up.'**
  String get allCaughtUp;

  /// No description provided for @unreadNotifications.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unread notification} other{{count} unread notifications}}'**
  String unreadNotifications(int count);

  /// No description provided for @cropHealthAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Crop Health Analytics'**
  String get cropHealthAnalytics;

  /// No description provided for @yourCropHealthOverview.
  ///
  /// In en, this message translates to:
  /// **'Your Crop Health Overview'**
  String get yourCropHealthOverview;

  /// No description provided for @analyticsHistoryNote.
  ///
  /// In en, this message translates to:
  /// **'Analytics generated from your saved diagnosis history.'**
  String get analyticsHistoryNote;

  /// No description provided for @diseaseFrequency.
  ///
  /// In en, this message translates to:
  /// **'Disease Frequency'**
  String get diseaseFrequency;

  /// No description provided for @severityDistribution.
  ///
  /// In en, this message translates to:
  /// **'Severity Distribution'**
  String get severityDistribution;

  /// No description provided for @healthScoreTrend.
  ///
  /// In en, this message translates to:
  /// **'Health Score Trend'**
  String get healthScoreTrend;

  /// No description provided for @healthScoreHistoryNote.
  ///
  /// In en, this message translates to:
  /// **'Health scores from your diagnosis history.'**
  String get healthScoreHistoryNote;

  /// No description provided for @recentDiagnosesTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent Diagnoses'**
  String get recentDiagnosesTitle;

  /// No description provided for @noDiseaseFrequencyData.
  ///
  /// In en, this message translates to:
  /// **'No disease frequency data available.'**
  String get noDiseaseFrequencyData;

  /// No description provided for @noSeverityData.
  ///
  /// In en, this message translates to:
  /// **'No severity data available.'**
  String get noSeverityData;

  /// No description provided for @noHealthTrendData.
  ///
  /// In en, this message translates to:
  /// **'No health-score trend data available.'**
  String get noHealthTrendData;

  /// No description provided for @noRecentDiagnoses.
  ///
  /// In en, this message translates to:
  /// **'No recent diagnoses available.'**
  String get noRecentDiagnoses;

  /// No description provided for @totalDiagnoses.
  ///
  /// In en, this message translates to:
  /// **'Total Diagnoses'**
  String get totalDiagnoses;

  /// No description provided for @savedDiagnosisRecords.
  ///
  /// In en, this message translates to:
  /// **'Saved diagnosis records'**
  String get savedDiagnosisRecords;

  /// No description provided for @averageConfidence.
  ///
  /// In en, this message translates to:
  /// **'Average Confidence'**
  String get averageConfidence;

  /// No description provided for @aiPredictionConfidence.
  ///
  /// In en, this message translates to:
  /// **'AI prediction confidence'**
  String get aiPredictionConfidence;

  /// No description provided for @averageHealthScore.
  ///
  /// In en, this message translates to:
  /// **'Average Health Score'**
  String get averageHealthScore;

  /// No description provided for @basedOnSavedDiagnoses.
  ///
  /// In en, this message translates to:
  /// **'Based on saved diagnoses'**
  String get basedOnSavedDiagnoses;

  /// No description provided for @healthScore.
  ///
  /// In en, this message translates to:
  /// **'Health Score'**
  String get healthScore;

  /// No description provided for @confidenceValue.
  ///
  /// In en, this message translates to:
  /// **'Confidence: {confidence}%'**
  String confidenceValue(String confidence);

  /// No description provided for @severityValue.
  ///
  /// In en, this message translates to:
  /// **'Severity: {severity}'**
  String severityValue(String severity);

  /// No description provided for @listen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listen;

  /// No description provided for @stopListening.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get stopListening;

  /// No description provided for @voiceInput.
  ///
  /// In en, this message translates to:
  /// **'Voice input'**
  String get voiceInput;

  /// No description provided for @speechRecognitionNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition is not available on this device.'**
  String get speechRecognitionNotAvailable;

  /// No description provided for @pageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page Not Found'**
  String get pageNotFound;

  /// No description provided for @noRouteDefined.
  ///
  /// In en, this message translates to:
  /// **'No route is defined for \"{route}\".'**
  String noRouteDefined(String route);

  /// No description provided for @diseaseAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'Crop Disease Alert'**
  String get diseaseAlertTitle;

  /// No description provided for @diseaseAlertBody.
  ///
  /// In en, this message translates to:
  /// **'{disease} detected. Severity: {severity}'**
  String diseaseAlertBody(String disease, String severity);

  /// No description provided for @weatherAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'Weather Disease Risk'**
  String get weatherAlertTitle;

  /// No description provided for @weatherAlertBody.
  ///
  /// In en, this message translates to:
  /// **'{riskLevel} risk ({score}/100). {advice}'**
  String weatherAlertBody(String riskLevel, int score, String advice);

  /// No description provided for @testNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart Crop Alert'**
  String get testNotificationTitle;

  /// No description provided for @testNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Notification system is working successfully.'**
  String get testNotificationBody;

  /// No description provided for @notificationChannelName.
  ///
  /// In en, this message translates to:
  /// **'Crop Alerts'**
  String get notificationChannelName;

  /// No description provided for @notificationChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Notifications related to crop disease and weather risks.'**
  String get notificationChannelDescription;

  /// No description provided for @communityForum.
  ///
  /// In en, this message translates to:
  /// **'Community Forum'**
  String get communityForum;

  /// No description provided for @forumSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Discuss crops, farming tips, and pest advice with fellow farmers'**
  String get forumSubtitle;

  /// No description provided for @createPost.
  ///
  /// In en, this message translates to:
  /// **'Create Post'**
  String get createPost;

  /// No description provided for @editPost.
  ///
  /// In en, this message translates to:
  /// **'Edit Post'**
  String get editPost;

  /// No description provided for @postTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get postTitle;

  /// No description provided for @postTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Brief title for your question or discussion'**
  String get postTitleHint;

  /// No description provided for @postDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get postDescription;

  /// No description provided for @postDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Share details, symptoms, farming methods, or questions...'**
  String get postDescriptionHint;

  /// No description provided for @cropCategory.
  ///
  /// In en, this message translates to:
  /// **'Crop Category'**
  String get cropCategory;

  /// No description provided for @selectCropCategory.
  ///
  /// In en, this message translates to:
  /// **'Select Crop Category'**
  String get selectCropCategory;

  /// No description provided for @allCrops.
  ///
  /// In en, this message translates to:
  /// **'All Crops'**
  String get allCrops;

  /// No description provided for @searchPostsHint.
  ///
  /// In en, this message translates to:
  /// **'Search posts by keyword...'**
  String get searchPostsHint;

  /// No description provided for @noPostsFound.
  ///
  /// In en, this message translates to:
  /// **'No posts found'**
  String get noPostsFound;

  /// No description provided for @noPostsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Be the first to start a conversation in the farming community!'**
  String get noPostsSubtitle;

  /// No description provided for @comments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get comments;

  /// No description provided for @addComment.
  ///
  /// In en, this message translates to:
  /// **'Add a comment...'**
  String get addComment;

  /// No description provided for @postComment.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get postComment;

  /// No description provided for @deletePostConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Post?'**
  String get deletePostConfirmTitle;

  /// No description provided for @deletePostConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this post? This cannot be undone.'**
  String get deletePostConfirmMessage;

  /// No description provided for @deleteCommentConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Comment?'**
  String get deleteCommentConfirmTitle;

  /// No description provided for @deleteCommentConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this comment?'**
  String get deleteCommentConfirmMessage;

  /// No description provided for @postCreatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Post published successfully.'**
  String get postCreatedSuccess;

  /// No description provided for @postUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Post updated successfully.'**
  String get postUpdatedSuccess;

  /// No description provided for @postDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Post deleted successfully.'**
  String get postDeletedSuccess;

  /// No description provided for @commentAddedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Comment added.'**
  String get commentAddedSuccess;

  /// No description provided for @commentDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Comment deleted.'**
  String get commentDeletedSuccess;

  /// No description provided for @author.
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get author;

  /// No description provided for @byAuthor.
  ///
  /// In en, this message translates to:
  /// **'By {author}'**
  String byAuthor(String author);

  /// No description provided for @likesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 like} other{{count} likes}}'**
  String likesCount(int count);

  /// No description provided for @commentsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 comment} other{{count} comments}}'**
  String commentsCount(int count);

  /// No description provided for @enterPostTitle.
  ///
  /// In en, this message translates to:
  /// **'Please enter a title.'**
  String get enterPostTitle;

  /// No description provided for @enterPostDescription.
  ///
  /// In en, this message translates to:
  /// **'Please enter a description.'**
  String get enterPostDescription;

  /// No description provided for @enterPostCategory.
  ///
  /// In en, this message translates to:
  /// **'Please select or enter a crop category.'**
  String get enterPostCategory;

  /// No description provided for @allPosts.
  ///
  /// In en, this message translates to:
  /// **'All Discussions'**
  String get allPosts;

  /// No description provided for @myPosts.
  ///
  /// In en, this message translates to:
  /// **'My Discussions'**
  String get myPosts;

  /// No description provided for @noMyPostsTitle.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t posted any questions yet'**
  String get noMyPostsTitle;

  /// No description provided for @noMyPostsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap + below to ask fellow farmers for advice or share your farming experience.'**
  String get noMyPostsSubtitle;

  /// No description provided for @qrCode.
  ///
  /// In en, this message translates to:
  /// **'QR Code'**
  String get qrCode;

  /// No description provided for @generateQrCode.
  ///
  /// In en, this message translates to:
  /// **'Generate QR Code'**
  String get generateQrCode;

  /// No description provided for @scanQrCode.
  ///
  /// In en, this message translates to:
  /// **'Scan QR Code'**
  String get scanQrCode;

  /// No description provided for @qrScannerTitle.
  ///
  /// In en, this message translates to:
  /// **'QR Code Scanner'**
  String get qrScannerTitle;

  /// No description provided for @qrScannerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Point your camera at a LeafLens farm or diagnosis QR code'**
  String get qrScannerSubtitle;

  /// No description provided for @shareQrCode.
  ///
  /// In en, this message translates to:
  /// **'Share QR'**
  String get shareQrCode;

  /// No description provided for @saveQrCode.
  ///
  /// In en, this message translates to:
  /// **'Save / Print'**
  String get saveQrCode;

  /// No description provided for @enterCodeManually.
  ///
  /// In en, this message translates to:
  /// **'Enter Code Manually'**
  String get enterCodeManually;

  /// No description provided for @enterQrCodeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. leaflens://qr?type=farm&id=...'**
  String get enterQrCodeHint;

  /// No description provided for @invalidQrCode.
  ///
  /// In en, this message translates to:
  /// **'Invalid QR Code'**
  String get invalidQrCode;

  /// No description provided for @qrAccessDenied.
  ///
  /// In en, this message translates to:
  /// **'Access Denied: This record belongs to another farmer account.'**
  String get qrAccessDenied;

  /// No description provided for @qrNotFound.
  ///
  /// In en, this message translates to:
  /// **'Record Not Found: The item linked to this QR code no longer exists.'**
  String get qrNotFound;

  /// No description provided for @qrCopied.
  ///
  /// In en, this message translates to:
  /// **'QR link copied to clipboard.'**
  String get qrCopied;

  /// No description provided for @validatingQr.
  ///
  /// In en, this message translates to:
  /// **'Validating QR code...'**
  String get validatingQr;

  /// No description provided for @qrScanSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Scan a QR code to open a farm or diagnosis report'**
  String get qrScanSubtitle;

  /// No description provided for @farmMapTitle.
  ///
  /// In en, this message translates to:
  /// **'Farms Map'**
  String get farmMapTitle;

  /// No description provided for @farmMapTooltip.
  ///
  /// In en, this message translates to:
  /// **'View Farms on Map'**
  String get farmMapTooltip;

  /// No description provided for @setLocation.
  ///
  /// In en, this message translates to:
  /// **'Set Location'**
  String get setLocation;

  /// No description provided for @updateLocation.
  ///
  /// In en, this message translates to:
  /// **'Update Location'**
  String get updateLocation;

  /// No description provided for @locationSetSuccess.
  ///
  /// In en, this message translates to:
  /// **'Farm location updated successfully.'**
  String get locationSetSuccess;

  /// No description provided for @noCoordinatesSet.
  ///
  /// In en, this message translates to:
  /// **'No GPS location set for this farm yet.'**
  String get noCoordinatesSet;

  /// No description provided for @openInMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Maps'**
  String get openInMaps;

  /// No description provided for @openInMapsError.
  ///
  /// In en, this message translates to:
  /// **'Could not open map application.'**
  String get openInMapsError;

  /// No description provided for @pickLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick Farm Location'**
  String get pickLocationTitle;

  /// No description provided for @useCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Use Device Location'**
  String get useCurrentLocation;

  /// No description provided for @confirmLocation.
  ///
  /// In en, this message translates to:
  /// **'Confirm Location'**
  String get confirmLocation;

  /// No description provided for @confirmOverwriteLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Update Location?'**
  String get confirmOverwriteLocationTitle;

  /// No description provided for @confirmOverwriteLocationMessage.
  ///
  /// In en, this message translates to:
  /// **'This farm already has coordinates saved. Do you want to update them with the new location?'**
  String get confirmOverwriteLocationMessage;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission was denied. Please allow location access in your device settings.'**
  String get locationPermissionDenied;

  /// No description provided for @locationServiceDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location services are disabled on your device. Please enable GPS.'**
  String get locationServiceDisabled;

  /// No description provided for @noFarmsOnMap.
  ///
  /// In en, this message translates to:
  /// **'None of your farms have coordinates set yet. Open a farm detail screen to set its location.'**
  String get noFarmsOnMap;

  /// No description provided for @tapMapToSelect.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere on the map or tap the GPS icon to select a location.'**
  String get tapMapToSelect;

  /// No description provided for @adminDashboard.
  ///
  /// In en, this message translates to:
  /// **'Admin Dashboard'**
  String get adminDashboard;

  /// No description provided for @adminOverview.
  ///
  /// In en, this message translates to:
  /// **'System Overview'**
  String get adminOverview;

  /// No description provided for @totalUsers.
  ///
  /// In en, this message translates to:
  /// **'Total Users'**
  String get totalUsers;

  /// No description provided for @activeUsers.
  ///
  /// In en, this message translates to:
  /// **'Active Users'**
  String get activeUsers;

  /// No description provided for @totalFarms.
  ///
  /// In en, this message translates to:
  /// **'Total Farms'**
  String get totalFarms;

  /// No description provided for @totalForumPosts.
  ///
  /// In en, this message translates to:
  /// **'Forum Posts'**
  String get totalForumPosts;

  /// No description provided for @systemHealth.
  ///
  /// In en, this message translates to:
  /// **'System Health'**
  String get systemHealth;

  /// No description provided for @serverStatus.
  ///
  /// In en, this message translates to:
  /// **'Server Status'**
  String get serverStatus;

  /// No description provided for @databaseStatus.
  ///
  /// In en, this message translates to:
  /// **'Database Status'**
  String get databaseStatus;

  /// No description provided for @uptime.
  ///
  /// In en, this message translates to:
  /// **'Uptime'**
  String get uptime;

  /// No description provided for @diseaseDistribution.
  ///
  /// In en, this message translates to:
  /// **'Disease Distribution'**
  String get diseaseDistribution;

  /// No description provided for @userManagement.
  ///
  /// In en, this message translates to:
  /// **'User Management'**
  String get userManagement;

  /// No description provided for @diseaseMonitoring.
  ///
  /// In en, this message translates to:
  /// **'Disease Monitoring'**
  String get diseaseMonitoring;

  /// No description provided for @communityModeration.
  ///
  /// In en, this message translates to:
  /// **'Community Moderation'**
  String get communityModeration;

  /// No description provided for @deactivateUser.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get deactivateUser;

  /// No description provided for @activateUser.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get activateUser;

  /// No description provided for @confirmUserStatusChange.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to change this user\'s account status?'**
  String get confirmUserStatusChange;

  /// No description provided for @userStatusUpdated.
  ///
  /// In en, this message translates to:
  /// **'User status updated successfully.'**
  String get userStatusUpdated;

  /// No description provided for @moderationDeletePostConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to permanently delete this post as a moderator?'**
  String get moderationDeletePostConfirm;

  /// No description provided for @postModeratedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Post deleted by moderator.'**
  String get postModeratedSuccess;

  /// No description provided for @searchUsersHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or email...'**
  String get searchUsersHint;

  /// No description provided for @noUsersFound.
  ///
  /// In en, this message translates to:
  /// **'No users found matching query.'**
  String get noUsersFound;

  /// No description provided for @noDiagnosesFound.
  ///
  /// In en, this message translates to:
  /// **'No diagnosis reports found.'**
  String get noDiagnosesFound;

  /// No description provided for @noModerationPosts.
  ///
  /// In en, this message translates to:
  /// **'No forum posts available for review.'**
  String get noModerationPosts;

  /// No description provided for @adminAccessOnly.
  ///
  /// In en, this message translates to:
  /// **'Administrator Access Only'**
  String get adminAccessOnly;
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
      <String>['en', 'hi', 'ta', 'te'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'ta':
      return AppLocalizationsTa();
    case 'te':
      return AppLocalizationsTe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
