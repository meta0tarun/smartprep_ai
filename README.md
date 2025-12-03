SmartPrep – AI-Powered PYQ Analyzer (MVP)

SmartPrep is a lightweight mobile MVP that helps students quickly understand high-priority topics from past year question papers (PYQs).
The system extracts text from uploaded PDFs/images, runs LLM-based topic analysis, and presents insights in a clean Flutter UI.

This repository includes both the Flutter frontend and FastAPI backend.

- Features :

Mobile App (Flutter)

Upload multiple PDFs or images

Camera & gallery support

Animated processing screen

Topic-wise insights with charts

Guest sign-in

Integrated Google AdMob (banner, interstitial, rewarded)

Backend (FastAPI)

No database required (MVP friendly)

PDF/Text extraction (pdfminer)

Optional OCR for images

LLM-powered topic classification via OpenRouter

Simple endpoints for single & batch analysis

Demo mode for fast offline testing

- File Structure:

/frontend      # Flutter App
/backend       # FastAPI Server

- Running the App : 

cd frontend
flutter pub get
flutter run


- Build APK:

flutter build apk --release


- Set backend URL inside:

lib/core/constants.dart

- Running the Backend :

cd backend
python -m venv .venv
source .venv/bin/activate       # Windows: .venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --reload

- API Endpoints :

GET /health

POST /analyze-llm (single file)

POST /analyze-llm-batch (multiple files)

- Example test:

curl -F "file=@a.pdf" http://localhost:8000/analyze-llm

- Environment Variables (Backend) :
Key	Purpose
DEMO_MODE	Return stub results for testing
OPENROUTER_API_KEY	Required for real LLM analysis
OPENROUTER_MODEL	e.g., mistralai/mistral-7b-instruct:free

- How SmartPrep Works :

User uploads PYQs

Backend extracts text

LLM identifies recurring concepts/topics

App displays a clear topic breakdown + summary

- Status :

This is an MVP intentionally built without a database to ensure fast, reliable demo performance.
