import 'package:asocial/modules/daatbase.dart';
import 'package:flutter/material.dart';

ValueNotifier<int> selectedPageNotifier = ValueNotifier(0);
ValueNotifier<bool> isDarkNotifier = ValueNotifier(true);
PeoplesNotifier peoplesNotifier = PeoplesNotifier();

class Person {
  PersonInfo info;
  List<double>? faceVector;
  List<double>? voiceVector;

  Person({required this.info, this.faceVector, this.voiceVector});
}

class PeoplesNotifier extends ValueNotifier<List<Person>> {
  final SocialDatabase _db = SocialDatabase();

  PeoplesNotifier() : super([]);

  Future<void> init() async {
    await _db.init();
    await _loadAllPersons();
  }

  Future<void> _loadAllPersons() async {
    final infos = await _db.getAllPersons();
    final persons = <Person>[];
    for (var info in infos) {
      final face = await _db.getFace(info.id);
      final voice = await _db.getVoice(info.id);
      persons.add(Person(info: info, faceVector: face, voiceVector: voice));
    }
    value = persons;
  }

  /// 查询声纹数据库
  Future<int?> queryVoice(List<double> voiceVector, {double threshold = 0.8}) async {
    return await _db.queryVoice(voiceVector, threshold: threshold);
  }

  /// 查询人脸数据库
  Future<int?> queryFace(List<double> faceVector, {double threshold = 1.0}) async {
    return await _db.queryFace(faceVector, threshold: threshold);
  }
  
  /// 申请新 ID
  Future<int> getNewId() async {
    return await _db.getNewId();
  }

  Future<void> insertPerson(PersonInfo info, {List<double>? faceVector, List<double>? voiceVector}) async {
    await _db.insertPerson(info);
    if (faceVector != null) {
      await _db.insertFace(info.id, faceVector);
    }
    if (voiceVector != null) {
      await _db.insertVoice(info.id, voiceVector);
    }

    // 确认在数据库添加后，再加入 value
    final person = Person(info: info, faceVector: faceVector, voiceVector: voiceVector);
    value.add(person);
  }

  PersonInfo? getPersonInto(int id) {
    for (Person person in value) {
      if (person.info.id == id) {
        return person.info;
      }
    }
    return null;
  }
}