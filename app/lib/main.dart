import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';

import 'l10n/sprache.dart';
import 'ui/screens/onboarding_screen.dart';
import 'ui/screens/start_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  HydratedBloc.storage = await HydratedStorage.build(
    storageDirectory:
        kIsWeb
            ? HydratedStorageDirectory.web
            : HydratedStorageDirectory(
              (await getApplicationDocumentsDirectory()).path,
            ),
  );
  ladeGewaehlteSprache();
  runApp(const BtcgApp());
}

class BtcgApp extends StatelessWidget {
  const BtcgApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale?>(
      valueListenable: gewaehlteSprache,
      builder:
          (context, sprache, _) => MaterialApp(
            locale: sprache,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            onGenerateTitle: (context) => context.l10n.appTitel,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
            ),
            // Die Einführung nur beim allerersten Start — danach über „?"
            // auf dem Startbildschirm.
            home: einfuehrungGesehen()
                ? const StartScreen()
                : Builder(
                    builder: (context) => OnboardingScreen(
                      onFertig: () {
                        merkeEinfuehrungGesehen();
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => const StartScreen(),
                          ),
                        );
                      },
                    ),
                  ),
          ),
    );
  }
}

const String _einfuehrungSchluessel = 'EinfuehrungGesehen';

bool einfuehrungGesehen() =>
    HydratedBloc.storage.read(_einfuehrungSchluessel) == true;

Future<void> merkeEinfuehrungGesehen() =>
    HydratedBloc.storage.write(_einfuehrungSchluessel, true);
