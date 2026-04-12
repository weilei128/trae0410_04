package com.example.blog.util;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.SerializationFeature;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;
import org.springframework.core.io.ClassPathResource;

import java.io.File;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

public class JsonFileUtil {
    private static final ObjectMapper objectMapper = new ObjectMapper()
            .registerModule(new JavaTimeModule())
            .disable(SerializationFeature.WRITE_DATES_AS_TIMESTAMPS);

    private static File getJsonFile() throws IOException {
        ClassPathResource resource = new ClassPathResource("articles.json");
        return resource.getFile();
    }

    public static List<com.example.blog.model.Article> readArticles() {
        try {
            File file = getJsonFile();
            if (file.length() == 0) {
                return new ArrayList<>();
            }
            return objectMapper.readValue(file, new TypeReference<List<com.example.blog.model.Article>>() {});
        } catch (IOException e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    public static void writeArticles(List<com.example.blog.model.Article> articles) {
        try {
            File file = getJsonFile();
            objectMapper.writerWithDefaultPrettyPrinter().writeValue(file, articles);
        } catch (IOException e) {
            e.printStackTrace();
        }
    }
}
