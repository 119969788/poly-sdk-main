#!/bin/bash

# poly-sdk-main 腾讯云自动安装脚本
# 使用方法: bash install-tencent-cloud.sh

set -e  # 遇到错误立即退出

echo "=========================================="
echo "poly-sdk-main 腾讯云自动安装脚本"
echo "=========================================="
echo ""

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 检测操作系统
detect_os() {
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        OS=$ID
        VER=$VERSION_ID
    elif type lsb_release >/dev/null 2>&1; then
        OS=$(lsb_release -si | tr '[:upper:]' '[:lower:]')
        VER=$(lsb_release -sr)
    else
        echo -e "${RED}无法检测操作系统${NC}"
        exit 1
    fi
    echo -e "${GREEN}检测到操作系统: $OS $VER${NC}"
}

# 检查是否为 root 用户
check_root() {
    if [ "$EUID" -ne 0 ]; then 
        echo -e "${YELLOW}警告: 建议使用 root 用户运行此脚本${NC}"
        echo "继续执行..."
    fi
}

# 更新系统包
update_system() {
    echo ""
    echo -e "${GREEN}[1/8] 更新系统包...${NC}"
    if [ "$OS" = "ubuntu" ] || [ "$OS" = "debian" ]; then
        apt update && apt upgrade -y
    elif [ "$OS" = "centos" ] || [ "$OS" = "rhel" ]; then
        if command -v dnf &> /dev/null; then
            dnf update -y
        else
            yum update -y
        fi
    fi
    echo -e "${GREEN}✓ 系统包更新完成${NC}"
}

# 安装基础工具
install_basic_tools() {
    echo ""
    echo -e "${GREEN}[2/8] 安装基础工具 (Git, curl, wget)...${NC}"
    if [ "$OS" = "ubuntu" ] || [ "$OS" = "debian" ]; then
        apt install -y git curl wget build-essential
    elif [ "$OS" = "centos" ] || [ "$OS" = "rhel" ]; then
        if command -v dnf &> /dev/null; then
            dnf install -y git curl wget gcc gcc-c++ make
        else
            yum install -y git curl wget gcc gcc-c++ make
        fi
    fi
    echo -e "${GREEN}✓ 基础工具安装完成${NC}"
}

# 安装 Node.js
install_nodejs() {
    echo ""
    echo -e "${GREEN}[3/8] 安装 Node.js...${NC}"
    
    # 检查 Node.js 是否已安装
    if command -v node &> /dev/null; then
        NODE_VERSION=$(node --version | cut -d'v' -f2 | cut -d'.' -f1)
        if [ "$NODE_VERSION" -ge 18 ]; then
            echo -e "${GREEN}✓ Node.js 已安装: $(node --version)${NC}"
            return
        else
            echo -e "${YELLOW}Node.js 版本过低，需要升级${NC}"
        fi
    fi
    
    # 安装 Node.js 18
    if [ "$OS" = "ubuntu" ] || [ "$OS" = "debian" ]; then
        curl -fsSL https://deb.nodesource.com/setup_18.x | bash -
        apt install -y nodejs
    elif [ "$OS" = "centos" ] || [ "$OS" = "rhel" ]; then
        curl -fsSL https://rpm.nodesource.com/setup_18.x | bash -
        if command -v dnf &> /dev/null; then
            dnf install -y nodejs
        else
            yum install -y nodejs
        fi
    fi
    
    echo -e "${GREEN}✓ Node.js 安装完成: $(node --version)${NC}"
}

# 安装 pnpm
install_pnpm() {
    echo ""
    echo -e "${GREEN}[4/8] 安装 pnpm...${NC}"
    
    # 检查 pnpm 是否已安装
    if command -v pnpm &> /dev/null; then
        echo -e "${GREEN}✓ pnpm 已安装: $(pnpm --version)${NC}"
        return
    fi
    
    # 使用独立安装脚本安装 pnpm
    curl -fsSL https://get.pnpm.io/install.sh | sh -
    
    # 重新加载环境变量
    export PNPM_HOME="$HOME/.local/share/pnpm"
    export PATH="$PNPM_HOME:$PATH"
    
    # 验证安装
    if command -v pnpm &> /dev/null; then
        echo -e "${GREEN}✓ pnpm 安装完成: $(pnpm --version)${NC}"
    else
        echo -e "${YELLOW}警告: pnpm 可能未正确添加到 PATH，请手动执行:${NC}"
        echo "export PNPM_HOME=\"\$HOME/.local/share/pnpm\""
        echo "export PATH=\"\$PNPM_HOME:\$PATH\""
        echo "或重新登录终端"
    fi
}

