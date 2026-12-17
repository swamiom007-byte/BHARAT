# BHARAT AI

**CREATE WITHOUT LIMITS** — Made in India, created for the world.

BHARAT AI is being built in small, testable phases. The selected privacy mode is **local-only**: no third-party AI calls, analytics, ads, or cloud project sync. Current features are a responsive English/Hindi studio and project drafts. **AI generation is not connected.**

## What is included now

- Responsive Next.js studio dashboard with Home, My projects, Downloads, and Settings navigation.
- English and Hindi UI switching; the choice is remembered in the current browser.
- Video, music, and voice project draft form with basic required-field validation.
- Project drafts are stored in browser local storage. Clearing site data removes them.
- FastAPI `/api/v1/health` endpoint only; no generation or user-data endpoints.
- Content Security Policy blocks browser connections to other origins.
- Android release workflow removes and checks for the `INTERNET` permission.
- CI checks app source for common outbound-network clients.
- Android offline tools can export an illustrated PNG, a 5-second silent MP4, an 8-second synthesized WAV loop, record the user's own voice, and mix that recording with the loop into a WAV file.
- Android 12+ on-device speech recognition can fill the local idea field when an offline recognition service is installed. There is no online fallback.

## Privacy guarantees and limits

- The web studio does not send project prompts/drafts to a backend or AI provider. Drafts are stored in browser `localStorage` on that device.
- The Android app has no internet permission in the release build. Drafts remain in app-private storage.
- Android app backup is disabled so local drafts are not included in Android cloud backup.
- The browser app's CSP allows network connections only to its own origin; source checks reject common outbound request clients.
- There is no login, cloud sync, analytics, ads, or third-party AI provider in this build.
- **This is not end-to-end encryption or app-level encrypted-at-rest storage.** Drafts rely on the browser profile and Android app sandbox/device encryption provided by the operating system. Anyone with access to an unlocked device/browser profile may be able to read local drafts.
- Hosting providers may see basic connection metadata when serving the website. Do not describe the hosted website as having zero data collection by all infrastructure.

No system can make the privacy rule impossible for the repository owner or a person who rebuilds/modifies the app to change. CI checks and the Android permission check help catch accidental network additions, but repository administrators can change those checks. For stronger governance, require reviewed pull requests and publish verifiable signed releases.

## Run the website

You need Node.js 22 or newer and npm. On an Android-only device, use a browser-based development environment such as GitHub Codespaces if it is enabled for your account/repository; creating a Codespace may consume usage and is subject to GitHub's current plan limits.

**हिंदी:** वेबसाइट चलाने के लिए Node.js 22+ और npm चाहिए। केवल Android फोन हो तो GitHub Codespaces जैसे browser-based editor का उपयोग करें, अगर आपके account में उपलब्ध हो। इसकी usage limits बदल सकती हैं।

```bash
npm ci
NEXT_TELEMETRY_DISABLED=1 npm run dev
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

The API currently serves only a health check. It does not accept or store project data.

## Use the offline Android creation tools

Open the app and tap **Offline creative tools**. Enter a title/idea, then create an illustrated PNG, silent MP4, or synthesized music loop. Grant microphone permission only if you choose to record your own voice or use on-device speech recognition. After recording a voice, you can mix it with the generated loop into a WAV. Generated files are saved in `Downloads/BharatAI` on recent Android versions; older devices may save them in the app's private Downloads folder.

These are real local file exports, **not generative AI**: the image/video use deterministic illustrated templates, the music is synthesized tones, and the voice is your own microphone recording. MP4 output is silent; voice/music mixing currently exports WAV and is not muxed into the MP4. Human-quality generated voice, photorealistic video, instrumental composition, and a trained on-device AI model are not implemented. Offline speech input requires Android 12+ and a device-installed on-device speech recognition service.

**हिंदी:** App खोलकर **Offline creative tools** चुनें। PNG illustration, 5-second बिना आवाज़ वाला MP4, synthesized music WAV बना सकते हैं। Microphone permission सिर्फ अपनी आवाज़ रिकॉर्ड करने या on-device speech recognition पर दें। Voice + music का mix WAV में सेव होता है। ये फिलहाल templates और synthesized tones हैं—photorealistic AI video, असली वाद्य संगीत या AI की human-like voice नहीं।

## Deploy the website from GitHub

The GitHub Actions workflow runs lint and a production build on pushes to `main` and pull requests. To publish the Next.js site, a straightforward beginner path is a managed Next.js host such as Vercel:

1. Push this repository to GitHub.
2. Sign in to the hosting provider and import `swamiom007-byte/BHARAT`.
3. Keep the detected Next.js build settings (`npm run build`); no environment variables are needed for this starter.
4. Deploy and open the generated URL. Preview builds may be created for pull requests.

Free hosting providers may collect connection metadata; review their terms before deployment. User drafts remain in the browser, but the website is served by that hosting provider.

**हिंदी:** GitHub repo को hosting provider से जोड़ें। Free plan की limits और privacy terms देखें। Drafts browser में रहते हैं, लेकिन website host करने वाला provider connection metadata देख सकता है।

## Planned shared architecture

```text
Next.js web ── local browser storage
Flutter app ── local app storage (no INTERNET permission)
```

### Next milestones

1. Revisit optional app-level encryption without transmitting or syncing keys.
2. Evaluate small on-device prompt and voice models that fit supported phones; generation must remain offline.
3. Measure device support and performance before promising video/music generation.

Professional-quality video/music models are not bundled here. Until suitable on-device models are integrated and tested, these AI features remain unavailable rather than sending user data to cloud providers.
