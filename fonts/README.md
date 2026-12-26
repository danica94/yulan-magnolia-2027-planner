# 字体 · Fonts

**中文**

- `LXGWWenKai-Regular.ttf`：[霞鹜文楷](https://github.com/lxgw/LxgwWenKai) v1.530，写字的地方默认用它。许可证是 SIL Open Font License 1.1，原文见 [OFL.txt](OFL.txt)。这个字体不受本项目非商用许可证的限制。
- 想换成别的字体：把你有权使用的 `.ttf` 文件放到这个文件夹，改名为 `hand.ttf`，再运行一次 `python3 build.py`。有 `hand.ttf` 时会优先用它。
- 如果换了字体后觉得字太大或太粗，可以在 `web/book.html` 里调整 `size-adjust` 和 `--thin`。

**English**

- `LXGWWenKai-Regular.ttf`: [LXGW WenKai](https://github.com/lxgw/LxgwWenKai) v1.530, used for handwritten text by default. It is licensed under the SIL Open Font License 1.1; see [OFL.txt](OFL.txt). This font file is not covered by this project's noncommercial licence.
- To use another font, put a `.ttf` file you are licensed to use here, name it `hand.ttf`, and run `python3 build.py` again. `hand.ttf` takes priority when present.
- Adjust `size-adjust` and `--thin` in `web/book.html` if the text looks too large or too heavy.
