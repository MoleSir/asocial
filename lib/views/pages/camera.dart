
import 'package:asocial/modules/daatbase.dart';
import 'package:asocial/modules/face.dart';
import 'package:asocial/views/widgets/camera_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart' as gfd;

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  late FaceRecognizer _faceRecognizer;
  final SocialDatabase _db = SocialDatabase();

  @override
  void initState() {
    super.initState();
    _initRecognizer();
  }

  Future<void> _initRecognizer() async {
    _faceRecognizer = FaceRecognizer();
    await _faceRecognizer.init();
    await _db.init();
  }

  @override
  Widget build(BuildContext context) {
    return CameraView(customPaint: null, onImage: processImage);
  }

  void processImage(img.Image image, gfd.InputImage inputImage) async {
    final List<FaceEmbedding> faces =
        await _faceRecognizer.processImage(image, inputImage);

    // 查询所有人脸的数据库记录
    final List<_FaceItem> faceItems = [];
    for (var face in faces) {
      final id = await _db.queryFace(face.embedding);
      PersonInfo? info;
      if (id != null) {
        info = await _db.queryPerson(id);
      }
      faceItems.add(_FaceItem(face: face, person: info));
    }

    if (!mounted) return;

    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text('识别结果'),
            content: SizedBox(
              width: double.maxFinite,
              height: 400,
              child: ListView.builder(
                itemCount: faceItems.length,
                itemBuilder: (context, index) {
                  final item = faceItems[index];
                  return Card(
                    child: ListTile(
                      leading: Image.memory(
                        Uint8List.fromList(img.encodeJpg(item.face.face)),
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                      ),
                      title: item.person != null
                          ? Text(item.person!.name ?? "未知姓名")
                          : const Text("未记录"),
                      subtitle: item.person != null
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('单位: ${item.person!.company ?? "未知"}'),
                                Text(
                                    '首次见面: ${item.person!.firstMeetTime ?? "未知"}'),
                                Text(
                                    '地点: ${item.person!.firstMeetPlace ?? "未知"}'),
                              ],
                            )
                          : const Text("点击添加记录"),
                      trailing: item.person != null
                          ? const Icon(Icons.check, color: Colors.green)
                          : ElevatedButton(
                              onPressed: () async {
                                await _showAddPersonDialog(item.face);
                                final id = await _db
                                    .queryFace(item.face.embedding); // 再查一次
                                if (id != null) {
                                  item.person = await _db.queryPerson(id);
                                  setStateDialog(() {}); // 刷新当前弹窗UI
                                }
                              },
                              child: const Text('添加'),
                            ),
                    ),
                  );
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('关闭'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showAddPersonDialog(FaceEmbedding face) async {
    String? name;
    String? company;
    String? firstMeetTime;
    String? firstMeetPlace;
    String? events;

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('新增人物'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.memory(
                Uint8List.fromList(img.encodeJpg(face.face)),
                width: 100,
                height: 100,
              ),
              TextField(
                decoration: const InputDecoration(labelText: '姓名'),
                onChanged: (v) => name = v,
              ),
              TextField(
                decoration: const InputDecoration(labelText: '单位'),
                onChanged: (v) => company = v,
              ),
              TextField(
                decoration: const InputDecoration(labelText: '首次见面时间'),
                onChanged: (v) => firstMeetTime = v,
              ),
              TextField(
                decoration: const InputDecoration(labelText: '首次见面地点'),
                onChanged: (v) => firstMeetPlace = v,
              ),
              TextField(
                decoration: const InputDecoration(labelText: '事件'),
                onChanged: (v) => events = v,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newId = await _db.getNewId();
              await _db.insertPerson(PersonInfo(
                id: newId,
                name: name,
                company: company,
                firstMeetTime: firstMeetTime,
                firstMeetPlace: firstMeetPlace,
                events: events,
                hasFaceVector: true,
                hasVoiceVector: false,
              ));
              await _db.insertFace(newId, face.embedding);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }
}

class _FaceItem {
  final FaceEmbedding face;
  PersonInfo? person;

  _FaceItem({required this.face, this.person});
}
