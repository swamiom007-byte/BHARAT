# BHARAT AI

**CREATE WITHOUT LIMITS** — Made in India, created for the world.

BHARAT AI is being built in small, testable phases. The web studio has responsive English/Hindi UI and browser-local project drafts. The backend now has an optional OpenAI prompt/script improver and text-to-speech preview. **These require your own OpenAI API account and may incur charges. Cinematic video generation, original music audio generation, login, and cloud sync are not connected.** Drafts stay in that browser's local storage and do not sync between devices.

## What is included now

- Responsive Next.js studio dashboard with Home, My projects, Downloads, and Settings navigation.
- English and Hindi UI switching; the choice is remembered in the current browser.
- Video, music, and voice project draft form with basic required-field validation.
- Project drafts are stored in browser local storage. Clearing site data removes them.
- FastAPI `/api/v1/health`, `/api/v1/creative/prompt-assist`, and `/api/v1/creative/voice` endpoints.
- OpenAI API key is read only by the backend process. AI endpoints stay disabled unless explicitly enabled.
- GitHub Actions web lint/build checks.

## Run the website

You need Node.js 22 or newer and npm. On an Android-only device, use a browser-based development environment such as GitHub Codespaces if it is enabled for your account/repository; creating a Codespace may consume usage and is subject to GitHub's current plan limits.

**हिंदी:** वेबसाइट चलाने के लिए Node.js 22+ और npm चाहिए। केवल Android फोन हो तो GitHub Codespaces जैसे browser-based editor का उपयोग करें, अगर आपके account में उपलब्ध हो। इसकी usage limits बदल सकती हैं।

```bash
npm ci
npm run dev
```

Open the URL printed by Next.js (usually `http://localhost:3000`). Stop the development server with `Ctrl+C`.

**हिंदी:** Next.js जो URL दिखाए (आमतौर पर `http://localhost:3000`), उसे खोलें। सर्वर रोकने के लिए `Ctrl+C` दबाएं।

## Run the API scaffold

Python 3.11+ is recommended. Create a virtual environment and install the backend's pinned dependencies:

**हिंदी:** API चलाने के लिए Python 3.11+ सुझाया गया है। पहले virtual environment बनाएं, फिर backend dependencies install करें:

```bash
cd backend
python -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
uvicorn app.main:app --reload
```

On Windows, activate with `.venv\Scripts\activate`. Check `http://127.0.0.1:8000/api/v1/health` or the interactive API docs at `http://127.0.0.1:8000/docs`.

**हिंदी:** Windows पर `.venv\Scripts\activate` चलाएं। Health check `http://127.0.0.1:8000/api/v1/health` पर और API docs `http://127.0.0.1:8000/docs` पर देखें।

### Enable prompt and voice features locally

1. Create an OpenAI API account and add billing/usage limits there. ChatGPT subscriptions do not automatically include API credits.
2. Set the API key in the backend shell without putting its value in your command history, then start the backend:

   ```bash
   cd backend
   read -rsp "OpenAI API key: " OPENAI_API_KEY; echo
   export OPENAI_API_KEY
   export BHARAT_AI_ENABLE_GENERATION=true
   uvicorn app.main:app --reload
   ```

3. In a separate terminal, run the web app with `npm run dev`. Open the studio, create a draft, then use **Improve idea with AI** or choose **Voiceover** and **Generate voice preview**.

The browser calls the local backend at `http://127.0.0.1:8000/api/v1` by default. Change it with `NEXT_PUBLIC_BHARAT_API_URL` if your local setup needs another URL. The prompt endpoint uses `OPENAI_TEXT_MODEL` (defaults to `gpt-4o-mini`); voice preview uses `OPENAI_TTS_MODEL` (defaults to `tts-1`). Availability and pricing depend on your OpenAI API account and model access.

**हिंदी:** OpenAI API account और billing/usage limit सेट करें—ChatGPT subscription में API credits शामिल होना जरूरी नहीं। API key केवल backend terminal में रखें। फिर वेबसाइट में draft बनाकर **Improve idea with AI** दबाएं। Voice के लिए **Voiceover → Generate voice preview** चुनें। इस्तेमाल का शुल्क लग सकता है।

