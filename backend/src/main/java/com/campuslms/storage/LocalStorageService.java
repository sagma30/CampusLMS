package com.campuslms.storage;

import org.springframework.core.io.Resource;
import org.springframework.core.io.UrlResource;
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

// Note: Bean registration is managed centrally via StorageConfig to ensure
// exactly one FileStorageService implementation is active at runtime.
public class LocalStorageService implements FileStorageService {

    public static final long MAX_FILE_SIZE_BYTES = FileContentValidator.MAX_FILE_SIZE_BYTES;
    public static final Set<String> ALLOWED_EXTENSIONS = FileContentValidator.ALLOWED_EXTENSIONS;

    private final Path rootLocation;

    public LocalStorageService(String basePath) {
        String effectivePath = (basePath != null && !basePath.trim().isEmpty())
                ? basePath.trim()
                : "./storage/campuslms";
        this.rootLocation = Paths.get(effectivePath).toAbsolutePath().normalize();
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
        PushbackInputStream pushbackInputStream = FileContentValidator.validateAndInspect(
                fileName, mimeType, sizeBytes, inputStream
        );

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
}

