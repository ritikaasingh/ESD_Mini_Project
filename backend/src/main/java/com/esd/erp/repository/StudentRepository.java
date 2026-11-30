package com.esd.erp.repository;

import com.esd.erp.entity.Student;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface StudentRepository extends JpaRepository<Student, Long> {

    /** Students enrolled in a course (through student_courses), with their domain loaded. */
    @Query("""
            select s from Student s
            join fetch s.domain
            join s.courses c
            where c.courseId = :courseId
            order by s.rollNumber
            """)
    List<Student> findStudentsEnrolledIn(@Param("courseId") Long courseId);
}
