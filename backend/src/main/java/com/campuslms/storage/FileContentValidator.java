package com.campuslms.storage;

import java.io.IOException;
import java.io.InputStream;
import java.io.PushbackInputStream;
import java.util.Set;

/**
 * Shared validator for file size, extension whitelist, and document content magic bytes.
 * Applied uniformly across Local and Supabase storage providers.
 */
public final class FileContentValidator {

    public static final long MAX_FILE_SIZE_BYTES = 20 * 1024 * 1024; // 20 MB
    public static final Set<String> ALLOWED_EXTENSIONS = Set.of(".pdf", ".doc", ".docx", ".ppt", ".pptx");

    private FileContentValidator() {}

    /**
     * Inspects file metadata and actual file content signature (magic bytes) to prevent disguised files.
     * Returns a PushbackInputStream reset to the beginning of the stream.
     */
    public static PushbackInputStream validateAndInspect(String fileName, String mimeType, long sizeBytes, InputStream inputStream) {
        validateFile(fileName, sizeBytes);

        byte[] header = new byte[8];
        PushbackInputStream pushbackInputStream = new PushbackInputStream(inputStream, 8);
        int bytesRead;
        try {
            bytesRead = pushbackInputStream.read(header);
            if (bytesRead > 0) {
                pushbackInputStream.unread(header, 0, bytesRead);
            }
        } catch (IOException e) {
            throw new StorageException("Failed to inspect file content signature: " + fileName, e);
        }

        validateContent(fileName, mimeType, header, bytesRead);
        return pushbackInputStream;
    }

    public static void validateFile(String fileName, long sizeBytes) {
        if (fileName == null || fileName.trim().isEmpty()) {
            throw new StorageException("Filename cannot be empty.");
        }
        if (sizeBytes <= 0) {
            throw new StorageException("File must have non-zero size.");
        }
        if (sizeBytes > MAX_FILE_SIZE_BYTES) {
            throw new StorageException("File size exceeds 20 MB limit. Provided: " + sizeBytes + " bytes");
        }

        String lower = fileName.toLowerCase();
        boolean extensionValid = ALLOWED_EXTENSIONS.stream().anyMatch(lower::endsWith);
        if (!extensionValid) {
            throw new StorageException("File extension not permitted. Supported formats: PDF, DOCX, PPT, PPTX. Provided: " + fileName);
        }
    }

    public static void validateContent(String fileName, String mimeType, byte[] header, int bytesRead) {
        if (bytesRead < 4) {
            throw new StorageException("File content is too small or truncated to be a valid document.");
        }

        String lower = fileName.toLowerCase();
        if (lower.endsWith(".pdf")) {
            // Must start with %PDF
            if (header[0] != 0x25 || header[1] != 0x50 || header[2] != 0x44 || header[3] != 0x46) {
                throw new StorageException("File content does not match PDF signature (%PDF). Rejected disguised file: " + fileName);
            }
        } else if (lower.endsWith(".docx") || lower.endsWith(".pptx")) {
            // Must start with PK\x03\x04
            if ((header[0] & 0xFF) != 0x50 || (header[1] & 0xFF) != 0x4B ||
                (header[2] & 0xFF) != 0x03 || (header[3] & 0xFF) != 0x04) {
                throw new StorageException("File content does not match Office Open XML (PK) signature. Rejected disguised file: " + fileName);
            }
        } else if (lower.endsWith(".doc") || lower.endsWith(".ppt")) {
            // Must start with OLE compound document: D0 CF 11 E0 A1 B1 1A E1 or PK\x03\x04
            boolean isOle = bytesRead >= 8 &&
                    (header[0] & 0xFF) == 0xD0 && (header[1] & 0xFF) == 0xCF &&
                    (header[2] & 0xFF) == 0x11 && (header[3] & 0xFF) == 0xE0 &&
                    (header[4] & 0xFF) == 0xA1 && (header[5] & 0xFF) == 0xB1 &&
                    (header[6] & 0xFF) == 0x1A && (header[7] & 0xFF) == 0xE1;
            boolean isZip = (header[0] & 0xFF) == 0x50 && (header[1] & 0xFF) == 0x4B &&
                    (header[2] & 0xFF) == 0x03 && (header[3] & 0xFF) == 0x04;
            if (!isOle && !isZip) {
                throw new StorageException("File content does not match Microsoft Document signature. Rejected disguised file: " + fileName);
            }
        } else {
            throw new StorageException("Unsupported file type: " + fileName);
        }
    }
}