These endpoints currently have no user authentication or per-user quotas. They are disabled by default; enable them only for a private local test. **Do not deploy the enabled generation API publicly** until authentication, rate limiting, spending limits, and abuse protection are implemented. The Flutter app does not call these endpoints yet.

### Use the web studio from Android with a private Codespace

1. Create an OpenAI API key in the OpenAI Platform and configure billing/usage alerts. ChatGPT subscriptions do not automatically include API credits.
2. In GitHub **Settings → Codespaces → Secrets**, add a secret named `OPENAI_API_KEY`, and grant it access only to `swamiom007-byte/BHARAT`. Add it before creating the Codespace; restart an existing Codespace after changing secrets.
3. Open this repository, choose **Code → Codespaces → Create codespace on main**. Codespaces availability and quotas depend on your GitHub plan.
4. In the Codespace terminal, start the backend:

   ```bash
   cd /workspaces/BHARAT/backend
   python -m venv .venv
   .venv/bin/python -m pip install -r requirements.txt
   export BHARAT_AI_ENABLE_GENERATION=true
   export BHARAT_AI_WEB_ORIGINS="https://${CODESPACE_NAME}-3000.app.github.dev"
   .venv/bin/uvicorn app.main:app --host 0.0.0.0 --port 8000
   ```

5. In a second terminal, start the website:

   ```bash
   cd /workspaces/BHARAT
   NEXT_PUBLIC_BHARAT_API_URL="https://${CODESPACE_NAME}-8000.app.github.dev/api/v1" npm run dev -- --hostname 0.0.0.0
   ```

6. In the Codespaces **Ports** tab, keep ports **3000 and 8000 Private**. Open the port 3000 URL on your Android phone while signed into GitHub.

The backend has no login or rate limiting yet: keep both forwarded ports private. This lets you use the **web studio in your phone browser**; the installed Flutter APK is not connected to AI yet. Never make these ports public or deploy the enabled generation API publicly.

## Deploy the website from GitHub

The GitHub Actions workflow runs lint and a production build on pushes to `main` and pull requests. To publish the Next.js site, a straightforward beginner path is a managed Next.js host such as Vercel:

1. Push this repository to GitHub.
2. Sign in to the hosting provider and import `swamiom007-byte/BHARAT`.
3. Keep the detected Next.js build settings (`npm run build`); no environment variables are needed for this starter.
4. Deploy and open the generated URL. Preview builds may be created for pull requests.

Free tiers and usage quotas can change; confirm current limits and terms with the provider before relying on them. Do not deploy the generation API publicly until authentication, rate limiting, storage controls, spending limits, and production CORS settings are implemented.

**हिंदी:** GitHub repo को Vercel जैसे Next.js hosting provider से जोड़ें और default build settings रखें। Free plan की limits बदल सकती हैं—पहले provider की मौजूदा शर्तें देखें। Authentication और सुरक्षा पूरी होने से पहले generation API को public deploy न करें।

## Planned shared architecture

```text
Next.js web ─────┐
                 ├── FastAPI /api/v1 ── Supabase Auth + PostgreSQL (planned)
Flutter Android ─┘                 └── isolated generation workers (planned)
```

Next.js and Flutter should call the same versioned API. Keep route handlers thin and place generation behind replaceable service interfaces. Long-running video/music jobs should become queued jobs with status polling, not requests held open until export finishes. Use object storage for generated files, with per-user authorization and expiring download links.

### Authentication plan (not implemented)

- Use Supabase Auth for signup/sign-in; verify the Supabase JWT server-side in FastAPI before serving user data.
- Keep service-role credentials only in the backend's secret store. Never ship them to Next.js browser code or Flutter.
- Add per-user ownership checks to every project/job/download endpoint, plus request rate limits and upload size/type validation.
- Add account deletion and retention policies before storing user prompts or media.
- Start with a free quota that matches actual worker capacity; publish limits before enabling generation.

### Next milestones

1. Add Supabase Auth and PostgreSQL migrations, then persist projects per account.
2. Add a job API and queue with explicit progress/failure states.
3. Evaluate model licenses, hardware requirements, and costs before connecting video/music models.
4. Build the Flutter client against the stable shared API.

The models and infrastructure required for professional video/music generation are not bundled here, and free cloud hosting should not be assumed to provide GPU inference.
