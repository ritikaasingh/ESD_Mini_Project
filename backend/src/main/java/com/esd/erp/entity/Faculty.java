package com.esd.erp.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

/** A professor. Maps to table: faculty */
@Entity
@Table(name = "faculty")
@Getter
@Setter
@NoArgsConstructor
public class Faculty {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long facultyId;

    private String firstName;

    private String lastName;

    private String email;

    private String designation;

    public String getFullName() {
        return lastName == null ? firstName : firstName + " " + lastName;
    }
}
