// PM2 配置文件示例
// 使用方法: cp ecosystem.config.example.js ecosystem.config.js
// 然后根据您的需求修改配置

module.exports = {
  apps: [
    {
      name: 'poly-sdk-main',
      script: 'pnpm',
      args: 'example:basic', // 或您要运行的脚本，例如: 'example:smart-money'
      cwd: '/opt/poly-sdk-main', // 修改为您的项目路径
      interpreter: '/usr/bin/bash',
      
      // 环境变量
      env: {
        NODE_ENV: 'production',
        // 添加您的环境变量
        // POLYMARKET_PRIVATE_KEY: 'your_private_key_here',
        // RPC_URL: 'https://polygon-rpc.com',
        // CHAIN_ID: '137',
      },
      
      // 日志配置
      error_file: './logs/err.log',
      out_file: './logs/out.log',
      log_date_format: 'YYYY-MM-DD HH:mm:ss Z',
      merge_logs: true,
      
      // 进程管理
      autorestart: true,
      watch: false, // 生产环境建议设为 false
      max_memory_restart: '1G',
      instances: 1,
      exec_mode: 'fork',
      
      // 重启策略
      min_uptime: '10s',
      max_restarts: 10,
      restart_delay: 4000,
    },
    
    // 可以添加多个应用配置
    // {
    //   name: 'poly-sdk-arbitrage',
    //   script: 'pnpm',
    //   args: 'example:arb-service',
    //   cwd: '/opt/poly-sdk-main',
    //   interpreter: '/usr/bin/bash',
    //   env: {
    //     NODE_ENV: 'production',
    //   },
    // },
  ],
};
