package com.example.asocial

data class PersonInfo(
    val id: Int,
    val name: String?,
    val company: String?,
    val firstMeetTime: String?,
    val firstMeetPlace: String?,
    val events: String?,
    val hasFaceVector: Boolean = false,
    val hasVoiceVector: Boolean = false
) {
    // Map -> PersonInfo
    companion object {
        fun fromMap(map: Map<String, Any?>): PersonInfo {
            return PersonInfo(
                id = map["id"] as Int,
                name = map["name"] as? String,
                company = map["company"] as? String,
                firstMeetTime = map["firstMeetTime"] as? String,
                firstMeetPlace = map["firstMeetPlace"] as? String,
                events = map["events"] as? String,
                hasFaceVector = map["hasFaceVector"] as? Boolean ?: false,
                hasVoiceVector = map["hasVoiceVector"] as? Boolean ?: false
            )
        }
    }

    // PersonInfo -> Map
    fun toMap(): Map<String, Any?> {
        return mapOf(
            "id" to id,
            "name" to name,
            "company" to company,
            "firstMeetTime" to firstMeetTime,
            "firstMeetPlace" to firstMeetPlace,
            "events" to events,
            "hasFaceVector" to hasFaceVector,
            "hasVoiceVector" to hasVoiceVector
        )
    }
}