import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'controllers/transaction_controller.dart';
import 'core/theme/app_theme.dart';
import 'data/datasources/hive_service.dart';
import 'services/notification_service.dart';
import 'services/sms_service.dart';
import 'views/screens/animated_splash_screen.dart';

const _smsBgChannel = MethodChannel('com.azazelyash.flowfi/sms_background');

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.init();
  await NotificationService.init();
  await NotificationService.scheduleDailyReminder();

  // Listen for handleSms calls from the native SmsReceiver BroadcastReceiver.
  // This runs in the background Dart isolate spun up by SmsReceiver.kt.
  _smsBgChannel.setMethodCallHandler((call) async {
    if (call.method == 'handleSms') {
      final args = call.arguments as Map<Object?, Object?>;
      final body = args['body'] as String? ?? '';
      final tsMillis = args['timestamp'] as int? ?? DateTime.now().millisecondsSinceEpoch;
      await handleBackgroundIncomingSms(body, DateTime.fromMillisecondsSinceEpoch(tsMillis));
    }
  });

  runApp(
    ProviderScope(
      child: const FlowfiApp(),
    ),
  );
}



class FlowfiApp extends ConsumerStatefulWidget {
  const FlowfiApp({super.key});

  @override
  ConsumerState<FlowfiApp> createState() => _FlowfiAppState();
}

class _FlowfiAppState extends ConsumerState<FlowfiApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      NotificationService.scheduleDailyReminder();
      // Refresh transactions so that any Hive writes that happened while
      // the app was backgrounded (e.g. from background SMS processing)
      // are immediately reflected in Riverpod state + home screen widget.
      ref
          .read(transactionControllerProvider.notifier)
          .refreshTransactions();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          title: 'Flowfi',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('en', ''),
          ],
          home: child,
        );
      },
      child: const AnimatedSplashScreen(),
    );
  }
}

