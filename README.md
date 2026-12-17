# BHARAT AI

**CREATE WITHOUT LIMITS** — Made in India, created for the world.

BHARAT AI is being built in small, testable phases. The current repository contains the first web-studio milestone: a responsive English/Hindi interface, project draft forms saved in the current browser, and a FastAPI health endpoint. **Video, music, voice generation, cloud storage, and login are not connected in this milestone.** Drafts stay in that browser's local storage and do not sync between devices.

## What is included now

- Responsive Next.js studio dashboard with Home, My projects, Downloads, and Settings navigation.
- English and Hindi UI switching; the choice is remembered in the current browser.
- Video, music, and voice project draft form with basic required-field validation.
- Project drafts are stored in browser local storage. Clearing site data removes them.
- FastAPI `/api/v1/health` endpoint as the first shared web/Android backend foundation.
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

The API currently serves only a health check. CORS is intentionally limited to the local web development origin; configure exact production origins before deployment. Do not put secret keys in frontend code or commit `.env` files.

## Deploy the website from GitHub

The GitHub Actions workflow runs lint and a production build on pushes to `main` and pull requests. To publish the Next.js site, a straightforward beginner path is a managed Next.js host such as Vercel:

1. Push this repository to GitHub.
2. Sign in to the hosting provider and import `swamiom007-byte/BHARAT`.
3. Keep the detected Next.js build settings (`npm run build`); no environment variables are needed for this starter.
4. Deploy and open the generated URL. Preview builds may be created for pull requests.

Free tiers and usage quotas can change; confirm current limits and terms with the provider before relying on them. Do not deploy the API publicly until authentication, rate limiting, storage controls, and production CORS settings are implemented.

**हिंदी:** GitHub repo को Vercel जैसे Next.js hosting provider से जोड़ें और default build settings रखें। Free plan की limits बदल सकती हैं—पहले provider की मौजूदा शर्तें देखें। Authentication और सुरक्षा पूरी होने से पहले API को public deploy न करें।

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
