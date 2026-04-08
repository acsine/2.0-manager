import 'package:get/get.dart';
import '../modules/splash/splash_view.dart';
import '../modules/auth/login_view.dart';
import '../modules/auth/register_view.dart';
import '../modules/auth/pending_validation_view.dart';
import '../modules/dashboard/home_view.dart';
import '../modules/membres/membres_list_view.dart';
import '../modules/finances/finances_view.dart';
import '../modules/presences/presences_view.dart';
import '../modules/draft/draft_view.dart';
import '../modules/matchs/matchs_view.dart';
import '../modules/stats/stats_view.dart';
import '../modules/classements/classements_view.dart';
import '../modules/chat/chat_view.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(name: AppRoutes.SPLASH, page: () => const SplashView()),
    GetPage(name: AppRoutes.LOGIN, page: () => const LoginView()),
    GetPage(name: AppRoutes.REGISTER, page: () => const RegisterView()),
    GetPage(
      name: AppRoutes.PENDING_VALIDATION,
      page: () => const PendingValidationView(),
    ),
    GetPage(name: AppRoutes.HOME, page: () => const HomeView()),
    GetPage(name: AppRoutes.MEMBRES_LIST, page: () => const MembresListView()),
    GetPage(name: AppRoutes.FINANCES, page: () => const FinancesView()),
    GetPage(name: AppRoutes.PRESENCES, page: () => const PresencesView()),
    GetPage(name: AppRoutes.DRAFT, page: () => const DraftView()),
    GetPage(name: AppRoutes.MATCHS, page: () => const MatchsView()),
    GetPage(name: AppRoutes.STATS, page: () => const StatsView()),
    GetPage(name: AppRoutes.CLASSEMENTS, page: () => const ClassementsView()),
    GetPage(name: AppRoutes.CHAT, page: () => const ChatView()),
  ];
}
