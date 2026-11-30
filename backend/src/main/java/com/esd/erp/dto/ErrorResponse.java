package com.esd.erp.dto;

import java.time.LocalDateTime;
import java.util.List;

/** The JSON returned for every error, e.g. { "status": 404, "message": "Domain with id 9 not found", ... } */
public record ErrorResponse(int status, String message, List<String> details, LocalDateTime timestamp) {
}
