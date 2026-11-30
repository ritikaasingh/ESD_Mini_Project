package com.esd.erp.repository;

import com.esd.erp.entity.CourseSchedule;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.DayOfWeek;
import java.time.LocalTime;
import java.util.List;

public interface CourseScheduleRepository extends JpaRepository<CourseSchedule, Long> {

    /** Every class slot of every course offered to the given domain (= the domain's timetable). */
    @Query("""
            select s from CourseSchedule s
            join fetch s.course c
            left join fetch c.faculty
            join c.domains d
            where d.domainId = :domainId
            """)
    List<CourseSchedule> findTimetableOfDomain(@Param("domainId") Long domainId);

    /**
     * Slots that already use this room on this day and overlap the given time.
     * Two time ranges overlap when: existing.start < new.end AND existing.end > new.start
     */
    @Query("""
            select s from CourseSchedule s
            join fetch s.course
            where s.room = :room
              and s.dayOfWeek = :day
              and s.startTime < :endTime
              and s.endTime > :startTime
            """)
    List<CourseSchedule> findRoomClashes(@Param("room") String room,
                                         @Param("day") DayOfWeek day,
                                         @Param("startTime") LocalTime startTime,
                                         @Param("endTime") LocalTime endTime);
}
