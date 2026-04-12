<template>
  <div class="new-article">
    <router-link to="/">← 返回首页</router-link>
    
    <h1>新增文章</h1>
    
    <form @submit.prevent="submitArticle">
      <div class="form-group">
        <label>标题：</label>
        <input v-model="article.title" type="text" required placeholder="请输入文章标题">
      </div>
      
      <div class="form-group">
        <label>内容：</label>
        <textarea v-model="article.content" required placeholder="请输入文章内容"></textarea>
      </div>
      
      <button type="submit">提交文章</button>
    </form>
  </div>
</template>

<script>
import articleApi from '../api/article'

export default {
  name: 'NewArticle',
  data() {
    return {
      article: {
        title: '',
        content: ''
      }
    }
  },
  methods: {
    async submitArticle() {
      if (!this.article.title.trim() || !this.article.content.trim()) {
        alert('标题和内容不能为空')
        return
      }
      
      try {
        await articleApi.createArticle(this.article)
        this.$router.push('/')
      } catch (error) {
        console.error('提交文章失败:', error)
        alert('提交失败，请重试')
      }
    }
  }
}
</script>

<style scoped>
.new-article {
  background: white;
  border-radius: 8px;
  padding: 30px;
}

.form-group {
  margin-bottom: 20px;
}

label {
  display: block;
  margin-bottom: 5px;
  font-weight: bold;
}

button[type="submit"] {
  margin-top: 10px;
}
</style>
