package com.campuslms.storage;

public record StoredFile(
        String filePath,
        String fileName,
        long fileSizeBytes,
        String mimeType
) {}
