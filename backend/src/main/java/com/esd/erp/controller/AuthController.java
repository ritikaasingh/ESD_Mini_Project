package com.esd.erp.controller;

import com.esd.erp.dto.CurrentUserDto;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.core.oidc.user.OidcUser;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * Tells the frontend who is logged in.
 * Not logged in -> Spring Security returns 401 before this method runs.
 */
@RestController
public class AuthController {

    @GetMapping("/api/me")
    public CurrentUserDto currentUser(@AuthenticationPrincipal OidcUser user) {
        // Authorities look like "ROLE_ADMIN" -> we send just "ADMIN"
        String role = user.getAuthorities().stream()
                .map(GrantedAuthority::getAuthority)
                .filter(authority -> authority.startsWith("ROLE_"))
                .map(authority -> authority.substring("ROLE_".length()))
                .findFirst()
                .orElse("USER");

        return new CurrentUserDto(user.getFullName(), user.getEmail(), role, user.getPicture());
    }
}
