import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/auth/domain/session_destination.dart';
import '../../features/auth/presentation/auth_page_transition.dart';
import '../../features/auth/presentation/auth_shell.dart';
import '../../features/auth/presentation/background/auth_background_spec.dart';
import '../../features/auth/presentation/screens/choose_username_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/recover_screen.dart';
import '../../features/auth/presentation/screens/recover_sent_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/welcome_screen.dart';
import '../../features/balances/presentation/attachment_viewer_screen.dart';
import '../../features/balances/presentation/balances_metrics.dart';
import '../../features/balances/presentation/balances_screen.dart';
import '../../features/balances/presentation/person/person_balance_screen.dart';
import '../../features/contacts/domain/contact_party.dart';
import '../../features/contacts/presentation/contacts_screen.dart';
import '../../features/events/presentation/detail/event_detail_screen.dart';
import '../../features/events/presentation/events_metrics.dart';
import '../../features/events/presentation/events_screen.dart';
import '../../features/events/presentation/form/event_form_screen.dart';
import '../../features/events/presentation/form/section_form_screen.dart';
import '../../features/events/presentation/photos/event_photos_viewer.dart';
import '../../features/groups/presentation/group_detail_screen.dart';
import '../../features/groups/presentation/groups_screen.dart';
import '../../features/home/presentation/home_metrics.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/home/presentation/home_shell.dart';
import '../../features/home/presentation/menu/avatar_menu_screen.dart';
import '../../features/onboarding/presentation/walkthrough_screen.dart';
import '../../features/outings/presentation/detail/outing_detail_screen.dart';
import '../../features/outings/presentation/form/outing_form_screen.dart';
import '../../features/outings/presentation/outings_metrics.dart';
import '../../features/outings/presentation/outings_screen.dart';
import '../../features/outings/presentation/photos/outing_photos_viewer.dart';
import '../../features/payment_accounts/presentation/form/edit_payment_account_screen.dart';
import '../../features/payment_accounts/presentation/form/payment_account_form_screen.dart';
import '../../features/payment_accounts/presentation/payment_accounts_screen.dart';
import '../../features/profile/presentation/complete_profile_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../theme/app_tokens.dart';

part 'app_router.g.dart';

