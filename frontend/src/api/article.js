import axios from 'axios'

const API_URL = 'http://localhost:10031/api/articles'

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
