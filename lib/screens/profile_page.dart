import 'package:flutter/material.dart';

import '../data/selection_store.dart';
import '../data/theme_store.dart';
import '../data/user_store.dart';
import '../models/app_user.dart';
import '../models/dataset.dart';
import '../models/event_selection.dart';
import '../theme/app_theme.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_dialog.dart';
import '../widgets/common.dart';
import '../widgets/segmented_selector.dart';
import 'login_page.dart';

part 'profile_page_state.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}
