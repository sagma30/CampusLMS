package com.campuslms.storage;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import org.springframework.core.io.Resource;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.web.client.MockRestServiceServer;
import org.springframework.web.client.RestClient;

import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;

import static org.junit.jupiter.api.Assertions.*;
import static org.springframework.test.web.client.match.MockRestRequestMatchers.*;
import static org.springframework.test.web.client.response.MockRestResponseCreators.*;

class SupabaseStorageServiceTest {

    private static final String SUPABASE_URL = "https://example.supabase.co";
    private static final String SERVICE_ROLE_KEY = "test-service-role-key-xyz123";
    private static final String BUCKET_NAME = "campuslms-private";

    @TempDir
    Path tempDir;

    private LocalStorageService localFallback;
    private MockRestServiceServer mockServer;
    private SupabaseStorageService storageService;

    @BeforeEach
    void setUp() {
        localFallback = new LocalStorageService(tempDir.toString());
        RestClient.Builder builder = RestClient.builder();
        mockServer = MockRestServiceServer.bindTo(builder).build();

        storageService = new SupabaseStorageService(
                SUPABASE_URL,
                SERVICE_ROLE_KEY,
                BUCKET_NAME,
                localFallback,
                builder
        );
    }

    @Nested
    @DisplayName("Uploads (store)")
    class UploadTests {

        @Test
        @DisplayName("Stores valid PDF file and returns supabase:// URI")
        void store_ValidPdf_ReturnsSupabaseUri() {
            byte[] pdfBytes = "%PDF-1.7 Test PDF assignment content".getBytes();
            MockMultipartFile file = new MockMultipartFile(
                    "file", "Assignment_1.pdf", "application/pdf", pdfBytes
            );

            mockServer.expect(requestTo(org.hamcrest.Matchers.startsWith(
                    "https://example.supabase.co/storage/v1/object/campuslms-private/assignments/50/"
            )))
                    .andExpect(method(HttpMethod.POST))
                    .andExpect(header("apikey", SERVICE_ROLE_KEY))
                    .andExpect(header("Authorization", "Bearer " + SERVICE_ROLE_KEY))
                    .andExpect(header("x-upsert", "false"))
                    .andExpect(content().contentType(MediaType.APPLICATION_PDF))
                    .andRespond(withSuccess("{\"Key\":\"campuslms-private/assignments/50/test.pdf\"}", MediaType.APPLICATION_JSON));

            StoredFile stored = storageService.store(file, "assignments/50");

            mockServer.verify();
            assertNotNull(stored.filePath());
            assertTrue(stored.filePath().startsWith("supabase://campuslms-private/assignments/50/"));
            assertTrue(stored.filePath().endsWith("_Assignment_1.pdf"));
            assertEquals("Assignment_1.pdf", stored.fileName());
            assertEquals(pdfBytes.length, stored.fileSizeBytes());
            assertEquals("application/pdf", stored.mimeType());
        }

        @Test
        @DisplayName("Stores student submission with submissions/ prefix normalization")
        void store_StudentSubmission_NormalizesKeyPrefix() {
            byte[] docxBytes = new byte[] { 0x50, 0x4B, 0x03, 0x04, 0x14, 0x00, 0x06, 0x00, 0x00, 0x00 };
            MockMultipartFile file = new MockMultipartFile(
                    "file", "Project_Report.docx",
                    "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
                    docxBytes
            );

            mockServer.expect(requestTo(org.hamcrest.Matchers.startsWith(
                    "https://example.supabase.co/storage/v1/object/campuslms-private/submissions/10/"
            )))
                    .andExpect(method(HttpMethod.POST))
                    .andExpect(header("apikey", SERVICE_ROLE_KEY))
                    .andRespond(withSuccess());

            StoredFile stored = storageService.store(file, "assignments/50/submissions/10");

            mockServer.verify();
            assertTrue(stored.filePath().startsWith("supabase://campuslms-private/submissions/10/"));
            assertTrue(stored.filePath().endsWith("_Project_Report.docx"));
        }

        @Test
        @DisplayName("Rejects disguised file before sending any HTTP request")
        void store_RejectsDisguisedPdf_NoHttpCall() {
            byte[] invalidHeader = new byte[] { 0x4D, 0x5A, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00 };
            MockMultipartFile file = new MockMultipartFile(
                    "file", "Disguised.pdf", "application/pdf", invalidHeader
            );

            StorageException ex = assertThrows(StorageException.class, () ->
                    storageService.store(file, "assignments/50")
            );

            assertTrue(ex.getMessage().contains("does not match PDF signature"));
            // mockServer has no expected requests, ensuring no HTTP traffic was attempted
            mockServer.verify();
        }

