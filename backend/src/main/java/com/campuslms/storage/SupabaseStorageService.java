package com.campuslms.storage;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.core.io.Resource;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.util.StringUtils;
import org.springframework.web.client.HttpClientErrorException;
import org.springframework.web.client.HttpStatusCodeException;
import org.springframework.web.client.ResourceAccessException;
import org.springframework.web.client.RestClient;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.InputStream;
import java.io.PushbackInputStream;
import java.util.UUID;

/**
 * Production file storage implementation using Supabase Storage REST API.
 * Uses private buckets and backend-mediated access via the service-role key.
 *
 * Persisted storage URIs use the scheme: supabase://{bucket}/{objectKey}
 * Supports seamless backward-compatible reading of legacy local filesystem paths.
 */
public class SupabaseStorageService implements FileStorageService {

    private static final Logger log = LoggerFactory.getLogger(SupabaseStorageService.class);
    public static final String SUPABASE_URI_SCHEME = "supabase://";

    private final String supabaseUrl;
    private final String defaultBucket;
    private final LocalStorageService localFallback;
    private final RestClient restClient;

    public SupabaseStorageService(
            String supabaseUrl,
            String serviceRoleKey,
            String defaultBucket,
            LocalStorageService localFallback,
            RestClient.Builder restClientBuilder
    ) {
        if (supabaseUrl == null || supabaseUrl.trim().isEmpty()) {
            throw new IllegalArgumentException("Supabase URL must not be empty.");
        }
        if (serviceRoleKey == null || serviceRoleKey.trim().isEmpty()) {
            throw new IllegalArgumentException("Supabase service-role key must not be empty.");
        }

        this.supabaseUrl = supabaseUrl.trim();
        this.defaultBucket = (defaultBucket != null && !defaultBucket.trim().isEmpty())
                ? defaultBucket.trim()
                : "campuslms-private";
        this.localFallback = localFallback;

        String baseUrl = normalizeBaseUrl(this.supabaseUrl);
        this.restClient = restClientBuilder
                .baseUrl(baseUrl)
                .defaultHeader("apikey", serviceRoleKey.trim())
                .defaultHeader(HttpHeaders.AUTHORIZATION, "Bearer " + serviceRoleKey.trim())
                .build();
    }

    public SupabaseStorageService(
            String supabaseUrl,
            String serviceRoleKey,
            String defaultBucket,
            LocalStorageService localFallback,
            RestClient restClient
    ) {
        this.supabaseUrl = supabaseUrl != null ? supabaseUrl.trim() : "";
        this.defaultBucket = (defaultBucket != null && !defaultBucket.trim().isEmpty())
                ? defaultBucket.trim()
                : "campuslms-private";
        this.localFallback = localFallback;
        this.restClient = restClient;
    }

    public static String normalizeBaseUrl(String url) {
        String base = url.trim();
        while (base.endsWith("/")) {
            base = base.substring(0, base.length() - 1);
        }
        if (!base.endsWith("/storage/v1")) {
            base += "/storage/v1";
        }
        return base;
    }

    @Override
    public StoredFile store(MultipartFile file, String destinationSubdirectory) {
        if (file == null || file.isEmpty()) {
            throw new StorageException("Cannot store an empty or missing file.");
        }

        String originalFilename = StringUtils.cleanPath(
                file.getOriginalFilename() != null ? file.getOriginalFilename() : "file"
        );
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

        String objectKey = buildObjectKey(destinationSubdirectory, uniqueFileName);

        byte[] bytes;
        try {
            bytes = pushbackInputStream.readAllBytes();
        } catch (IOException e) {
            throw new StorageException("Failed to read file contents for upload: " + fileName, e);
        }

        try {
            restClient.post()
                    .uri("/object/" + defaultBucket + "/" + objectKey)
                    .contentType(MediaType.parseMediaType(mimeType != null ? mimeType : "application/octet-stream"))
                    .header("x-upsert", "false")
                    .body(bytes)
                    .retrieve()
                    .toBodilessEntity();

            String storageUri = SUPABASE_URI_SCHEME + defaultBucket + "/" + objectKey;
            log.info("Successfully uploaded object to Supabase bucket '{}' with key '{}'", defaultBucket, objectKey);
            return new StoredFile(storageUri, cleanName, sizeBytes, mimeType);
        } catch (HttpClientErrorException.Unauthorized | HttpClientErrorException.Forbidden ex) {
            throw new StorageException("Supabase authentication failure: Service-role key invalid or lacks permission.", ex);
        } catch (HttpClientErrorException.Conflict ex) {
            throw new StorageException("Object key collision in Supabase bucket: " + objectKey, ex);
        } catch (HttpStatusCodeException ex) {
            throw new StorageException("Supabase Storage error (" + ex.getStatusCode() + "): " + ex.getResponseBodyAsString(), ex);
        } catch (ResourceAccessException ex) {
            throw new StorageException("Connection timeout or network failure reaching Supabase Storage: " + ex.getMessage(), ex);
        } catch (StorageException ex) {
            throw ex;
        } catch (Exception ex) {
            throw new StorageException("Unexpected error uploading to Supabase Storage: " + ex.getMessage(), ex);
        }
    }

