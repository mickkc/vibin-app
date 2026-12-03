import 'dart:async';

class WebsocketAwaiter {
  final _controller = StreamController<dynamic>.broadcast();

  void onMessage(dynamic data) {
    _controller.add(data);
  }

  void onError(Object e, StackTrace st) {
    _controller.add({
      "error": e,
      "stackTrace": st
    });
  }

  void onDone() {
    _controller.add("Done.");
  }

  Future<dynamic> nextMessage({Duration timeout = const Duration(seconds: 5)}) {
    final completer = Completer<dynamic>();
    final sub = _controller.stream.listen(completer.complete);

    return completer.future.timeout(timeout, onTimeout: () {
      sub.cancel();
      throw TimeoutException('No message received in ${timeout.inSeconds}s');
    }).whenComplete(sub.cancel);
  }
}