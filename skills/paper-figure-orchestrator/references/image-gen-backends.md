# Image Generation Backends & Fallback Playbook

Reference options for generating **Phase 4 visual blueprints** and **Phase 5 standalone high-resolution icons/motifs** (`≥ 256–600 px`, isolated on white, zero text). Always check your target venue's AI-assistance disclosure policy (note: API outputs from providers like Google include invisible watermarks such as SynthID).

## Selection Matrix

| Backend | Cost / Access | Best For | Integration Notes |
| :--- | :--- | :--- | :--- |
| **Built-in Harness Tool** | Included in plan | Fastest integrated loop | Antigravity `image-generator` subagent, Codex `$imagegen`, or equivalent built-in MCP tool. |
| **Google AI Studio / Gemini API** | Pay-as-you-go (verify quota!) | OpenCode, custom scripts, Gemini-native editing | Connect via `GEMINI_API_KEY` (e.g., OpenCode `/connect Google`). Legacy standalone Imagen endpoints were shut down in mid-2026; use native Gemini image models (e.g., `gemini-3.1-flash-image` / `gemini-nano-banana-*`) with `responseModalities: ["TEXT", "IMAGE"]`. **Free-tier caveat**: AI Studio's *text* models have a free tier, but *image generation* endpoints commonly return `Quota exceeded (limit: 0)` unless a billing profile is linked. |
| **OpenRouter Unified Image API** | Pay-per-image | One key across Flux, OpenAI, Google, Recraft, Qwen, etc. | `POST /api/v1/images` (dynamic model list: `GET /api/v1/images/models`). Supports server-side `openrouter:image_generation` tool calling for text-only LLMs. |
| **Venice AI** | Credits / pay-as-you-go / x402 | Privacy-first / zero-data-retention | Drop-in OpenAI-compatible `POST /api/v1/images/generations` and native `POST /api/v1/image/generate` (Flux, SD 3.5, Ideogram + `style_preset`). |
| **Local Hugging Face (`diffusers`)** | Free (uses local GPU/CPU) | Offline / private / zero API cost | Python `diffusers` with `enable_model_cpu_offload()` or quantized low-VRAM models (e.g., FLUX Klein / SD variants). For zero-Python browser execution on WebGPU, `Diffusers.js` runs locally with no server or API key. |
| **Cloud GPU via MCP (Colab / Kaggle)** | Free tier / quota | Low-VRAM laptops running HF `diffusers` | Agent writes and executes a notebook cell via **Google Colab MCP (`colab-mcp`)**, VS Code Colab integration, or **Kaggle MCP (`kaggle-mcp`)**, downloads resulting PNGs into `fig_work/references/` or `fig_work/assets/<fig>/`. |
| **SSH to RunPod / Remote GPU** | Existing pod or remote desktop cost | Full-VRAM FLUX/SD/custom models via SSH | Agent invokes a remote Python `diffusers` script (or local ComfyUI/API forwarded over SSH) on a user-configured host alias in `~/.ssh/config` (e.g., `ssh gpu-box`), then pulls outputs via `scp`/`rsync` into `fig_work/references/` or `fig_work/assets/<fig>/`. **Hygiene**: never commit host IPs, ports, or keys; keep SSH keys in your agent/config; ask before installing packages remotely, and remind the user to stop/terminate metered pods (e.g., RunPod) once asset generation finishes. |
| **Zero-API Manual Handoff** | Free web UI | No API key, no GPU, no plan | Agent prints exact, copy-paste-ready prompts (locked palette hex codes, flat academic vector look, clean white background, zero text for icons) + target filenames (`fig_work/references/<fig>.png` or `fig_work/assets/<fig>/<icon>.png`), **pauses cleanly**, and resumes once the user drops the images in place. |

## Manual Handoff Prompt Format (When Pausing for User)

Always give the user a numbered batch so they can generate everything in one sitting:
- **Save path**: exact target filename (e.g., `fig_work/assets/fig1/motif_encoder.png`)
- **Aspect ratio / framing**: e.g., `1:1 centered isolated icon, generous white margin` or `16:9 clean white canvas`
- **Style lock**: exact palette hex codes from `style_guide.md`, flat editorial academic vector aesthetic, crisp lighting, **no text/labels inside isolated motifs**.
- **Resume cue**: *"Reply 'done' (or paste the file paths) once saved and I will crop, border-flood-fill alpha-mat, verify sharpness, and build the final editable `.drawio` files."*

## When No Image Generation Is Used

The workflow still completes end-to-end using user-supplied images (`REFERENCE_IMAGES_DIR`), clean original inline SVGs for simple geometric glyphs, and crisp native `.drawio` vectors — never stalling on a missing image API.
