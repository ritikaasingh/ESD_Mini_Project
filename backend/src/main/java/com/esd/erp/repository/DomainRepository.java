package com.esd.erp.repository;

import com.esd.erp.entity.Domain;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface DomainRepository extends JpaRepository<Domain, Long> {

    // Spring builds the SQL from the method name: ... ORDER BY name ASC
    List<Domain> findAllByOrderByNameAsc();
}
