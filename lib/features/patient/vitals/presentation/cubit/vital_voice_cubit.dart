import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/features/patient/vitals/presentation/cubit/vital_voice_state.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart';

class VitalVoiceCubit extends Cubit<VitalVoiceState> {
  final SpeechToText _speech = SpeechToText();
  final TextEditingController textController = TextEditingController();
  bool _available = false;
  String? _localeId;
  String _committedText = '';
  String _currentSegment = '';

  VitalVoiceCubit() : super(const VitalVoiceState());

  String _join(String a, String b) {
    final left = a.trim(), right = b.trim();
    if (left.isEmpty) return right;
    if (right.isEmpty) return left;
    return '$left $right';
  }

  bool _isContinuation(String prev, String next) {
    final p = prev.trim().toLowerCase();
    final n = next.trim().toLowerCase();
    if (p.isEmpty || n.isEmpty) return true;
    if (n.startsWith(p) || p.startsWith(n)) return true;
    final pWords = p.split(RegExp(r'\s+'));
    final nWords = n.split(RegExp(r'\s+'));
    return pWords.isNotEmpty && nWords.isNotEmpty && pWords.first == nWords.first;
  }

  void _setText(String value) {
    textController.text = value;
    textController.selection = TextSelection.collapsed(offset: value.length);
  }

  void _commitCurrentSegment() {
    if (_currentSegment.trim().isEmpty) return;
    _committedText = _join(_committedText, _currentSegment);
    _currentSegment = '';
    _setText(_committedText);
  }

  Future<void> initAndListen() async {
    if (!await _ensureMicPermission()) {
      emit(const VitalVoiceState(initFailed: true));
      return;
    }
    try {
      final ok = await _speech.initialize(
        onStatus: (status) {
          final active = status == 'listening';
          if (!active && state.isListening) _commitCurrentSegment();
          emit(VitalVoiceState(isListening: active, initFailed: state.initFailed));
        },
        onError: (_) {
          _commitCurrentSegment();
          emit(const VitalVoiceState(isListening: false, initFailed: true));
        },
      );
      if (ok) _localeId = (await _speech.systemLocale())?.localeId;
      _available = ok;
      emit(VitalVoiceState(isListening: state.isListening, initFailed: !ok));
      if (ok) await startListening();
    } catch (_) {
      emit(const VitalVoiceState(initFailed: true));
    }
  }

  Future<bool> _ensureMicPermission() async {
    if (kIsWeb) return true;
    try {
      var status = await Permission.microphone.status;
      if (!status.isGranted) status = await Permission.microphone.request();
      return status.isGranted;
    } catch (_) {
      return true;
    }
  }

  Future<void> startListening() async {
    if (!_available) return;
    _committedText = textController.text.trim();
    _currentSegment = '';
    emit(const VitalVoiceState(isListening: true, initFailed: false));
    await _speech.listen(
      listenOptions: SpeechListenOptions(localeId: _localeId, partialResults: true, cancelOnError: false, listenMode: ListenMode.dictation, listenFor: const Duration(seconds: 45), pauseFor: const Duration(seconds: 6)),
      onResult: (res) {
        final spoken = res.recognizedWords.trim();
        if (spoken.isEmpty) return;
        if (_currentSegment.isNotEmpty && !_isContinuation(_currentSegment, spoken)) {
          _committedText = _join(_committedText, _currentSegment);
        }
        _currentSegment = spoken;
        _setText(_join(_committedText, _currentSegment));
        if (res.finalResult) _commitCurrentSegment();
      },
    );
  }

  Future<void> toggleListening() async {
    if (state.isListening) {
      await _speech.stop();
      _commitCurrentSegment();
      emit(const VitalVoiceState(isListening: false));
      return;
    }
    _available ? await startListening() : await initAndListen();
  }

  @override
  Future<void> close() {
    _speech.stop();
    textController.dispose();
    return super.close();
  }
}
