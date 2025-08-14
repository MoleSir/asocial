
import 'package:asocial/modules/daatbase.dart';
import 'package:flutter/material.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final SocialDatabase _db = SocialDatabase();
  List<PersonInfo> _persons = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPersons();
  }

  Future<void> _loadPersons() async {
    await _db.init();
    final persons = await _db.getAllPersons();
    setState(() {
      _persons = persons;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_persons.isEmpty) {
      return const Center(child: Text("还没有保存任何人物信息"));
    }

    return ListView.builder(
      itemCount: _persons.length,
      itemBuilder: (context, index) {
        final p = _persons[index];
        return Card(
          child: ListTile(
            leading: Icon(
              p.hasFaceVector ? Icons.person : Icons.person_off,
              size: 40,
              color: p.hasFaceVector ? Colors.blue : Colors.grey,
            ),
            title: Text(p.name ?? "未知姓名"),
            subtitle: Text(p.company ?? "未知单位"),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => _showPersonDetail(context, p),
          ),
        );
      },
    );
  }

  void _showPersonDetail(BuildContext context, PersonInfo person) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(person.name ?? "未知姓名"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('单位: ${person.company ?? "未知"}'),
            Text('首次见面时间: ${person.firstMeetTime ?? "未知"}'),
            Text('首次见面地点: ${person.firstMeetPlace ?? "未知"}'),
            Text('事件: ${person.events ?? "无"}'),
            const SizedBox(height: 8),
            Text('有人脸数据: ${person.hasFaceVector ? "是" : "否"}'),
            Text('有声纹数据: ${person.hasVoiceVector ? "是" : "否"}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('关闭'),
          ),
          TextButton(
            onPressed: () async {
              await _db.deletePerson(person.id);
              Navigator.pop(context); // 关详情
              _loadPersons(); // 刷新列表
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }
}
