package com.campuslms.storage;

import org.springframework.core.io.Resource;
import org.springframework.web.multipart.MultipartFile;

import java.io.InputStream;

public interface FileStorageService {

    /**
     * Stores an uploaded multipart file in the designated relative subfolder.
     * Enforces the 20 MB size limit and whitelisted extensions (PDF, DOCX, PPT, PPTX).
     */
    StoredFile store(MultipartFile file, String destinationSubdirectory);

    /**
     * Stores raw input stream data with provided metadata.
     */
    StoredFile store(String fileName, String mimeType, long sizeBytes, InputStream inputStream, String destinationSubdirectory);

    /**
     * Loads the stored file as a Spring Resource for secure streaming download.
     */
    Resource loadAsResource(String filePath);

    /**
     * Deletes a file from storage if it exists.
     */
    void delete(String filePath);
}