        @Test
        @DisplayName("Rejects file exceeding 20 MB before sending any HTTP request")
        void store_RejectsOversizedFile_NoHttpCall() {
            long oversized = 20 * 1024 * 1024 + 1;
            ByteArrayInputStream stream = new ByteArrayInputStream("%PDF-dummy".getBytes());

            StorageException ex = assertThrows(StorageException.class, () ->
                    storageService.store("large.pdf", "application/pdf", oversized, stream, "assignments/50")
            );

            assertTrue(ex.getMessage().contains("exceeds 20 MB limit"));
            mockServer.verify();
        }

        @Test
        @DisplayName("Rejects unpermitted file extension")
        void store_RejectsInvalidExtension() {
            byte[] bytes = new byte[] { 0x7F, 0x45, 0x4C, 0x46 }; // ELF header
            MockMultipartFile file = new MockMultipartFile("file", "script.sh", "application/x-sh", bytes);

            StorageException ex = assertThrows(StorageException.class, () ->
                    storageService.store(file, "assignments/50")
            );

            assertTrue(ex.getMessage().contains("File extension not permitted"));
            mockServer.verify();
        }

        @Test
        @DisplayName("Throws StorageException with descriptive message on 401 Unauthorized")
        void store_Supabase401_ThrowsDescriptiveStorageException() {
            byte[] pdfBytes = "%PDF-1.7 Valid PDF".getBytes();
            MockMultipartFile file = new MockMultipartFile("file", "doc.pdf", "application/pdf", pdfBytes);

            mockServer.expect(requestTo(org.hamcrest.Matchers.containsString("/object/campuslms-private/")))
                    .andRespond(withUnauthorizedRequest());

            StorageException ex = assertThrows(StorageException.class, () ->
                    storageService.store(file, "assignments/50")
            );

            assertTrue(ex.getMessage().contains("Supabase authentication failure"));
            mockServer.verify();
        }
    }

    @Nested
    @DisplayName("Downloads (loadAsResource)")
    class DownloadTests {

        @Test
        @DisplayName("Loads object from Supabase and returns NamedByteArrayResource")
        void loadAsResource_SupabaseUri_ReturnsNamedResource() throws IOException {
            String objectKey = "assignments/50/c8b209d8-963b-4899-b14d-176bc55fa427_Sample_Spec.pdf";
            String storageUri = "supabase://campuslms-private/" + objectKey;
            byte[] fileBytes = "%PDF-1.7 Binary PDF File Content".getBytes();

            mockServer.expect(requestTo("https://example.supabase.co/storage/v1/object/authenticated/campuslms-private/" + objectKey))
                    .andExpect(method(HttpMethod.GET))
                    .andExpect(header("apikey", SERVICE_ROLE_KEY))
                    .andExpect(header("Authorization", "Bearer " + SERVICE_ROLE_KEY))
                    .andRespond(withSuccess(fileBytes, MediaType.APPLICATION_PDF));

            Resource resource = storageService.loadAsResource(storageUri);

            mockServer.verify();
            assertNotNull(resource);
            assertTrue(resource instanceof NamedByteArrayResource);
            NamedByteArrayResource named = (NamedByteArrayResource) resource;
            assertEquals("Sample_Spec.pdf", named.getFilename());
            assertEquals("application/pdf", named.getContentType());
            assertEquals(fileBytes.length, named.contentLength());
            assertArrayEquals(fileBytes, resource.getInputStream().readAllBytes());
        }

        @Test
        @DisplayName("Seamlessly falls back to local storage for legacy filesystem paths")
        void loadAsResource_LegacyLocalPath_ReturnsLocalResource() throws IOException {
            Path legacySubdir = tempDir.resolve("assignments/50");
            Files.createDirectories(legacySubdir);
            Path legacyFile = legacySubdir.resolve("legacy_assignment.pdf");
            byte[] localBytes = "%PDF-1.7 Legacy local file on disk".getBytes();
            Files.write(legacyFile, localBytes);

            // Path relative to rootLocation, without supabase:// scheme
            String legacyRelativePath = "assignments/50/legacy_assignment.pdf";

            Resource resource = storageService.loadAsResource(legacyRelativePath);

            // Should succeed from local fallback without any HTTP call
            assertNotNull(resource);
            assertTrue(resource.exists());
            try (var is = resource.getInputStream()) {
                assertArrayEquals(localBytes, is.readAllBytes());
            }
            mockServer.verify();
        }

