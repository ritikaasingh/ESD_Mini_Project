package com.esd.erp.dto;

import com.esd.erp.entity.Course;

/** A course with the faculty who teaches it. */
public record CourseDto(Long courseId, String courseCode, String courseName, Integer credits, String facultyName) {

    public static CourseDto from(Course course) {
        return new CourseDto(
                course.getCourseId(),
                course.getCourseCode(),
                course.getName(),
                course.getCredits(),
                course.getFacultyName());
    }
}
