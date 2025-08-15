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

  Future<int?> queryVoice(List<double> voiceVector, {double threshold = 0.8}) async {
    return await _db.queryVoice(voiceVector, threshold: threshold);
  }

  Future<int?> queryFace(List<double> faceVector, {double threshold = 1.0}) async {
    return await _db.queryFace(faceVector, threshold: threshold);
  }
  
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
    value = [...value, Person(info: info, faceVector: faceVector, voiceVector: voiceVector)];
  }

  Future<void> updatePerson(PersonInfo info) async {
    await _db.insertPerson(info);
    value = value.map((p) => p.info.id == info.id ? Person(info: info, faceVector: p.faceVector, voiceVector: p.voiceVector) : p).toList();
  }

  Future<void> deletePerson(int id) async {
    await _db.deletePerson(id);
    await _db.deleteFace(id);
    await _db.deleteVoice(id);
    value = value.where((p) => p.info.id != id).toList();
  }

  Future<void> updateFace(int id, List<double> faceVector) async {
    await _db.insertFace(id, faceVector);
    value = value.map((p) => p.info.id == id ? Person(info: p.info, faceVector: faceVector, voiceVector: p.voiceVector) : p).toList();
  }

  Future<void> updateVoice(int id, List<double> voiceVector) async {
    await _db.insertVoice(id, voiceVector);
    value = value.map((p) => p.info.id == id ? Person(info: p.info, faceVector: p.faceVector, voiceVector: voiceVector) : p).toList();
  }

  PersonInfo? getPersonInfo(int id) {
    return value.firstWhere((p) => p.info.id == id, orElse: () => Person(info: PersonInfo(id: id), faceVector: null, voiceVector: null)).info;
  }
}
