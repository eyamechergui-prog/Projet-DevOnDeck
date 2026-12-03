package com.devondeck.backend.service;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.server.ResponseStatusException;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.Locale;
import java.util.Set;
import java.util.UUID;

@Service
public class FileStorageService {

    private static final long MAX_IMAGE_BYTES = 5L * 1024 * 1024;
    private static final long MAX_RESUME_BYTES = 10L * 1024 * 1024;

    private static final Set<String> IMAGE_EXTENSIONS = Set.of(".png", ".jpg", ".jpeg", ".webp");
    private static final Set<String> IMAGE_MIME_TYPES = Set.of("image/png", "image/jpeg", "image/webp");

    private static final Set<String> RESUME_EXTENSIONS = Set.of(".pdf", ".doc", ".docx");
    private static final Set<String> RESUME_MIME_TYPES = Set.of(
            "application/pdf",
            "application/msword",
            "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
    );

    private final Path uploadRoot;

    public FileStorageService(@Value("${app.upload.dir:uploads}") String uploadDir) {
        this.uploadRoot = Paths.get(uploadDir).toAbsolutePath().normalize();
    }

    public String storeImage(MultipartFile file, String subfolder) {
        return storeFile(file, subfolder, IMAGE_EXTENSIONS, IMAGE_MIME_TYPES, MAX_IMAGE_BYTES,
                "Format d'image non supporté (PNG, JPG, JPEG ou WEBP uniquement, max 5 Mo).");
    }

    public String storeResume(MultipartFile file, String subfolder) {
        return storeFile(file, subfolder, RESUME_EXTENSIONS, RESUME_MIME_TYPES, MAX_RESUME_BYTES,
                "Format de CV non supporté (PDF, DOC ou DOCX uniquement, max 10 Mo).");
    }

    private String storeFile(
            MultipartFile file,
            String subfolder,
            Set<String> allowedExtensions,
            Set<String> allowedMimeTypes,
            long maxBytes,
            String validationMessage) {

        if (file == null || file.isEmpty()) {
            return null;
        }

        if (file.getSize() > maxBytes) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, validationMessage);
        }

        String originalName = file.getOriginalFilename() == null ? "" : file.getOriginalFilename();
        String extension = extractExtension(originalName);
        String contentType = file.getContentType() == null
                ? ""
                : file.getContentType().toLowerCase(Locale.ROOT);

        if (!allowedExtensions.contains(extension) || (!contentType.isEmpty() && !allowedMimeTypes.contains(contentType))) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, validationMessage);
        }

        String safeFolder = subfolder.replaceAll("[^a-zA-Z0-9_-]", "");
        Path targetDirectory = uploadRoot.resolve(safeFolder).normalize();
        if (!targetDirectory.startsWith(uploadRoot)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Chemin de destination invalide.");
        }

        String storedFileName = UUID.randomUUID() + extension;
        Path targetPath = targetDirectory.resolve(storedFileName).normalize();
        if (!targetPath.startsWith(targetDirectory)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Nom de fichier invalide.");
        }

        try {
            Files.createDirectories(targetDirectory);
            try (InputStream inputStream = file.getInputStream()) {
                Files.copy(inputStream, targetPath, StandardCopyOption.REPLACE_EXISTING);
            }
            return safeFolder + "/" + storedFileName;
        } catch (IOException ex) {
            throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Erreur lors de l'enregistrement du fichier.");
        }
    }

    private String extractExtension(String filename) {
        int dotIndex = filename.lastIndexOf('.');
        if (dotIndex < 0) {
            return "";
        }
        return filename.substring(dotIndex).toLowerCase(Locale.ROOT);
    }
}
