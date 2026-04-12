module.exports = {
  publicPath: '/blog-10011/',
  devServer: {
    port: 10032,
    proxy: {
      '/api': {
        target: 'http://localhost:10011',
        changeOrigin: true
      }
    }
  }
}