/// Route paths of the app.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String walkthrough = '/walkthrough';

  // Tabs of the signed-in shell.
  static const String home = '/home';
  static const String events = '/events';
  static const String balances = '/balances';

  /// Balance with one person; `?group=` is a group id or `all`.
  static const String personBalance = '/balances/person/:uid';
  static const String groupQuery = 'group';

  /// Opens the detail of this movement id once the balance loads (from a
  /// notification); with [rejectQuery] = `1`, straight to rejecting it.
  static const String movementQuery = 'movement';
  static const String rejectQuery = 'reject';

  /// Full-screen image of a movement (the arguments go in `extra`).
  static const String attachment = '/attachment';
  static const String profile = '/profile';

  // Pages over the shell (no bottom bar).
  static const String menu = '/menu';
  static const String accounts = '/accounts';
  static const String newAccount = '/accounts/new';
  static const String editAccount = '/accounts/:accountId/edit';
  static const String groups = '/groups';

  /// The catalog of people without an account.
  static const String contacts = '/contacts';

  /// Balance with one of them (outside `/contacts`, so pushing it from
  /// "Saldos" does not stack the catalog).
  static const String contactBalance = '/contact/:contactId';
  static const String groupDetail = '/groups/:groupId';

  /// Form of a new event.
  static const String newEvent = '/events/new';

  /// Detail of an event; `?group=` is its group id.
  static const String eventDetail = '/events/:eventId';
  static const String editEvent = '/events/:eventId/edit';
  static const String eventPhotos = '/events/:eventId/photos';
  static const String newSection = '/events/:eventId/sections/new';
  static const String editSection = '/events/:eventId/sections/:sectionId/edit';

  /// The outings of the active group.
  static const String outings = '/outings';
  static const String newOuting = '/outings/new';

  /// Detail of an outing; `?group=` is its group id.
  static const String outingDetail = '/outings/:outingId';
  static const String editOuting = '/outings/:outingId/edit';
  static const String outingPhotos = '/outings/:outingId/photos';
  static const String indexQuery = 'index';

  // Auth (nested so the back stack follows the auth flow).
  static const String welcome = '/auth';
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String recover = '/auth/login/recover';
  static const String recoverSent = '/auth/login/recover/sent';
  static const String chooseUsername = '/auth/username';

  /// Optional profile data after signing up. Outside `/auth`, so back never
  /// returns to the sign-in screens.
  static const String completeProfile = '/profile/complete';

  /// Form to edit the payment account [accountId].
  static String editAccountFor(String accountId) => '$accounts/$accountId/edit';

  /// Balance with [uid] in [scopeParam] (a group id or `all`), optionally
  /// opening the movement [movementId] (see [movementQuery]).
  static String personBalanceFor(
    String uid,
    String scopeParam, {
    String? movementId,
    bool reject = false,
  }) => Uri(
    path: '$balances/person/$uid',
    queryParameters: {
      groupQuery: scopeParam,
      movementQuery: ?movementId,
      if (movementId != null && reject) rejectQuery: '1',
    },
  ).toString();

  /// Balance with the contact [contactId].
  static String contactBalanceFor(String contactId) => '/contact/$contactId';

  /// Detail of the outing [outingId] of [groupId].
  static String outingDetailFor(String groupId, String outingId) => Uri(
    path: '$outings/$outingId',
    queryParameters: {groupQuery: groupId},
  ).toString();

  /// Form to edit the outing [outingId] of [groupId].
  static String editOutingFor(String groupId, String outingId) => Uri(
    path: '$outings/$outingId/edit',
    queryParameters: {groupQuery: groupId},
  ).toString();

  /// The photos of the outing [outingId] of [groupId], from [index].
  static String outingPhotosFor(
    String groupId,
    String outingId, {
    int index = 0,
  }) => Uri(
    path: '$outings/$outingId/photos',
    queryParameters: {groupQuery: groupId, indexQuery: '$index'},
  ).toString();

  /// Detail of the event [eventId] of [groupId].
  static String eventDetailFor(String groupId, String eventId) => Uri(
    path: '$events/$eventId',
    queryParameters: {groupQuery: groupId},
  ).toString();

  /// Form to edit the event [eventId] of [groupId].
  static String editEventFor(String groupId, String eventId) => Uri(
    path: '$events/$eventId/edit',
    queryParameters: {groupQuery: groupId},
  ).toString();

  /// The photos of the event [eventId] of [groupId], from [index].
  static String eventPhotosFor(
    String groupId,
    String eventId, {
    int index = 0,
  }) => Uri(
    path: '$events/$eventId/photos',
    queryParameters: {groupQuery: groupId, indexQuery: '$index'},
  ).toString();

  /// Form of a new section of the event [eventId] of [groupId].
  static String newSectionFor(String groupId, String eventId) => Uri(
    path: '$events/$eventId/sections/new',
    queryParameters: {groupQuery: groupId},
  ).toString();

  /// Form to edit the section [sectionId] of the event [eventId].
  static String editSectionFor(
    String groupId,
    String eventId,
    String sectionId,
  ) => Uri(
    path: '$events/$eventId/sections/$sectionId/edit',
    queryParameters: {groupQuery: groupId},
  ).toString();

  /// Detail of the group [groupId].
  static String groupDetailFor(String groupId) => '$groups/$groupId';

  /// Route of a signed-in user's [SessionDestination].
  static String forSession(SessionDestination destination) =>
      switch (destination) {
        SessionDestination.home => home,
        SessionDestination.chooseNickname => chooseUsername,
        SessionDestination.completeProfile => completeProfile,
      };
}

/// Navigator of the whole app; pages over the shell are pushed here.
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      homeShellRoute(),
      ...overShellRoutes(),
      GoRoute(
        path: AppRoutes.walkthrough,
        pageBuilder: (context, state) => _fadePage(
          context: context,
          state: state,
          child: const WalkthroughScreen(),
        ),
      ),
      authShellRoute(),
    ],
  );
}

