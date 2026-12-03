import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

class _StringsCubit extends Cubit<int> {
  _StringsCubit(this.strings) : super(0);

  final AppLocalizations strings;
}

void main() {
  testWidgets(
    'a lazy BlocProvider can hand localizations to its cubit without throwing',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              final strings = AppLocalizations.of(context);
              return BlocProvider<_StringsCubit>(
                create: (_) => _StringsCubit(strings),
                child: BlocListener<_StringsCubit, int>(
                  listener: (_, __) {},
                  child: const SizedBox(),
                ),
              );
            },
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    },
  );
}
