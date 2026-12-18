import 'package:flutter_inappwebview_forge/flutter_inappwebview_forge.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainlog_app/core/data/controllers/trainlog_web_controller.dart';

/// A web view that takes the scripts and answers nothing: the page calls
/// back (or not) through [TrainlogWebPageController.onSaveTripDone].
class _SilentWebView implements InAppWebViewController {
  int scripts = 0;

  @override
  Future<dynamic> evaluateJavascript({
    required String source,
    ContentWorld? contentWorld,
  }) async {
    scripts++;
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  const short = Duration(milliseconds: 20);

  test('a submit that timed out does not block the next one', () async {
    final web = _SilentWebView();
    final controller = TrainlogWebPageController()
      ..attach(web)
      ..markReady();

    final first = await controller.submitTrip(timeout: short);
    expect(first.ok, isFalse);
    expect(first.error, 'Submit timeout');

    // The page answers this time.
    final second = controller.submitTrip(timeout: const Duration(seconds: 5));
    await Future<void>.delayed(Duration.zero);
    controller.onSaveTripDone(true, {'newTrip': null});
    final result = await second;
    expect(result.ok, isTrue);
    expect(result.error, isNull);
    expect(web.scripts, 2);
  });

  test('a submit still running refuses a second one', () async {
    final controller = TrainlogWebPageController()
      ..attach(_SilentWebView())
      ..markReady();

    final first = controller.submitTrip(timeout: const Duration(seconds: 5));
    await Future<void>.delayed(Duration.zero);
    final second = await controller.submitTrip(timeout: short);
    expect(second.error, 'Submit already in progress');

    controller.onSaveTripDone(true, null);
    expect((await first).ok, isTrue);
  });
}
