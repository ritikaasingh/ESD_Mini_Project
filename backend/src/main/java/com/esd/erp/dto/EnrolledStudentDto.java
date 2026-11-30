package com.esd.erp.dto;

import com.esd.erp.entity.Student;

/** One row of the "enrolled students" table. */
public record EnrolledStudentDto(Long studentId, String rollNumber, String name, String email, String domainName) {

    public static EnrolledStudentDto from(Student student) {
        return new EnrolledStudentDto(
                student.getStudentId(),
                student.getRollNumber(),
                student.getFullName(),
                student.getEmail(),
                student.getDomain().getName());
    }
}