# 克隆项目
clone_project() {
    echo ""
    echo -e "${GREEN}[5/8] 克隆项目仓库...${NC}"
    
    PROJECT_DIR="/opt/poly-sdk-main"
    
    if [ -d "$PROJECT_DIR" ]; then
        echo -e "${YELLOW}项目目录已存在: $PROJECT_DIR${NC}"
        read -p "是否删除并重新克隆? (y/N): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            rm -rf "$PROJECT_DIR"
        else
            echo -e "${GREEN}使用现有项目目录${NC}"
            cd "$PROJECT_DIR"
            return
        fi
    fi
    
    cd /opt
    git clone https://github.com/119969788/poly-sdk-main.git
    cd "$PROJECT_DIR"
    echo -e "${GREEN}✓ 项目克隆完成${NC}"
}

# 安装项目依赖
install_dependencies() {
    echo ""
    echo -e "${GREEN}[6/8] 安装项目依赖...${NC}"
    
    # 确保 pnpm 在 PATH 中
    export PNPM_HOME="$HOME/.local/share/pnpm"
    export PATH="$PNPM_HOME:$PATH"
    
    # 如果 pnpm 仍然不可用，使用 npm 安装
    if ! command -v pnpm &> /dev/null; then
        echo -e "${YELLOW}pnpm 不可用，使用 npm 安装 pnpm...${NC}"
        npm install -g pnpm
    fi
    
    pnpm install
    echo -e "${GREEN}✓ 依赖安装完成${NC}"
}

# 构建项目
build_project() {
    echo ""
    echo -e "${GREEN}[7/8] 构建项目...${NC}"
    
    export PNPM_HOME="$HOME/.local/share/pnpm"
    export PATH="$PNPM_HOME:$PATH"
    
    pnpm build
    
    if [ -d "dist" ]; then
        echo -e "${GREEN}✓ 项目构建完成${NC}"
    else
        echo -e "${RED}✗ 构建失败: dist 目录不存在${NC}"
        exit 1
    fi
}

# 安装 PM2 (可选)
install_pm2() {
    echo ""
    echo -e "${GREEN}[8/8] 安装 PM2 (进程管理器)...${NC}"
    
    export PNPM_HOME="$HOME/.local/share/pnpm"
    export PATH="$PNPM_HOME:$PATH"
    
    if command -v pnpm &> /dev/null; then
        pnpm add -g pm2
    else
        npm install -g pm2
    fi
    
    echo -e "${GREEN}✓ PM2 安装完成${NC}"
    echo ""
    echo -e "${YELLOW}提示: 使用以下命令管理应用:${NC}"
    echo "  pm2 start ecosystem.config.js  # 启动应用"
    echo "  pm2 status                    # 查看状态"
    echo "  pm2 logs                      # 查看日志"
    echo "  pm2 stop poly-sdk-main        # 停止应用"
}

# 显示完成信息
show_completion() {
    echo ""
    echo "=========================================="
    echo -e "${GREEN}安装完成！${NC}"
    echo "=========================================="
    echo ""
    echo "项目位置: /opt/poly-sdk-main"
    echo ""
    echo "下一步操作:"
    echo "1. 进入项目目录:"
    echo "   cd /opt/poly-sdk-main"
    echo ""
    echo "2. 配置环境变量 (如需要):"
    echo "   nano .env"
    echo ""
    echo "3. 运行示例:"
    echo "   pnpm example:basic"
    echo ""
    echo "4. 使用 PM2 运行 (生产环境):"
    echo "   pm2 start ecosystem.config.js"
    echo "   pm2 save"
    echo "   pm2 startup"
    echo ""
    echo "详细文档请查看: 腾讯云安装指南.md"
    echo ""
}

# 主函数
main() {
    detect_os
    check_root
    
    update_system
    install_basic_tools
    install_nodejs
    install_pnpm
    clone_project
    install_dependencies
    build_project
    
    read -p "是否安装 PM2 进程管理器? (Y/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Nn]$ ]]; then
        install_pm2
    fi
    
    show_completion
}

# 运行主函数
main
