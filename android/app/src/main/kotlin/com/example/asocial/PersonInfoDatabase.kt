package com.example.asocial

import android.content.ContentValues
import android.content.Context
import android.database.Cursor
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper

class PersonInfoDatabase(
    context: Context,
) : SQLiteOpenHelper(context, "person_info.sqlite", null, 1) {

    override fun onCreate(db: SQLiteDatabase) {
        db.execSQL("""
            CREATE TABLE IF NOT EXISTS person_info (
                id INTEGER PRIMARY KEY,
                name TEXT,
                company TEXT,
                first_meet_time TEXT,
                first_meet_place TEXT,
                events TEXT
            )
        """.trimIndent())
    }

    override fun onUpgrade(db: SQLiteDatabase, oldVersion: Int, newVersion: Int) {
        db.execSQL("DROP TABLE IF EXISTS person_info")
        onCreate(db)
    }

    private val db get() = writableDatabase

    /** 插入或更新人物信息 */
    fun insert(person: PersonInfo) {
        val values = ContentValues().apply {
            put("id", person.id)
            put("name", person.name)
            put("company", person.company)
            put("first_meet_time", person.firstMeetTime)
            put("first_meet_place", person.firstMeetPlace)
            put("events", person.events)
        }
        db.insertWithOnConflict("person_info", null, values, SQLiteDatabase.CONFLICT_REPLACE)
    }

    /** 查询人物信息 */
    fun query(id: Int): PersonInfo? {
        val cursor: Cursor = db.rawQuery("SELECT * FROM person_info WHERE id = ?", arrayOf(id.toString()))
        cursor.use {
            if (it.moveToFirst()) return cursorToPerson(it)
        }
        return null
    }

    /** 删除人物信息 */
    fun delete(id: Int) {
        db.delete("person_info", "id = ?", arrayOf(id.toString()))
    }

    /** 获取所有人物信息 */
    fun getAll(): List<PersonInfo> {
        val cursor = db.rawQuery("SELECT * FROM person_info", null)
        val result = mutableListOf<PersonInfo>()
        cursor.use {
            while (it.moveToNext()) result.add(cursorToPerson(it))
        }
        return result
    }

    /** 申请新 ID（最小未使用整数） */
    fun getNewId(): Int {
        val usedIds = mutableSetOf<Int>()
        val cursor = db.rawQuery("SELECT id FROM person_info", null)
        cursor.use { while (it.moveToNext()) usedIds.add(it.getInt(0)) }

        var newId = 1
        while (usedIds.contains(newId)) newId++
        return newId
    }

    private fun cursorToPerson(cursor: Cursor): PersonInfo {
        return PersonInfo(
            id = cursor.getInt(cursor.getColumnIndexOrThrow("id")),
            name = cursor.getString(cursor.getColumnIndexOrThrow("name")),
            company = cursor.getString(cursor.getColumnIndexOrThrow("company")),
            firstMeetTime = cursor.getString(cursor.getColumnIndexOrThrow("first_meet_time")),
            firstMeetPlace = cursor.getString(cursor.getColumnIndexOrThrow("first_meet_place")),
            events = cursor.getString(cursor.getColumnIndexOrThrow("events")),
        )
    }
}
