import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('es'),
  ];

  /// No description provided for @navExplore.
  ///
  /// In es, this message translates to:
  /// **'Explorar'**
  String get navExplore;

  /// No description provided for @navInscriptions.
  ///
  /// In es, this message translates to:
  /// **'Inscripciones'**
  String get navInscriptions;

  /// No description provided for @navOrganize.
  ///
  /// In es, this message translates to:
  /// **'Organizar'**
  String get navOrganize;

  /// No description provided for @navProfile.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get navProfile;

  /// No description provided for @errorScreenTitle.
  ///
  /// In es, this message translates to:
  /// **'No encontramos esa pantalla'**
  String get errorScreenTitle;

  /// No description provided for @errorScreenBody.
  ///
  /// In es, this message translates to:
  /// **'Puede que el evento ya no exista o el enlace esté roto.'**
  String get errorScreenBody;

  /// No description provided for @errorScreenBack.
  ///
  /// In es, this message translates to:
  /// **'Volver a Explorar'**
  String get errorScreenBack;

  /// No description provided for @clearSearch.
  ///
  /// In es, this message translates to:
  /// **'Borrar búsqueda'**
  String get clearSearch;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @done.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get done;

  /// No description provided for @free.
  ///
  /// In es, this message translates to:
  /// **'Gratis'**
  String get free;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @apply.
  ///
  /// In es, this message translates to:
  /// **'Aplicar'**
  String get apply;

  /// No description provided for @reset.
  ///
  /// In es, this message translates to:
  /// **'Restablecer'**
  String get reset;

  /// No description provided for @back.
  ///
  /// In es, this message translates to:
  /// **'Atrás'**
  String get back;

  /// No description provided for @next.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get next;

  /// No description provided for @loadError.
  ///
  /// In es, this message translates to:
  /// **'Error: {error}'**
  String loadError(Object error);

  /// No description provided for @sportFootball.
  ///
  /// In es, this message translates to:
  /// **'Fútbol'**
  String get sportFootball;

  /// No description provided for @sportPadel.
  ///
  /// In es, this message translates to:
  /// **'Pádel'**
  String get sportPadel;

  /// No description provided for @sportTennis.
  ///
  /// In es, this message translates to:
  /// **'Tenis'**
  String get sportTennis;

  /// No description provided for @sportBasketball.
  ///
  /// In es, this message translates to:
  /// **'Básquet'**
  String get sportBasketball;

  /// No description provided for @kindElimination.
  ///
  /// In es, this message translates to:
  /// **'Eliminación'**
  String get kindElimination;

  /// No description provided for @kindLeague.
  ///
  /// In es, this message translates to:
  /// **'Liga'**
  String get kindLeague;

  /// No description provided for @genderMale.
  ///
  /// In es, this message translates to:
  /// **'Hombre'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In es, this message translates to:
  /// **'Mujer'**
  String get genderFemale;

  /// No description provided for @genderOther.
  ///
  /// In es, this message translates to:
  /// **'Otro'**
  String get genderOther;

  /// No description provided for @countryAR.
  ///
  /// In es, this message translates to:
  /// **'Argentina'**
  String get countryAR;

  /// No description provided for @countryBO.
  ///
  /// In es, this message translates to:
  /// **'Bolivia'**
  String get countryBO;

  /// No description provided for @countryBR.
  ///
  /// In es, this message translates to:
  /// **'Brasil'**
  String get countryBR;

  /// No description provided for @countryCL.
  ///
  /// In es, this message translates to:
  /// **'Chile'**
  String get countryCL;

  /// No description provided for @countryCO.
  ///
  /// In es, this message translates to:
  /// **'Colombia'**
  String get countryCO;

  /// No description provided for @countryEC.
  ///
  /// In es, this message translates to:
  /// **'Ecuador'**
  String get countryEC;

  /// No description provided for @countryES.
  ///
  /// In es, this message translates to:
  /// **'España'**
  String get countryES;

  /// No description provided for @countryUS.
  ///
  /// In es, this message translates to:
  /// **'Estados Unidos'**
  String get countryUS;

  /// No description provided for @countryFR.
  ///
  /// In es, this message translates to:
  /// **'Francia'**
  String get countryFR;

  /// No description provided for @countryIT.
  ///
  /// In es, this message translates to:
  /// **'Italia'**
  String get countryIT;

  /// No description provided for @countryMX.
  ///
  /// In es, this message translates to:
  /// **'México'**
  String get countryMX;

  /// No description provided for @countryPY.
  ///
  /// In es, this message translates to:
  /// **'Paraguay'**
  String get countryPY;

  /// No description provided for @countryPE.
  ///
  /// In es, this message translates to:
  /// **'Perú'**
  String get countryPE;

  /// No description provided for @countryPT.
  ///
  /// In es, this message translates to:
  /// **'Portugal'**
  String get countryPT;

  /// No description provided for @countryGB.
  ///
  /// In es, this message translates to:
  /// **'Reino Unido'**
  String get countryGB;

  /// No description provided for @countryUY.
  ///
  /// In es, this message translates to:
  /// **'Uruguay'**
  String get countryUY;

  /// No description provided for @countryVE.
  ///
  /// In es, this message translates to:
  /// **'Venezuela'**
  String get countryVE;

  /// No description provided for @statusOpen.
  ///
  /// In es, this message translates to:
  /// **'Abierto'**
  String get statusOpen;

  /// No description provided for @statusFull.
  ///
  /// In es, this message translates to:
  /// **'Completo'**
  String get statusFull;

  /// No description provided for @statusClosed.
  ///
  /// In es, this message translates to:
  /// **'Cerrado'**
  String get statusClosed;

  /// No description provided for @inscriptionPending.
  ///
  /// In es, this message translates to:
  /// **'Pendiente'**
  String get inscriptionPending;

  /// No description provided for @inscriptionConfirmed.
  ///
  /// In es, this message translates to:
  /// **'Confirmada'**
  String get inscriptionConfirmed;

  /// No description provided for @inscriptionRejected.
  ///
  /// In es, this message translates to:
  /// **'Rechazada'**
  String get inscriptionRejected;

  /// No description provided for @inscriptionCancelled.
  ///
  /// In es, this message translates to:
  /// **'Cancelada'**
  String get inscriptionCancelled;

  /// No description provided for @loginTagline.
  ///
  /// In es, this message translates to:
  /// **'Tu torneo empieza acá'**
  String get loginTagline;

  /// No description provided for @emailLabel.
  ///
  /// In es, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @invalidEmail.
  ///
  /// In es, this message translates to:
  /// **'Ingresá un email válido'**
  String get invalidEmail;

  /// No description provided for @passwordLabel.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get passwordLabel;

  /// No description provided for @passwordTooShort.
  ///
  /// In es, this message translates to:
  /// **'La contraseña debe tener al menos 6 caracteres'**
  String get passwordTooShort;

  /// No description provided for @signIn.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión'**
  String get signIn;

  /// No description provided for @orContinueWith.
  ///
  /// In es, this message translates to:
  /// **'o continuá con'**
  String get orContinueWith;

  /// No description provided for @continueWith.
  ///
  /// In es, this message translates to:
  /// **'Continuar con {provider}'**
  String continueWith(Object provider);

  /// No description provided for @noAccountSignup.
  ///
  /// In es, this message translates to:
  /// **'¿No tenés cuenta? Registrate'**
  String get noAccountSignup;

  /// No description provided for @browseAsGuest.
  ///
  /// In es, this message translates to:
  /// **'Explorar eventos sin cuenta'**
  String get browseAsGuest;

  /// No description provided for @currencyLabel.
  ///
  /// In es, this message translates to:
  /// **'Moneda'**
  String get currencyLabel;

  /// No description provided for @forgotPassword.
  ///
  /// In es, this message translates to:
  /// **'¿Olvidaste tu contraseña?'**
  String get forgotPassword;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In es, this message translates to:
  /// **'Recuperar contraseña'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordBody.
  ///
  /// In es, this message translates to:
  /// **'Ingresá tu email y te mandamos un enlace para elegir una contraseña nueva.'**
  String get forgotPasswordBody;

  /// No description provided for @sendResetLink.
  ///
  /// In es, this message translates to:
  /// **'Enviar enlace'**
  String get sendResetLink;

  /// No description provided for @resetEmailSent.
  ///
  /// In es, this message translates to:
  /// **'Si existe una cuenta con ese email, te enviamos un enlace para restablecer la contraseña.'**
  String get resetEmailSent;

  /// No description provided for @backToSignIn.
  ///
  /// In es, this message translates to:
  /// **'Volver a iniciar sesión'**
  String get backToSignIn;

  /// No description provided for @newPassword.
  ///
  /// In es, this message translates to:
  /// **'Contraseña nueva'**
  String get newPassword;

  /// No description provided for @resetPasswordBody.
  ///
  /// In es, this message translates to:
  /// **'Elegí una contraseña nueva para tu cuenta.'**
  String get resetPasswordBody;

  /// No description provided for @savePassword.
  ///
  /// In es, this message translates to:
  /// **'Guardar contraseña'**
  String get savePassword;

  /// No description provided for @passwordUpdated.
  ///
  /// In es, this message translates to:
  /// **'Contraseña actualizada.'**
  String get passwordUpdated;

  /// No description provided for @authUnknownAccount.
  ///
  /// In es, this message translates to:
  /// **'Cuenta desconocida. Login demo: nico@demo.app / password123'**
  String get authUnknownAccount;

  /// No description provided for @authEmailTaken.
  ///
  /// In es, this message translates to:
  /// **'Ya existe una cuenta con ese email.'**
  String get authEmailTaken;

  /// No description provided for @authSocialMissing.
  ///
  /// In es, this message translates to:
  /// **'Cuenta social demo no encontrada.'**
  String get authSocialMissing;

  /// No description provided for @authInvalidEmail.
  ///
  /// In es, this message translates to:
  /// **'Ingresá un email válido.'**
  String get authInvalidEmail;

  /// No description provided for @authPasswordShort.
  ///
  /// In es, this message translates to:
  /// **'La contraseña debe tener al menos 6 caracteres.'**
  String get authPasswordShort;

  /// No description provided for @authSignInFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo iniciar sesión.'**
  String get authSignInFailed;

  /// No description provided for @authBrowserFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir el navegador.'**
  String get authBrowserFailed;

  /// No description provided for @authOAuthCancelled.
  ///
  /// In es, this message translates to:
  /// **'Se canceló el inicio de sesión con el proveedor.'**
  String get authOAuthCancelled;

  /// No description provided for @signupHeroTitle.
  ///
  /// In es, this message translates to:
  /// **'Unite a Tande'**
  String get signupHeroTitle;

  /// No description provided for @signupHeroSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Registrate para inscribirte a eventos y organizar los tuyos.'**
  String get signupHeroSubtitle;

  /// No description provided for @fullName.
  ///
  /// In es, this message translates to:
  /// **'Nombre completo'**
  String get fullName;

  /// No description provided for @enterName.
  ///
  /// In es, this message translates to:
  /// **'Ingresá tu nombre'**
  String get enterName;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In es, this message translates to:
  /// **'¿Ya tenés cuenta? Iniciá sesión'**
  String get alreadyHaveAccount;

  /// No description provided for @aboutYou.
  ///
  /// In es, this message translates to:
  /// **'Sobre vos'**
  String get aboutYou;

  /// No description provided for @gender.
  ///
  /// In es, this message translates to:
  /// **'Género'**
  String get gender;

  /// No description provided for @whatDoYouPlay.
  ///
  /// In es, this message translates to:
  /// **'¿Qué jugás?'**
  String get whatDoYouPlay;

  /// No description provided for @sportsFilterHint.
  ///
  /// In es, this message translates to:
  /// **'Tus deportes filtran los eventos que ves en Explorar.'**
  String get sportsFilterHint;

  /// No description provided for @createAccount.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta'**
  String get createAccount;

  /// No description provided for @chooseBirthDate.
  ///
  /// In es, this message translates to:
  /// **'Elegí tu fecha de nacimiento'**
  String get chooseBirthDate;

  /// No description provided for @mustBe18.
  ///
  /// In es, this message translates to:
  /// **'Tenés que tener 18 años o más para usar Tande.'**
  String get mustBe18;

  /// No description provided for @chooseSport.
  ///
  /// In es, this message translates to:
  /// **'Elegí al menos un deporte'**
  String get chooseSport;

  /// No description provided for @bannerSectionLabel.
  ///
  /// In es, this message translates to:
  /// **'Imagen del torneo'**
  String get bannerSectionLabel;

  /// No description provided for @bannerHint.
  ///
  /// In es, this message translates to:
  /// **'Opcional. Se muestra en Explorar y en la ficha del torneo.'**
  String get bannerHint;

  /// No description provided for @bannerAdd.
  ///
  /// In es, this message translates to:
  /// **'Agregar imagen'**
  String get bannerAdd;

  /// No description provided for @bannerChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar imagen'**
  String get bannerChange;

  /// No description provided for @bannerRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar imagen'**
  String get bannerRemove;

  /// No description provided for @bannerSaveFailed.
  ///
  /// In es, this message translates to:
  /// **'Se guardó el evento, pero la imagen no se pudo subir. Probá de nuevo desde Editar.'**
  String get bannerSaveFailed;

  /// No description provided for @acceptTermsPrefix.
  ///
  /// In es, this message translates to:
  /// **'Acepto los '**
  String get acceptTermsPrefix;

  /// No description provided for @termsAndConditions.
  ///
  /// In es, this message translates to:
  /// **'Términos y condiciones'**
  String get termsAndConditions;

  /// No description provided for @acceptTermsError.
  ///
  /// In es, this message translates to:
  /// **'Para crear la cuenta, aceptá los Términos y condiciones.'**
  String get acceptTermsError;

  /// No description provided for @socialTermsPrefix.
  ///
  /// In es, this message translates to:
  /// **'Al continuar, aceptás los '**
  String get socialTermsPrefix;

  /// No description provided for @proTitle.
  ///
  /// In es, this message translates to:
  /// **'Tande Pro'**
  String get proTitle;

  /// No description provided for @proProfileHint.
  ///
  /// In es, this message translates to:
  /// **'Torneos sin límites para organizadores'**
  String get proProfileHint;

  /// No description provided for @proChoosePlan.
  ///
  /// In es, this message translates to:
  /// **'Elegí tu plan'**
  String get proChoosePlan;

  /// No description provided for @proBenefit1.
  ///
  /// In es, this message translates to:
  /// **'Torneos activos ilimitados'**
  String get proBenefit1;

  /// No description provided for @proBenefit2.
  ///
  /// In es, this message translates to:
  /// **'Exportar inscripciones a CSV (planilla lista para Excel)'**
  String get proBenefit2;

  /// No description provided for @proMonthly.
  ///
  /// In es, this message translates to:
  /// **'Mensual'**
  String get proMonthly;

  /// No description provided for @proYearly.
  ///
  /// In es, this message translates to:
  /// **'Anual'**
  String get proYearly;

  /// No description provided for @proBestValue.
  ///
  /// In es, this message translates to:
  /// **'Mejor valor'**
  String get proBestValue;

  /// No description provided for @proTrialCta.
  ///
  /// In es, this message translates to:
  /// **'Probar gratis'**
  String get proTrialCta;

  /// No description provided for @proSubscribeCta.
  ///
  /// In es, this message translates to:
  /// **'Suscribirme'**
  String get proSubscribeCta;

  /// No description provided for @proTrialNotice.
  ///
  /// In es, this message translates to:
  /// **'Prueba gratis por {days} días. Después se cobra la suscripción, salvo que la canceles antes.'**
  String proTrialNotice(Object days);

  /// No description provided for @proDisclosure.
  ///
  /// In es, this message translates to:
  /// **'Suscripción con cargo a tu cuenta de Google Play. Se renueva automáticamente hasta que la cancelás; podés cancelarla cuando quieras desde Google Play.'**
  String get proDisclosure;

  /// No description provided for @proRestore.
  ///
  /// In es, this message translates to:
  /// **'Restaurar compras'**
  String get proRestore;

  /// No description provided for @proRestoreMissing.
  ///
  /// In es, this message translates to:
  /// **'No encontramos compras para restaurar.'**
  String get proRestoreMissing;

  /// No description provided for @proComingSoon.
  ///
  /// In es, this message translates to:
  /// **'Próximamente'**
  String get proComingSoon;

  /// No description provided for @proComingSoonBody.
  ///
  /// In es, this message translates to:
  /// **'Tande Pro se está por lanzar. ¡Volvé pronto!'**
  String get proComingSoonBody;

  /// No description provided for @proAlready.
  ///
  /// In es, this message translates to:
  /// **'Ya tenés Tande Pro'**
  String get proAlready;

  /// No description provided for @proAlreadyBody.
  ///
  /// In es, this message translates to:
  /// **'Tus torneos activos no tienen límite.'**
  String get proAlreadyBody;

  /// No description provided for @proPurchaseError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo completar la compra. Intentá de nuevo.'**
  String get proPurchaseError;

  /// No description provided for @proLegalPrefix.
  ///
  /// In es, this message translates to:
  /// **'Leé los '**
  String get proLegalPrefix;

  /// No description provided for @privacyPolicy.
  ///
  /// In es, this message translates to:
  /// **'Política de privacidad'**
  String get privacyPolicy;

  /// No description provided for @legalAndHelp.
  ///
  /// In es, this message translates to:
  /// **'Legal y ayuda'**
  String get legalAndHelp;

  /// No description provided for @accountDeletionPage.
  ///
  /// In es, this message translates to:
  /// **'Cómo eliminar tu cuenta'**
  String get accountDeletionPage;

  /// No description provided for @contactSupport.
  ///
  /// In es, this message translates to:
  /// **'Escribinos'**
  String get contactSupport;

  /// No description provided for @reportEvent.
  ///
  /// In es, this message translates to:
  /// **'Reportar torneo'**
  String get reportEvent;

  /// No description provided for @reportEventTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Por qué reportás este torneo?'**
  String get reportEventTitle;

  /// No description provided for @reportEventBody.
  ///
  /// In es, this message translates to:
  /// **'El organizador no ve quién reportó. Revisamos el aviso y tomamos medidas si corresponde.'**
  String get reportEventBody;

  /// No description provided for @reportReasonSpam.
  ///
  /// In es, this message translates to:
  /// **'Spam o publicidad'**
  String get reportReasonSpam;

  /// No description provided for @reportReasonScam.
  ///
  /// In es, this message translates to:
  /// **'Estafa o cobro indebido'**
  String get reportReasonScam;

  /// No description provided for @reportReasonOffensive.
  ///
  /// In es, this message translates to:
  /// **'Contenido ofensivo'**
  String get reportReasonOffensive;

  /// No description provided for @reportReasonWrongInfo.
  ///
  /// In es, this message translates to:
  /// **'Información falsa o engañosa'**
  String get reportReasonWrongInfo;

  /// No description provided for @reportReasonOther.
  ///
  /// In es, this message translates to:
  /// **'Otro motivo'**
  String get reportReasonOther;

  /// No description provided for @reportDetailsLabel.
  ///
  /// In es, this message translates to:
  /// **'Contanos un poco más (opcional)'**
  String get reportDetailsLabel;

  /// No description provided for @reportSubmit.
  ///
  /// In es, this message translates to:
  /// **'Enviar reporte'**
  String get reportSubmit;

  /// No description provided for @reportSent.
  ///
  /// In es, this message translates to:
  /// **'Recibimos tu reporte. Gracias por avisar.'**
  String get reportSent;

  /// No description provided for @reportFailed.
  ///
  /// In es, this message translates to:
  /// **'No pudimos enviar el reporte. Intentá de nuevo.'**
  String get reportFailed;

  /// No description provided for @reportRequiresSignIn.
  ///
  /// In es, this message translates to:
  /// **'Iniciá sesión para reportar un torneo.'**
  String get reportRequiresSignIn;

  /// No description provided for @blockOrganizer.
  ///
  /// In es, this message translates to:
  /// **'Bloquear organizador'**
  String get blockOrganizer;

  /// No description provided for @blockOrganizerTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Bloquear a {name}?'**
  String blockOrganizerTitle(Object name);

  /// No description provided for @blockOrganizerBody.
  ///
  /// In es, this message translates to:
  /// **'Sus torneos dejan de aparecer en Explorar. Podés desbloquearlo cuando quieras desde tu perfil.'**
  String get blockOrganizerBody;

  /// No description provided for @blockOrganizerConfirm.
  ///
  /// In es, this message translates to:
  /// **'Bloquear'**
  String get blockOrganizerConfirm;

  /// No description provided for @blockOrganizerDone.
  ///
  /// In es, this message translates to:
  /// **'Bloqueaste a {name}.'**
  String blockOrganizerDone(Object name);

  /// No description provided for @blockedOrganizers.
  ///
  /// In es, this message translates to:
  /// **'Organizadores bloqueados'**
  String get blockedOrganizers;

  /// No description provided for @blockedOrganizersHint.
  ///
  /// In es, this message translates to:
  /// **'Sus torneos no aparecen en Explorar.'**
  String get blockedOrganizersHint;

  /// No description provided for @blockedOrganizersEmpty.
  ///
  /// In es, this message translates to:
  /// **'No bloqueaste a ningún organizador.'**
  String get blockedOrganizersEmpty;

  /// No description provided for @unblockOrganizer.
  ///
  /// In es, this message translates to:
  /// **'Desbloquear'**
  String get unblockOrganizer;

  /// No description provided for @unblockedOrganizer.
  ///
  /// In es, this message translates to:
  /// **'Desbloqueaste a {name}.'**
  String unblockedOrganizer(Object name);

  /// No description provided for @organizerFallback.
  ///
  /// In es, this message translates to:
  /// **'este organizador'**
  String get organizerFallback;

  /// No description provided for @accountCreatedConfirmEmail.
  ///
  /// In es, this message translates to:
  /// **'Cuenta creada. Revisá tu email para confirmarla y luego iniciá sesión.'**
  String get accountCreatedConfirmEmail;

  /// No description provided for @pwUseAtLeast8.
  ///
  /// In es, this message translates to:
  /// **'Usá al menos 8 caracteres'**
  String get pwUseAtLeast8;

  /// No description provided for @pwAddUppercase.
  ///
  /// In es, this message translates to:
  /// **'Agregá una letra mayúscula'**
  String get pwAddUppercase;

  /// No description provided for @pwAddLowercase.
  ///
  /// In es, this message translates to:
  /// **'Agregá una letra minúscula'**
  String get pwAddLowercase;

  /// No description provided for @pwAddNumber.
  ///
  /// In es, this message translates to:
  /// **'Agregá un número'**
  String get pwAddNumber;

  /// No description provided for @pwCheckAtLeast8.
  ///
  /// In es, this message translates to:
  /// **'Al menos 8 caracteres'**
  String get pwCheckAtLeast8;

  /// No description provided for @pwCheckUppercase.
  ///
  /// In es, this message translates to:
  /// **'Una mayúscula'**
  String get pwCheckUppercase;

  /// No description provided for @pwCheckLowercase.
  ///
  /// In es, this message translates to:
  /// **'Una minúscula'**
  String get pwCheckLowercase;

  /// No description provided for @pwCheckNumber.
  ///
  /// In es, this message translates to:
  /// **'Un número'**
  String get pwCheckNumber;

  /// No description provided for @usernameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre de usuario'**
  String get usernameLabel;

  /// No description provided for @usernameHelp.
  ///
  /// In es, this message translates to:
  /// **'Letras, números, puntos y guiones bajos'**
  String get usernameHelp;

  /// No description provided for @usernameRequired.
  ///
  /// In es, this message translates to:
  /// **'Elegí un nombre de usuario'**
  String get usernameRequired;

  /// No description provided for @usernameFormat.
  ///
  /// In es, this message translates to:
  /// **'Solo letras, números, . y _'**
  String get usernameFormat;

  /// No description provided for @usernameTaken.
  ///
  /// In es, this message translates to:
  /// **'Ese nombre de usuario ya está en uso.'**
  String get usernameTaken;

  /// No description provided for @birthDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha de nacimiento'**
  String get birthDate;

  /// No description provided for @tapToChoose.
  ///
  /// In es, this message translates to:
  /// **'Tocá para elegir'**
  String get tapToChoose;

  /// No description provided for @noSession.
  ///
  /// In es, this message translates to:
  /// **'No hay sesión iniciada'**
  String get noSession;

  /// No description provided for @saveFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar. Intentá de nuevo.'**
  String get saveFailed;

  /// No description provided for @sportsYouPlay.
  ///
  /// In es, this message translates to:
  /// **'Deportes que jugás'**
  String get sportsYouPlay;

  /// No description provided for @country.
  ///
  /// In es, this message translates to:
  /// **'País'**
  String get country;

  /// No description provided for @phoneOptional.
  ///
  /// In es, this message translates to:
  /// **'Teléfono / WhatsApp (opcional)'**
  String get phoneOptional;

  /// No description provided for @phoneHelp.
  ///
  /// In es, this message translates to:
  /// **'Sin el código de país, ej.: 911 2233-4455'**
  String get phoneHelp;

  /// No description provided for @phoneInvalid.
  ///
  /// In es, this message translates to:
  /// **'Ingresá un número válido'**
  String get phoneInvalid;

  /// No description provided for @organizerMode.
  ///
  /// In es, this message translates to:
  /// **'Organizo torneos'**
  String get organizerMode;

  /// No description provided for @organizerModeHint.
  ///
  /// In es, this message translates to:
  /// **'Muestra la pestaña Organizar para crear eventos'**
  String get organizerModeHint;

  /// No description provided for @saveChanges.
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios'**
  String get saveChanges;

  /// No description provided for @startButton.
  ///
  /// In es, this message translates to:
  /// **'Comenzar'**
  String get startButton;

  /// No description provided for @signOutConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cerrar sesión?'**
  String get signOutConfirmTitle;

  /// No description provided for @signOutConfirmMessage.
  ///
  /// In es, this message translates to:
  /// **'Podés volver a iniciar sesión cuando quieras.'**
  String get signOutConfirmMessage;

  /// No description provided for @signOut.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get signOut;

  /// No description provided for @notSignedIn.
  ///
  /// In es, this message translates to:
  /// **'No has iniciado sesión.'**
  String get notSignedIn;

  /// No description provided for @incompleteProfile.
  ///
  /// In es, this message translates to:
  /// **'Tu perfil está incompleto'**
  String get incompleteProfile;

  /// No description provided for @completeProfileHint.
  ///
  /// In es, this message translates to:
  /// **'Completalo para inscribirte a eventos.'**
  String get completeProfileHint;

  /// No description provided for @phoneLabel.
  ///
  /// In es, this message translates to:
  /// **'Teléfono / WhatsApp'**
  String get phoneLabel;

  /// No description provided for @role.
  ///
  /// In es, this message translates to:
  /// **'Rol'**
  String get role;

  /// No description provided for @organizer.
  ///
  /// In es, this message translates to:
  /// **'Organizador'**
  String get organizer;

  /// No description provided for @player.
  ///
  /// In es, this message translates to:
  /// **'Jugador'**
  String get player;

  /// No description provided for @sportsTitle.
  ///
  /// In es, this message translates to:
  /// **'Deportes'**
  String get sportsTitle;

  /// No description provided for @editProfile.
  ///
  /// In es, this message translates to:
  /// **'Editar perfil'**
  String get editProfile;

  /// No description provided for @filters.
  ///
  /// In es, this message translates to:
  /// **'Filtros'**
  String get filters;

  /// No description provided for @switchToList.
  ///
  /// In es, this message translates to:
  /// **'Cambiar a lista'**
  String get switchToList;

  /// No description provided for @switchToMap.
  ///
  /// In es, this message translates to:
  /// **'Cambiar a mapa'**
  String get switchToMap;

  /// No description provided for @exploreLoadError.
  ///
  /// In es, this message translates to:
  /// **'Algo salió mal al cargar los eventos.'**
  String get exploreLoadError;

  /// No description provided for @loadMore.
  ///
  /// In es, this message translates to:
  /// **'Ver más'**
  String get loadMore;

  /// No description provided for @mapClusterSemantics.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{{count} evento acá} other{{count} eventos acá}}'**
  String mapClusterSemantics(int count);

  /// No description provided for @yourLocation.
  ///
  /// In es, this message translates to:
  /// **'Tu ubicación'**
  String get yourLocation;

  /// No description provided for @viewEvent.
  ///
  /// In es, this message translates to:
  /// **'Ver evento'**
  String get viewEvent;

  /// No description provided for @searchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar eventos, canchas, ciudades'**
  String get searchHint;

  /// No description provided for @noLocationTitle.
  ///
  /// In es, this message translates to:
  /// **'No pudimos encontrar tu ubicación'**
  String get noLocationTitle;

  /// No description provided for @noLocationBody.
  ///
  /// In es, this message translates to:
  /// **'Activá la ubicación para ver los torneos cerca tuyo.'**
  String get noLocationBody;

  /// No description provided for @useMyLocation.
  ///
  /// In es, this message translates to:
  /// **'Usar mi ubicación'**
  String get useMyLocation;

  /// No description provided for @sport.
  ///
  /// In es, this message translates to:
  /// **'Deporte'**
  String get sport;

  /// No description provided for @all.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get all;

  /// No description provided for @distanceFrom.
  ///
  /// In es, this message translates to:
  /// **'Distancia desde mi ubicación'**
  String get distanceFrom;

  /// No description provided for @any.
  ///
  /// In es, this message translates to:
  /// **'Cualquiera'**
  String get any;

  /// No description provided for @updateLocation.
  ///
  /// In es, this message translates to:
  /// **'Actualizar ubicación'**
  String get updateLocation;

  /// No description provided for @onlyAvailable.
  ///
  /// In es, this message translates to:
  /// **'Solo eventos con lugares disponibles'**
  String get onlyAvailable;

  /// No description provided for @spotsLeft.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{{count} lugar libre} other{{count} lugares libres}}'**
  String spotsLeft(int count);

  /// No description provided for @noTournaments.
  ///
  /// In es, this message translates to:
  /// **'No se encontraron torneos'**
  String get noTournaments;

  /// No description provided for @noTournamentsBody.
  ///
  /// In es, this message translates to:
  /// **'Probá con otra búsqueda o borrá los filtros.'**
  String get noTournamentsBody;

  /// No description provided for @clearFilters.
  ///
  /// In es, this message translates to:
  /// **'Borrar filtros'**
  String get clearFilters;

  /// No description provided for @eventsInArea.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{{count} evento en esta zona} other{{count} eventos en esta zona}}'**
  String eventsInArea(int count);

  /// No description provided for @centerOnMe.
  ///
  /// In es, this message translates to:
  /// **'Centrar en mi ubicación'**
  String get centerOnMe;

  /// No description provided for @viewDetails.
  ///
  /// In es, this message translates to:
  /// **'Ver detalle'**
  String get viewDetails;

  /// No description provided for @filterAll.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get filterAll;

  /// No description provided for @filterPending.
  ///
  /// In es, this message translates to:
  /// **'Pendientes'**
  String get filterPending;

  /// No description provided for @filterConfirmed.
  ///
  /// In es, this message translates to:
  /// **'Confirmadas'**
  String get filterConfirmed;

  /// No description provided for @filterRejected.
  ///
  /// In es, this message translates to:
  /// **'Rechazadas'**
  String get filterRejected;

  /// No description provided for @filterWaitlist.
  ///
  /// In es, this message translates to:
  /// **'En espera'**
  String get filterWaitlist;

  /// No description provided for @emptyRequestsWaitlist.
  ///
  /// In es, this message translates to:
  /// **'Nadie en lista de espera todavía.'**
  String get emptyRequestsWaitlist;

  /// No description provided for @joinWaitlist.
  ///
  /// In es, this message translates to:
  /// **'Anotarme en lista de espera'**
  String get joinWaitlist;

  /// No description provided for @waitlistSuccess.
  ///
  /// In es, this message translates to:
  /// **'Quedaste en lista de espera. Si se libera un cupo te confirmamos y el organizador te avisa.'**
  String get waitlistSuccess;

  /// No description provided for @waitlistedTitle.
  ///
  /// In es, this message translates to:
  /// **'En lista de espera'**
  String get waitlistedTitle;

  /// No description provided for @waitlistedHint.
  ///
  /// In es, this message translates to:
  /// **'El torneo está lleno. Te avisamos si se libera un cupo.'**
  String get waitlistedHint;

  /// No description provided for @inscriptionWaitlisted.
  ///
  /// In es, this message translates to:
  /// **'En espera'**
  String get inscriptionWaitlisted;

  /// No description provided for @exportCsv.
  ///
  /// In es, this message translates to:
  /// **'Exportar inscripciones (CSV)'**
  String get exportCsv;

  /// No description provided for @exportCsvEmpty.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay inscripciones para exportar.'**
  String get exportCsvEmpty;

  /// No description provided for @exportCsvFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo preparar la planilla. Probá de nuevo.'**
  String get exportCsvFailed;

  /// No description provided for @duplicateEvent.
  ///
  /// In es, this message translates to:
  /// **'Duplicar torneo'**
  String get duplicateEvent;

  /// No description provided for @myLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar las inscripciones: {error}'**
  String myLoadError(Object error);

  /// No description provided for @emptyInscriptionsAll.
  ///
  /// In es, this message translates to:
  /// **'No hay inscripciones todavía'**
  String get emptyInscriptionsAll;

  /// No description provided for @emptyInscriptionsPending.
  ///
  /// In es, this message translates to:
  /// **'No hay inscripciones pendientes'**
  String get emptyInscriptionsPending;

  /// No description provided for @emptyInscriptionsConfirmed.
  ///
  /// In es, this message translates to:
  /// **'No hay inscripciones confirmadas'**
  String get emptyInscriptionsConfirmed;

  /// No description provided for @searchNoResults.
  ///
  /// In es, this message translates to:
  /// **'No encontramos eventos que coincidan con \"{query}\".'**
  String searchNoResults(Object query);

  /// No description provided for @searchMyInscriptions.
  ///
  /// In es, this message translates to:
  /// **'Buscar mis inscripciones'**
  String get searchMyInscriptions;

  /// No description provided for @fallbackTitle.
  ///
  /// In es, this message translates to:
  /// **'Torneo'**
  String get fallbackTitle;

  /// No description provided for @noInscriptionsTitle.
  ///
  /// In es, this message translates to:
  /// **'Todavía no tenés inscripciones'**
  String get noInscriptionsTitle;

  /// No description provided for @noInscriptionsBody.
  ///
  /// In es, this message translates to:
  /// **'Encontrá un torneo cerca tuyo — el pago se coordina directamente con el organizador.'**
  String get noInscriptionsBody;

  /// No description provided for @exploreEvents.
  ///
  /// In es, this message translates to:
  /// **'Explorar eventos'**
  String get exploreEvents;

  /// No description provided for @sortSoonest.
  ///
  /// In es, this message translates to:
  /// **'Más próximos'**
  String get sortSoonest;

  /// No description provided for @sortCreated.
  ///
  /// In es, this message translates to:
  /// **'Creados recientemente'**
  String get sortCreated;

  /// No description provided for @sortTitleAZ.
  ///
  /// In es, this message translates to:
  /// **'Título (A–Z)'**
  String get sortTitleAZ;

  /// No description provided for @sortMenu.
  ///
  /// In es, this message translates to:
  /// **'Ordenar'**
  String get sortMenu;

  /// No description provided for @organizerLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar tus eventos: {error}'**
  String organizerLoadError(Object error);

  /// No description provided for @searchMyEvents.
  ///
  /// In es, this message translates to:
  /// **'Buscar mis eventos'**
  String get searchMyEvents;

  /// No description provided for @createEvent.
  ///
  /// In es, this message translates to:
  /// **'Crear evento'**
  String get createEvent;

  /// No description provided for @organizerGateTitle.
  ///
  /// In es, this message translates to:
  /// **'El modo organizador está desactivado'**
  String get organizerGateTitle;

  /// No description provided for @organizerGateBody.
  ///
  /// In es, this message translates to:
  /// **'Activalo desde tu perfil para crear eventos y confirmar a los jugadores después de que te paguen directamente.'**
  String get organizerGateBody;

  /// No description provided for @goToProfile.
  ///
  /// In es, this message translates to:
  /// **'Ir al perfil'**
  String get goToProfile;

  /// No description provided for @noEventsTitle.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay eventos'**
  String get noEventsTitle;

  /// No description provided for @noEventsBody.
  ///
  /// In es, this message translates to:
  /// **'Creá tu primer evento. Los jugadores se inscriben acá y te pagan directamente — vos confirmás cada lugar.'**
  String get noEventsBody;

  /// No description provided for @pastEvents.
  ///
  /// In es, this message translates to:
  /// **'Eventos pasados'**
  String get pastEvents;

  /// No description provided for @spotsOf.
  ///
  /// In es, this message translates to:
  /// **'{confirmed} de {total, plural, =1{{total} lugar} other{{total} lugares}}'**
  String spotsOf(int confirmed, int total);

  /// No description provided for @requestsCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{{count} solicitud} other{{count} solicitudes}}'**
  String requestsCount(int count);

  /// No description provided for @eventLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el evento: {error}'**
  String eventLoadError(Object error);

  /// No description provided for @formatLabel.
  ///
  /// In es, this message translates to:
  /// **'Formato'**
  String get formatLabel;

  /// No description provided for @titleLabel.
  ///
  /// In es, this message translates to:
  /// **'Título'**
  String get titleLabel;

  /// No description provided for @descriptionLabel.
  ///
  /// In es, this message translates to:
  /// **'Descripción'**
  String get descriptionLabel;

  /// No description provided for @prizesLabel.
  ///
  /// In es, this message translates to:
  /// **'Premios (opcional)'**
  String get prizesLabel;

  /// No description provided for @startsLabel.
  ///
  /// In es, this message translates to:
  /// **'Comienza'**
  String get startsLabel;

  /// No description provided for @endsLabel.
  ///
  /// In es, this message translates to:
  /// **'Finaliza'**
  String get endsLabel;

  /// No description provided for @teamsLabel.
  ///
  /// In es, this message translates to:
  /// **'Equipos'**
  String get teamsLabel;

  /// No description provided for @spotsTotal.
  ///
  /// In es, this message translates to:
  /// **'Lugares disponibles en total'**
  String get spotsTotal;

  /// No description provided for @costLabel.
  ///
  /// In es, this message translates to:
  /// **'Costo de inscripción'**
  String get costLabel;

  /// No description provided for @costFreeHint.
  ///
  /// In es, this message translates to:
  /// **'Dejalo vacío si el evento es gratis'**
  String get costFreeHint;

  /// No description provided for @venueLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la sede'**
  String get venueLabel;

  /// No description provided for @addressLabel.
  ///
  /// In es, this message translates to:
  /// **'Dirección'**
  String get addressLabel;

  /// No description provided for @cityLabel.
  ///
  /// In es, this message translates to:
  /// **'Ciudad'**
  String get cityLabel;

  /// No description provided for @locationLabel.
  ///
  /// In es, this message translates to:
  /// **'Ubicación'**
  String get locationLabel;

  /// No description provided for @locationHint.
  ///
  /// In es, this message translates to:
  /// **'Tocá el mapa para ubicar el pin de la sede. Usá tu ubicación actual para completar la dirección.'**
  String get locationHint;

  /// No description provided for @pinPlaced.
  ///
  /// In es, this message translates to:
  /// **'Pin ubicado en {lat}, {lng}'**
  String pinPlaced(Object lat, Object lng);

  /// No description provided for @publishEvent.
  ///
  /// In es, this message translates to:
  /// **'Publicar evento'**
  String get publishEvent;

  /// No description provided for @locationDenied.
  ///
  /// In es, this message translates to:
  /// **'No se pudo obtener tu ubicación. Revisá los permisos de la app.'**
  String get locationDenied;

  /// No description provided for @locationNoAddress.
  ///
  /// In es, this message translates to:
  /// **'Ubicación actualizada. No se pudo completar la dirección.'**
  String get locationNoAddress;

  /// No description provided for @addressFilled.
  ///
  /// In es, this message translates to:
  /// **'Dirección completada con tu ubicación.'**
  String get addressFilled;

  /// No description provided for @locationUpdated.
  ///
  /// In es, this message translates to:
  /// **'Ubicación actualizada.'**
  String get locationUpdated;

  /// No description provided for @addressFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo completar la dirección desde el punto elegido. Escribila a mano.'**
  String get addressFailed;

  /// No description provided for @required.
  ///
  /// In es, this message translates to:
  /// **'Obligatorio'**
  String get required;

  /// No description provided for @minOneTeam.
  ///
  /// In es, this message translates to:
  /// **'Ingresá un número igual o mayor a 1'**
  String get minOneTeam;

  /// No description provided for @invalidAmount.
  ///
  /// In es, this message translates to:
  /// **'Ingresá un monto válido'**
  String get invalidAmount;

  /// No description provided for @endDateBeforeStart.
  ///
  /// In es, this message translates to:
  /// **'La fecha de fin debe ser posterior a la de inicio.'**
  String get endDateBeforeStart;

  /// No description provided for @eventNotFound.
  ///
  /// In es, this message translates to:
  /// **'Evento no encontrado'**
  String get eventNotFound;

  /// No description provided for @phoneRequiredToPublish.
  ///
  /// In es, this message translates to:
  /// **'Para publicar tu torneo necesitás un teléfono de contacto en tu perfil.'**
  String get phoneRequiredToPublish;

  /// No description provided for @capBelowConfirmed.
  ///
  /// In es, this message translates to:
  /// **'No podés bajar el cupo por debajo de los equipos confirmados ({confirmed}).'**
  String capBelowConfirmed(Object confirmed);

  /// No description provided for @eventSaved.
  ///
  /// In es, this message translates to:
  /// **'Evento guardado'**
  String get eventSaved;

  /// No description provided for @eventPublished.
  ///
  /// In es, this message translates to:
  /// **'Evento publicado'**
  String get eventPublished;

  /// No description provided for @eventSaveError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar el evento. Intentá de nuevo.'**
  String get eventSaveError;

  /// No description provided for @editEvent.
  ///
  /// In es, this message translates to:
  /// **'Editar evento'**
  String get editEvent;

  /// No description provided for @moreActions.
  ///
  /// In es, this message translates to:
  /// **'Más acciones'**
  String get moreActions;

  /// No description provided for @closeRegistrations.
  ///
  /// In es, this message translates to:
  /// **'Cerrar inscripciones'**
  String get closeRegistrations;

  /// No description provided for @reopenRegistrations.
  ///
  /// In es, this message translates to:
  /// **'Reabrir inscripciones'**
  String get reopenRegistrations;

  /// No description provided for @deleteEvent.
  ///
  /// In es, this message translates to:
  /// **'Eliminar evento'**
  String get deleteEvent;

  /// No description provided for @registrationsClosed.
  ///
  /// In es, this message translates to:
  /// **'Inscripciones cerradas'**
  String get registrationsClosed;

  /// No description provided for @registrationsReopened.
  ///
  /// In es, this message translates to:
  /// **'Inscripciones reabiertas'**
  String get registrationsReopened;

  /// No description provided for @requestsLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar las solicitudes: {error}'**
  String requestsLoadError(Object error);

  /// No description provided for @emptyRequestsPending.
  ///
  /// In es, this message translates to:
  /// **'No hay solicitudes pendientes'**
  String get emptyRequestsPending;

  /// No description provided for @emptyRequestsConfirmed.
  ///
  /// In es, this message translates to:
  /// **'No hay solicitudes confirmadas'**
  String get emptyRequestsConfirmed;

  /// No description provided for @emptyRequestsRejected.
  ///
  /// In es, this message translates to:
  /// **'No hay solicitudes rechazadas'**
  String get emptyRequestsRejected;

  /// No description provided for @updateEventError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo actualizar el evento. Intentá de nuevo.'**
  String get updateEventError;

  /// No description provided for @outsideUpdated.
  ///
  /// In es, this message translates to:
  /// **'Confirmados fuera de la app actualizados'**
  String get outsideUpdated;

  /// No description provided for @updateError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo actualizar. Intentá de nuevo.'**
  String get updateError;

  /// No description provided for @deleteConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar evento?'**
  String get deleteConfirmTitle;

  /// No description provided for @deleteConfirmMessage.
  ///
  /// In es, this message translates to:
  /// **'Esto elimina el evento y todas sus inscripciones. No se puede deshacer.'**
  String get deleteConfirmMessage;

  /// No description provided for @deleteError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo eliminar el evento. Intentá de nuevo.'**
  String get deleteError;

  /// No description provided for @registrationConfirmed.
  ///
  /// In es, this message translates to:
  /// **'Inscripción confirmada'**
  String get registrationConfirmed;

  /// No description provided for @registrationRejected.
  ///
  /// In es, this message translates to:
  /// **'Inscripción rechazada'**
  String get registrationRejected;

  /// No description provided for @notifyWhatsApp.
  ///
  /// In es, this message translates to:
  /// **'Avisar por WhatsApp'**
  String get notifyWhatsApp;

  /// No description provided for @whatsappOpenFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir WhatsApp. Llamá al {phone}.'**
  String whatsappOpenFailed(Object phone);

  /// No description provided for @requestedOn.
  ///
  /// In es, this message translates to:
  /// **'Solicitada el {date}'**
  String requestedOn(Object date);

  /// No description provided for @confirm.
  ///
  /// In es, this message translates to:
  /// **'Confirmar'**
  String get confirm;

  /// No description provided for @reject.
  ///
  /// In es, this message translates to:
  /// **'Rechazar'**
  String get reject;

  /// No description provided for @outsideTitle.
  ///
  /// In es, this message translates to:
  /// **'Confirmados fuera de la app'**
  String get outsideTitle;

  /// No description provided for @outsideShortTitle.
  ///
  /// In es, this message translates to:
  /// **'Fuera de la app'**
  String get outsideShortTitle;

  /// No description provided for @outsideHelp.
  ///
  /// In es, this message translates to:
  /// **'Equipos que confirmaron por tu cuenta (efectivo, en persona, WhatsApp).'**
  String get outsideHelp;

  /// No description provided for @contactChannelsTitle.
  ///
  /// In es, this message translates to:
  /// **'Cómo te contactan'**
  String get contactChannelsTitle;

  /// No description provided for @contactChannelsHelp.
  ///
  /// In es, this message translates to:
  /// **'Además del teléfono. Los jugadores las ven al tocar Contactar.'**
  String get contactChannelsHelp;

  /// No description provided for @contactAction.
  ///
  /// In es, this message translates to:
  /// **'Contactar'**
  String get contactAction;

  /// No description provided for @contactSheetTitle.
  ///
  /// In es, this message translates to:
  /// **'Contactar a {name}'**
  String contactSheetTitle(Object name);

  /// No description provided for @contactWhatsApp.
  ///
  /// In es, this message translates to:
  /// **'WhatsApp'**
  String get contactWhatsApp;

  /// No description provided for @contactCall.
  ///
  /// In es, this message translates to:
  /// **'Llamar'**
  String get contactCall;

  /// No description provided for @contactInstagram.
  ///
  /// In es, this message translates to:
  /// **'Instagram'**
  String get contactInstagram;

  /// No description provided for @contactTelegram.
  ///
  /// In es, this message translates to:
  /// **'Telegram'**
  String get contactTelegram;

  /// No description provided for @contactLink.
  ///
  /// In es, this message translates to:
  /// **'Ver enlace'**
  String get contactLink;

  /// No description provided for @contactLinkDefault.
  ///
  /// In es, this message translates to:
  /// **'Formulario o enlace'**
  String get contactLinkDefault;

  /// No description provided for @contactOpenFailed.
  ///
  /// In es, this message translates to:
  /// **'No pudimos abrir esa vía. Probá con otra.'**
  String get contactOpenFailed;

  /// No description provided for @instagramOptional.
  ///
  /// In es, this message translates to:
  /// **'Instagram (opcional)'**
  String get instagramOptional;

  /// No description provided for @instagramHint.
  ///
  /// In es, this message translates to:
  /// **'@tuclub'**
  String get instagramHint;

  /// No description provided for @telegramOptional.
  ///
  /// In es, this message translates to:
  /// **'Telegram (opcional)'**
  String get telegramOptional;

  /// No description provided for @telegramHint.
  ///
  /// In es, this message translates to:
  /// **'@tuclub'**
  String get telegramHint;

  /// No description provided for @contactUrlOptional.
  ///
  /// In es, this message translates to:
  /// **'Formulario o enlace (opcional)'**
  String get contactUrlOptional;

  /// No description provided for @contactUrlHelp.
  ///
  /// In es, this message translates to:
  /// **'Un Google Form, una planilla o el sitio del club.'**
  String get contactUrlHelp;

  /// No description provided for @contactUrlInvalid.
  ///
  /// In es, this message translates to:
  /// **'Poné un enlace válido (https://…)'**
  String get contactUrlInvalid;

  /// No description provided for @decreaseOne.
  ///
  /// In es, this message translates to:
  /// **'Quitar uno'**
  String get decreaseOne;

  /// No description provided for @increaseOne.
  ///
  /// In es, this message translates to:
  /// **'Agregar uno'**
  String get increaseOne;

  /// No description provided for @outsideFull.
  ///
  /// In es, this message translates to:
  /// **'Las {confirmed} confirmadas en la app ya llenan el cupo.'**
  String outsideFull(Object confirmed);

  /// No description provided for @outsideMax.
  ///
  /// In es, this message translates to:
  /// **'En la app hay {confirmed} confirmadas. El total no puede superar {total}.'**
  String outsideMax(Object confirmed, Object total);

  /// No description provided for @registerSuccessNoContact.
  ///
  /// In es, this message translates to:
  /// **'Inscripción solicitada. Coordiná el pago directamente con el organizador.'**
  String get registerSuccessNoContact;

  /// No description provided for @registerSuccessWhatsApp.
  ///
  /// In es, this message translates to:
  /// **'Inscripción solicitada. Coordiná el pago por WhatsApp — el organizador confirma tu lugar.'**
  String get registerSuccessWhatsApp;

  /// No description provided for @registerSuccessFallback.
  ///
  /// In es, this message translates to:
  /// **'Inscripción solicitada. Escribile al organizador por WhatsApp para coordinar el pago.'**
  String get registerSuccessFallback;

  /// No description provided for @registerError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo inscribir. Intentá de nuevo.'**
  String get registerError;

  /// No description provided for @cancelConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cancelar inscripción?'**
  String get cancelConfirmTitle;

  /// No description provided for @cancelConfirmMessage.
  ///
  /// In es, this message translates to:
  /// **'Se liberará tu lugar. Podés volver a inscribirte después, sujeto a disponibilidad.'**
  String get cancelConfirmMessage;

  /// No description provided for @cancelRegistration.
  ///
  /// In es, this message translates to:
  /// **'Cancelar inscripción'**
  String get cancelRegistration;

  /// No description provided for @registrationCancelled.
  ///
  /// In es, this message translates to:
  /// **'Inscripción cancelada'**
  String get registrationCancelled;

  /// No description provided for @cancelError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cancelar. Intentá de nuevo.'**
  String get cancelError;

  /// No description provided for @tournamentLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el torneo: {error}'**
  String tournamentLoadError(Object error);

  /// No description provided for @tournamentNotFound.
  ///
  /// In es, this message translates to:
  /// **'Torneo no encontrado'**
  String get tournamentNotFound;

  /// No description provided for @dateLabel.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get dateLabel;

  /// No description provided for @venueLabelShort.
  ///
  /// In es, this message translates to:
  /// **'Sede'**
  String get venueLabelShort;

  /// No description provided for @prizesLabelShort.
  ///
  /// In es, this message translates to:
  /// **'Premios'**
  String get prizesLabelShort;

  /// No description provided for @teamsCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{{count} equipo} other{{count} equipos}}'**
  String teamsCount(int count);

  /// No description provided for @spotsTaken.
  ///
  /// In es, this message translates to:
  /// **'{confirmed} de {total, plural, =1{{total} lugar tomado} other{{total} lugares tomados}}'**
  String spotsTaken(int confirmed, int total);

  /// No description provided for @aboutTournament.
  ///
  /// In es, this message translates to:
  /// **'Acerca del torneo'**
  String get aboutTournament;

  /// No description provided for @organizerTitle.
  ///
  /// In es, this message translates to:
  /// **'Organizador'**
  String get organizerTitle;

  /// No description provided for @signInToRegister.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión para inscribirte'**
  String get signInToRegister;

  /// No description provided for @registeredTitle.
  ///
  /// In es, this message translates to:
  /// **'Estás inscripto'**
  String get registeredTitle;

  /// No description provided for @awaitingConfirmation.
  ///
  /// In es, this message translates to:
  /// **'Esperando confirmación'**
  String get awaitingConfirmation;

  /// No description provided for @registrationsClosedButton.
  ///
  /// In es, this message translates to:
  /// **'Inscripciones cerradas'**
  String get registrationsClosedButton;

  /// No description provided for @tournamentFull.
  ///
  /// In es, this message translates to:
  /// **'Torneo completo'**
  String get tournamentFull;

  /// No description provided for @registerButton.
  ///
  /// In es, this message translates to:
  /// **'Inscribirme'**
  String get registerButton;

  /// No description provided for @teamNameTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Con qué equipo te anotás?'**
  String get teamNameTitle;

  /// No description provided for @teamNameBody.
  ///
  /// In es, this message translates to:
  /// **'Es el nombre que va a ver el organizador en su lista, y el que sale en la planilla.'**
  String get teamNameBody;

  /// No description provided for @teamNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre del equipo'**
  String get teamNameLabel;

  /// No description provided for @teamNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Poné un nombre para que el organizador te identifique.'**
  String get teamNameRequired;

  /// No description provided for @spotsLeftLabel.
  ///
  /// In es, this message translates to:
  /// **'lugares libres'**
  String get spotsLeftLabel;

  /// No description provided for @noSpotsAvailable.
  ///
  /// In es, this message translates to:
  /// **'No hay lugares disponibles'**
  String get noSpotsAvailable;

  /// No description provided for @paymentHint.
  ///
  /// In es, this message translates to:
  /// **'Coordiná el pago con el organizador por WhatsApp; tu lugar se confirma cuando lo apruebe.'**
  String get paymentHint;

  /// No description provided for @deleteAccount.
  ///
  /// In es, this message translates to:
  /// **'Eliminar cuenta'**
  String get deleteAccount;

  /// No description provided for @deleteAccountContinue.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get deleteAccountContinue;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar tu cuenta?'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountConfirmMessage.
  ///
  /// In es, this message translates to:
  /// **'Se borra tu perfil, tus torneos y tus inscripciones. No se puede deshacer.'**
  String get deleteAccountConfirmMessage;

  /// No description provided for @deleteAccountFinalTitle.
  ///
  /// In es, this message translates to:
  /// **'Última confirmación'**
  String get deleteAccountFinalTitle;

  /// No description provided for @deleteAccountFinalMessage.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta, tus datos y tus eventos se eliminan para siempre. Si te arrepentís, tendrás que crear una cuenta nueva.'**
  String get deleteAccountFinalMessage;

  /// No description provided for @deleteAccountSuccess.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta fue eliminada.'**
  String get deleteAccountSuccess;

  /// No description provided for @deleteAccountFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo eliminar la cuenta. Intentá de nuevo.'**
  String get deleteAccountFailed;

  /// No description provided for @createEventNoContactTitle.
  ///
  /// In es, this message translates to:
  /// **'Falta una forma de contacto'**
  String get createEventNoContactTitle;

  /// No description provided for @createEventNoContactMessage.
  ///
  /// In es, this message translates to:
  /// **'Para publicar un torneo necesitás una forma de contacto — teléfono, Instagram, Telegram o un link — para que los jugadores te puedan escribir.'**
  String get createEventNoContactMessage;

  /// No description provided for @createEventNoContactAction.
  ///
  /// In es, this message translates to:
  /// **'Agregar contacto'**
  String get createEventNoContactAction;

  /// No description provided for @createEventNoContactPending.
  ///
  /// In es, this message translates to:
  /// **'Seguís sin tener forma de contacto: agregala para poder publicar tu torneo.'**
  String get createEventNoContactPending;

  /// No description provided for @addContact.
  ///
  /// In es, this message translates to:
  /// **'Agregar contacto'**
  String get addContact;

  /// No description provided for @shareEvent.
  ///
  /// In es, this message translates to:
  /// **'Compartir evento'**
  String get shareEvent;

  /// No description provided for @shareEventText.
  ///
  /// In es, this message translates to:
  /// **'Torneo {title} — {date} en {venue}. {teams}.'**
  String shareEventText(Object date, Object teams, Object title, Object venue);

  /// No description provided for @shareEventTextLink.
  ///
  /// In es, this message translates to:
  /// **'Torneo {title} — {date} en {venue}. {teams}. Anotate en Tande: {link}'**
  String shareEventTextLink(
    Object date,
    Object link,
    Object teams,
    Object title,
    Object venue,
  );

  /// No description provided for @shareFailed.
  ///
  /// In es, this message translates to:
  /// **'No pudimos abrir el menú para compartir.'**
  String get shareFailed;

  /// No description provided for @notifNewRequest.
  ///
  /// In es, this message translates to:
  /// **'Nueva solicitud para {event}'**
  String notifNewRequest(String event);

  /// No description provided for @notifConfirmed.
  ///
  /// In es, this message translates to:
  /// **'Confirmaron tu inscripción en {event}'**
  String notifConfirmed(String event);

  /// No description provided for @notifRejected.
  ///
  /// In es, this message translates to:
  /// **'Rechazaron tu inscripción en {event}'**
  String notifRejected(String event);

  /// No description provided for @notifWaitlisted.
  ///
  /// In es, this message translates to:
  /// **'Quedaste en lista de espera para {event}'**
  String notifWaitlisted(String event);

  /// No description provided for @notifFallbackEvent.
  ///
  /// In es, this message translates to:
  /// **'tu torneo'**
  String get notifFallbackEvent;

  /// No description provided for @notifView.
  ///
  /// In es, this message translates to:
  /// **'Ver'**
  String get notifView;

  /// No description provided for @loadErrorTitle.
  ///
  /// In es, this message translates to:
  /// **'No pudimos cargar esto'**
  String get loadErrorTitle;

  /// No description provided for @loadErrorBody.
  ///
  /// In es, this message translates to:
  /// **'Revisá tu conexión e intentá de nuevo.'**
  String get loadErrorBody;

  /// No description provided for @loading.
  ///
  /// In es, this message translates to:
  /// **'Cargando…'**
  String get loading;

  /// No description provided for @showPassword.
  ///
  /// In es, this message translates to:
  /// **'Mostrar contraseña'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In es, this message translates to:
  /// **'Ocultar contraseña'**
  String get hidePassword;

  /// No description provided for @completeProfileTitle.
  ///
  /// In es, this message translates to:
  /// **'Completá tu perfil'**
  String get completeProfileTitle;

  /// No description provided for @notSignedInBody.
  ///
  /// In es, this message translates to:
  /// **'Iniciá sesión para ver tu perfil y tus inscripciones.'**
  String get notSignedInBody;

  /// No description provided for @eventRequestsTitle.
  ///
  /// In es, this message translates to:
  /// **'Solicitudes'**
  String get eventRequestsTitle;

  /// No description provided for @emptyFilterBody.
  ///
  /// In es, this message translates to:
  /// **'Probá con otro filtro para ver más resultados.'**
  String get emptyFilterBody;

  /// No description provided for @emptySearchBody.
  ///
  /// In es, this message translates to:
  /// **'Probá con otra búsqueda o borrá el texto.'**
  String get emptySearchBody;

  /// No description provided for @viewAsList.
  ///
  /// In es, this message translates to:
  /// **'Ver eventos en lista'**
  String get viewAsList;

  /// No description provided for @whatsappRegistrationMessage.
  ///
  /// In es, this message translates to:
  /// **'¡Hola! Me acabo de inscribir en \"{title}\" ({date}). ¿Cómo coordino el pago?'**
  String whatsappRegistrationMessage(String title, String date);

  /// No description provided for @whatsappContactMessage.
  ///
  /// In es, this message translates to:
  /// **'¡Hola! Tengo una consulta sobre \"{title}\".'**
  String whatsappContactMessage(String title);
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
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
