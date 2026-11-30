package com.esd.erp.service;

import com.esd.erp.dto.*;
import com.esd.erp.entity.Course;
import com.esd.erp.entity.CourseSchedule;
import com.esd.erp.entity.Domain;
import com.esd.erp.exception.BadRequestException;
import com.esd.erp.exception.ConflictException;
import com.esd.erp.exception.ResourceNotFoundException;
import com.esd.erp.repository.CourseRepository;
import com.esd.erp.repository.CourseScheduleRepository;
import com.esd.erp.repository.DomainRepository;
import com.esd.erp.repository.StudentRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Comparator;
import java.util.List;

/**
 * All the business logic of Module 2.5 (Course TimeTable).
 * Controllers call this class; this class calls the repositories.
 */
@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class TimetableService {

    private final DomainRepository domainRepository;
    private final CourseRepository courseRepository;
    private final CourseScheduleRepository scheduleRepository;
    private final StudentRepository studentRepository;

    /** For the domain drop-down. */
    public List<DomainDto> getAllDomains() {
        return domainRepository.findAllByOrderByNameAsc().stream()
                .map(DomainDto::from)
                .toList();
    }

    /** Courses (with faculty) and weekly class slots of one domain, sorted by day and then time. */
    public DomainTimetableDto getDomainTimetable(Long domainId) {
        Domain domain = findDomain(domainId);

        List<CourseDto> courses = courseRepository.findCoursesOfDomain(domainId).stream()
                .map(CourseDto::from)
                .toList();

        List<TimetableSlotDto> slots = scheduleRepository.findTimetableOfDomain(domainId).stream()
                .sorted(Comparator.comparing(CourseSchedule::getDayOfWeek)
                        .thenComparing(CourseSchedule::getStartTime))
                .map(TimetableSlotDto::from)
                .toList();

        return new DomainTimetableDto(domain.getDomainId(), domain.getName(), courses, slots);
    }

    /** Students enrolled in one course. */
    public List<EnrolledStudentDto> getEnrolledStudents(Long courseId) {
        findCourse(courseId); // throws 404 if the course does not exist
        return studentRepository.findStudentsEnrolledIn(courseId).stream()
                .map(EnrolledStudentDto::from)
                .toList();
    }

    /** ADMIN only: add a weekly class slot to a course. */
    @Transactional
    public TimetableSlotDto addSlot(Long courseId, CreateSlotRequest request) {
        Course course = findCourse(courseId);

        if (!request.startTime().isBefore(request.endTime())) {
            throw new BadRequestException("Start time must be before end time");
        }

        String room = request.room().trim().toUpperCase();

        List<CourseSchedule> clashes = scheduleRepository.findRoomClashes(
                room, request.day(), request.startTime(), request.endTime());
        if (!clashes.isEmpty()) {
            CourseSchedule clash = clashes.get(0);
            throw new ConflictException("Room %s is already booked on %s from %s to %s for %s".formatted(
                    room, clash.getDayOfWeek(), clash.getStartTime(), clash.getEndTime(),
                    clash.getCourse().getCourseCode()));
        }

        CourseSchedule slot = new CourseSchedule();
        slot.setCourse(course);
        slot.setDayOfWeek(request.day());
        slot.setStartTime(request.startTime());
        slot.setEndTime(request.endTime());
        slot.setRoom(room);

        return TimetableSlotDto.from(scheduleRepository.save(slot));
    }

    /** ADMIN only: remove a class slot. */
    @Transactional
    public void deleteSlot(Long scheduleId) {
        if (!scheduleRepository.existsById(scheduleId)) {
            throw new ResourceNotFoundException("Class slot with id " + scheduleId + " not found");
        }
        scheduleRepository.deleteById(scheduleId);
    }

    // ---------- helpers ----------

    private Domain findDomain(Long domainId) {
        return domainRepository.findById(domainId)
                .orElseThrow(() -> new ResourceNotFoundException("Domain with id " + domainId + " not found"));
    }

    private Course findCourse(Long courseId) {
        return courseRepository.findById(courseId)
                .orElseThrow(() -> new ResourceNotFoundException("Course with id " + courseId + " not found"));
    }
}
