package com.esd.erp.controller;

import com.esd.erp.dto.*;
import com.esd.erp.service.TimetableService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * REST endpoints for Module 2.5 (Course TimeTable).
 * The controller only receives the request and returns the response. All the logic lives in TimetableService.
 * Who can call what is decided in SecurityConfig (GET = any logged-in user, POST/DELETE = ADMIN).
 */
@RestController
@RequestMapping("/api")
@RequiredArgsConstructor
public class TimetableController {

    private final TimetableService timetableService;

    @GetMapping("/domains")
    public List<DomainDto> getDomains() {
        return timetableService.getAllDomains();
    }

    @GetMapping("/domains/{domainId}/timetable")
    public DomainTimetableDto getTimetable(@PathVariable("domainId") Long domainId) {
        return timetableService.getDomainTimetable(domainId);
    }

    @GetMapping("/courses/{courseId}/students")
    public List<EnrolledStudentDto> getEnrolledStudents(@PathVariable("courseId") Long courseId) {
        return timetableService.getEnrolledStudents(courseId);
    }

    @PostMapping("/courses/{courseId}/schedule")
    @ResponseStatus(HttpStatus.CREATED)
    public TimetableSlotDto addSlot(@PathVariable("courseId") Long courseId,
                                    @Valid @RequestBody CreateSlotRequest request) {
        return timetableService.addSlot(courseId, request);
    }

    @DeleteMapping("/schedule/{scheduleId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deleteSlot(@PathVariable("scheduleId") Long scheduleId) {
        timetableService.deleteSlot(scheduleId);
    }
}
