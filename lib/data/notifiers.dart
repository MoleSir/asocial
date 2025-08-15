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

  Future<int?> queryVoice(List<double> voiceVector) async {
    return await _db.queryVoice(voiceVector);
  }

  Future<int?> queryFace(List<double> faceVector) async {
    return await _db.queryFace(faceVector);
  }
  
  Future<int> getNewId() async {
    return await _db.getNewId();
  }

  Future<void> insertPerson(PersonInfo info, {List<double>? faceVector, List<double>? voiceVector}) async {
    // Update database
    await _db.insertPerson(info);
    assert(!(faceVector == null && voiceVector == null));
    if (faceVector != null) {
      await _db.insertFace(info.id, faceVector);
    } else {
      await _db.deleteFace(info.id);
    }
    if (voiceVector != null) {
      await _db.insertVoice(info.id, voiceVector);
    } else {
      await _db.deleteVoice(info.id);
    }
    
    // Update value
    for (Person p in value) {
      // 已经存在，修改数据
      if (p.info.id == info.id) {
        p.info = info;
        p.faceVector = faceVector;
        p.voiceVector = voiceVector;
        notifyListeners();
        return;
      }
    }

    // 不存在，插入新的 id
    value.add(Person(info: info, faceVector: faceVector, voiceVector: voiceVector));
    notifyListeners();
  }

  Future<void> deletePerson(int id) async {
    await _db.deletePerson(id);
    await _db.deleteFace(id);
    await _db.deleteVoice(id);
    value.removeWhere((p) => p.info.id == id);
    notifyListeners();
  }

  Person? getPerson(int id) {
    return value.firstWhere((p) => p.info.id == id, orElse: () => Person(info: PersonInfo(id: id), faceVector: null, voiceVector: null));
  }
}
