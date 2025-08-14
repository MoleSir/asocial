package com.example.asocial

import android.content.ContentValues
import android.content.Context
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper
import kotlin.math.sqrt


class VoiceVectorDatabase(
    context: Context,
    private val tableName: String
) : SQLiteOpenHelper(context, "voice_vectors.sqlite", null, 1) {

    override fun onCreate(db: SQLiteDatabase) {
        // 只创建自己负责的向量表
        db.execSQL("""
            CREATE TABLE IF NOT EXISTS $tableName (
                id INTEGER PRIMARY KEY,
                vector BLOB NOT NULL
            )
        """.trimIndent())
    }

    override fun onUpgrade(db: SQLiteDatabase, oldVersion: Int, newVersion: Int) {
        // 简单处理：删除重建（生产环境可改为迁移）
        db.execSQL("DROP TABLE IF EXISTS $tableName")
        onCreate(db)
    }

    private val db get() = writableDatabase

    /** 插入或更新向量 */
    fun insert(id: Int, vector: DoubleArray) {
        val values = ContentValues().apply {
            put("id", id)
            put("vector", doubleArrayToBytes(vector))
        }
        db.insertWithOnConflict(tableName, null, values, SQLiteDatabase.CONFLICT_REPLACE)
    }

    /** 删除向量 */
    fun delete(id: Int) {
        db.delete(tableName, "id = ?", arrayOf(id.toString()))
    }

    /** 查询最接近的 ID */
    fun query(inputVector: DoubleArray, threshold: Double): Int? {
        val cursor = db.rawQuery("SELECT id, vector FROM $tableName", null)
        var bestId: Int? = null
        var bestScore = Double.NEGATIVE_INFINITY

        cursor.use {
            while (it.moveToNext()) {
                val id = it.getInt(0)
                val vec = bytesToDoubleArray(it.getBlob(1))
                val score = cosineSimilarity(inputVector, vec)
                if (score > bestScore) {
                    bestScore = score
                    bestId = id
                }
            }
        }

        return if (bestScore >= threshold) bestId else null
    }

    /** 根据 id 查询向量，如果不存在返回 null */
    fun getVector(id: Int): DoubleArray? {
        val cursor = db.rawQuery("SELECT vector FROM $tableName WHERE id = ?", arrayOf(id.toString()))
        cursor.use {
            if (it.moveToFirst()) {
                val bytes = it.getBlob(0)
                return bytesToDoubleArray(bytes)
            }
        }
        return null
    }

    /** 工具函数：DoubleArray <-> ByteArray */
    private fun doubleArrayToBytes(array: DoubleArray): ByteArray {
        val buffer = java.nio.ByteBuffer.allocate(array.size * 8)
            .order(java.nio.ByteOrder.LITTLE_ENDIAN)
        array.forEach { buffer.putDouble(it) }
        return buffer.array()
    }

    private fun bytesToDoubleArray(bytes: ByteArray): DoubleArray {
        val buffer = java.nio.ByteBuffer.wrap(bytes)
            .order(java.nio.ByteOrder.LITTLE_ENDIAN)
        return DoubleArray(bytes.size / 8) { buffer.getDouble() }
    }

    /** 余弦相似度 */
    private fun cosineSimilarity(a: DoubleArray, b: DoubleArray): Double {
        require(a.size == b.size) { "向量维度不匹配 ${a.size} != ${b.size}" }
        var dot = 0.0
        var normA = 0.0
        var normB = 0.0
        for (i in a.indices) {
            dot += a[i] * b[i]
            normA += a[i] * a[i]
            normB += b[i] * b[i]
        }
        return if (normA > 0 && normB > 0) dot / (sqrt(normA) * sqrt(normB)) else 0.0
    }
}
