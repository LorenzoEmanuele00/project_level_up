package com.lorenzoemanuele.levelup

import java.time.Instant
import java.time.LocalDateTime
import java.time.ZoneId
import org.junit.Assert.assertEquals
import org.junit.Test

class ReminderZoneTest {
    private val rome = ZoneId.of("Europe/Rome")
    private val tokyo = ZoneId.of("Asia/Tokyo")
    private val newYork = ZoneId.of("America/New_York")

    private fun wall(dateTime: String, zone: String = "Europe/Rome") =
        CachedReminder(zone, dateTime, WALL_CLOCK_PAYLOAD)

    /** As written by the previous build. */
    private fun utc(dateTime: String) = CachedReminder("Etc/UTC", dateTime, null)

    private fun at(dateTime: String, zone: ZoneId): Instant =
        LocalDateTime.parse(dateTime).atZone(zone).toInstant()

    @Test
    fun theSameZoneChangesNothing() {
        val entry = wall("2026-06-02T08:00:00")

        assertEquals(Repin.Keep, repin(entry, rome, at("2026-06-01T12:00:00", rome)))
    }

    @Test
    fun aFutureReminderKeepsItsWallTimeInTheNewZone() {
        val entry = wall("2026-06-02T20:00:00")

        assertEquals(
            Repin.Move("America/New_York", "2026-06-02T20:00:00"),
            repin(entry, newYork, at("2026-06-01T12:00:00", rome)),
        )
    }

    @Test
    fun aReminderAlreadyDueIsNeverMovedIntoTheFuture() {
        // 09:00 in Rome is 03:00 in New York: 08:00 there is still to come.
        val entry = wall("2026-06-01T08:00:00")

        assertEquals(Repin.Keep, repin(entry, newYork, at("2026-06-01T09:00:00", rome)))
    }

    @Test
    fun aReminderDueExactlyNowIsKept() {
        val entry = wall("2026-06-01T08:00:00")

        assertEquals(Repin.Keep, repin(entry, newYork, at("2026-06-01T08:00:00", rome)))
    }

    @Test
    fun aWallTimeAlreadyGoneInTheNewZoneIsDropped() {
        // 07:00 in Rome is 14:00 in Tokyo: that 08:00 is over there.
        val entry = wall("2026-06-01T08:00:00")

        assertEquals(Repin.Drop, repin(entry, tokyo, at("2026-06-01T07:00:00", rome)))
    }

    @Test
    fun daylightSavingIsLeftToTheZone() {
        val entry = wall("2026-10-26T08:00:00", "Asia/Tokyo")

        val move = repin(entry, rome, at("2026-10-01T12:00:00", tokyo))

        assertEquals(Repin.Move("Europe/Rome", "2026-10-26T08:00:00"), move)
    }

    @Test
    fun aUtcEntryBecomesTheWallTimeOfTheDeviceZone() {
        // Summer: 06:00 UTC is 08:00 in Rome. Winter: 07:00 UTC is.
        val now = at("2026-06-01T12:00:00", rome)

        assertEquals(
            Repin.Move("Europe/Rome", "2026-06-02T08:00:00"),
            repin(utc("2026-06-02T06:00:00"), rome, now),
        )
        assertEquals(
            Repin.Move("Europe/Rome", "2026-12-02T08:00:00"),
            repin(utc("2026-12-02T07:00:00"), rome, now),
        )
    }

    @Test
    fun aUtcEntryAlreadyDueIsKept() {
        val now = at("2026-06-01T12:00:00", rome)

        assertEquals(Repin.Keep, repin(utc("2026-06-01T06:00:00"), rome, now))
    }

    @Test
    fun aWallTimeOfAUtcDeviceIsNotTakenForAnOldEntry() {
        val entry = wall("2026-06-02T08:00:00", "Etc/UTC")

        assertEquals(
            Repin.Move("Europe/Rome", "2026-06-02T08:00:00"),
            repin(entry, rome, at("2026-06-01T12:00:00", rome)),
        )
    }

    @Test
    fun anEntryOfAnotherKindIsLeftAlone() {
        val entry = CachedReminder("Asia/Tokyo", "2026-06-02T08:00:00", null)

        assertEquals(Repin.Keep, repin(entry, rome, at("2026-06-01T12:00:00", rome)))
    }
}
