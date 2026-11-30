package com.esd.erp.dto;

import com.esd.erp.entity.Domain;

/** One entry of the domain drop-down. */
public record DomainDto(Long domainId, String name) {

    public static DomainDto from(Domain domain) {
        return new DomainDto(domain.getDomainId(), domain.getName());
    }
}
