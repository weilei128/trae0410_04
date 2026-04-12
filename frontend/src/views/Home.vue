<template>
  <div class="home">
    <h1>博客文章</h1>
    <router-link to="/new">
      <button class="new-article-btn">新增文章</button>
    </router-link>
    
    <div v-if="articles.length === 0" class="empty">
      暂无文章
    </div>
    
    <div v-else class="article-list">
      <div v-for="article in articles" :key="article.id" class="article-item">
        <router-link :to="`/article/${article.id}`" class="article-title">
          {{ article.title }}
        </router-link>
        <div class="article-time">
          {{ formatTime(article.createTime) }}
        </div>
        <button @click="deleteArticle(article.id)" class="delete-btn">删除</button>
      </div>
    </div>
  </div>
</template>

<script>
import articleApi from '../api/article'

export default {
  name: 'Home',
  data() {
    return {
      articles: []
    }
  },
  mounted() {
    this.loadArticles()
  },
  methods: {
    async loadArticles() {
      try {
        const response = await articleApi.getAllArticles()
        this.articles = response.data
      } catch (error) {
        console.error('加载文章失败:', error)
      }
    },
    formatTime(time) {
      if (!time) return ''
      const date = new Date(time)
      return date.toLocaleString('zh-CN')
    },
    async deleteArticle(id) {
      if (confirm('确定要删除这篇文章吗？')) {
        try {
          await articleApi.deleteArticle(id)
          this.loadArticles()
        } catch (error) {
          console.error('删除文章失败:', error)
        }
      }
    }
  }
}
</script>

<style scoped>
.new-article-btn {
  margin-bottom: 20px;
}

.empty {
  text-align: center;
  color: #999;
  padding: 40px;
}

.article-list {
  background: white;
  border-radius: 8px;
  padding: 20px;
}

.article-item {
  padding: 15px 0;
  border-bottom: 1px solid #eee;
  display: flex;
  align-items: center;
  gap: 15px;
}

.article-item:last-child {
  border-bottom: none;
}

.article-title {
  flex: 1;
  font-size: 18px;
  font-weight: bold;
}

.article-time {
  color: #999;
  font-size: 14px;
}

.delete-btn {
  background-color: #ff4d4f;
  padding: 5px 15px;
  font-size: 12px;
}

.delete-btn:hover {
  background-color: #d9363e;
}
</style>
