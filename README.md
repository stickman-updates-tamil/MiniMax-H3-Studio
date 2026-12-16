# MiniMax H3 Studio

One-click **MiniMax H3** for Windows: make **AI video with sound** (engine noise, sirens, dialogue, even Tamil speech) on your own **NVIDIA GPU laptop**, or on **Modal cloud** when you have no GPU.

From the Tamil tutorial on **[Stickman Updates Tamil](https://www.youtube.com/@stickman-updates-tamil)**.

**⬇ Download:** [MiniMax-H3-Studio.zip](https://github.com/stickman-updates-tamil/MiniMax-H3-Studio/raw/main/MiniMax-H3-Studio.zip) → extract → double-click **`1 - Setup (first time only).bat`**

## What it does
- Downloads ComfyUI portable, the ComfyUI-GGUF node and the MiniMax H3 files (~32 GB) and puts every file in the right folder
- Opens **H3 Studio** in your browser (`http://127.0.0.1:7865`): Image, *Petti video* (camera reference) and Character sheet inputs, prompt, 5–15 s length
- **Laptop mode (free, no account, no card):** 8 GB VRAM makes 864×480 (tested, about 10 minutes per 5 s shot with other apps closed); 6 GB makes 672×384 (rehearsed on an 8 GB card held to about 6 GB: 13 minutes per 5 s shot, not tried on a real 6 GB card yet); 4 GB makes 512×288 (experimental, can run out of memory)
- **Cloud mode (any laptop, no GPU needed):** Modal 48 GB GPU, 1344×768, about 4 minutes per shot, uses Modal's $30 monthly free credit (Modal asks for a card first) and stops at $29
- `PROMPTS.txt` has every prompt used in the video (police chase, tiger, Tamil talking head, product ad)

**📄 Manual setup guide (PDF, Tanglish): folders, files, workflow, step by step for 8 / 6 / 4 GB GPUs and no-GPU laptops:** [H3_Studio_Manual_Guide.pdf](https://github.com/stickman-updates-tamil/MiniMax-H3-Studio/raw/main/H3_Studio_Manual_Guide.pdf)

Full instructions: [`README.txt`](README.txt)

## Needs
Windows 10/11 and internet.

- **Laptop mode:** NVIDIA RTX 20xx / GTX 16xx or newer with at least 4 GB VRAM (8 GB tested and recommended) · driver 580 or newer · 16 GB RAM · ~40 GB free disk
- **Cloud mode:** any Windows laptop, no GPU needed. Videos are made on Modal ($30 free credit every month, needs a card on the Modal account).
- **Only Cloud mode shows?** Run `1 - Setup (first time only).bat` again. 6 GB GPU: press Enter. 4 GB GPU: type `L`.
- **No NVIDIA GPU, GTX 10xx or older, or under 4 GB VRAM?** The setup installs **Cloud mode only** (small download, no 40 GB models).
- 8 GB **RAM** is not 8 GB **VRAM**: VRAM is the memory on the NVIDIA graphics card.

## Licence
- H3 Studio scripts in this repo: MIT (see [`LICENSE`](LICENSE)).
- The **MiniMax H3 weights are not in this repo**; the setup downloads them. They are under the **MiniMax H3 Community License**, which is not an open-source licence: not licensed in the EU, UK, South Korea and USA; above $20M yearly revenue needs written permission from MiniMax; commercial products must show "MiniMax H3". Read it before commercial use: https://huggingface.co/MiniMaxAI/MiniMax-H3/blob/main/LICENSE
- Made with MiniMax H3. This is general information, not legal advice.
