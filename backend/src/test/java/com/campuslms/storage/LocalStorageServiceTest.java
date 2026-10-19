package com.campuslms.storage;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import org.springframework.core.io.Resource;
import org.springframework.mock.web.MockMultipartFile;

import java.io.ByteArrayInputStream;
import java.nio.file.Path;

import static org.junit.jupiter.api.Assertions.*;

class LocalStorageServiceTest {

    @TempDir
    Path tempDir;

    private LocalStorageService storageService;

    @BeforeEach
    void setUp() {
        storageService = new LocalStorageService(tempDir.toString());
    }

    @Test
    @DisplayName("Stores valid PDF file within 20 MB limit and loads as resource")
    void storeAndLoad_ValidPdf() throws Exception {
        byte[] content = "%PDF-1.7 Valid PDF binary stream content".getBytes();
        MockMultipartFile file = new MockMultipartFile(
                "file", "Interactive_Wireframes.pdf", "application/pdf", content
        );

        StoredFile stored = storageService.store(file, "assignments/50/submissions/1");

        assertNotNull(stored.filePath());
        assertEquals("Interactive_Wireframes.pdf", stored.fileName());
        assertEquals(content.length, stored.fileSizeBytes());
        assertEquals("application/pdf", stored.mimeType());

        Resource resource = storageService.loadAsResource(stored.filePath());
        assertTrue(resource.exists());
        assertTrue(resource.isReadable());
    }

    @Test
    @DisplayName("Rejects disguised PDF file containing executable or invalid header")
    void store_RejectsDisguisedPdf() {
        byte[] mzExecutableHeader = new byte[] { 0x4D, 0x5A, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00 };
        MockMultipartFile file = new MockMultipartFile(
                "file", "Disguised.pdf", "application/pdf", mzExecutableHeader
        );

        StorageException ex = assertThrows(StorageException.class, () ->
                storageService.store(file, "assignments/50")
        );

        assertTrue(ex.getMessage().contains("does not match PDF signature"));
    }

    @Test
    @DisplayName("Accepts valid DOCX file with PK\\x03\\x04 zip container header")
    void store_AcceptsValidDocx() {
        byte[] pkZipHeader = new byte[] { 0x50, 0x4B, 0x03, 0x04, 0x14, 0x00, 0x06, 0x00 };
        MockMultipartFile file = new MockMultipartFile(
                "file", "TermPaper.docx",
                "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
                pkZipHeader
        );

        StoredFile stored = storageService.store(file, "assignments/50");
        assertNotNull(stored.filePath());
        assertEquals("TermPaper.docx", stored.fileName());
    }

    @Test
    @DisplayName("Rejects disguised DOCX file with plain text content")
    void store_RejectsDisguisedDocx() {
        byte[] textContent = "This is not a zip or ooxml document".getBytes();
        MockMultipartFile file = new MockMultipartFile(
                "file", "FakeDocument.docx",
                "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
                textContent
        );

        StorageException ex = assertThrows(StorageException.class, () ->
                storageService.store(file, "assignments/50")
        );

        assertTrue(ex.getMessage().contains("does not match Office Open XML"));
    }

    @Test
    @DisplayName("Accepts valid DOC file with OLE Compound File header")
    void store_AcceptsValidDoc() {
        byte[] oleHeader = new byte[] {
                (byte) 0xD0, (byte) 0xCF, 0x11, (byte) 0xE0, (byte) 0xA1, (byte) 0xB1, 0x1A, (byte) 0xE1
        };
        MockMultipartFile file = new MockMultipartFile(
                "file", "LegacyNotes.doc", "application/msword", oleHeader
        );

        StoredFile stored = storageService.store(file, "assignments/50");
        assertNotNull(stored.filePath());
        assertEquals("LegacyNotes.doc", stored.fileName());
    }

    @Test
    @DisplayName("Rejects file exceeding 20 MB limit with StorageException")
    void store_RejectsFileExceeding20Mb() {
        long oversize = 21 * 1024 * 1024; // 21 MB
        ByteArrayInputStream is = new ByteArrayInputStream("%PDF-1.4 header".getBytes());

        StorageException ex = assertThrows(StorageException.class, () ->
                storageService.store("Heavy_Asset.pdf", "application/pdf", oversize, is, "assignments/50")
        );

        assertTrue(ex.getMessage().contains("exceeds 20 MB limit"));
    }

    @Test
    @DisplayName("Rejects unsupported file format (.exe, .zip) with StorageException")
    void store_RejectsUnsupportedExtension() {
        MockMultipartFile exeFile = new MockMultipartFile(
                "file", "Malicious.exe", "application/octet-stream", "dummy".getBytes()
        );

        StorageException ex = assertThrows(StorageException.class, () ->
                storageService.store(exeFile, "assignments/50")
        );

        assertTrue(ex.getMessage().contains("File extension not permitted"));
    }

    @Test
    @DisplayName("Rejects path traversal attempts in destination subdirectory")
    void store_RejectsPathTraversal() {
        byte[] content = "%PDF-1.7 Safe content".getBytes();
        MockMultipartFile file = new MockMultipartFile(
                "file", "Safe.pdf", "application/pdf", content
        );

        assertThrows(StorageException.class, () ->
                storageService.store(file, "../../outside/directory")
        );
    }
}
