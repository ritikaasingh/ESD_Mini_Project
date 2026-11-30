package com.esd.erp.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.HashSet;
import java.util.Set;

/** A course like "CS501 Algorithms". Maps to table: courses */
@Entity
@Table(name = "courses")
@Getter
@Setter
@NoArgsConstructor
public class Course {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long courseId;

    private String courseCode;

    private String name;

    private Integer credits;

    private Integer capacity;

    /** Many courses -> one faculty (column courses.faculty_id) */
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "faculty_id")
    private Faculty faculty;

    /** Many courses <-> many domains, through the join table domain_courses */
    @ManyToMany
    @JoinTable(
            name = "domain_courses",
            joinColumns = @JoinColumn(name = "course_id"),
            inverseJoinColumns = @JoinColumn(name = "domain_id"))
    private Set<Domain> domains = new HashSet<>();

    /** Name shown in the UI, or "Not assigned" if no faculty teaches it yet. */
    public String getFacultyName() {
        return faculty == null ? "Not assigned" : faculty.getFullName();
    }
}
