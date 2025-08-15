package com.example.asocial

import android.content.ContentValues
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {

    private lateinit var faceDb: FaceVectorDatabase
    private lateinit var voiceDb: VoiceVectorDatabase
    private lateinit var personDb: PersonInfoDatabase

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.example.social_db")
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "initDatabase" -> {
                            initDatabase()
                            result.success(null)
                        }
                        "queryVoice" -> {
                            val vector = (call.argument<List<Double>>("vector")!!).toDoubleArray()
                            val threshold = call.argument<Double>("threshold") ?: 0.8
                            val id = voiceDb.query(vector, threshold)
                            result.success(id)
                        }
                        "getVoice" -> {
                            val id = call.argument<Int>("id")!!
                            val vector = voiceDb.getVector(id)
                            result.success(vector)
                        }
                        "deleteVoice" -> {
                            val id = call.argument<Int>("id")!!
                            voiceDb.delete(id)
                            result.success(null)
                        }
                        "queryFace" -> {
                            val vector = (call.argument<List<Double>>("vector")!!).toDoubleArray()
                            val threshold = call.argument<Double>("threshold") ?: 0.8
                            val id = faceDb.query(vector, threshold)
                            result.success(id)
                        }
                        "getFace" -> {
                            val id = call.argument<Int>("id")!!
                            val vector = faceDb.getVector(id)
                            result.success(vector)
                        }
                        "deleteFace" -> {
                            val id = call.argument<Int>("id")!!
                            faceDb.delete(id)
                            result.success(null)
                        }
                        "insertVoice" -> {
                            val id = call.argument<Int>("id")!!
                            val vector = (call.argument<List<Double>>("vector")!!).toDoubleArray()
                            voiceDb.insert(id, vector)
                            result.success(null)
                        }
                        "insertFace" -> {
                            val id = call.argument<Int>("id")!!
                            val vector = (call.argument<List<Double>>("vector")!!).toDoubleArray()
                            faceDb.insert(id, vector)
                            result.success(null)
                        }
                        "queryPerson" -> {
                            val id = call.argument<Int>("id")!!
                            val person = personDb.query(id)
                            if (person == null) result.success(null)
                            else result.success(person.toMap())
                        }
                        "insertPerson" -> {
                            val map = call.argument<Map<String, Any>>("person")!!
                            val person = PersonInfo.fromMap(map)
                            personDb.insert(person)
                            result.success(null)
                        }
                        "deletePerson" -> {
                            val id = call.argument<Int>("id")!!
                            personDb.delete(id)
                            faceDb.delete(id)
                            voiceDb.delete(id)
                            result.success(null)
                        }
                        "getNewId" -> {
                            val newId = personDb.getNewId()
                            result.success(newId)
                        }
                        "getAllPersons" -> {
                            val all = personDb.getAll()
                            result.success(all.map { it.toMap() })
                        }
                        else -> result.notImplemented()
                    }
                } catch (e: Exception) {
                    result.error("DB_ERROR", e.message, null)
                }
            }
    }

    private fun initDatabase() {
        // 初始化数据库对象
        faceDb = FaceVectorDatabase(this, "face_vectors")
        voiceDb = VoiceVectorDatabase(this, "voice_vectors")
        personDb = PersonInfoDatabase(this)

        // 强制触发表创建
        faceDb.writableDatabase
        voiceDb.writableDatabase
        personDb.writableDatabase
    }
}