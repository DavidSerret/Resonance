import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../data/collision_loader.dart';
import '../data/notebook_store.dart';
import '../models/collision.dart';
import '../theme/app_theme.dart';
import '../widgets/app_icons.dart';
import '../widgets/common.dart';
import 'collisions_page.dart';
import 'histogram_page.dart';
import 'home_page.dart';
import 'notebook_page.dart';
import 'profile_page.dart';

part 'main_page_state.dart';

/// Holds the four tabs and the bottom bar. The collisions are loaded here
/// once and shared with the tabs.
class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}
