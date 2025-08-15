import 'package:flutter/services.dart';

class PersonInfo {
  final int id;
  final String? name;
  final String? company;
  final String? firstMeetTime;
  final String? firstMeetPlace;
  final String? events;

  PersonInfo({
    required this.id,
    this.name,
    this.company,
    this.firstMeetTime,
    this.firstMeetPlace,
    this.events,
  });

  factory PersonInfo.fromMap(Map<String, dynamic> map) {
    return PersonInfo(
      id: map['id'],
      name: map['name'],
      company: map['company'],
      firstMeetTime: map['firstMeetTime'],
      firstMeetPlace: map['firstMeetPlace'],
      events: map['events'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'company': company,
      'firstMeetTime': firstMeetTime,
      'firstMeetPlace': firstMeetPlace,
      'events': events,
    };
  }
}

class SocialDatabase {
  static final SocialDatabase _instance = SocialDatabase._internal();
  factory SocialDatabase() => _instance;
  SocialDatabase._internal();

  static const MethodChannel _channel = MethodChannel('com.example.social_db');

  Future<void> init() async {
    try {
      await _channel.invokeMethod('initDatabase');
    } on PlatformException catch (e) {
      throw Exception("Database initialization failed: ${e.message}");
    }
  }

  /// 查询声纹数据库
  Future<int?> queryVoice(List<double> voiceVector,
      {double threshold = 0.8}) async {
    try {
      final result = await _channel.invokeMethod<int>(
          'queryVoice', {'vector': voiceVector, 'threshold': threshold});
      return result;
    } on PlatformException catch (e) {
      throw Exception("queryVoice failed: ${e.message}");
    }
  }

  Future<List<double>?> getVoice(int id) async {
    try {
      final result = await _channel.invokeMethod('getVoice', {
        'id': id,
      });
      return result;
    } on PlatformException catch (e) {
      throw Exception("getVoice failed: ${e.message}");
    }
  }

  Future<void> deleteVoice(int id) async {
    try {
      final result = await _channel.invokeMethod('deleteVoice', {
        'id': id,
      });
      return result;
    } on PlatformException catch (e) {
      throw Exception("deleteVoice failed: ${e.message}");
    }
  }

  /// 查询人脸数据库
  Future<int?> queryFace(List<double> faceVector,
      {double threshold = 0.8}) async {
    try {
      final result = await _channel.invokeMethod<int>(
          'queryFace', {'vector': faceVector, 'threshold': threshold});
      return result;
    } on PlatformException catch (e) {
      throw Exception("queryFace failed: ${e.message}");
    }
  }

  Future<List<double>?> getFace(int id) async {
    try {
      final result = await _channel.invokeMethod('getFace', {
        'id': id,
      });
      return result;
    } on PlatformException catch (e) {
      throw Exception("getFace failed: ${e.message}");
    }
  }

  Future<void> deleteFace(int id) async {
    try {
      final result = await _channel.invokeMethod('deleteFace', {
        'id': id,
      });
      return result;
    } on PlatformException catch (e) {
      throw Exception("deleteFace failed: ${e.message}");
    }
  }

  /// 插入声纹向量
  Future<void> insertVoice(int id, List<double> voiceVector) async {
    try {
      await _channel.invokeMethod('insertVoice', {
        'id': id,
        'vector': voiceVector,
      });
    } on PlatformException catch (e) {
      throw Exception("insertVoice failed: ${e.message}");
    }
  }

  /// 插入人脸向量
  Future<void> insertFace(int id, List<double> faceVector) async {
    try {
      await _channel.invokeMethod('insertFace', {
        'id': id,
        'vector': faceVector,
      });
    } on PlatformException catch (e) {
      throw Exception("insertFace failed: ${e.message}");
    }
  }

  /// 查询人物信息
  Future<PersonInfo?> queryPerson(int id) async {
    try {
      final Map<dynamic, dynamic>? result =
          await _channel.invokeMethod('queryPerson', {'id': id});
      if (result == null) return null;
      return PersonInfo.fromMap(Map<String, dynamic>.from(result));
    } on PlatformException catch (e) {
      throw Exception("queryPerson failed: ${e.message}");
    }
  }

  /// 插入或更新人物信息
  Future<void> insertPerson(PersonInfo person) async {
    try {
      await _channel.invokeMethod('insertPerson', {'person': person.toMap()});
    } on PlatformException catch (e) {
      throw Exception("insertPerson failed: ${e.message}");
    }
  }

  /// 删除人物信息以及对应向量
  Future<void> deletePerson(int id) async {
    try {
      await _channel.invokeMethod('deletePerson', {'id': id});
    } on PlatformException catch (e) {
      throw Exception("deletePerson failed: ${e.message}");
    }
  }

  /// 申请新 ID
  Future<int> getNewId() async {
    try {
      final int result = await _channel.invokeMethod('getNewId');
      return result;
    } on PlatformException catch (e) {
      throw Exception("getNewId failed: ${e.message}");
    }
  }

  /// 获取所有人物信息
  Future<List<PersonInfo>> getAllPersons() async {
    try {
      final List<dynamic> result =
          await _channel.invokeMethod('getAllPersons');
      return result
          .map((e) => PersonInfo.fromMap(Map<String, dynamic>.from(e)))
          .toList();
    } on PlatformException catch (e) {
      throw Exception("getAllPersons failed: ${e.message}");
    }
  }
}
