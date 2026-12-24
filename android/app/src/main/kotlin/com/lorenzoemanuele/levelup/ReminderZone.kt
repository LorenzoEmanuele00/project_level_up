package com.lorenzoemanuele.levelup

import java.time.Instant
import java.time.LocalDateTime
import java.time.ZoneId
import java.time.format.DateTimeFormatter

/** Payload of an entry holding a wall time, set by the Dart gateway. */
const val WALL_CLOCK_PAYLOAD = "wall-clock"

/** Zone of the entries of the previous build, which stored the instant as UTC. */
private const val OLD_UTC_ZONE = "Etc/UTC"

/** The time fields of a scheduled notification cached by the plugin. */
data class CachedReminder(val zone: String, val dateTime: String, val payload: String?)

/** What to do with a cached reminder, given the zone of the device. */
sealed interface Repin {
    object Keep : Repin

    /** Store this wall time, marked [WALL_CLOCK_PAYLOAD], and arm it again. */
    data class Move(val zone: String, val dateTime: String) : Repin

    /** Its wall time is already past in the new zone. */
    object Drop : Repin
}

/**
 * Keeps the wall clock time of [reminder] in [deviceZone].
 *
 * A reminder already due at [now] is kept as it is, so it cannot be shown
 * twice. An entry of the previous build keeps its instant and only takes the
 * wall time of the device zone: the zone it was made in is not stored.
 */
fun repin(reminder: CachedReminder, deviceZone: ZoneId, now: Instant): Repin {
    val isWallClock = reminder.payload == WALL_CLOCK_PAYLOAD
    if (!isWallClock && reminder.zone != OLD_UTC_ZONE) return Repin.Keep
    if (isWallClock && reminder.zone == deviceZone.id) return Repin.Keep

    val wall = LocalDateTime.parse(reminder.dateTime)
    val due = wall.atZone(ZoneId.of(reminder.zone))
    if (!due.toInstant().isAfter(now)) return Repin.Keep

    val newWall =
        if (isWallClock) wall
        else due.withZoneSameInstant(deviceZone).toLocalDateTime()
    if (!newWall.atZone(deviceZone).toInstant().isAfter(now)) return Repin.Drop
    return Repin.Move(deviceZone.id, newWall.format(DateTimeFormatter.ISO_LOCAL_DATE_TIME))
}
