
import 'package:asocial/data/notifiers.dart';
import 'package:asocial/modules/daatbase.dart';
import 'package:asocial/modules/face.dart';
import 'package:asocial/modules/voice.dart';
import 'package:asocial/views/widgets/recorder.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ImagePicker _picker = ImagePicker();
  final FaceRecognizer _faceRecognizer = FaceRecognizer();
  final VoiceRecognizer _voiceRecognizer = VoiceRecognizer();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: peoplesNotifier,
      builder: (_, List<Person> people, __) {
        if (people.isEmpty) {
          return const Center(child: Text("还没有保存任何人物信息"));
        }

        return ListView.builder(
          itemCount: people.length,
          itemBuilder: (context, index) {
            final p = people[index];
            return Card(
              child: ListTile(
                leading: const Icon(Icons.person, size: 40, color: Colors.grey),
                title: Text(p.info.name ?? "未知姓名"),
                subtitle: Text(p.info.company ?? "未知单位"),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (p.faceVector == null)
                      IconButton(
                        icon: const Icon(Icons.camera_alt),
                        onPressed: () => _addOrUpdateFace(p),
                      ),
                    if (p.voiceVector == null)
                      IconButton(
                        icon: const Icon(Icons.mic),
                        onPressed: () => _addOrUpdateVoice(p),
                      ),
                    const Icon(Icons.arrow_forward_ios, size: 16),
                  ],
                ),
                onTap: () => _showPersonDetail(p),
              ),
            );
          },
        );
      },
    );
  }

  void _showPersonDetail(Person person) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(person.info.name ?? "未知姓名"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('单位: ${person.info.company ?? "未知"}'),
            Text('首次见面时间: ${person.info.firstMeetTime ?? "未知"}'),
            Text('首次见面地点: ${person.info.firstMeetPlace ?? "未知"}'),
            Text('事件: ${person.info.events ?? "无"}'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('关闭')),
          TextButton(
            onPressed: () => _editPerson(person),
            child: const Text('编辑'),
          ),
          TextButton(
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('确认删除？'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('取消')),
                    TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('删除')),
                  ],
                ),
              );
              if (confirm == true) {
                await peoplesNotifier.deletePerson(person.info.id);
                if (mounted) Navigator.pop(context);
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }

  Future<void> _editPerson(Person person) async {
    final info = await _showPersonInfoDialog(person.info);
    if (info != null) {
      await peoplesNotifier.insertPerson(info, voiceVector: person.voiceVector, faceVector: person.faceVector);
      if (mounted) Navigator.pop(context);
    }
  }

  Future<void> _addOrUpdateFace(Person person) async {
    ImageSource? source;
    await showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.camera_alt),
                title: Text('拍照'),
                onTap: () { 
                  source = ImageSource.camera; 
                  Navigator.pop(context);
                }
              ),
              ListTile(
                leading: Icon(Icons.photo_library),
                title: Text('从相册选择'),
                onTap: () { 
                  source = ImageSource.gallery; 
                  Navigator.pop(context);
                }
              ),
            ],
          ),
        );
      },
    );  

    if (source == null) {
      return;
    }

    final XFile? picture = await _picker.pickImage(source: source!);

    if (picture == null) {
      return;
    }

    final faces = await _faceRecognizer.processImage(picture);
    if (faces.isEmpty) {
      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text("提示"),
          content: Text("未检测到人脸，请确保照片中有人脸。"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text("确定"),
            ),
          ],
        ),
      );
    } else if (faces.length > 1) {
      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text("提示"),
          content: Text("检测到多个人脸，请确保照片中只有一张人脸。"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text("确定"),
            ),
          ],
        ),
      );
    } else {
      assert(person.voiceVector != null);

      if (!mounted) return;
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text("确认保存"),
          content: Text("已获取到人脸特征向量，是否确定保存？"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("取消"),
            ),
            ElevatedButton(
              onPressed: () async {
                await peoplesNotifier.insertPerson(
                  person.info,
                  faceVector: faces[0].embedding,
                  voiceVector: person.voiceVector,
                );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("人脸特征已更新")),
                  );
                  Navigator.pop(context);
                }
              },
              child: Text("确定"),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _addOrUpdateVoice(Person person) async {
    final recorderService = AudioRecorderService();
    await recorderService.init();

    bool isRecording = false;
    List<double>? voiceVector;

    recorderService.onRecordingComplete = (pcmData) {
      voiceVector = _voiceRecognizer.processPCMs(pcmData);
    };

    if (!mounted) return;
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("录制声纹"),
              content: Text(isRecording ? "录音中..." : "点击开始录音"),
              actions: [
                TextButton(
                  onPressed: () async {
                    if (!isRecording) {
                      await recorderService.startRecording();
                      setDialogState(() => isRecording = true);
                    } else {
                      await recorderService.stopRecording();
                      setDialogState(() => isRecording = false);
                      Navigator.pop(context);
                    }
                  },
                  child: Text(isRecording ? "停止录音" : "开始录音"),
                ),
                if (!isRecording)
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text("取消"),
                  ),
              ],
            );
          },
        );
      },
    );

    await recorderService.dispose();

    if (voiceVector != null) {
      assert(person.faceVector != null);

      if (!mounted) return;
      final bool? confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text("确认保存"),
          content: Text("已获取到声纹特征向量，是否确定保存？"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text("取消"),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text("确定"),
            ),
          ],
        ),
      );

      if (confirm == true) {
        await peoplesNotifier.insertPerson(person.info, voiceVector: voiceVector, faceVector: person.faceVector);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("声纹已更新")),
        );
      }
    }
  }

  Future<PersonInfo?> _showPersonInfoDialog(PersonInfo oldInfo) {
    final nameController = TextEditingController(text: oldInfo.name ?? '');
    final companyController = TextEditingController(text: oldInfo.company ?? '');
    final placeController = TextEditingController(text: oldInfo.firstMeetPlace ?? '');
    final eventsController = TextEditingController(text: oldInfo.events ?? '');

    return showDialog<PersonInfo>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("编辑人物信息"),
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
              Navigator.pop(
                context,
                PersonInfo(
                  id: oldInfo.id,
                  name: nameController.text,
                  company: companyController.text,
                  firstMeetTime: firstMeetTime,
                  firstMeetPlace: placeController.text,
                  events: eventsController.text,
                ),
              );
            },
            child: const Text("保存"),
          ),
        ],
      ),
    );
  }
}
