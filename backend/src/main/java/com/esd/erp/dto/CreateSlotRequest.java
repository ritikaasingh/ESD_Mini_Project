package com.esd.erp.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.time.DayOfWeek;
import java.time.LocalTime;

/**
 * JSON body sent by the admin to add a class slot, e.g.
 * { "day": "MONDAY", "startTime": "09:00", "endTime": "10:30", "room": "R101" }
 *
 * The annotations are checked automatically because the controller uses @Valid.
 */
public record CreateSlotRequest(
        @NotNull(message = "Day is required")
        DayOfWeek day,

        @NotNull(message = "Start time is required")
        LocalTime startTime,

        @NotNull(message = "End time is required")
        LocalTime endTime,

        @NotBlank(message = "Room is required")
        @Size(max = 20, message = "Room must be at most 20 characters")
        String room) {
}
