import 'package:tande/data/auth/auth_repository.dart';
import 'package:tande/data/auth/mock_auth_repository.dart';
import 'package:tande/data/repositories/mock/mock_profile_repository.dart';
import 'package:tande/data/repositories/mock/mock_store.dart';
import 'package:tande/core/utils/age.dart';
import 'package:tande/core/utils/format.dart';
import 'package:tande/core/theme/app_theme.dart';
import 'package:tande/features/auth/forgot_password_screen.dart';
import 'package:tande/features/auth/profile_form_screen.dart';
import 'package:tande/features/auth/reset_password_screen.dart';
import 'package:tande/features/auth/signup_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

void main() {
  setUp(MockStore().reset);

  group('MockAuthRepository', () {
    test('starts signed in as the demo player by default', () {
      final auth = MockAuthRepository();
      expect(auth.currentSession, isNotNull);
      expect(auth.currentSession!.userId, 'u-player-1');
    });

    test('signedIn: false starts signed out', () {
      final auth = MockAuthRepository(signedIn: false);
      expect(auth.currentSession, isNull);
    });

    test('signs in with a seeded demo account', () async {
      final auth = MockAuthRepository(signedIn: false);

      final session = await auth.signIn(
        email: 'nico@demo.app',
        password: 'password123',
      );

      expect(session.userId, 'u-player-1');
      expect(auth.currentSession, session);
    });

    test('signing in survives a username rename', () async {
      final store = MockStore();
      final auth = MockAuthRepository(signedIn: false);

      // The player renames their handle: the account email keeps working
      // (sign-in matches emails, not usernames — Supabase parity).
      await MockProfileRepository(
        store,
      ).save(store.player.copyWith(username: 'nicolas_p'));

      final session = await auth.signIn(
        email: 'nico@demo.app',
        password: 'password123',
      );

      expect(session.userId, 'u-player-1');
    });

    test('profile save rejects a username taken by another account', () async {
      final store = MockStore();

      final clash = store.player.copyWith(username: 'el_turco');
      await expectLater(
        MockProfileRepository(store).save(clash),
        throwsStateError,
      );
    });

    test('social sign-in lands on the seeded provider account', () async {
      final auth = MockAuthRepository(signedIn: false);

      final google = await auth.signInWithOAuth(SocialProvider.google);
      expect(google.userId, MockStore.socialGoogleId);
      expect(auth.currentSession, google);

      await auth.signOut();
      final apple = await auth.signInWithOAuth(SocialProvider.apple);
      expect(apple.userId, MockStore.socialAppleId);
      expect(auth.currentSession, apple);
    });

    test('rejects unknown accounts and weak input', () async {
      final auth = MockAuthRepository(signedIn: false);

      await expectLater(
        auth.signIn(email: 'nope@demo.app', password: 'password123'),
        throwsA(isA<AuthFailure>()),
      );
      await expectLater(
        auth.signIn(email: 'not-an-email', password: 'password123'),
        throwsA(isA<AuthFailure>()),
      );
      await expectLater(
        auth.signIn(email: 'nico@demo.app', password: 'short'),
        throwsA(isA<AuthFailure>()),
      );
    });

    test('signUp creates an incomplete profile and signs in', () async {
      final auth = MockAuthRepository(signedIn: false);
      final store = MockStore();

      final session = await auth.signUp(
        email: 'newbie@demo.app',
        password: 'password123',
        fullName: 'New Bie',
      );

      expect(session, isNotNull); // Mock mode signs in immediately.
      expect(auth.currentSession, session);
      final profile = store.profileById(session!.userId);
      expect(profile, isNotNull);
      expect(profile!.fullName, 'New Bie');
      expect(profile.isComplete, isFalse);
    });

    test('signUp carries the collected profile fields (metadata)', () async {
      final auth = MockAuthRepository(signedIn: false);
      final store = MockStore();

      final session = await auth.signUp(
        email: 'newbie@demo.app',
        password: 'password123',
        fullName: 'New Bie',
        username: 'newbie',
        birthDate: DateTime(2001, 10, 15),
        gender: 'female',
        sports: const ['football', 'padel'],
      );

      // What the DB trigger writes from the metadata: every field the
      // form collected lands with the account, complete from the start.
      expect(session, isNotNull);
      final profile = store.profileById(session!.userId)!;
      expect(profile.username, 'newbie');
      expect(profile.fullName, 'New Bie');
      expect(profile.birthDate, DateTime(2001, 10, 15));
      expect(profile.gender, 'female');
      expect(profile.sports, ['football', 'padel']);
      expect(profile.isComplete, isTrue);
    });

    test('signUp rejects a duplicate email', () async {
      final auth = MockAuthRepository(signedIn: false);

      await expectLater(
        auth.signUp(email: 'nico@demo.app', password: 'password123'),
        throwsA(isA<AuthFailure>()),
      );
    });

    test('signOut clears the session and emits on stateChanges', () async {
      final auth = MockAuthRepository();
      final events = <AuthSession?>[];
      final sub = auth.stateChanges.listen(events.add);

      await auth.signOut();
      await Future<void>.delayed(Duration.zero);

      expect(auth.currentSession, isNull);
      expect(events, [isNull]);
      await sub.cancel();
    });
  });

  group('isAdult (the 18+ gate)', () {
    final now = DateTime(2026, 10, 26);

    test('a birthday still ahead means a minor', () {
      // Born 2 Nov 2008: 17 years, 11 months on 26 Oct 2026 — and the
      // day before the 18th birthday counts as 17 too.
      expect(isAdult(DateTime(2008, 11, 2), now: now), isFalse);
      expect(isAdult(DateTime(2008, 10, 27), now: now), isFalse);
    });

    test('turning 18 today is enough', () {
      expect(isAdult(DateTime(2008, 10, 26), now: now), isTrue);
    });

    test('adults pass and future birth dates fail', () {
      expect(isAdult(DateTime(1996, 4, 12), now: now), isTrue);
      expect(isAdult(DateTime(2027, 1, 1), now: now), isFalse);
    });
  });

  /// Taps a bottom-nav destination (icons in screen bodies can collide).
  Finder navIcon(IconData icon) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.byIcon(icon),
  );

  group('Auth flows (widgets)', () {
    Widget app({bool signedIn = true}) => appHarness(signedIn: signedIn);

    testWidgets('protected tabs redirect signed-out users to login', (
      tester,
    ) async {
      await tester.pumpWidget(app(signedIn: false));
      await tester.pumpAndSettle();

      await tester.tap(navIcon(Icons.emoji_events_outlined));
      await tester.pumpAndSettle();

      // Login screen (bar carries no title): only the button says this.
      expect(find.text('Iniciar sesión'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2));
    });

    // Split in two: the signed-out harness carries an extra auth override,
    // and Riverpod forbids re-pumping a scope with a different override
    // count — one signed-in state per test.
    testWidgets('auth screens carry no app bar', (tester) async {
      // Login (reached via a protected tab) is bar-less — an empty AppBar
      // only left a blank strip content scrolled under.
      await tester.pumpWidget(app(signedIn: false));
      await tester.pumpAndSettle();
      await tester.tap(navIcon(Icons.emoji_events_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Iniciar sesión'), findsOneWidget);
      expect(find.byType(AppBar), findsNothing);

      // ...and signup too (the link sits below the fold).
      final registerLink = find.widgetWithText(
        TextButton,
        '¿No tenés cuenta? Registrate',
      );
      await tester.scrollUntilVisible(
        registerLink,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(registerLink);
      await tester.pumpAndSettle();
      expect(find.text('Unite a Tande'), findsOneWidget);
      expect(find.byType(AppBar), findsNothing);
    });

    testWidgets('tab screens carry no app bar', (tester) async {
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await tester.tap(navIcon(Icons.confirmation_num_outlined));
      await tester.pumpAndSettle();
      expect(find.byType(AppBar), findsNothing);

      await tester.tap(navIcon(Icons.person_outline));
      await tester.pumpAndSettle();
      expect(find.byType(AppBar), findsNothing);
    });

    testWidgets('signing in returns to the requested tab', (tester) async {
      await tester.pumpWidget(app(signedIn: false));
      await tester.pumpAndSettle();

      await tester.tap(navIcon(Icons.emoji_events_outlined));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(0), 'nico@demo.app');
      await tester.enterText(find.byType(TextFormField).at(1), 'password123');
      await tester.tap(find.widgetWithText(FilledButton, 'Iniciar sesión'));
      await tester.pumpAndSettle();

      // Landed back on the Organize tab (demo player sees the gate).
      expect(find.text('El modo organizador está desactivado'), findsOneWidget);
    });

    testWidgets('profile shows the favorite sports as sport chips', (
      tester,
    ) async {
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await tester.tap(navIcon(Icons.person_outline));
      await tester.pumpAndSettle();

      // The sports section sits below the fold on the profile list.
      await tester.scrollUntilVisible(
        find.text('Deportes'),
        300,
        scrollable: find.byType(Scrollable),
      );
      await tester.pumpAndSettle();

      // Nico's favorites: football + padel — each chip carries its sport
      // glyph; the tag is glyph + label with no tinted fill (design §7).
      expect(find.text('Fútbol'), findsOneWidget);
      expect(find.text('Pádel'), findsOneWidget);
      expect(find.byIcon(Icons.sports_soccer), findsOneWidget);
      expect(find.byIcon(Icons.sports_tennis), findsOneWidget);

      // The tag itself — the nearest Container ancestor — is decoration-free.
      final chip = tester.widget<Container>(
        find
            .ancestor(of: find.text('Fútbol'), matching: find.byType(Container))
            .first,
      );
      expect(chip.decoration, isNull);
    });

    testWidgets('profile shows the birth date without the time', (
      tester,
    ) async {
      // Nico has no birth date (—); Sofia's seed does: 12 Apr 1996.
      await tester.pumpWidget(appHarness(signedInAs: MockStore.socialGoogleId));
      await tester.pumpAndSettle();

      await tester.tap(navIcon(Icons.person_outline));
      await tester.pumpAndSettle();

      final label = find.text('Fecha de nacimiento');
      await tester.scrollUntilVisible(
        label,
        300,
        scrollable: find.byType(Scrollable),
      );
      await tester.pumpAndSettle();

      // Date only, es_UY — never the event-date pattern with a time.
      expect(find.text('12 abr 1996'), findsOneWidget);
      expect(find.textContaining('• 00:00'), findsNothing);
    });

    /// Login screen → "Registrate" → the sign-up form.
    Future<void> openSignUp(WidgetTester tester) async {
      await tester.tap(navIcon(Icons.person_outline));
      await tester.pumpAndSettle();
      // The social buttons pushed the signup link below the fold.
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();
      await tester.tap(find.text("¿No tenés cuenta? Registrate"));
      await tester.pumpAndSettle();
    }

    /// The sign-up form's own ListView (text fields add nested scrollables).
    Finder signUpScrollable() => find
        .descendant(
          of: find.byType(SignUpScreen),
          matching: find.byType(Scrollable),
        )
        .first;

    /// Ticks the terms checkbox on step 1 — required to leave it.
    Future<void> acceptTerms(WidgetTester tester) async {
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
    }

    testWidgets('signing up creates the account with a complete profile', (
      tester,
    ) async {
      await tester.pumpWidget(app(signedIn: false));
      await tester.pumpAndSettle();
      await openSignUp(tester);

      // Step 1 — the account: name, email, secure password + checklist.
      await tester.enterText(find.byType(TextFormField).at(0), 'New Bie');
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'newbie@demo.app',
      );
      await tester.pump(const Duration(milliseconds: 300)); // email check
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(2), 'Password123');
      await tester.pumpAndSettle();

      final next = find.widgetWithText(FilledButton, 'Siguiente');
      await tester.scrollUntilVisible(
        next,
        300,
        scrollable: signUpScrollable(),
      );
      await tester.pumpAndSettle();
      await acceptTerms(tester);
      await tester.tap(next);
      await tester.pumpAndSettle();

      // Step 2 — "Sobre vos": username, birth date (Material calendar in
      // tests), gender.
      await tester.enterText(find.byType(TextFormField).at(0), 'newbie');
      await tester.pump(const Duration(milliseconds: 300)); // username check
      await tester.pumpAndSettle();

      // The back arrow (step header) returns to step 1; everything typed
      // survives the round trip.
      await tester.tap(find.byTooltip('Atrás'));
      await tester.pumpAndSettle();
      expect(find.text('Unite a Tande'), findsOneWidget);
      expect(find.text('Sobre vos'), findsNothing);

      // Step 1 remounts unscrolled: bring the action back into view.
      await tester.scrollUntilVisible(
        next,
        300,
        scrollable: signUpScrollable(),
      );
      await tester.pumpAndSettle();
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.text('Sobre vos'), findsOneWidget);
      expect(find.text('newbie'), findsOneWidget); // kept by the controller

      await tester.scrollUntilVisible(
        find.text('Tocá para elegir'),
        300,
        scrollable: signUpScrollable(),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tocá para elegir'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('15'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ACEPTAR'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.widgetWithText(ChoiceChip, 'Hombre'),
        300,
        scrollable: signUpScrollable(),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Hombre'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Siguiente'));
      await tester.pumpAndSettle();

      // Step 3 — sports (football comes preselected, like on the
      // profile-edit form — the tap adds a second one).
      await tester.scrollUntilVisible(
        find.widgetWithText(ChoiceChip, 'Pádel'),
        300,
        scrollable: signUpScrollable(),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Pádel'));
      await tester.pumpAndSettle();

      final submit = find.widgetWithText(FilledButton, 'Crear cuenta');
      await tester.scrollUntilVisible(
        submit,
        300,
        scrollable: signUpScrollable(),
      );
      await tester.pumpAndSettle();
      await tester.tap(submit);
      await tester.pumpAndSettle();

      // Landed back on the profile tab the user came from (the login link
      // carries `from`), with the collected data and no completion step:
      // no "incomplete profile" banner either.
      expect(find.byType(SignUpScreen), findsNothing);
      expect(find.text('New Bie'), findsOneWidget);
      expect(find.text('@newbie'), findsOneWidget);
      // The picker opens at `now.year - 25` and the tap lands on the 15th
      // of whatever month it shows — format it the way the profile screen
      // does instead of hardcoding a date that goes stale on month rollover.
      final now = DateTime.now();
      expect(
        find.text(formatDate(DateTime(now.year - 25, now.month, 15))),
        findsOneWidget,
      );
      expect(find.text('Tu perfil está incompleto'), findsNothing);
    });

    testWidgets('confirm-email sign-up keeps every field the form collected', (
      tester,
    ) async {
      // Supabase's default: the account (and profile, via the metadata and
      // the DB trigger) is created, but there is no session until the
      // email link is clicked — the exact cut that used to lose data.
      final auth = MockAuthRepository(
        signedIn: false,
        requiresEmailConfirmation: true,
      );
      await tester.pumpWidget(appHarness(signedIn: false, auth: auth));
      await tester.pumpAndSettle();
      await openSignUp(tester);

      // Step 1 — the account: name, email, password.
      await tester.enterText(find.byType(TextFormField).at(0), 'New Bie');
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'newbie@demo.app',
      );
      await tester.pump(const Duration(milliseconds: 300)); // email check
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(2), 'Password123');
      await tester.pumpAndSettle();

      final next = find.widgetWithText(FilledButton, 'Siguiente');
      await tester.scrollUntilVisible(
        next,
        300,
        scrollable: signUpScrollable(),
      );
      await tester.pumpAndSettle();
      await acceptTerms(tester);
      await tester.tap(next);
      await tester.pumpAndSettle();

      // Step 2 — username, birth date (Material calendar), gender.
      await tester.enterText(find.byType(TextFormField).at(0), 'newbie');
      await tester.pump(const Duration(milliseconds: 300)); // username check
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Tocá para elegir'),
        300,
        scrollable: signUpScrollable(),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tocá para elegir'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('15'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ACEPTAR'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.widgetWithText(ChoiceChip, 'Hombre'),
        300,
        scrollable: signUpScrollable(),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Hombre'));
      await tester.pumpAndSettle();
      await tester.tap(next);
      await tester.pumpAndSettle();

      // Step 3 — sports (football comes preselected; the tap adds Pádel).
      await tester.scrollUntilVisible(
        find.widgetWithText(ChoiceChip, 'Pádel'),
        300,
        scrollable: signUpScrollable(),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Pádel'));
      await tester.pumpAndSettle();

      final submit = find.widgetWithText(FilledButton, 'Crear cuenta');
      await tester.scrollUntilVisible(
        submit,
        300,
        scrollable: signUpScrollable(),
      );
      await tester.pumpAndSettle();
      await tester.tap(submit);
      await tester.pumpAndSettle();

      // No session: the informational cut lands back on login with the
      // note — and, the point of the fix, the form data is kept.
      expect(
        find.text(
          'Cuenta creada. Revisá tu email para confirmarla y luego iniciá sesión.',
        ),
        findsOneWidget,
      );
      expect(find.byType(SignUpScreen), findsNothing);
      expect(
        find.widgetWithText(FilledButton, 'Iniciar sesión'),
        findsOneWidget,
      );

      // What the trigger wrote from the metadata: every collected field.
      final store = MockStore();
      final id = store.profileIdForEmail('newbie@demo.app');
      final profile = store.profileById(id!)!;
      expect(profile.username, 'newbie');
      expect(profile.fullName, 'New Bie');
      expect(profile.gender, 'male');
      expect(profile.sports, contains('padel'));
      final now = DateTime.now();
      expect(profile.birthDate, DateTime(now.year - 25, now.month, 15));
      expect(profile.isComplete, isTrue);

      // Confirming the email changes nothing: signing in finds the profile
      // complete — no completion step, nothing to re-enter.
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'newbie@demo.app',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'Password123');
      await tester.tap(find.widgetWithText(FilledButton, 'Iniciar sesión'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(FilledButton, 'Iniciar sesión'), findsNothing);

      await tester.tap(navIcon(Icons.person_outline));
      await tester.pumpAndSettle();
      expect(find.text('Tu perfil está incompleto'), findsNothing);
      expect(find.text('@newbie'), findsOneWidget);
      expect(find.text('New Bie'), findsOneWidget);
    });

    testWidgets('signing up enforces a strong password', (tester) async {
      await tester.pumpWidget(app(signedIn: false));
      await tester.pumpAndSettle();
      await openSignUp(tester);

      // Digits only: in the live checklist only the number rule ticks.
      await tester.enterText(find.byType(TextFormField).at(2), '123456');
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check), findsOneWidget);

      final next = find.widgetWithText(FilledButton, 'Siguiente');
      await tester.scrollUntilVisible(
        next,
        300,
        scrollable: signUpScrollable(),
      );
      await tester.pumpAndSettle();
      await tester.tap(next);
      await tester.pumpAndSettle();

      // The step change is rejected with the first failing rule — still
      // on step 1 (step 2's heading never mounts).
      expect(find.text('Usá al menos 8 caracteres'), findsOneWidget);
      expect(find.text('Sobre vos'), findsNothing);

      // Uppercase + lowercase + digits + length: all four rules tick.
      await tester.scrollUntilVisible(
        find.byType(TextFormField).at(2),
        -300,
        scrollable: signUpScrollable(),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(2), 'Password123');
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check), findsNWidgets(4));
    });

    testWidgets('sign-up flags a registered email and a taken username', (
      tester,
    ) async {
      await tester.pumpWidget(app(signedIn: false));
      await tester.pumpAndSettle();
      await openSignUp(tester);

      await tester.enterText(find.byType(TextFormField).at(0), 'New Bie');
      await tester.enterText(find.byType(TextFormField).at(2), 'Password123');

      // Nico's demo email is registered: the field flags it live (250 ms
      // debounce) and the step change is blocked.
      await tester.enterText(find.byType(TextFormField).at(1), 'nico@demo.app');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(find.text('Ya existe una cuenta con ese email.'), findsOneWidget);

      final next = find.widgetWithText(FilledButton, 'Siguiente');
      await tester.scrollUntilVisible(
        next,
        300,
        scrollable: signUpScrollable(),
      );
      await tester.pumpAndSettle();
      await acceptTerms(tester);
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.text('Sobre vos'), findsNothing); // blocked by the email

      // A free email clears the flag and the step advances.
      await tester.enterText(find.byType(TextFormField).at(1), 'free@demo.app');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(find.text('Ya existe una cuenta con ese email.'), findsNothing);

      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.text('Sobre vos'), findsOneWidget);

      // Lucia's seeded username: the same live flag on step 2.
      await tester.enterText(find.byType(TextFormField).at(0), 'lucia');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(
        find.text('Ese nombre de usuario ya está en uso.'),
        findsOneWidget,
      );
    });

    testWidgets('advancing awaits the availability check, not the debounce', (
      tester,
    ) async {
      await tester.pumpWidget(app(signedIn: false));
      await tester.pumpAndSettle();
      await openSignUp(tester);

      await tester.enterText(find.byType(TextFormField).at(0), 'New Bie');
      await tester.enterText(find.byType(TextFormField).at(2), 'Password123');
      final next = find.widgetWithText(FilledButton, 'Siguiente');
      await tester.scrollUntilVisible(
        next,
        300,
        scrollable: signUpScrollable(),
      );
      await tester.pumpAndSettle();
      await acceptTerms(tester);

      // Registered email, then the action right away — far short of the
      // 250 ms debounce: the fresh check must still block the step.
      await tester.enterText(find.byType(TextFormField).at(1), 'nico@demo.app');
      await tester.pump();
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.text('Sobre vos'), findsNothing);
      expect(find.text('Ya existe una cuenta con ese email.'), findsOneWidget);

      // Free email with the same rush: the fresh check clears it and the
      // step advances.
      await tester.enterText(find.byType(TextFormField).at(1), 'free@demo.app');
      await tester.pump();
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.text('Sobre vos'), findsOneWidget);

      // Step 2 the same way: Lucia's handle is taken and the tap waits
      // for it instead of stepping over the field.
      await tester.enterText(find.byType(TextFormField).at(0), 'lucia');
      await tester.pump();
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.text('¿Qué jugás?'), findsNothing);
      expect(
        find.text('Ese nombre de usuario ya está en uso.'),
        findsOneWidget,
      );
    });

    testWidgets('advancing requires accepting the terms', (tester) async {
      await tester.pumpWidget(app(signedIn: false));
      await tester.pumpAndSettle();
      await openSignUp(tester);

      await tester.enterText(find.byType(TextFormField).at(0), 'New Bie');
      await tester.enterText(find.byType(TextFormField).at(1), 'free@demo.app');
      await tester.pump(const Duration(milliseconds: 300)); // email check
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(2), 'Password123');
      await tester.pumpAndSettle();

      final next = find.widgetWithText(FilledButton, 'Siguiente');
      await tester.scrollUntilVisible(
        next,
        300,
        scrollable: signUpScrollable(),
      );
      await tester.pumpAndSettle();
      await tester.tap(next);
      await tester.pumpAndSettle();

      // Valid fields but no tick: the snackbar fires and step 1 holds.
      expect(
        find.text('Para crear la cuenta, aceptá los Términos y condiciones.'),
        findsOneWidget,
      );
      expect(find.text('Sobre vos'), findsNothing);

      // Let the snackbar clear (it overlays the checkbox), then tick.
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      await acceptTerms(tester);
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.text('Sobre vos'), findsOneWidget);
    });

    testWidgets('sign-up blocks an under-18 birth date', (tester) async {
      final auth = MockAuthRepository(signedIn: false);
      await tester.pumpWidget(appHarness(signedIn: false, auth: auth));
      await tester.pumpAndSettle();
      await openSignUp(tester);

      // Step 1 — the account: name, email, password + terms.
      await tester.enterText(find.byType(TextFormField).at(0), 'New Bie');
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'minor@demo.app',
      );
      await tester.pump(const Duration(milliseconds: 300)); // email check
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(2), 'Password123');
      await tester.pumpAndSettle();

      final next = find.widgetWithText(FilledButton, 'Siguiente');
      await tester.scrollUntilVisible(
        next,
        300,
        scrollable: signUpScrollable(),
      );
      await tester.pumpAndSettle();
      await acceptTerms(tester);
      await tester.tap(next);
      await tester.pumpAndSettle();

      // Step 2 — username, then the birth date through the picker's
      // text-input mode (this Flutter's Material calendar has no year
      // navigation, so tapping back 13 years isn't possible).
      await tester.enterText(find.byType(TextFormField).at(0), 'minor');
      await tester.pump(const Duration(milliseconds: 300)); // username check
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Tocá para elegir'),
        300,
        scrollable: signUpScrollable(),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tocá para elegir'));
      await tester.pumpAndSettle();

      // The entry-mode button (its tooltip differs per locale → icon).
      await tester.tap(
        find.descendant(
          of: find.byType(DatePickerDialog),
          matching: find.byIcon(Icons.edit_outlined),
        ),
      );
      await tester.pumpAndSettle();

      // The field pre-fills with the compact date of the initial date
      // (now.year - 25); keep its shape, swap in a 10-year-old's year.
      final dateField = find.descendant(
        of: find.byType(InputDatePickerFormField),
        matching: find.byType(TextField),
      );
      final prefill = tester.widget<TextField>(dateField).controller!.text;
      final segments = prefill.split('/');
      segments[segments.length - 1] = '${DateTime.now().year - 10}';
      await tester.enterText(dateField, segments.join('/'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ACEPTAR'));
      await tester.pumpAndSettle();

      // The gate fires before the step advances — the snackbar shows, the
      // step holds, and no account exists.
      await tester.scrollUntilVisible(
        next,
        300,
        scrollable: signUpScrollable(),
      );
      await tester.pumpAndSettle();
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(
        find.text('Tenés que tener 18 años o más para usar Tande.'),
        findsOneWidget,
      );
      expect(find.text('Sobre vos'), findsOneWidget);
      expect(auth.currentSession, isNull);
    });

    testWidgets('signing out returns to the login screen', (tester) async {
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await tester.tap(navIcon(Icons.person_outline));
      await tester.pumpAndSettle();
      expect(find.text('Nicolas Perez'), findsOneWidget);

      final signOutButton = find.widgetWithText(FilledButton, 'Cerrar sesión');
      // The button sits below the fold in the 800x600 test viewport.
      await tester.scrollUntilVisible(
        signOutButton,
        300,
        scrollable: find.byType(Scrollable),
      );
      await tester.pumpAndSettle();
      await tester.tap(signOutButton);
      await tester.pumpAndSettle();

      // The dialog cancels from the close (X) on top — there is no cancel
      // action in the row (design.md §7) — and only the full-width
      // confirm signs out.
      final close = find.descendant(
        of: find.byType(Dialog),
        matching: find.byIcon(Icons.close),
      );
      expect(close, findsOneWidget);
      expect(find.text('Cancelar'), findsNothing);

      await tester.tap(close);
      await tester.pumpAndSettle();
      // Closed without signing out: the profile (and its button) remains.
      expect(find.byType(Dialog), findsNothing);
      expect(signOutButton, findsOneWidget);

      await tester.tap(signOutButton);
      await tester.pumpAndSettle();

      final confirm = find.descendant(
        of: find.byType(Dialog),
        matching: find.widgetWithText(FilledButton, 'Cerrar sesión'),
      );
      await tester.tap(confirm);
      await tester.pumpAndSettle();

      expect(find.byType(TextFormField), findsNWidgets(2));
    });

    testWidgets('on iOS the sign-out dialog is the native Cupertino alert', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        await tester.pumpWidget(app());
        await tester.pumpAndSettle();

        await tester.tap(navIcon(Icons.person_outline));
        await tester.pumpAndSettle();

        final signOutButton = find.widgetWithText(
          FilledButton,
          'Cerrar sesión',
        );
        await tester.scrollUntilVisible(
          signOutButton,
          300,
          scrollable: find.byType(Scrollable),
        );
        await tester.pumpAndSettle();
        await tester.tap(signOutButton);
        await tester.pumpAndSettle();

        // Native alert with the red destructive action and the X on top —
        // no second action (design.md §7 "Platform adaptation").
        final alert = find.byType(CupertinoAlertDialog);
        expect(alert, findsOneWidget);
        expect(find.byType(AlertDialog), findsNothing);
        expect(find.byIcon(CupertinoIcons.xmark), findsOneWidget);
        expect(
          find.descendant(
            of: alert,
            matching: find.widgetWithText(
              CupertinoDialogAction,
              'Cerrar sesión',
            ),
          ),
          findsOneWidget,
        );

        await tester.tap(
          find.descendant(
            of: alert,
            matching: find.widgetWithText(
              CupertinoDialogAction,
              'Cerrar sesión',
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(TextFormField), findsNWidgets(2));
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('deleting the account needs two confirmations and lands on '
        'login', (tester) async {
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await tester.tap(navIcon(Icons.person_outline));
      await tester.pumpAndSettle();
      expect(find.text('Nicolas Perez'), findsOneWidget);

      // The destructive action sits at the very bottom of the list.
      final deleteButton = find.widgetWithText(
        OutlinedButton,
        'Eliminar cuenta',
      );
      await tester.scrollUntilVisible(
        deleteButton,
        300,
        scrollable: find.byType(Scrollable),
      );
      await tester.pumpAndSettle();
      await tester.tap(deleteButton);
      await tester.pumpAndSettle();

      // First confirmation: cancelling from the X (no cancel action in the
      // row, design.md §7) leaves the account untouched.
      expect(find.text('¿Eliminar tu cuenta?'), findsOneWidget);
      final close = find.descendant(
        of: find.byType(Dialog),
        matching: find.byIcon(Icons.close),
      );
      await tester.tap(close);
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(deleteButton, findsOneWidget); // still on the profile
      expect(MockStore().profileById('u-player-1'), isNotNull);

      // Two taps minimum for the irreversible action.
      await tester.tap(deleteButton);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.widgetWithText(FilledButton, 'Continuar'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Última confirmación'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.widgetWithText(FilledButton, 'Eliminar cuenta'),
        ),
      );
      await tester.pumpAndSettle();

      // The cascade ran (the mock mirrors migration 0012) and the router
      // took over: back on login with the success notice still on screen.
      expect(MockStore().profileById('u-player-1'), isNull);
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.text('Tu cuenta fue eliminada.'), findsOneWidget);

      // Let the snackbar dismiss so no timers leak into teardown.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });
  });

  group('Profile phone (widgets)', () {
    /// Profile tab → "Editar perfil" → the profile form.
    Future<void> openProfileForm(WidgetTester tester) async {
      await tester.tap(navIcon(Icons.person_outline));
      await tester.pumpAndSettle();

      final editButton = find.text('Editar perfil');
      await tester.scrollUntilVisible(
        editButton,
        300,
        scrollable: find.byType(Scrollable),
      );
      await tester.pumpAndSettle();
      await tester.tap(editButton);
      await tester.pumpAndSettle();
    }

    /// Name, username, phone — in field order on the form.
    Finder phoneField() => find.byType(TextFormField).at(2);

    Finder saveButton() => find.widgetWithText(FilledButton, 'Guardar cambios');

    /// The form's own Scrollable: the profile screen under the pushed route
    /// scrolls too, and nested text fields add their own.
    Finder formScrollable() => find
        .descendant(
          of: find.byType(ProfileFormScreen),
          matching: find.byType(Scrollable),
        )
        .first;

    testWidgets('selected sport chip label reads white on the green fill', (
      tester,
    ) async {
      await tester.pumpWidget(appHarness());
      await tester.pumpAndSettle();

      await openProfileForm(tester);

      // The sports section sits below the fold on the form.
      await tester.scrollUntilVisible(
        find.text('Deportes que jugás'),
        300,
        scrollable: formScrollable(),
      );
      await tester.pumpAndSettle();

      // Nico has football + padel: tennis is the unselected one to tap.
      final chip = find.widgetWithText(ChoiceChip, 'Tenis');
      await tester.tap(chip);
      await tester.pumpAndSettle();

      expect(tester.widget<ChoiceChip>(chip).selected, isTrue);
      // The selected label rides the theme's secondaryLabelStyle — white,
      // bold — never the resting grey on the solid primary fill.
      final label = tester.widget<RichText>(
        find.descendant(of: chip, matching: find.byType(RichText)).first,
      );
      expect(label.text.style?.color, AppTheme.light.colorScheme.onPrimary);
    });

    testWidgets('dial code defaults to the location country', (tester) async {
      await tester.pumpWidget(
        appHarness(
          signedInAs: MockStore.socialGoogleId,
          withLocation: true,
          reverseCountryCode: 'uy',
        ),
      );
      await tester.pumpAndSettle();

      await openProfileForm(tester);

      // Empty phone: the dial code follows the (fake) device location.
      expect(find.text('+598'), findsOneWidget);
      expect(find.text('+54'), findsNothing);
    });

    testWidgets('falls back to +598 and saves dial + national digits', (
      tester,
    ) async {
      // No device location available: the app's default country.
      await tester.pumpWidget(appHarness(signedInAs: MockStore.socialGoogleId));
      await tester.pumpAndSettle();

      await openProfileForm(tester);
      expect(find.text('+598'), findsOneWidget);

      await tester.enterText(phoneField(), '9912 3456');
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        saveButton(),
        300,
        scrollable: formScrollable(),
      );
      await tester.pumpAndSettle();
      await tester.tap(saveButton());
      await tester.pumpAndSettle();

      // One international digit string, no `+`: the format WhatsApp wants.
      expect(
        MockStore().profileById(MockStore.socialGoogleId)!.phone,
        '59899123456',
      );
    });

    testWidgets('a stored number opens split into dial and national part', (
      tester,
    ) async {
      await tester.pumpWidget(appHarness()); // Nico: 5491155551234.
      await tester.pumpAndSettle();

      await openProfileForm(tester);

      expect(find.text('+54'), findsOneWidget);
      expect(find.text('91155551234'), findsOneWidget);
    });

    testWidgets('an untouched optional phone stays empty on save', (
      tester,
    ) async {
      await tester.pumpWidget(appHarness(signedInAs: MockStore.socialGoogleId));
      await tester.pumpAndSettle();

      await openProfileForm(tester);

      await tester.scrollUntilVisible(
        saveButton(),
        300,
        scrollable: formScrollable(),
      );
      await tester.pumpAndSettle();
      await tester.tap(saveButton());
      await tester.pumpAndSettle();

      // The empty field must not persist a bare dial code.
      expect(MockStore().profileById(MockStore.socialGoogleId)!.phone, isEmpty);
    });
  });

  group('Password reset', () {
    /// Taps a bottom-nav destination to reach login while signed out.
    Future<void> openLogin(WidgetTester tester) async {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.byIcon(Icons.emoji_events_outlined),
        ),
      );
      await tester.pumpAndSettle();
    }

    test('a recovery session is not the plain one', () {
      const plain = AuthSession(userId: 'u1', email: 'a@b.co');
      const recovered = AuthSession(
        userId: 'u1',
        email: 'a@b.co',
        recovery: true,
      );
      expect(plain == recovered, isFalse);
      expect(
        recovered,
        const AuthSession(userId: 'u1', email: 'a@b.co', recovery: true),
      );
      expect(
        recovered.hashCode,
        const AuthSession(
          userId: 'u1',
          email: 'a@b.co',
          recovery: true,
        ).hashCode,
      );
    });

    test('resetPasswordForEmail records the address without checking '
        'whether the account exists', () async {
      final auth = MockAuthRepository(signedIn: false);

      // Known and unknown addresses behave the same — the backend never
      // reveals which is registered, and the mock mirrors that.
      await auth.resetPasswordForEmail('nico@demo.app');
      expect(auth.lastResetEmail, 'nico@demo.app');
      await expectLater(
        auth.resetPasswordForEmail('nobody@demo.app'),
        completes,
      );
      expect(auth.lastResetEmail, 'nobody@demo.app');
    });

    test('resetPasswordForEmail rejects malformed addresses', () async {
      final auth = MockAuthRepository(signedIn: false);

      await expectLater(
        auth.resetPasswordForEmail('not-an-email'),
        throwsA(isA<AuthFailure>()),
      );
      expect(auth.lastResetEmail, isNull);
    });

    test(
      'updatePassword needs a session and a strong enough password',
      () async {
        final signedOut = MockAuthRepository(signedIn: false);
        await expectLater(
          signedOut.updatePassword('secret123'),
          throwsA(isA<AuthFailure>()),
        );

        final auth = MockAuthRepository(recovering: true);
        await expectLater(
          auth.updatePassword('short'),
          throwsA(isA<AuthFailure>()),
        );
        // A failed attempt must not release the /reset-password hold.
        expect(auth.currentSession!.recovery, isTrue);
      },
    );

    test('updatePassword releases the recovery hold', () async {
      final auth = MockAuthRepository(recovering: true);
      expect(auth.currentSession!.recovery, isTrue);

      await auth.updatePassword('secret123');

      expect(auth.currentSession, isNotNull);
      expect(auth.currentSession!.recovery, isFalse);
    });

    testWidgets('the login password can be revealed', (tester) async {
      final auth = MockAuthRepository(signedIn: false);
      await tester.pumpWidget(appHarness(auth: auth));
      await tester.pumpAndSettle();
      await openLogin(tester);

      final passwordField = find.byType(TextFormField).last;
      bool obscured() => tester
          .widget<EditableText>(
            find.descendant(
              of: passwordField,
              matching: find.byType(EditableText),
            ),
          )
          .obscureText;

      expect(obscured(), isTrue);
      expect(find.byTooltip('Mostrar contraseña'), findsOneWidget);

      await tester.tap(find.byTooltip('Mostrar contraseña'));
      await tester.pumpAndSettle();

      expect(obscured(), isFalse);
      expect(find.byTooltip('Ocultar contraseña'), findsOneWidget);
    });

    testWidgets('login offers the reset link and emails the address', (
      tester,
    ) async {
      final auth = MockAuthRepository(signedIn: false);
      await tester.pumpWidget(appHarness(auth: auth));
      await tester.pumpAndSettle();
      await openLogin(tester);

      await tester.tap(
        find.widgetWithText(TextButton, '¿Olvidaste tu contraseña?'),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ForgotPasswordScreen), findsOneWidget);
      expect(find.byType(AppBar), findsNothing); // auth screens, no bar

      await tester.enterText(find.byType(TextFormField), 'nico@demo.app');
      await tester.tap(find.widgetWithText(FilledButton, 'Enviar enlace'));
      await tester.pumpAndSettle();

      // Hedged confirmation (never leaks whether the account exists) and
      // back on login; the mock's outbox holds the address.
      expect(
        find.text(
          'Si existe una cuenta con ese email, te enviamos un enlace '
          'para restablecer la contraseña.',
        ),
        findsOneWidget,
      );
      expect(find.byType(ForgotPasswordScreen), findsNothing);
      expect(
        find.widgetWithText(FilledButton, 'Iniciar sesión'),
        findsOneWidget,
      );
      expect(auth.lastResetEmail, 'nico@demo.app');
    });

    testWidgets('a recovery session is held on the reset screen', (
      tester,
    ) async {
      final auth = MockAuthRepository(recovering: true);
      await tester.pumpWidget(appHarness(auth: auth));
      await tester.pumpAndSettle();

      // The router pins the recovery session here — a pushed page with no
      // bar and no nav capsule (leaving would only bounce back).
      expect(find.byType(ResetPasswordScreen), findsOneWidget);
      expect(find.byType(AppBar), findsNothing);
      expect(find.byType(NavigationBar), findsNothing);

      await tester.enterText(find.byType(TextFormField), 'claveNueva123');
      await tester.tap(find.widgetWithText(FilledButton, 'Guardar contraseña'));
      await tester.pumpAndSettle();

      // Password saved: the hold releases and the screen exits to Explore.
      expect(find.byType(ResetPasswordScreen), findsNothing);
      expect(find.text('Contraseña actualizada.'), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
    });
  });
}
