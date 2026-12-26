#!/bin/bash
# 双击运行：用这个文件夹里的源码生成 app，并替换已经装好的 app。写过的内容不会动。
# Double-click: builds the app from the source in this folder and replaces the installed one. Your writing is not touched.
cd "$(dirname "$0")" || exit 1
pause() { echo; read -r -p "按回车关闭 · Press Return to close " _; exit "${1:-0}"; }

echo "玉兰手帐 · Magnolia Planner"
echo "生成并安装 · Build and install"
echo

# 1. 工具：没有就请系统装上，装好后再双击一次
if ! xcode-select -p >/dev/null 2>&1 || ! xcrun --find swiftc >/dev/null 2>&1 || ! command -v python3 >/dev/null 2>&1; then
  echo "第一次使用，需要先装苹果的开发工具。马上会弹出安装窗口，点「安装」。"
  echo "装好后（大约几分钟），再双击一次这个文件。"
  echo
  echo "First time only: macOS needs its developer tools. A window will appear; click Install."
  echo "When it has finished (a few minutes), double-click this file again."
  xcode-select --install >/dev/null 2>&1
  pause
fi

# 2. 选版本
echo "要生成哪个版本？ Which version?"
echo "  1  中文版（玉兰手帐）"
echo "  2  English (Magnolia Planner)"
read -r -p "输入 1 或 2，按回车 · Type 1 or 2 and press Return: " pick
case "$pick" in
  2) APP="Magnolia Planner.app"; ID="local.yulan.planner.en"; FLAG="--en" ;;
  *) APP="玉兰手帐.app"; ID="local.yulan.planner"; FLAG="" ;;
esac

# 3. 生成
echo
echo "正在生成，大约需要一两分钟…… · Building, this takes a minute or two..."
if ! python3 build.py --mac $FLAG; then
  echo
  echo "没能生成。上面的提示说明了哪里出错。改回刚才的修改再试，或者在 GitHub 的 Issues 里把提示贴给我。"
  echo "The build failed; the messages above say why. Undo your last change and try again, or post them in Issues on GitHub."
  pause 1
fi

# 4. 换掉旧的 app：先正常退出（会把最后写的内容存好），再替换
if [ -n "$YULAN_INSTALL_TO" ]; then DEST="$YULAN_INSTALL_TO/$APP"   # 只给测试用 · for testing only
elif [ -d "$HOME/Applications/$APP" ]; then DEST="$HOME/Applications/$APP"
else DEST="/Applications/$APP"; fi
if [ -z "$YULAN_INSTALL_TO" ] && osascript -e "application id \"$ID\" is running" 2>/dev/null | grep -q true; then
  echo "先退出正在用的手帐…… · Quitting the planner first..."
  osascript -e "tell application id \"$ID\" to quit" >/dev/null 2>&1
  for _ in $(seq 1 30); do osascript -e "application id \"$ID\" is running" 2>/dev/null | grep -q true || break; sleep 1; done
  if osascript -e "application id \"$ID\" is running" 2>/dev/null | grep -q true; then
    echo "手帐还没退出，可能有一句话还没存好。请在手帐里处理完，再双击一次这个文件。"
    echo "The planner did not quit, maybe because something is not saved yet. Deal with it there, then double-click this file again."
    pause 1
  fi
fi
# 先把新的完整复制到旁边，成功了才删旧的、换上新的；中途失败时旧的 app 还在
rm -rf "$DEST.new" 2>/dev/null
if ! { ditto "build/$APP" "$DEST.new" 2>/dev/null && rm -rf "$DEST" 2>/dev/null && mv "$DEST.new" "$DEST" 2>/dev/null; }; then
  rm -rf "$DEST.new" 2>/dev/null
  echo "没能放进「应用程序」。已经打开 build 文件夹：把里面的 app 拖进「应用程序」，选「替换」就好。"
  echo "Could not put it into Applications. The build folder is now open: drag the app into Applications and choose Replace."
  open build
  pause 1
fi

echo
echo "好了。新的 app 在：$DEST"
echo "你写过的内容都还在。 · Done. Your writing is all still there."
[ -z "$YULAN_INSTALL_TO" ] && open "$DEST"
pause
