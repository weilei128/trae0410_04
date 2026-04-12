package com.example.blog.controller;

import com.example.blog.model.Article;
import com.example.blog.util.JsonFileUtil;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.Comparator;
import java.util.List;
import java.util.Optional;

@RestController
@RequestMapping("/api/articles")
@CrossOrigin(origins = "*")
public class ArticleController {

    @GetMapping
    public List<Article> getAllArticles() {
        List<Article> articles = JsonFileUtil.readArticles();
        articles.sort(Comparator.comparing(Article::getCreateTime).reversed());
        return articles;
    }

    @GetMapping("/{id}")
    public Article getArticleById(@PathVariable Long id) {
        List<Article> articles = JsonFileUtil.readArticles();
        Optional<Article> article = articles.stream()
                .filter(a -> a.getId().equals(id))
                .findFirst();
        return article.orElse(null);
    }

    @PostMapping
    public Article createArticle(@RequestBody Article article) {
        List<Article> articles = JsonFileUtil.readArticles();
        
        Long maxId = articles.stream()
                .mapToLong(Article::getId)
                .max()
                .orElse(0L);
        
        article.setId(maxId + 1);
        article.setCreateTime(LocalDateTime.now());
        
        articles.add(article);
        JsonFileUtil.writeArticles(articles);
        
        return article;
    }

    @DeleteMapping("/{id}")
    public boolean deleteArticle(@PathVariable Long id) {
        List<Article> articles = JsonFileUtil.readArticles();
        boolean removed = articles.removeIf(a -> a.getId().equals(id));
        
        if (removed) {
            JsonFileUtil.writeArticles(articles);
        }
        
        return removed;
    }
}