    @Override
    public Resource loadAsResource(String filePath) {
        if (filePath == null || filePath.trim().isEmpty()) {
            throw new StorageException("File path cannot be null or empty.");
        }

        if (filePath.startsWith(SUPABASE_URI_SCHEME)) {
            String pathWithoutScheme = filePath.substring(SUPABASE_URI_SCHEME.length());
            int firstSlash = pathWithoutScheme.indexOf('/');
            if (firstSlash == -1) {
                throw new StorageException("Malformed Supabase URI: " + filePath);
            }
            String bucket = pathWithoutScheme.substring(0, firstSlash);
            String objectKey = pathWithoutScheme.substring(firstSlash + 1);

            try {
                ResponseEntity<byte[]> response = restClient.get()
                        .uri("/object/authenticated/" + bucket + "/" + objectKey)
                        .retrieve()
                        .toEntity(byte[].class);

                byte[] body = response.getBody();
                if (body == null || body.length == 0) {
                    throw new StorageException("Empty file received from Supabase Storage: " + objectKey);
                }

                String filename = extractFilenameFromKey(objectKey);
                String contentType = response.getHeaders().getContentType() != null
                        ? response.getHeaders().getContentType().toString()
                        : "application/octet-stream";

                return new NamedByteArrayResource(body, filename, contentType);
            } catch (HttpClientErrorException.NotFound ex) {
                throw new StorageException("File not found in Supabase Storage: " + objectKey, ex);
            } catch (HttpClientErrorException.Unauthorized | HttpClientErrorException.Forbidden ex) {
                throw new StorageException("Supabase authentication failure reading object: " + objectKey, ex);
            } catch (HttpStatusCodeException ex) {
                throw new StorageException("Supabase Storage error (" + ex.getStatusCode() + ") reading object: " + objectKey, ex);
            } catch (ResourceAccessException ex) {
                throw new StorageException("Network timeout downloading from Supabase Storage: " + ex.getMessage(), ex);
            } catch (StorageException ex) {
                throw ex;
            } catch (Exception ex) {
                throw new StorageException("Unexpected error reading from Supabase Storage: " + ex.getMessage(), ex);
            }
        } else {
            // Backward compatibility: legacy local file on disk
            if (localFallback != null) {
                return localFallback.loadAsResource(filePath);
            }
            throw new StorageException("Local file fallback not configured for legacy path: " + filePath);
        }
    }

    @Override
    public void delete(String filePath) {
        if (filePath == null || filePath.trim().isEmpty()) {
            return;
        }

        if (filePath.startsWith(SUPABASE_URI_SCHEME)) {
            String pathWithoutScheme = filePath.substring(SUPABASE_URI_SCHEME.length());
            int firstSlash = pathWithoutScheme.indexOf('/');
            if (firstSlash != -1) {
                String bucket = pathWithoutScheme.substring(0, firstSlash);
                String objectKey = pathWithoutScheme.substring(firstSlash + 1);
                try {
                    restClient.delete()
                            .uri("/object/" + bucket + "/" + objectKey)
                            .retrieve()
                            .toBodilessEntity();
                    log.info("Deleted object from Supabase bucket '{}': {}", bucket, objectKey);
                } catch (HttpClientErrorException.NotFound ignored) {
                    // Idempotent delete: file was already gone
                } catch (Exception e) {
                    log.warn("Failed to delete object '{}' from Supabase Storage: {}", objectKey, e.getMessage());
                }
            }
        } else {
            if (localFallback != null) {
                localFallback.delete(filePath);
            }
        }
    }

    /**
     * Determines logical key prefix following the approved bucket strategy:
     * - assignments/ for teacher reference files
     * - submissions/ for student submissions
     */
    public static String buildObjectKey(String destinationSubdirectory, String uniqueFileName) {
        String cleanDir = destinationSubdirectory != null ? destinationSubdirectory.trim().replace('\\', '/') : "";
        while (cleanDir.startsWith("/")) {
            cleanDir = cleanDir.substring(1);
        }
        while (cleanDir.endsWith("/")) {
            cleanDir = cleanDir.substring(0, cleanDir.length() - 1);
        }

        if (cleanDir.contains("submissions")) {
            // Normalize submissions under submissions/ logical prefix
            if (cleanDir.startsWith("assignments/")) {
                int subIdx = cleanDir.indexOf("submissions/");
                if (subIdx != -1) {
                    cleanDir = cleanDir.substring(subIdx);
                }
            }
            if (!cleanDir.startsWith("submissions")) {
                cleanDir = "submissions/" + cleanDir;
            }
        } else {
            // Reference files under assignments/ logical prefix
            if (!cleanDir.startsWith("assignments")) {
                cleanDir = "assignments/" + cleanDir;
            }
        }

        return cleanDir.isEmpty() ? uniqueFileName : cleanDir + "/" + uniqueFileName;
    }

    /**
     * Extracts original filename from object key (stripping UUID prefix if present).
     */
    public static String extractFilenameFromKey(String objectKey) {
        if (objectKey == null || objectKey.isEmpty()) {
            return "downloaded_file";
        }
        String lastPart = objectKey;
        int lastSlash = objectKey.lastIndexOf('/');
        if (lastSlash != -1) {
            lastPart = objectKey.substring(lastSlash + 1);
        }
        // If prefixed by UUID_ (36 hex characters + underscore = 37 chars)
        if (lastPart.length() > 37 && lastPart.charAt(36) == '_') {
            return lastPart.substring(37);
        }
        return lastPart;
    }

    public String getDefaultBucket() {
        return defaultBucket;
    }

    public String getSupabaseUrl() {
        return supabaseUrl;
    }
}
