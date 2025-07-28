#!/bin/bash

set -e

echo -e "\n🌐 [KSpeeder] 通用安装脚本\n"

# 检查是否为 root
if [ "$EUID" -ne 0 ]; then
  echo "❌ 请以 root 用户运行此脚本。"
  exit 1
fi

# 检测系统类型
detect_os() {
  if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS=$ID
  elif [ -f /etc/openwrt_release ]; then
    OS="openwrt"
  else
    OS=$(uname -s)
  fi
  echo "🔍 系统检测: $OS"
}

# 安装 Docker
install_docker() {
  if command -v docker &> /dev/null; then
    echo "✅ Docker 已安装"
    return
  fi

  echo "📦 安装 Docker 中..."
  case "$OS" in
    ubuntu|debian)
      apt update
      apt install -y ca-certificates curl gnupg lsb-release
      curl -fsSL https://get.docker.com | bash
      ;;
    centos|fedora|rocky)
      yum install -y yum-utils
      yum-config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo
      yum install -y docker-ce docker-ce-cli containerd.io
      ;;
    openwrt)
      opkg update
      opkg install docker dockerd docker-compose
      /etc/init.d/dockerd enable
      /etc/init.d/dockerd start
      ;;
    alpine)
      apk add docker
      rc-update add docker boot
      service docker start
      ;;
    *)
      echo "❌ 暂不支持该系统自动安装 Docker，请手动安装后再运行此脚本"
      exit 1
      ;;
  esac
  systemctl enable docker || true
  systemctl start docker || true
}

# 安装 docker-compose
install_compose() {
  if command -v docker-compose &> /dev/null; then
    echo "✅ docker-compose 已安装"
    return
  fi

  echo "📦 安装 docker-compose..."
  curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" \
    -o /usr/local/bin/docker-compose
  chmod +x /usr/local/bin/docker-compose
  ln -s /usr/local/bin/docker-compose /usr/bin/docker-compose || true
}

# 写入 docker-compose.yml
generate_compose() {
  echo -e "\n🛠️ 生成配置文件..."
  mkdir -p /opt/kspeeder
  cd /opt/kspeeder

  read -p "请输入 Web 管理端口（默认 5443）: " PORT
  PORT=${PORT:-5443}

  echo -e "\n📁 挂载路径设置（用于存储配置和缓存）"

  read -p "请输入配置文件挂载路径（例如 /etc/kspeeder/config）: " CONFIG_PATH
  if [ ! -d "$CONFIG_PATH" ]; then
    read -p "路径不存在，是否创建？(y/n): " create_config
    [[ "$create_config" == "y" || "$create_config" == "Y" ]] && mkdir -p "$CONFIG_PATH"
  fi

  read -p "请输入数据缓存挂载路径（例如 /var/lib/kspeeder/data）: " DATA_PATH
  if [ ! -d "$DATA_PATH" ]; then
    read -p "路径不存在，是否创建？(y/n): " create_data
    [[ "$create_data" == "y" || "$create_data" == "Y" ]] && mkdir -p "$DATA_PATH"
  fi

  # 写入 compose 文件
  cat <<EOF > docker-compose.yml
version: '3'
services:
  kspeeder:
    image: linkease/kspeeder:latest
    container_name: kspeeder
    network_mode: bridge
    ports:
      - "$PORT:5443"
    restart: unless-stopped
    environment:
      - TZ=Asia/Shanghai
    volumes:
      - $CONFIG_PATH:/kspeeder-config
      - $DATA_PATH:/kspeeder-data
EOF
}


# 启动容器
start_container() {
  echo -e "\n🚀 启动 KSpeeder 容器..."
  docker-compose up -d
  echo -e "\n🎉 KSpeeder 已部署成功！"
  echo "👉 请访问：http://$(hostname -I | awk '{print $1}'):$PORT"
}

main() {
  detect_os
  install_docker
  install_compose
  generate_compose
  start_container
}

main
