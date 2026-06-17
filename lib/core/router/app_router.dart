import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/auth/auth_screen.dart';
import '../../features/auth/otp_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/listing_detail/listing_detail_screen.dart';
import '../../features/booking/booking_flow_screen.dart';
import '../../features/booking/booking_confirm_screen.dart';
import '../../features/booking/booking_success_screen.dart';
import '../../features/my_bookings/my_bookings_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/host_onboarding/host_onboarding_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/auth',
        builder: (context, state) => const AuthScreen(),
      ),
      GoRoute(
        path: '/auth/otp',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return OtpScreen(
            phone: extra['phone'] as String,
            verificationId: extra['verificationId'] as String,
          );
        },
      ),
      ShellRoute(
        builder: (context, state, child) =>
            HomeShell(location: state.uri.toString(), child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/bookings',
            builder: (context, state) => const MyBookingsScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/listing/:id',
        builder: (context, state) => ListingDetailScreen(
          terraceId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/booking/flow',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return BookingFlowScreen(params: extra);
        },
      ),
      GoRoute(
        path: '/booking/confirm',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return BookingConfirmScreen(params: extra);
        },
      ),
      GoRoute(
        path: '/booking/success',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return BookingSuccessScreen(params: extra);
        },
      ),
      GoRoute(
        path: '/host/onboarding',
        builder: (context, state) => const HostOnboardingScreen(),
      ),
    ],
  );
});

class HomeShell extends StatelessWidget {
  final Widget child;
  final String location;

  const HomeShell({super.key, required this.child, required this.location});

  int get _selectedIndex {
    if (location.startsWith('/bookings')) return 1;
    if (location.startsWith('/profile')) return 2;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
          color: Colors.white,
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (i) {
            if (i == 0) context.go('/home');
            if (i == 1) context.go('/bookings');
            if (i == 2) context.go('/profile');
          },
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFF10B981),
          unselectedItemColor: const Color(0xFF6B7280),
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.explore_outlined),
              activeIcon: Icon(Icons.explore),
              label: 'Explore',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_outlined),
              activeIcon: Icon(Icons.calendar_today),
              label: 'Bookings',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
