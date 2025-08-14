
import 'package:asocial/data/notifiers.dart';
import 'package:flutter/material.dart';

// class ProfilePage extends StatelessWidget { const ProfilePage({super.key}); @override Widget build(BuildContext context) { return Center( child: Text("Profile"), ); } }

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  Widget build(BuildContext context) {
    if (peoplesNotifier.value.isEmpty) {
      return const Center(child: Text("还没有保存任何人物信息"));
    }

    return ListView.builder(
      itemCount: peoplesNotifier.value.length,
      itemBuilder: (context, index) {
        final p = peoplesNotifier.value[index];
        return Card(
          child: ListTile(
            leading: Icon(
              Icons.person,
              size: 40,
              color: Colors.grey,
            ),
            title: Text(p.info.name ?? "未知姓名"),
            subtitle: Text(p.info.company ?? "未知单位"),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => _showPersonDetail(context, p),
          ),
        );
      },
    );
  }

  void _showPersonDetail(BuildContext context, Person person) {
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
            const SizedBox(height: 8),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('关闭'),
          ),
          TextButton(
            onPressed: () {},
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }
}
