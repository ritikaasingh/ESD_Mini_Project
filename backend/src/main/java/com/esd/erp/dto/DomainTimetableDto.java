package com.esd.erp.dto;

import java.util.List;

/** Everything the timetable page needs for one domain. */
public record DomainTimetableDto(
        Long domainId,
        String domainName,
        List<CourseDto> courses,
        List<TimetableSlotDto> slots) {
}
