/// Playback repeat modes supported by Pulse.
enum PulseRepeatMode {
  off,
  all,
  one;

  PulseRepeatMode get next {
    switch (this) {
      case PulseRepeatMode.off:
        return PulseRepeatMode.all;
      case PulseRepeatMode.all:
        return PulseRepeatMode.one;
      case PulseRepeatMode.one:
        return PulseRepeatMode.off;
    }
  }

  String get label {
    switch (this) {
      case PulseRepeatMode.off:
        return 'Repeat off';
      case PulseRepeatMode.all:
        return 'Repeat all';
      case PulseRepeatMode.one:
        return 'Repeat one';
    }
  }
}
