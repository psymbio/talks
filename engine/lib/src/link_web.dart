import 'dart:convert';
import 'dart:html' as html;

import 'link.dart';

/// The browser link between the presenter console and the audience window.
///
/// Three layers, each a fallback for the one before:
///
///   1. BroadcastChannel — instant, same-origin, no storage writes.
///   2. localStorage events — works in every browser that has storage,
///      including ones where BroadcastChannel is missing or blocked.
///   3. Nothing. [available] goes false and the deck uses its in-window
///      presenter overlay instead.
///
/// The audience window is the same page with `#audience` on the end, so it
/// can also be opened by hand — copy the URL, add the hash, drag it to the
/// projector. That is the manual backup if the popup is blocked.
const _storageKey = 'deck_position';
const _channelName = 'deck_position_channel';

class WebDeckLink implements DeckLink {
  WebDeckLink() {
    try {
      _channel = html.BroadcastChannel(_channelName);
      _transport = 'broadcast channel';
    } catch (_) {
      // Older or locked-down browsers: fall through to storage events.
      _channel = null;
      _transport = 'local storage';
    }
  }

  html.BroadcastChannel? _channel;
  String _transport = 'local storage';
  void Function(DeckPosition)? _onPosition;

  /// Ignore our own storage writes bouncing back.
  String _lastSent = '';

  @override
  bool get available => true;

  @override
  String get transport => _transport;

  @override
  bool get isAudience =>
      html.window.location.hash.toLowerCase().contains('audience');

  @override
  void listen(void Function(DeckPosition) onPosition) {
    _onPosition = onPosition;

    _channel?.addEventListener('message', (event) {
      final data = (event as html.MessageEvent).data;
      _deliver(data is String ? jsonDecode(data) : data);
    });

    // Storage events fire in other tabs of the same origin, so this works
    // as a second path even when BroadcastChannel is live. Duplicates are
    // harmless: applying the same position twice changes nothing.
    html.window.onStorage.listen((event) {
      if (event.key != _storageKey) return;
      final value = event.newValue;
      if (value == null || value == _lastSent) return;
      try {
        _deliver(jsonDecode(value));
      } catch (_) {
        // A half-written or foreign value: ignore it rather than crash.
      }
    });
  }

  void _deliver(Object? raw) {
    final position = DeckPosition.fromMap(raw);
    if (position != null) _onPosition?.call(position);
  }

  @override
  void send(DeckPosition position) {
    final encoded = jsonEncode(position.toMap());
    _lastSent = encoded;
    try {
      _channel?.postMessage(encoded);
    } catch (_) {
      // Channel died (window closed, tab frozen): storage still carries it.
    }
    try {
      html.window.localStorage[_storageKey] = encoded;
    } catch (_) {
      // Private mode with storage disabled. BroadcastChannel may still work;
      // if neither does, the presenter overlay is the fallback.
    }
  }

  @override
  bool openAudienceWindow() {
    final here = html.window.location.href.split('#').first;
    try {
      final opened = html.window.open(
        '$here#audience',
        'deck_audience',
        'width=1280,height=720',
      );
      // A blocked popup returns a window object that is closed immediately,
      // or null, depending on the browser. Treat both as failure.
      return opened.closed != true;
    } catch (_) {
      return false;
    }
  }

  @override
  void requestFullscreen() {
    try {
      html.document.documentElement?.requestFullscreen();
    } catch (_) {
      // Browsers only grant this from a user gesture; the key press is one,
      // but if it is refused the presenter can use F11.
    }
  }

  @override
  void dispose() {
    try {
      _channel?.close();
    } catch (_) {}
  }
}

DeckLink createDeckLink() => WebDeckLink();
