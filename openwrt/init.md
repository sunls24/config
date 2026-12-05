1. delete pkg: luci-app-attendedsysupgrade
2. add pkg:
   luci-i18n-base-zh-cn luci-i18n-firewall-zh-cn luci-i18n-package-manager-zh-cn
   kmod-tun kmod-nft-queue kmod-tcp-bbr
3. theme:
   https://github.com/eamonxg/luci-theme-aurora
   https://github.com/eamonxg/luci-app-aurora-config
4. rm -rf /etc/profile.d/apk-cheatsheet.sh
5. ddns / sing-box:
   - `ddns`: 脚本放 `/root/ddns/`，`ddns.hotplug` → `/etc/hotplug.d/iface/99-ddns`
   - `sing-box`: 程序与配置放 `/root/sb/`，`sb.procd` → `/etc/init.d/sb`（不 `enable`），`sb.hotplug` → `/etc/hotplug.d/iface/99-sb`；重载防火墙后需重启 `sb`
   - `pro` 代理子网（网桥 `br-pro`，对应 `include_interface`）: 加入防火墙 `lan` zone，DHCP 关本地 DNS（`dns_service=0`），下发 DHCP Option `6,198.18.0.2`（让客户端 DNS 走 `sbtun`）
6. authorized_keys:
   curl -fsSL https://raw.githubusercontent.com/sunls24/config/main/authorized_keys -o /etc/dropbear/authorized_keys && chmod 600 /etc/dropbear/authorized_keys
7. `/etc/sysupgrade.conf`:
   ```text
   /etc/hotplug.d/iface/99-ddns
   /etc/hotplug.d/iface/99-sb
   /etc/init.d/sb
   /root/ddns/
   /root/sb/
   ```
8. 通用配置:
   - `/etc/sysctl.conf`: `net.core.default_qdisc=fq_codel`、`net.ipv4.tcp_congestion_control=bbr`、`net.ipv4.tcp_fastopen=3`
   - 阿里云 NTP、`dnsmasq` `cachesize=4000`、防火墙 `flow_offloading`、定时重启 `0 4 * * 5 /sbin/reboot`
