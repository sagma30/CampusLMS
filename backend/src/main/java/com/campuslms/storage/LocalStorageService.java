package com.campuslms.storage;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.Resource;
import org.springframework.core.io.UrlResource;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.InputStream;
import java.io.PushbackInputStream;
import java.net.MalformedURLException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.Set;
import java.util.UUID;

@Service
public class LocalStorageService implements FileStorageService {

    public static final long MAX_FILE_SIZE_BYTES = 20 * 1024 * 1024; // 20 MB
    private static final Set<String> ALLOWED_EXTENSIONS = Set.of(".pdf", ".doc", ".docx", ".ppt", ".pptx");

    private final Path rootLocation;

    public LocalStorageService(@Value("${app.storage.base-path:./storage/campuslms}") String basePath) {
        this.rootLocation = Paths.get(basePath).toAbsolutePath().normalize();
        try {
            Files.createDirectories(this.rootLocation);
        } catch (IOException e) {
            throw new StorageException("Could not initialize storage directory: " + this.rootLocation, e);
        }
    }

    @Override
    public StoredFile store(MultipartFile file, String destinationSubdirectory) {
        if (file == null || file.isEmpty()) {
            throw new StorageException("Cannot store an empty or missing file.");
        }

        String originalFilename = StringUtils.cleanPath(file.getOriginalFilename() != null ? file.getOriginalFilename() : "file");
        long size = file.getSize();
        String contentType = file.getContentType() != null ? file.getContentType() : "application/octet-stream";

        try {
            return store(originalFilename, contentType, size, file.getInputStream(), destinationSubdirectory);
        } catch (IOException e) {
            throw new StorageException("Failed to read file input stream: " + originalFilename, e);
        }
    }

    @Override
    public StoredFile store(String fileName, String mimeType, long sizeBytes, InputStream inputStream, String destinationSubdirectory) {
        validateFile(fileName, sizeBytes);

        // Inspect actual file content signature (magic bytes) to prevent disguised files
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

        String cleanName = StringUtils.cleanPath(fileName);
        String safeName = cleanName.replaceAll("[^a-zA-Z0-9._-]", "_");
        String uniqueFileName = UUID.randomUUID().toString() + "_" + safeName;

        try {
            Path targetDir = this.rootLocation.resolve(destinationSubdirectory).normalize();
            if (!targetDir.startsWith(this.rootLocation)) {
                throw new StorageException("Directory traversal attempt detected: " + destinationSubdirectory);
            }
            Files.createDirectories(targetDir);

            Path targetPath = targetDir.resolve(uniqueFileName).normalize();
            if (!targetPath.startsWith(this.rootLocation)) {
                throw new StorageException("Path traversal attempt detected: " + uniqueFileName);
            }

            Files.copy(pushbackInputStream, targetPath, StandardCopyOption.REPLACE_EXISTING);

            String relativeStoredPath = this.rootLocation.relativize(targetPath).toString().replace('\\', '/');
            return new StoredFile(relativeStoredPath, cleanName, sizeBytes, mimeType);
        } catch (IOException e) {
            throw new StorageException("Failed to store file: " + fileName, e);
        }
    }

    @Override
    public Resource loadAsResource(String filePath) {
        try {
            Path file = this.rootLocation.resolve(filePath).normalize();
            if (!file.startsWith(this.rootLocation)) {
                throw new StorageException("Access denied: File outside storage directory.");
            }

            Resource resource = new UrlResource(file.toUri());
            if (resource.exists() && resource.isReadable()) {
                return resource;
            } else {
                throw new StorageException("File not found or unreadable: " + filePath);
            }
        } catch (MalformedURLException e) {
            throw new StorageException("Could not read file: " + filePath, e);
        }
    }

    @Override
    public void delete(String filePath) {
        if (filePath == null || filePath.trim().isEmpty()) {
            return;
        }
        try {
            Path file = this.rootLocation.resolve(filePath).normalize();
            if (file.startsWith(this.rootLocation)) {
                Files.deleteIfExists(file);
            }
        } catch (IOException ignored) {
            // Best effort cleanup
        }
    }

    private void validateFile(String fileName, long sizeBytes) {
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

    private void validateContent(String fileName, String mimeType, byte[] header, int bytesRead) {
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
