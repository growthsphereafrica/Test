import 'package:flutter/material.dart';
import '../../layout/responsive_layout.dart';
import '../../layout/mobile_shell.dart';
import '../../layout/desktop_shell.dart';

class AppShell extends StatelessWidget {
  final int initialTab;

  const AppShell({super.key, this.initialTab = 0});

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobile: MobileShell(initialIndex: initialTab),
      tablet: DesktopShell(initialIndex: initialTab),
      desktop: DesktopShell(initialIndex: initialTab),
    );
  }
}
