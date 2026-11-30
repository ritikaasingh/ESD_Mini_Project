package com.esd.erp.dto;

/** The logged-in user, sent to the frontend so it knows what to show. */
public record CurrentUserDto(String name, String email, String role, String pictureUrl) {
}
