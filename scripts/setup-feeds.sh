#!/bin/sh

set -eu

if [ $# -ne 1 ]; then
	echo "usage: $0 <istoreos-dir>" >&2
	exit 1
fi

TREE=$1
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)

cd "$TREE"

rm -rf feeds/luci/applications/luci-app-ttyd \
	feeds/luci/applications/luci-app-sqm \
	feeds/luci/applications/luci-app-upnp \
	feeds/luci/applications/luci-app-package-manager \
	feeds/luci/applications/luci-app-autoreboot \
	feeds/luci/applications/luci-app-hd-idle \
	feeds/luci/applications/luci-app-samba4 \
	feeds/luci/applications/luci-app-smartdns \
	feeds/luci/applications/luci-app-adguardhome
rm -rf feeds/packages/net/smartdns feeds/packages/net/tailscale feeds/packages/lang/golang/golang1.26

rm -rf feeds/packages/lang/golang/golang1.27
mv package/lang/golang/golang1.27 feeds/packages/lang/golang/

rm -rf package/luci/luci-app-adguardhome
GIT_TERMINAL_PROMPT=0 git clone --depth 1 \
	https://github.com/wzdddyy/luci-app-adguardhome.git \
	package/luci/luci-app-adguardhome
rm -rf package/luci/luci-app-adguardhome/.git \
	package/luci/luci-app-adguardhome/.github \
	package/luci/luci-app-adguardhome/assets

# iStoreOS luci feed 不含 luci-app-openclash，从 ImmortalWrt 25.12 luci feed 稀疏检出单个包
rm -rf package/luci/luci-app-openclash .openclash-src
GIT_TERMINAL_PROMPT=0 git clone --depth 1 --filter=blob:none --sparse \
	-b openwrt-25.12 https://github.com/immortalwrt/luci.git .openclash-src
(cd .openclash-src && git sparse-checkout set applications/luci-app-openclash)
cp -r .openclash-src/applications/luci-app-openclash package/luci/luci-app-openclash
rm -rf .openclash-src

rm -rf package/ghboost
GIT_TERMINAL_PROMPT=0 git clone --depth 1 \
	https://github.com/wzdddyy/luci-app-ghboost.git \
	package/ghboost
rm -rf package/ghboost/.git package/ghboost/.github

# Explicitly source the retained plugins from upstream GitHub repos, not iStore feeds.
# openwrt/luci: SQM, UPnP, Package Manager
for app in luci-app-sqm luci-app-upnp luci-app-package-manager; do
	rm -rf "package/luci/$app"
	done
TREE_OWL=$(mktemp -d)
GIT_TERMINAL_PROMPT=0 git clone --depth 1 --filter=blob:none --sparse \
	-b openwrt-25.12 https://github.com/openwrt/luci.git "$TREE_OWL"
(cd "$TREE_OWL" && git sparse-checkout set \
	applications/luci-app-sqm applications/luci-app-upnp applications/luci-app-package-manager)
for app in luci-app-sqm luci-app-upnp luci-app-package-manager; do
	cp -r "$TREE_OWL/applications/$app" "package/luci/$app"
	# upstream Makefile uses ../../luci.mk (relative to feeds/luci/applications/<pkg>);
	# inside package/luci/<pkg> resolve it via TOPDIR instead.
	sed -i 's|^include \.\./\.\./luci\.mk$|include $(TOPDIR)/feeds/luci/luci.mk|' \
		"package/luci/$app/Makefile"
	done
rm -rf "$TREE_OWL"

# immortalwrt/luci: Autoreboot
TREE_IWT=$(mktemp -d)
GIT_TERMINAL_PROMPT=0 git clone --depth 1 --filter=blob:none --sparse \
	-b openwrt-25.12 https://github.com/immortalwrt/luci.git "$TREE_IWT"
(cd "$TREE_IWT" && git sparse-checkout set applications/luci-app-autoreboot)
cp -r "$TREE_IWT/applications/luci-app-autoreboot" package/luci/luci-app-autoreboot
sed -i 's|^include \.\./\.\./luci\.mk$|include $(TOPDIR)/feeds/luci/luci.mk|' \
	package/luci/luci-app-autoreboot/Makefile
rm -rf "$TREE_IWT"

# gdy666/luci-app-lucky: Lucky + its LuCI app
TREE_LUCKY=$(mktemp -d)
GIT_TERMINAL_PROMPT=0 git clone --depth 1 --filter=blob:none --sparse \
	-b main https://github.com/gdy666/luci-app-lucky.git "$TREE_LUCKY"
(cd "$TREE_LUCKY" && git sparse-checkout set luci-app-lucky lucky)
cp -r "$TREE_LUCKY/luci-app-lucky" package/luci/luci-app-lucky
cp -r "$TREE_LUCKY/lucky" package/luci/lucky
rm -rf "$TREE_LUCKY"

for p in "$REPO_DIR"/patches/*.patch; do
	patch -p1 -i "$p"
done


LUCI_ZH_PO=feeds/luci/modules/luci-base/po/zh_Hans/base.po
if [ -f "$LUCI_ZH_PO" ]; then
	for _pair in 'About|关于' 'Temperature|温度' 'Donation QR Code|赞赏码'; do
		_msgid=${_pair%%|*}
		_msgstr=${_pair#*|}
		if ! grep -qxF "msgid \"$_msgid\"" "$LUCI_ZH_PO"; then
			printf '\nmsgid "%s"\nmsgstr "%s"\n' "$_msgid" "$_msgstr" >> "$LUCI_ZH_PO"
		fi
	done
fi

UPNP_ZH_PO=feeds/luci/applications/luci-app-upnp/po/zh_Hans/upnp.po
if [ -f "$UPNP_ZH_PO" ]; then
	sed -i '/^msgid "UPnP IGD & PCP"$/,/^msgstr /s/^msgstr .*/msgstr "端口映射"/' "$UPNP_ZH_PO"
fi
