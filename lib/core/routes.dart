// FixMyStreet — Routes configuration
// ponytail: named route navigation with route guards

import 'package:flutter/material.dart';
import 'package:fixmycity/views/home_view.dart';
import 'package:fixmycity/views/map_view.dart';
import 'package:fixmycity/views/report_issue_view.dart';
import 'package:fixmycity/views/issue_detail_view.dart';
import 'package:fixmycity/views/officer_dashboard_view.dart';
import 'package:fixmycity/views/profile_view.dart';
import 'package:fixmycity/views/my_reports_view.dart';

class Routes {
  static const String home = '/';
  static const String map = '/map';
  static const String reportIssue = '/report-issue';
  static const String issueDetail = '/issue-detail';
  static const String officerDashboard = '/officer-dashboard';
  static const String profile = '/profile';
  static const String myReports = '/my-reports';
}

class RouteGenerator {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.home:
        return MaterialPageRoute(builder: (_) => const HomeView());

      case Routes.map:
        return MaterialPageRoute(builder: (_) => const MapView());

      case Routes.reportIssue:
        return MaterialPageRoute(builder: (_) => const ReportIssueView());

      case Routes.issueDetail:
        final ticketId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => IssueDetailView(ticketId: ticketId),
        );

      case Routes.officerDashboard:
        return MaterialPageRoute(builder: (_) => const OfficerDashboardView());

      case Routes.profile:
        return MaterialPageRoute(builder: (_) => const ProfileView());

      case Routes.myReports:
        return MaterialPageRoute(builder: (_) => const MyReportsView());

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}
