package com.esd.erp.exception;

/** Thrown when the request clashes with existing data (e.g. room already booked). Becomes HTTP 409. */
public class ConflictException extends RuntimeException {

    public ConflictException(String message) {
        super(message);
    }
}
