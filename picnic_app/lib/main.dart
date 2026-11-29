// ignore_for_file: unused_import

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_branch_sdk/flutter_branch_sdk.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_phoenix/flutter_phoenix.dart';
import 'package:picnic_app/app.dart';
import 'package:picnic_app/firebase_options.dart';
import 'package:picnic_lib/core/config/environment.dart';
import 'package:picnic_lib/core/utils/app_initializer.dart';
import 'package:picnic_lib/core/utils/logger.dart';
import 'package:picnic_lib/core/utils/logging_observer.dart';

import 'package:picnic_lib/supabase_options.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:universal_platform/universal_platform.dart';
import 'package:intl/intl.dart';
import 'package:picnic_lib/core/constatns/constants.dart';
import 'package:picnic_lib/l10n.dart';
import 'package:picnic_lib/core/utils/shorebird_utils.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';
import 'package:picnic_lib/core/utils/main_initializer.dart';

void main() async {
  const environment = String.fromEnvironment('ENVIRONMENT');
  if (environment != 'local' && environment != 'dev' && environment != 'prod') {
    throw StateError('ENVIRONMENT dart-define is required (local, dev, or prod)');
  }

  // MainInitializer를 사용하여 앱 초기화
  await MainInitializer.initializeApp(
    picnicBlueCheckEnabled: true,
    environment: environment, // 동적 환경값 사용
    firebaseOptions: DefaultFirebaseOptions.currentPlatform,
    appBuilder: () => Phoenix(
      child: const App(),
    ),
  );
}