        @Test
        @DisplayName("Throws 404 StorageException when Supabase returns Not Found")
        void loadAsResource_Supabase404_ThrowsStorageException() {
            String storageUri = "supabase://campuslms-private/assignments/missing.pdf";

            mockServer.expect(requestTo("https://example.supabase.co/storage/v1/object/authenticated/campuslms-private/assignments/missing.pdf"))
                    .andRespond(withResourceNotFound());

            StorageException ex = assertThrows(StorageException.class, () ->
                    storageService.loadAsResource(storageUri)
            );

            assertTrue(ex.getMessage().contains("File not found in Supabase Storage"));
            mockServer.verify();
        }

        @Test
        @DisplayName("Throws StorageException when URI is malformed")
        void loadAsResource_MalformedUri_ThrowsStorageException() {
            assertThrows(StorageException.class, () ->
                    storageService.loadAsResource("supabase://just-bucket-no-slash")
            );
        }
    }

    @Nested
    @DisplayName("Deletions (delete)")
    class DeleteTests {

        @Test
        @DisplayName("Deletes object from Supabase bucket")
        void delete_SupabaseUri_SendsDeleteRequest() {
            String storageUri = "supabase://campuslms-private/assignments/50/test.pdf";

            mockServer.expect(requestTo("https://example.supabase.co/storage/v1/object/campuslms-private/assignments/50/test.pdf"))
                    .andExpect(method(HttpMethod.DELETE))
                    .andExpect(header("apikey", SERVICE_ROLE_KEY))
                    .andRespond(withSuccess());

            storageService.delete(storageUri);
            mockServer.verify();
        }

        @Test
        @DisplayName("Deletes legacy local file via localFallback")
        void delete_LegacyLocalPath_DeletesFromDisk() throws IOException {
            Path file = tempDir.resolve("old_file.pdf");
            Files.write(file, "test".getBytes());
            assertTrue(Files.exists(file));

            storageService.delete("old_file.pdf");

            assertFalse(Files.exists(file));
            mockServer.verify();
        }
    }

    @Nested
    @DisplayName("Utilities and Key Normalization")
    class UtilityTests {

        @Test
        @DisplayName("Normalizes Supabase URL with trailing slashes and storage/v1")
        void normalizeBaseUrl_HandlesVariants() {
            assertEquals("https://xyz.supabase.co/storage/v1",
                    SupabaseStorageService.normalizeBaseUrl("https://xyz.supabase.co"));
            assertEquals("https://xyz.supabase.co/storage/v1",
                    SupabaseStorageService.normalizeBaseUrl("https://xyz.supabase.co/"));
            assertEquals("https://xyz.supabase.co/storage/v1",
                    SupabaseStorageService.normalizeBaseUrl("https://xyz.supabase.co/storage/v1"));
            assertEquals("https://xyz.supabase.co/storage/v1",
                    SupabaseStorageService.normalizeBaseUrl("https://xyz.supabase.co/storage/v1/"));
        }

        @Test
        @DisplayName("Extracts original filename by stripping UUID prefix")
        void extractFilenameFromKey_StripsUuid() {
            String key = "assignments/50/c8b209d8-963b-4899-b14d-176bc55fa427_Course_Syllabus.pdf";
            assertEquals("Course_Syllabus.pdf", SupabaseStorageService.extractFilenameFromKey(key));

            String keyNoUuid = "assignments/50/plain.pdf";
            assertEquals("plain.pdf", SupabaseStorageService.extractFilenameFromKey(keyNoUuid));
        }

        @Test
        @DisplayName("Validates constructor parameters")
        void constructor_ValidatesParameters() {
            assertThrows(IllegalArgumentException.class, () ->
                    new SupabaseStorageService(null, "key", "bucket", localFallback, RestClient.builder())
            );
            assertThrows(IllegalArgumentException.class, () ->
                    new SupabaseStorageService("https://url.com", "", "bucket", localFallback, RestClient.builder())
            );
        }
    }
}
