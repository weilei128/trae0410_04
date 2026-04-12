import axios from 'axios'

// 生产环境使用相对路径，通过 Nginx 代理到后端
const API_URL = process.env.NODE_ENV === 'production' 
  ? '/api/articles'
  : 'http://localhost:10013/api/articles'

export default {
  getAllArticles() {
    return axios.get(API_URL)
  },
  
  getArticleById(id) {
    return axios.get(`${API_URL}/${id}`)
  },
  
  createArticle(article) {
    return axios.post(API_URL, article)
  },
  
  deleteArticle(id) {
    return axios.delete(`${API_URL}/${id}`)
  }
}
