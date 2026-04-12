module.exports = {
  devServer: {
    port: 10032,
    proxy: {
      '/api': {
        target: 'http://localhost:10031',
        changeOrigin: true
      }
    }
  }
}
