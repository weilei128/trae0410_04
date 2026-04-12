module.exports = {
  devServer: {
    port: 10032,
    proxy: {
      '/api': {
        target: 'http://localhost:10013',
        changeOrigin: true
      }
    }
  },
  // 生产环境配置
  publicPath: '/',
  outputDir: 'dist'
}
