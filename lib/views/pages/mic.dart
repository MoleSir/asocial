import 'dart:async';
import 'dart:typed_data';
import 'package:asocial/modules/daatbase.dart';
import 'package:asocial/modules/voice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:asocial/data/notifiers.dart';

class MicPage extends StatefulWidget {
  const MicPage({super.key});
  
  @override
  State<MicPage> createState() => _MicPageState();
}

class _MicPageState extends State<MicPage> {
  final FlutterSoundRecorder _recorder = FlutterSoundRecorder();
  bool _recorderInitialized = false;

  final List<double> _pcmData = [];
  StreamSubscription? _audioStreamSubscription;

  final VoiceRecognizer _recognizer = VoiceRecognizer();

  @override
  void initState() {
    super.initState();
    _initRecorder();
  }

  Future<void> _initRecorder() async {
    final status = await Permission.microphone.request();
    if (status != PermissionStatus.granted) {
      throw Exception('Microphone permission not granted');
    }

    await _recorder.openRecorder();
    _recorderInitialized = true;
    setState(() {});
  }

  void _processPCMData(Uint8List data) {
    final byteData = ByteData.sublistView(data);
    for (int i = 0; i < data.length; i += 2) {
      final sample = byteData.getInt16(i, Endian.little);
      _pcmData.add(sample / 32768.0);
    }
  }

  Future<void> _startRecording() async {
    if (!_recorderInitialized) return;

    _pcmData.clear();

    final audioStreamController = StreamController<Uint8List>();
    _audioStreamSubscription = audioStreamController.stream.listen((pcmBytes) {
      _processPCMData(pcmBytes);
    });

    await _recorder.startRecorder(
      toStream: audioStreamController.sink,
      codec: Codec.pcm16,
      sampleRate: 16000,
      numChannels: 1,
    );

    setState(() {});
  }

  Future<void> _stopRecording() async {
    if (!_recorderInitialized) return;

    await _recorder.stopRecorder();
    await _audioStreamSubscription?.cancel();
    _audioStreamSubscription = null;
    _runModelInference();
    setState(() {});
  }

  void _runModelInference() async {
    final voiceVector = _recognizer.processPCMs(_pcmData);

    var id = await peoplesNotifier.queryVoice(voiceVector);
    if (id != null) {
      final person = peoplesNotifier.getPerson(id);
      assert(person != null);
      final info = person!.info;
      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("已识别人物"),
          content: Text(
              "姓名: ${info.name ?? "未知"}\n单位: ${info.company ?? ""}\n首次见面时间: ${info.firstMeetTime ?? ""}"),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("关闭")),
          ],
        ),
      );        
    } else {
      if (!mounted) return;
      final action = await showDialog<String>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("未识别人物"),
          content: const Text("此声纹未在数据库中找到，是否新建条目？"),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, "cancel"), child: const Text("取消")),
            TextButton(onPressed: () => Navigator.pop(context, "new"), child: const Text("新建")),
          ],
        ),
      );

      if (action == "new") {
        final newId = await peoplesNotifier.getNewId();
        final info = await _showInputPersonDialog(newId);
        if (info != null) {
          await peoplesNotifier.insertPerson(info, voiceVector: voiceVector);
          if (!mounted) return;
          ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text("已创建新人物")));
        }
      }
    }
  } 

  // 输入人物信息对话框
  Future<PersonInfo?> _showInputPersonDialog(int id) async {
    final nameController = TextEditingController();
    final companyController = TextEditingController();
    final placeController = TextEditingController();
    final eventsController = TextEditingController();

    return showDialog<PersonInfo>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("输入人物信息"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: "姓名")),
              TextField(controller: companyController, decoration: const InputDecoration(labelText: "单位")),
              TextField(controller: placeController, decoration: const InputDecoration(labelText: "首次见面地点")),
              TextField(controller: eventsController, decoration: const InputDecoration(labelText: "相关事件")),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, null), child: const Text("取消")),
          TextButton(
            onPressed: () {
              final now = DateTime.now();
              final firstMeetTime = 
                    "${now.year.toString().padLeft(4, '0')}/"
                    "${now.month.toString().padLeft(2, '0')}/"
                    "${now.day.toString().padLeft(2, '0')}";
              final info = PersonInfo(
                id: id,
                name: nameController.text,
                company: companyController.text,
                firstMeetTime: firstMeetTime,
                firstMeetPlace: placeController.text,
                events: eventsController.text,
              );
              Navigator.pop(context, info);
            },
            child: const Text("保存"),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _audioStreamSubscription?.cancel();
    _recorder.closeRecorder();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isRecording = _recorder.isRecording;
    return Center(
      child: GestureDetector(
        onTapDown: (_) => _startRecording(),
        onTapUp: (_) => _stopRecording(),
        onTapCancel: () => _stopRecording(),
        child: Container(
          width: 140,
          height: 140,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isRecording ? Colors.redAccent : Colors.deepPurple,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: isRecording ? Colors.redAccent.withValues(alpha: 0.6) : Colors.deepPurple.withValues(alpha: 0.6),
                blurRadius: 12,
                spreadRadius: 3,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Text(
            isRecording ? '录音中...' : '按住录音',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}