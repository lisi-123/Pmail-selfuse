#!/bin/bash

PORT=25

echo "========== 检查 ${PORT} 端口 =========="

PIDS=$(ss -lntpH "sport = :$PORT" | grep -oP 'pid=\K[0-9]+' | sort -u)

if [ -z "$PIDS" ]; then
    echo "25 端口未被占用，无需处理。"
    exit 0
fi

for PID in $PIDS; do
    PROCESS=$(ps -p "$PID" -o comm=)
    echo
    echo "发现占用进程：$PROCESS (PID: $PID)"

    # 查找所属 systemd 服务
    SERVICE=$(systemctl status "$PID" 2>/dev/null | grep -oP 'Loaded: loaded \K[^;]+' | head -n1)

    if [ -n "$SERVICE" ]; then
        echo "对应服务：$SERVICE"
        systemctl disable --now "$SERVICE"
        echo "已停止并禁止开机启动：$SERVICE"
    else
        echo "未找到对应 systemd 服务，尝试停止进程。"
        kill "$PID"
    fi
done

echo
echo "========== 最终检查 =========="

ss -lntp "sport = :$PORT"

echo "检查完成。"
