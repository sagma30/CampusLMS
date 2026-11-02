package com.campuslms.storage;

import org.springframework.core.io.ByteArrayResource;

/**
 * Spring Resource implementation backed by a byte array with filename and contentType support.
 * Ensures ResponseEntity headers (Content-Disposition, Content-Type) can be populated accurately.
 */
public class NamedByteArrayResource extends ByteArrayResource {

    private final String filename;
    private final String contentType;

    public NamedByteArrayResource(byte[] byteArray, String filename, String contentType) {
        super(byteArray);
        this.filename = filename != null ? filename : "file";
        this.contentType = contentType != null ? contentType : "application/octet-stream";
    }

    @Override
    public String getFilename() {
        return this.filename;
    }

    public String getContentType() {
        return this.contentType;
    }
}
