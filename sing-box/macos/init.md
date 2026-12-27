1. 部署到 `/opt/sb/`（以 `root` 运行使 `route_exclude_address_set: "cnip"` 生效，`sbd` 通过 `scutil` 写入内存态 DNS，退出自动还原）：
   ```bash
   sudo mkdir -p /opt/sb
   sudo curl -fsSL https://raw.githubusercontent.com/sunls24/config/main/sing-box/macos/sbd -o /opt/sb/sbd && sudo chmod 755 /opt/sb/sbd
   sudo curl -fsSL https://raw.githubusercontent.com/sunls24/config/main/sing-box/macos/com.sunls.sing-box.plist -o /Library/LaunchDaemons/com.sunls.sing-box.plist
   mkdir -p ~/.local/bin && ln -sfn /opt/sb/sbd ~/.local/bin/sbd
   sudo install -o root -g wheel -m 644 /path/to/sing-box.json /opt/sb/config.json
   sbd up
   ```
2. 日常管理（启动前先退出 SFM；日志 `/opt/sb/sing-box.log`，无参数执行 `sbd` 查看帮助）：
   ```bash
   sbd start | stop | restart | status | log | check | up
   ```
