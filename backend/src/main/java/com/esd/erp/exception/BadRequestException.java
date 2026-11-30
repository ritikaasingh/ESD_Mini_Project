package com.esd.erp.exception;

/** Thrown when the input breaks a business rule (e.g. end time before start time). Becomes HTTP 400. */
public class BadRequestException extends RuntimeException {

    public BadRequestException(String message) {
        super(message);
    }
}
