module.exports = {
  devServer: {
    port: 10012,
    proxy: {
      '/api': {
        target: 'http://localhost:10012',
        changeOrigin: true
      }
    }
  }
}
