# 🦊 Camoufox VNC & Camoufox MCP — Stealth Browser in Docker with Live noVNC & MCP Server

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Docker Image](https://img.shields.io/badge/Docker-xorao%2Fcamoufox--vnc-blue.svg)](https://hub.docker.com/r/xorao/camoufox-vnc)
[![MCP Compatible](https://img.shields.io/badge/MCP-Compatible-green.svg)](https://modelcontextprotocol.io)

**Camoufox VNC** meets **Camoufox MCP**: A self-contained, anti-detect Docker stealth browser environment combining live **noVNC** visual streaming (`:5800`) and a native **Model Context Protocol (MCP)** server (**26 tools**) for AI coding agents (Claude, Cursor, Antigravity, OpenCode, Windsurf).

---

## ✨ Key Features

* 🛡️ **Camoufox Anti-Detect Core:** C++ stealth Firefox fork with fingerprint spoofing (`navigator.webdriver = false`, WebGL, Canvas, Audio, GPU, font randomization) and built-in WebRTC leak protection.
* 🌐 **Camoufox VNC (Live Visual Stream):** Watch every click, search, and navigation in real time directly in your browser on `http://localhost:5800` (auto-connects with zero clicks).
* 🔌 **Camoufox MCP Server (26 Native Tools):** Complete direct control for AI agents with navigation, clean text/HTML extraction (`browse_get_text` with Shadow DOM + pagination), real `Ctrl+V` clipboard paste (`browse_type`), Bézier clicks, waits, `<select>` dropdowns, cookies, screenshots, tab management, file uploads/downloads, and JS execution.
* 🧩 **Firefox Multi-Account Containers & Per-Container Proxies:** Create isolated containers with dedicated **HTTP, HTTPS, SOCKS5, or SOCKS4** proxies, **Auto-GeoIP** (automatically detects proxy IP timezone, locale, `Accept-Language`, and GPS coordinates, with manual overrides), **Data Saver** modes (`off`, `smart`, `media`, `images`, `aggressive` — 0 bytes sent through proxy for blocked resources, with CAPTCHA/Cloudflare allowlist), and a built-in **Container Manager Popup UI** pinned to the Firefox toolbar.
* 🤖 **Multi-Agent Tab Isolation:** Concurrent agents can safely share one browser window using `session_id` or `tab_index` without overwriting each other's tabs. Read-only/background DOM & API tools (`browse_get_text`, `browse_wait`, `browse_evaluate`, `browse_cookies`, `browse_tabs`, `browse_*_container`) run without stealing visual tab focus in noVNC.
* 🖱️ **Humanized Bézier Mouse Physics:** Smooth cubic Bézier mouse movement (`browse_click`, `browse_move`, `browse_drag_and_drop`) with variable acceleration and micro-jitter.
* 📎 **File Upload & Remote Download Retrieval:** Upload host files straight into `<input type='file'>` elements and retrieve downloads remotely (`browse_list_downloads`, `browse_get_download`).
* 🔄 **Healthcheck, Rotation & Persistence:** Docker `HEALTHCHECK`, automatic screenshot rotation (`SCREENSHOT_MAX_FILES`), optional API key auth (`CAMOUFOX_API_KEY`), and persistent `/root/profile` volume for cookies, logins, containers, and extensions.

---

## 🚀 Run Locally

### 1. Start the container
```bash
docker compose up -d
```

### 2. Open the visual interface
* **Web browser (noVNC):** [http://localhost:5800](http://localhost:5800)
* **Direct VNC client:** `localhost:5900`

### 3. Stop the container
```bash
docker compose down
```

---

## ☁️ Deploy on a VPS (1 file)

On a remote VPS (Ubuntu, Debian, etc.) you don't need to clone the whole repo or build anything — just use the pre-built public image:

1. Create a folder on the VPS:
   ```bash
   mkdir -p ~/camoufox && cd ~/camoufox
   ```
2. Copy [`docker-compose.vps.example.yml`](./docker-compose.vps.example.yml) to the VPS as `docker-compose.yml`.
3. Start the service (public image, no login required):
   ```bash
   docker compose up -d
   ```
4. Open `http://YOUR_VPS_IP:5800` in your browser.

Or without compose:
```bash
docker run -d --name camoufox-vnc --shm-size=2g \
  -p 5800:5800 -p 5900:5900 -p 9377:9377 \
  -e VNC_PASSWORD=change_this_secure_password \
  -v camoufox_profile:/root/profile \
  xorao/camoufox-vnc:latest
```

---

## 🔌 MCP Setup (OpenCode, Cursor, Claude Desktop)

Add to your MCP config file (`mcp_config.json` or `claude_desktop_config.json`):

```json
{
  "mcpServers": {
    "camoufox": {
      "command": "node",
      "args": [
        "/path/to/camoufox-vnc/mcp_vnc_bridge.js"
      ],
      "env": {
        "CAMOUFOX_API_URL": "http://127.0.0.1:9377",
        "CAMOUFOX_API_KEY": ""
      }
    }
  }
}
```

> **If Docker runs on a remote VPS:**
> Replace `http://127.0.0.1:9377` with `http://YOUR_VPS_IP:9377` (and set `CAMOUFOX_API_KEY` if enabled on the server).

---

## 🛠️ Available MCP Tools (26)

### Navigation & Reading
| Tool | Description |
|---|---|
| `browse(url, new_tab, container, ...)` | Navigate to a URL in the active tab (or open in a new tab / Firefox Multi-Account Container). |
| `browse_navigate(url, container, ...)` | Direct navigation in the active (or specified `tab_index` / `session_id` / `container`) tab. |
| `browse_snapshot(...)` | Get page title, URL, viewport info, interactive elements (CSS selectors + `x, y`), visible images, and readable text. |
| `browse_get_text(selector, format, max_chars, offset, include_shadow, ...)` | Extract clean readable text or HTML from the page or a CSS selector, including open Shadow DOM, with pagination (`offset` / `max_chars`). |
| `browse_screenshot(selector, full_page, ...)` | Capture a PNG screenshot (full viewport, element selector, or full scrollable page) and return both image + HTTP URL. |
| `browse_wait(selector, text, state, load_state, timeout_ms, ...)` | Wait for a CSS selector, visible text, or page load state (`networkidle`, `load`, `domcontentloaded`). |
| `browse_evaluate(script, ...)` | Execute JavaScript directly in the page context. |

### Interaction
| Tool | Description |
|---|---|
| `browse_click(selector, x, y, timeout_ms, ...)` | Click an element by CSS selector OR exact `(x, y)` coordinates with humanized Bézier mouse movement. |
| `browse_move(selector, x, y, ...)` | Smoothly hover/move the mouse cursor to a CSS selector or `(x, y)` coordinates. |
| `browse_drag_and_drop(...)` | Drag and drop from source (`selector` or `x, y`) to target (`selector` or `x, y`) with human mouse physics. |
| `browse_type(selector, text, clear_first, paste, timeout_ms, ...)` | Type into inputs/textareas/rich editors. Automatically uses real `Ctrl+V` clipboard paste for long (`>150` chars) or multiline text (configurable via `paste`). |
| `browse_select(selector, value, label, index, ...)` | Select an option in an HTML `<select>` dropdown by value, visible label, or zero-based index. |
| `browse_press_key(key, ...)` | Press keyboard keys (`Enter`, `Tab`, `Escape`, etc.). |
| `browse_scroll(direction, amount, ...)` | Scroll the page `down` or `up` by pixel amount. |

### Files & Downloads
| Tool | Description |
|---|---|
| `browse_upload_file(selector, file_path, ...)` | Upload a host file directly to an `<input type='file'>` element. |
| `browse_list_downloads()` | List all downloaded files in the downloads directory with size and modification time. |
| `browse_get_download(filename, save_path)` | Retrieve a downloaded file from the container (save locally or return Base64). |

### Tabs (Single-Window Mode)
| Tool | Description |
|---|---|
| `browse_new_tab(url, container, session_id)` | Open a new tab inside the existing browser window (optionally in a container). |
| `browse_tabs()` | List all open tabs with indices, URLs, titles, `cookieStoreId`, active status, and `session_id`. |
| `browse_switch_tab(index, session_id)` | Switch active tab by index. |
| `browse_close_tab(index, ...)` | Close a tab by index, `session_id`, or active tab. |

### Containers, Proxies & Cookies
| Tool | Description |
|---|---|
| `browse_list_containers()` | List all Firefox Multi-Account Containers with their `cookieStoreId`, color, icon, proxy, and GeoIP/Data Saver config. |
| `browse_create_container(name, color, icon, proxy, auto_geo, timezone, locale, latitude, longitude, data_saver)` | Create a new container with optional dedicated proxy, Auto-GeoIP (or manual geo overrides), and Data Saver mode. |
| `browse_set_container_proxy(container, proxy, auto_geo, timezone, locale, latitude, longitude, data_saver)` | Assign, update, or remove a proxy, GeoIP settings, and/or Data Saver mode for an existing container. |
| `browse_delete_container(container)` | Delete a container, close its tabs, clear its isolated cookies/storage, and remove its proxy. |
| `browse_cookies(action, container, ...)` | Get, set, or clear cookies isolated to a specific container (or default profile). |

---

## ⚙️ Environment Settings (`.env`)

| Variable | Description | Default |
|---|---|---|
| `PORT_WEB` | noVNC web UI port | `5800` |
| `PORT_VNC` | Direct VNC client port | `5900` |
| `PORT_API` | HTTP API / MCP bridge port | `9377` |
| `RESOLUTION_WIDTH` | Virtual screen width | `1366` |
| `RESOLUTION_HEIGHT` | Virtual screen height | `768` |
| `TZ` | System timezone | `Europe/Lisbon` |
| `OS_SPOOF` | Emulated OS for anti-detection (`windows`, `macos`, `linux`) | `windows` |
| `AUTO_UPDATE` | Auto-update Camoufox on boot | `false` |
| `START_URL` | Page opened on startup | `https://duckduckgo.com` |
| `VNC_PASSWORD` | VNC access password (optional) | *(empty)* |
| `CAMOUFOX_API_KEY` | Optional API key (`X-API-Key`) for HTTP API protection | *(empty)* |
| `SCREENSHOT_MAX_FILES` | Max retained PNG screenshots before auto-rotation | `50` |
| `PROXY_SERVER` | Optional global default proxy URL | *(empty)* |
| `PROXY_USERNAME` | Optional global proxy username | *(empty)* |
| `PROXY_PASSWORD` | Optional global proxy password | *(empty)* |

---

## 📁 Project Structure

```text
camoufox-vnc/
├── .github/
│   └── workflows/docker-publish.yml  # CI: build & push to Docker Hub
├── data/
│   └── downloads/                  # Files downloaded by the browser
├── extensions/
│   └── container-bridge/           # MV2 WebExtension (per-container proxy, GeoIP, Data Saver, Popup UI)
├── .env                            # Active environment variables (local, git-ignored)
├── .env.example                    # Environment variables example
├── .gitattributes                  # Enforces LF line endings for shell/Python scripts
├── .gitignore                      # Git exclusion rules
├── docker-compose.yml              # Compose for local development
├── docker-compose.vps.example.yml  # Compose ready for VPS deploy
├── Dockerfile                      # Docker image with Camoufox + xclip + healthcheck
├── entrypoint.sh                   # Startup and auto-update routine
├── launch-camoufox.py              # Stealth C++ engine and HTTP API
├── launch-x11vnc.sh                # VNC server
├── mcp_vnc_bridge.js               # Universal MCP bridge (26 tools)
├── novnc-index.html                # noVNC landing page (direct auto-connect)
├── openbox-rc.xml                  # Window manager configuration
├── package.json                    # MCP SDK dependencies
├── README.md                       # Full documentation
└── supervisord.conf                # Internal process management
```

---

## 📄 License

This project is licensed under the [MIT License](LICENSE) - see the [LICENSE](LICENSE) file for details.
