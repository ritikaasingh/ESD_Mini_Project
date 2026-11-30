package com.esd.erp.repository;

import com.esd.erp.entity.Course;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface CourseRepository extends JpaRepository<Course, Long> {

    /** All courses offered to a domain, with their faculty loaded in the same query. */
    @Query("""
            select c from Course c
            left join fetch c.faculty
            join c.domains d
            where d.domainId = :domainId
            order by c.courseCode
            """)
    List<Course> findCoursesOfDomain(@Param("domainId") Long domainId);
}
