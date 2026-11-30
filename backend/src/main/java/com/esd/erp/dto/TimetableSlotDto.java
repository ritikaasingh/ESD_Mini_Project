package com.esd.erp.dto;

import com.esd.erp.entity.Course;
import com.esd.erp.entity.CourseSchedule;

import java.time.DayOfWeek;
import java.time.LocalTime;

/** One box in the timetable: which course, who teaches it, when and where. */
public record TimetableSlotDto(
        Long scheduleId,
        Long courseId,
        String courseCode,
        String courseName,
        String facultyName,
        DayOfWeek day,
        LocalTime startTime,
        LocalTime endTime,
        String room) {

    public static TimetableSlotDto from(CourseSchedule slot) {
        Course course = slot.getCourse();
        return new TimetableSlotDto(
                slot.getScheduleId(),
                course.getCourseId(),
                course.getCourseCode(),
                course.getName(),
                course.getFacultyName(),
                slot.getDayOfWeek(),
                slot.getStartTime(),
                slot.getEndTime(),
                slot.getRoom());
    }
}
