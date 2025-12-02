# SmartPrep Backend — Deployment Guide

## Prerequisites
- Docker installed (local build / Render uses Dockerfile)
- OpenRouter API key 
- Your hosting choice: Render, Railway, VPS, or Docker on VPS

## 1) Local dev (optional)
- Create a `.env` file in the repo root:

OPENROUTER_API_KEY=your_key_here # optional
DEMO_MODE=true # use stub LLM if you don't want OpenRouter usage

- Start docker-compose (backend):


docker-compose up --build


- Test:


curl -F "file=@/path/to/sample.jpg" http://localhost:8000/analyze-llm


## 2) Deploy to Render / Railway (recommended quick path)
### Render
1. Create new Web Service in Render → connect GitHub repo.
2. Select "Docker" (it will use the repository Dockerfile).
3. In Environment → set Environment Variables:
 - `OPENROUTER_API_KEY` = (your key) or leave blank and set `DEMO_MODE=true`
 - `DEMO_MODE` = "false" or "true"
 - `UPLOAD_DIR` = "/tmp/uploads"
4. Deploy. Render will build and run the container. The app listens on port 8000.

### Railway
Similar: create a new project, deploy Docker, add env vars.



## 3) Set your Flutter app backend URL
Update `Constants.BACKEND_BASE_URL` in Flutter to:


https://<your-render-service>.onrender.com

or the domain provided by Railway.

## 4) Test full flow from a device
1. Install APK on device.
2. Make sure backend URL is reachable.
3. Upload a PDF or image and validate insights UI.

## Troubleshooting
- If you get 500 errors: check server logs (Render/ Railway logs). Paste exception trace into the console to fix.
- If OCR fails: verify container has `tesseract --version` and `pdftoppm` installed.
- If LLM errors: verify OPENROUTER_API_KEY and check response body in server logs.

## Security notes
- Do NOT store OPENROUTER_API_KEY in the mobile app.
- Use HTTPS in production.