/// Auth screens (and "Completa tu perfil") over one shared animated
/// background. Sub-routes are nested so `go` builds the back stack of the
/// flow (e.g. sent → recover → login → welcome). Public so tests can mount
/// the flow without the splash.
ShellRoute authShellRoute() {
  return ShellRoute(
    pageBuilder: (context, state, child) => _fadePage(
      context: context,
      state: state,
      child: AuthShell(
        variant: state.uri.path == AppRoutes.welcome
            ? AuthBackgroundVariant.welcome
            : AuthBackgroundVariant.form,
        child: child,
      ),
    ),
    routes: [
      GoRoute(
        path: AppRoutes.welcome,
        pageBuilder: (context, state) => authPage(
          context: context,
          state: state,
          child: const WelcomeScreen(),
        ),
        routes: [
          GoRoute(
            path: _child(AppRoutes.register, of: AppRoutes.welcome),
            pageBuilder: (context, state) => authPage(
              context: context,
              state: state,
              child: const RegisterScreen(),
            ),
          ),
          GoRoute(
            path: _child(AppRoutes.login, of: AppRoutes.welcome),
            pageBuilder: (context, state) => authPage(
              context: context,
              state: state,
              child: const LoginScreen(),
            ),
            routes: [
              GoRoute(
                path: _child(AppRoutes.recover, of: AppRoutes.login),
                pageBuilder: (context, state) => authPage(
                  context: context,
                  state: state,
                  child: const RecoverScreen(),
                ),
                routes: [
                  GoRoute(
                    path: _child(AppRoutes.recoverSent, of: AppRoutes.recover),
                    pageBuilder: (context, state) => authPage(
                      context: context,
                      state: state,
                      child: RecoverSentScreen(
                        email: state.extra is String
                            ? state.extra! as String
                            : '',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: _child(AppRoutes.chooseUsername, of: AppRoutes.welcome),
            pageBuilder: (context, state) => authPage(
              context: context,
              state: state,
              child: const ChooseUsernameScreen(),
            ),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.completeProfile,
        pageBuilder: (context, state) => authPage(
          context: context,
          state: state,
          child: const CompleteProfileScreen(),
        ),
      ),
    ],
  );
}

/// The signed-in shell: Inicio, Eventos, Saldos and Perfil, each keeping
/// its state, over the bottom bar. Public so tests can mount it.
StatefulShellRoute homeShellRoute() {
  return StatefulShellRoute.indexedStack(
    pageBuilder: (context, state, navigationShell) => _fadePage(
      context: context,
      state: state,
      child: HomeShell(navigationShell: navigationShell),
    ),
    branches: [
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) => const HomeScreen(),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.events,
            builder: (context, state) => const EventsScreen(),
            routes: [
              GoRoute(
                path: _child(AppRoutes.newEvent, of: AppRoutes.events),
                parentNavigatorKey: rootNavigatorKey,
                pageBuilder: (context, state) => MaterialPage<void>(
                  key: state.pageKey,
                  fullscreenDialog: true,
                  child: EventFormScreen(
                    groupId: state.uri.queryParameters[AppRoutes.groupQuery],
                  ),
                ),
              ),
              // After `new`, so "new" is not taken for an id.
              GoRoute(
                path: _child(AppRoutes.eventDetail, of: AppRoutes.events),
                parentNavigatorKey: rootNavigatorKey,
                pageBuilder: (context, state) => _eventPage(context, state),
                routes: [
                  GoRoute(
                    path: _child(
                      AppRoutes.eventPhotos,
                      of: AppRoutes.eventDetail,
                    ),
                    parentNavigatorKey: rootNavigatorKey,
                    pageBuilder: (context, state) {
                      final duration = MediaQuery.disableAnimationsOf(context)
                          ? EventsMetrics.reducedFade
                          : EventsMetrics.heroFlight;
                      return CustomTransitionPage<void>(
                        key: state.pageKey,
                        transitionDuration: duration,
                        reverseTransitionDuration: duration,
                        child: EventPhotosViewer(
                          groupId:
                              state.uri.queryParameters[AppRoutes.groupQuery] ??
                              '',
                          eventId: state.pathParameters['eventId']!,
                          initialIndex:
                              int.tryParse(
                                state.uri.queryParameters[AppRoutes
                                        .indexQuery] ??
                                    '',
                              ) ??
                              0,
                        ),
                        transitionsBuilder: (context, animation, _, child) =>
                            FadeTransition(opacity: animation, child: child),
                      );
                    },
                  ),
                  GoRoute(
                    path: _child(
                      AppRoutes.editEvent,
                      of: AppRoutes.eventDetail,
                    ),
                    parentNavigatorKey: rootNavigatorKey,
                    pageBuilder: (context, state) => MaterialPage<void>(
                      key: state.pageKey,
                      fullscreenDialog: true,
                      child: EventFormScreen(
                        groupId:
                            state.uri.queryParameters[AppRoutes.groupQuery],
                        eventId: state.pathParameters['eventId'],
                      ),
                    ),
                  ),
                  // Before `:sectionId`, so "new" is not taken for an id.
                  GoRoute(
                    path: _child(
                      AppRoutes.newSection,
                      of: AppRoutes.eventDetail,
                    ),
                    parentNavigatorKey: rootNavigatorKey,
                    pageBuilder: (context, state) => MaterialPage<void>(
                      key: state.pageKey,
                      fullscreenDialog: true,
                      child: SectionFormScreen(
                        groupId:
                            state.uri.queryParameters[AppRoutes.groupQuery] ??
                            '',
                        eventId: state.pathParameters['eventId']!,
                      ),
                    ),
                  ),
                  GoRoute(
                    path: _child(
                      AppRoutes.editSection,
                      of: AppRoutes.eventDetail,
                    ),
                    parentNavigatorKey: rootNavigatorKey,
                    pageBuilder: (context, state) => MaterialPage<void>(
                      key: state.pageKey,
                      fullscreenDialog: true,
                      child: SectionFormScreen(
                        groupId:
                            state.uri.queryParameters[AppRoutes.groupQuery] ??
                            '',
                        eventId: state.pathParameters['eventId']!,
                        sectionId: state.pathParameters['sectionId'],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.balances,
            builder: (context, state) => const BalancesScreen(),
            routes: [
              GoRoute(
                path: _child(AppRoutes.personBalance, of: AppRoutes.balances),
                parentNavigatorKey: rootNavigatorKey,
                pageBuilder: (context, state) => _personPage(context, state),
              ),
            ],
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.profile,
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
    ],
  );
}

/// Pages that cover the shell: the avatar menu and the screens of future
/// modules. Public so tests can mount them.
List<RouteBase> overShellRoutes() => [
  GoRoute(
    path: AppRoutes.menu,
    parentNavigatorKey: rootNavigatorKey,
    pageBuilder: (context, state) => _menuPage(context, state),
  ),
  GoRoute(
    path: AppRoutes.accounts,
    parentNavigatorKey: rootNavigatorKey,
    builder: (context, state) => const PaymentAccountsScreen(),
    routes: [
      GoRoute(
        path: _child(AppRoutes.newAccount, of: AppRoutes.accounts),
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => MaterialPage<void>(
          key: state.pageKey,
          fullscreenDialog: true,
          child: const PaymentAccountFormScreen(),
        ),
      ),
      GoRoute(
        path: _child(AppRoutes.editAccount, of: AppRoutes.accounts),
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => MaterialPage<void>(
          key: state.pageKey,
          fullscreenDialog: true,
          child: EditPaymentAccountScreen(
            accountId: state.pathParameters['accountId']!,
          ),
        ),
      ),
    ],
  ),
  GoRoute(
    path: AppRoutes.groups,
    parentNavigatorKey: rootNavigatorKey,
    builder: (context, state) => const GroupsScreen(),
    routes: [
      GoRoute(
        path: _child(AppRoutes.groupDetail, of: AppRoutes.groups),
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) =>
            GroupDetailScreen(groupId: state.pathParameters['groupId']!),
      ),
    ],
  ),
  GoRoute(
    path: AppRoutes.outings,
    parentNavigatorKey: rootNavigatorKey,
    builder: (context, state) => const OutingsScreen(),
    routes: [
      // Before `:outingId`, so "new" is not taken for an id.
      GoRoute(
        path: _child(AppRoutes.newOuting, of: AppRoutes.outings),
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => MaterialPage<void>(
          key: state.pageKey,
          fullscreenDialog: true,
          child: OutingFormScreen(
            groupId: state.uri.queryParameters[AppRoutes.groupQuery],
          ),
        ),
      ),
      GoRoute(
        path: _child(AppRoutes.outingDetail, of: AppRoutes.outings),
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => _outingPage(context, state),
        routes: [
          GoRoute(
            path: _child(AppRoutes.outingPhotos, of: AppRoutes.outingDetail),
            parentNavigatorKey: rootNavigatorKey,
            pageBuilder: (context, state) {
              final duration = MediaQuery.disableAnimationsOf(context)
                  ? OutingsMetrics.reducedFade
                  : OutingsMetrics.heroFlight;
              return CustomTransitionPage<void>(
                key: state.pageKey,
                transitionDuration: duration,
                reverseTransitionDuration: duration,
                child: OutingPhotosViewer(
                  groupId:
                      state.uri.queryParameters[AppRoutes.groupQuery] ?? '',
                  outingId: state.pathParameters['outingId']!,
                  initialIndex:
                      int.tryParse(
                        state.uri.queryParameters[AppRoutes.indexQuery] ?? '',
                      ) ??
                      0,
                ),
                transitionsBuilder: (context, animation, _, child) =>
                    FadeTransition(opacity: animation, child: child),
              );
            },
          ),
          GoRoute(
            path: _child(AppRoutes.editOuting, of: AppRoutes.outingDetail),
            parentNavigatorKey: rootNavigatorKey,
            pageBuilder: (context, state) => MaterialPage<void>(
              key: state.pageKey,
              fullscreenDialog: true,
              child: OutingFormScreen(
                groupId: state.uri.queryParameters[AppRoutes.groupQuery],
                outingId: state.pathParameters['outingId'],
              ),
            ),
          ),
        ],
      ),
    ],
  ),
  GoRoute(
    path: AppRoutes.contacts,
    parentNavigatorKey: rootNavigatorKey,
    builder: (context, state) => const ContactsScreen(),
  ),
  GoRoute(
    path: AppRoutes.contactBalance,
    parentNavigatorKey: rootNavigatorKey,
    pageBuilder: (context, state) => _personPage(
      context,
      state,
      uid: ContactParty.idOf(state.pathParameters['contactId']!),
    ),
  ),
  GoRoute(
    path: AppRoutes.attachment,
    parentNavigatorKey: rootNavigatorKey,
    pageBuilder: (context, state) {
      final args = state.extra;
      return CustomTransitionPage<void>(
        key: state.pageKey,
        opaque: false,
        transitionDuration: BalancesMetrics.heroFlight,
        reverseTransitionDuration: BalancesMetrics.heroFlight,
        child: AttachmentViewerScreen(
          args: args is AttachmentViewerArgs ? args : null,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
      );
    },
  ),
];

/// The avatar menu: 450 ms, during which the avatar flies as a Hero and the
/// page fades in. With `MediaQuery.disableAnimations`, a 150 ms fade.
CustomTransitionPage<void> _menuPage(
  BuildContext context,
  GoRouterState state,
) {
  final reduceMotion = MediaQuery.disableAnimationsOf(context);
  final duration = reduceMotion
      ? HomeMetrics.reducedMotionFade
      : HomeMetrics.menuTransition;
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: const AvatarMenuScreen(),
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.fastOutSlowIn,
          ),
          child: child,
        ),
  );
}

/// The detail of an outing: a fade of 350 ms while the cover flies as a
/// Hero from its card. With `MediaQuery.disableAnimations`, 150 ms. A
/// missing `?group=` means the active group.
CustomTransitionPage<void> _outingPage(
  BuildContext context,
  GoRouterState state,
) {
  final duration = MediaQuery.disableAnimationsOf(context)
      ? OutingsMetrics.reducedFade
      : OutingsMetrics.heroFlight;
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    child: OutingDetailScreen(
      groupId: state.uri.queryParameters[AppRoutes.groupQuery] ?? '',
      outingId: state.pathParameters['outingId']!,
    ),
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.fastOutSlowIn,
          ),
          child: child,
        ),
  );
}

/// The detail of an event: a fade of 350 ms while the cover flies as a Hero
/// from its card. With `MediaQuery.disableAnimations`, 150 ms. A missing
/// `?group=` means the active group.
CustomTransitionPage<void> _eventPage(
  BuildContext context,
  GoRouterState state,
) {
  final duration = MediaQuery.disableAnimationsOf(context)
      ? EventsMetrics.reducedFade
      : EventsMetrics.heroFlight;
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    child: EventDetailScreen(
      groupId: state.uri.queryParameters[AppRoutes.groupQuery] ?? '',
      eventId: state.pathParameters['eventId']!,
    ),
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.fastOutSlowIn,
          ),
          child: child,
        ),
  );
}

/// The balance with a person (or with the contact [uid]): a fade of 350 ms
/// while the avatar flies as a Hero from the list row. With
/// `MediaQuery.disableAnimations`, 150 ms.
CustomTransitionPage<void> _personPage(
  BuildContext context,
  GoRouterState state, {
  String? uid,
}) {
  final duration = MediaQuery.disableAnimationsOf(context)
      ? BalancesMetrics.reducedFade
      : BalancesMetrics.heroFlight;
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    child: PersonBalanceScreen(
      uid: uid ?? state.pathParameters['uid']!,
      scopeParam: state.uri.queryParameters[AppRoutes.groupQuery],
      movementId: state.uri.queryParameters[AppRoutes.movementQuery],
      openReject: state.uri.queryParameters[AppRoutes.rejectQuery] == '1',
    ),
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.fastOutSlowIn,
          ),
          child: child,
        ),
  );
}

/// Relative path of a nested route: `_child('/a/b', of: '/a')` → `b`.
String _child(String path, {required String of}) {
  assert(path.startsWith('$of/'), '$path is not under $of');
  return path.substring(of.length + 1);
}

/// Cross-fade transition that honors `MediaQuery.disableAnimations`.
CustomTransitionPage<void> _fadePage({
  required BuildContext context,
  required GoRouterState state,
  required Widget child,
}) {
  final duration = MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : context.tokens.motionMedium;
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}
