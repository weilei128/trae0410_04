<template>
  <div class="article-detail">
    <router-link to="/">← 返回首页</router-link>
    
    <div v-if="article">
      <h1>{{ article.title }}</h1>
      <div class="article-meta">
        发布时间：{{ formatTime(article.createTime) }}
      </div>
      <div class="article-content">
        {{ article.content }}
      </div>
    </div>
    
    <div v-else class="loading">
      加载中...
    </div>
  </div>
</template>

<script>
import articleApi from '../api/article'

export default {
  name: 'ArticleDetail',
  data() {
    return {
      article: null
    }
  },
  mounted() {
    this.loadArticle()
  },
  methods: {
    async loadArticle() {
      const id = this.$route.params.id
      try {
        const response = await articleApi.getArticleById(id)
        this.article = response.data
      } catch (error) {
        console.error('加载文章失败:', error)
      }
    },
    formatTime(time) {
      if (!time) return ''
      const date = new Date(time)
      return date.toLocaleString('zh-CN')
    }
  }
}
</script>

<style scoped>
.article-detail {
  background: white;
  border-radius: 8px;
  padding: 30px;
}

.article-meta {
  color: #999;
  margin: 10px 0 30px 0;
  font-size: 14px;
}

.article-content {
  line-height: 1.8;
  white-space: pre-wrap;
  word-wrap: break-word;
}

.loading {
  text-align: center;
  padding: 40px;
  color: #999;
}
</style>
