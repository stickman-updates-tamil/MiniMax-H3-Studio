MINIMAX H3 STUDIO  -  MiniMax H3 video + sound on your own PC (free, no credits, no limit)
=========================================================================================
From the "Stickman Updates Tamil" YouTube tutorial  ->  youtube.com/@stickman-updates-tamil

NEEDS: Windows 10/11 and internet.
  Laptop mode : free, no account, no card. NVIDIA RTX 20xx / GTX 16xx or newer, 16 GB RAM, about 40 GB free disk,
                NVIDIA driver 580 or newer (https://www.nvidia.com/drivers).
                  8 GB VRAM : 864x480 (tested)
                  6 GB VRAM : 672x384 (about 13 min per 5 sec on an 8 GB card held to ~6 GB; no real 6 GB card tried yet)
                  4 GB VRAM : 512x288 (experimental, can run out of memory)
  Cloud mode  : any Windows laptop, no GPU needed - videos are made on Modal ($30 free credit every month;
                Modal asks for a card first).
  No NVIDIA GPU, a GTX 10xx or older, or under 4 GB VRAM? The setup installs Cloud mode only (small download).
  Note: 8 GB RAM is not 8 GB VRAM. VRAM is the memory on the NVIDIA graphics card.

SETUP (one time)
 1. Make a folder C:\AI and extract this zip there, so you have  C:\AI\MiniMax-H3-Studio
 2. Double-click  "1 - Setup (first time only).bat"
      - checks your GPU (NVIDIA + VRAM)
      - NVIDIA 8 GB+ : downloads ComfyUI portable, the ComfyUI-GGUF node and the 5 MiniMax H3 files (~32 GB)
      - NVIDIA 6 GB  : just press Enter = Laptop + Cloud  (or type C = Cloud only)
      - NVIDIA 4 GB  : type  L = Laptop + Cloud  or  C = Cloud only
      - no usable NVIDIA GPU: installs Cloud mode only (small Python + Modal, a few minutes) and tells you why
      - puts every file in the right folder by itself
      - if the internet breaks, just run it again: it continues where it stopped
      - if you already have ComfyUI portable in C:\AI or %USERPROFILE%\AI, it uses that one
 3. When it says ALL DONE, H3 Studio opens in the browser (http://127.0.0.1:7865).
    Next time: double-click "MiniMax H3 Studio" on your desktop (or "2 - Start H3 Studio.bat").

LAPTOP MODE IS NOT THERE / ONLY CLOUD SHOWS?
 The setup was finished as "Cloud only". Run "1 - Setup (first time only).bat" again:
  6 GB GPU: press Enter. 4 GB GPU: type L. It downloads the models and turns Laptop mode on.
 "Driver is not answering" or "The engine stopped while starting": update the NVIDIA driver, restart the PC, start again.
 "No module named imageio_ffmpeg": fixed. Download the new zip, extract it over the old folder, double-click "2 - Start H3 Studio.bat".
 Out of memory: More options > Laptop size > a smaller size, 5 sec, close the other apps.

MAKE A VIDEO
 1. Inputs (all three are optional)
      Image            - the first frame of the shot
      Petti video      - a rough box video (Blender previz): the camera and layout follow it
      Character sheet  - your hero / car / product (Cloud mode)
 2. Prompt  - in English: what happens, what sound, who says what
 3. Length  - 5 sec is the quick one on a laptop; the model makes 4 to 15 sec per shot
 4. Generate. The MP4 (with sound) is saved in  MiniMax-H3-Studio\app\outputs
 On an 8 GB laptop (16 GB RAM) a 5 sec shot takes about 10 minutes when little else is running,
 with or without a start image. With a browser and other apps open it can take 17-24 minutes,
 so close other apps before you click Generate. With a petti video: about 16-22 minutes.
 The first time you use a petti video, H3 Studio downloads one more file (2.3 GB).

CLOUD MODE (optional on an NVIDIA PC, the only mode without one): Modal, 48 GB GPU, 1344x768, about 4 minutes per shot
 1. Free account at https://modal.com  (Starter plan = $30 free credit every month). Modal asks for a card before
    you can use the credit; without one, Connect Modal stops at step 3 with "add a payment method".
 2. In Modal: Settings > Usage & Billing > set a Workspace budget (for example $29) so you are never charged.
 3. In H3 Studio press "Connect Modal" (a browser tab opens -> Authorize). The first connect copies the models
    inside Modal: 15-25 minutes, one time.
 4. Switch Laptop -> Cloud and Generate. (On a Cloud-only setup the Studio is already in Cloud mode.)
 H3 Studio shows the credit used this month (an estimate) and stops cloud jobs at $29.

USING COMFYUI DIRECTLY
 Start ComfyUI with run_nvidia_gpu.bat and load  workflow\MiniMax_H3_8GB.json  (File > Open). Write the prompt, Run.

MODEL FILES (if you want to download by hand)   ComfyUI\models\...
 text_encoders  qwen3vl_32b_minimax_h3_nvfp4_awq.safetensors          https://huggingface.co/Comfy-Org/MiniMax-H3
 vae            minimax_h3_video_vae_int8_convrot.safetensors          https://huggingface.co/Comfy-Org/MiniMax-H3
 vae            minimax_h3_audio_vae_fp32.safetensors                  https://huggingface.co/Comfy-Org/MiniMax-H3
 unet           minimax_h3_fl2va_pruned_fp8_Q4_0.gguf                  https://huggingface.co/molbal/MiniMax-H3-GGUF
 loras          minimax_h3_fl2v_turbo_8step_v1.0_comfyui_bf16.safetensors   https://huggingface.co/lightx2v/Minimax-h3-Turbo
 ComfyUI-GGUF needs "minimax_h3" in IMG_ARCH_LIST (loader.py); the setup adds it.

LICENCE: the MiniMax H3 weights are under the MiniMax H3 Community License (not an open-source licence).
 Read it before any commercial use: https://huggingface.co/MiniMaxAI/MiniMax-H3/blob/main/LICENSE
 - Not licensed in the European Union, the United Kingdom, South Korea and the USA (MiniMax takes requests from those regions).
 - Above 20 million US dollars of yearly revenue you need written permission from MiniMax.
 - Commercial products must show "MiniMax H3"; "Powered by MiniMax H3" is suggested.
 - Comfy's documentation also mentions a commercial licence sold through Comfy - check it too.
 This is general information, not legal advice. H3 Studio's own scripts: MIT licence (see the GitHub page).
 GitHub: https://github.com/stickman-updates-tamil/MiniMax-H3-Studio
