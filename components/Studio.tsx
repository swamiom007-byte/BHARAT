"use client";

import { FormEvent, useEffect, useMemo, useState } from "react";

type ProjectType = "Video" | "Music" | "Voice";
type Project = {
  id: string;
  title: string;
  type: ProjectType;
  prompt: string;
  createdAt: string;
};
type Language = "en" | "hi";
type Section = "home" | "projects" | "downloads" | "settings";

const copy = {
  en: {
    workspace: "WORKSPACE",
    home: "Home",
    projects: "My projects",
    downloads: "Downloads",
    settings: "Settings",
    create: "Create new",
    welcome: "Your next big idea starts here.",
    intro: "Turn a simple thought into a story worth sharing.",
    video: "AI video",
    music: "AI music",
    voice: "Voiceover",
    improvePrompt: "Improve idea with AI",
    improveBusy: "Improving…",
    speak: "Generate voice preview",
    speakBusy: "Generating voice…",
    aiSetup: "AI needs a configured backend and OpenAI API account. API usage may cost money.",
    generatedVoice: "Generated voice preview",
    newProject: "New project",
    recent: "Recent projects",
    viewAll: "View all",
    empty: "Your creative journey starts here.",
    emptyHelp: "Create a project draft to keep your ideas in one place.",
    createFirst: "Create your first project",
    usage: "Free studio",
    usageDetail: "Drafts stay on this device. Prompt and voice AI need backend setup; video and music generation aren't connected.",
    modalTitle: "Start a creative project",
    projectName: "Project name",
    prompt: "Describe your idea",
    type: "What are you creating?",
    cancel: "Cancel",
    save: "Save draft",
    namePlaceholder: "e.g. Monsoon in Mumbai",
    promptPlaceholder: "A cinematic scene of rain over a lively Mumbai street…",
    saved: "Draft saved on this device.",
    required: "Add a project name and a short idea to continue.",
    localBadge: "LOCAL DRAFT",
    draft: "Draft",
    language: "Language",
    downloadsMessage: "No exports yet. Generated downloads will appear here when the AI services are connected.",
    settingsMessage: "Your language preference is saved in this browser. Account sign-in is planned, not available yet.",
    demoTitle: "A studio for ideas, built for everyone.",
    demoText: "Start with a story, a sound, or a spark of inspiration.",
    navToggle: "Toggle navigation",
  },
  hi: {
    workspace: "आपका वर्कस्पेस",
    home: "होम",
    projects: "मेरे प्रोजेक्ट",
    downloads: "डाउनलोड",
    settings: "सेटिंग्स",
    create: "नया बनाएं",
    welcome: "आपका अगला बड़ा आइडिया यहाँ से शुरू होता है।",
    intro: "एक छोटे से विचार को साझा करने लायक कहानी बनाएं।",
    video: "AI वीडियो",
    music: "AI संगीत",
    voice: "वॉइसओवर",
    improvePrompt: "AI से आइडिया बेहतर करें",
    improveBusy: "बेहतर कर रहे हैं…",
    speak: "आवाज़ का नमूना बनाएं",
    speakBusy: "आवाज़ बना रहे हैं…",
    aiSetup: "AI के लिए backend और OpenAI API account चाहिए। API इस्तेमाल का शुल्क लग सकता है।",
    generatedVoice: "बनी हुई आवाज़ का नमूना",
    newProject: "नया प्रोजेक्ट",
    recent: "हाल के प्रोजेक्ट",
    viewAll: "सभी देखें",
    empty: "आपकी रचनात्मक यात्रा यहीं से शुरू होती है।",
    emptyHelp: "अपने विचारों को एक जगह रखने के लिए प्रोजेक्ट ड्राफ्ट बनाएं।",
    createFirst: "पहला प्रोजेक्ट बनाएं",
    usage: "मुफ़्त स्टूडियो",
    usageDetail: "ड्राफ्ट इसी डिवाइस पर रहते हैं। AI prompt और voice के लिए backend सेटअप चाहिए; वीडियो और संगीत जनरेशन अभी नहीं जुड़ा।",
    modalTitle: "नया क्रिएटिव प्रोजेक्ट शुरू करें",
    projectName: "प्रोजेक्ट का नाम",
    prompt: "अपना आइडिया बताएं",
    type: "आप क्या बना रहे हैं?",
    cancel: "रद्द करें",
    save: "ड्राफ्ट सेव करें",
    namePlaceholder: "जैसे: मुंबई की मानसूनी शाम",
    promptPlaceholder: "मुंबई की रौनक भरी सड़क पर बारिश का सिनेमाई दृश्य…",
    saved: "ड्राफ्ट इस डिवाइस पर सेव हुआ।",
    required: "जारी रखने के लिए नाम और छोटा-सा आइडिया लिखें।",
    localBadge: "लोकल ड्राफ्ट",
    draft: "ड्राफ्ट",
    language: "भाषा",
    downloadsMessage: "अभी कोई एक्सपोर्ट नहीं है। AI सेवाएं जुड़ने पर डाउनलोड यहाँ दिखेंगे।",
    settingsMessage: "भाषा की पसंद इस ब्राउज़र में सेव होती है। अकाउंट लॉगिन की योजना है, अभी उपलब्ध नहीं।",
    demoTitle: "सबके लिए बना आइडिया स्टूडियो।",
    demoText: "कहानी, संगीत या प्रेरणा की एक चिंगारी से शुरुआत करें।",
    navToggle: "नेविगेशन खोलें या बंद करें",
  },
} as const;

const navItems: { key: Section; icon: string }[] = [
  { key: "home", icon: "⌂" },
  { key: "projects", icon: "▧" },
  { key: "downloads", icon: "↓" },
  { key: "settings", icon: "⚙" },
];

const typeIcons: Record<ProjectType, string> = { Video: "▶", Music: "♫", Voice: "◖" };
const apiBase = (process.env.NEXT_PUBLIC_BHARAT_API_URL ?? "http://127.0.0.1:8000/api/v1").replace(/\/$/, "");

function readStored<T>(key: string, fallback: T): T {
  try {
    const raw = window.localStorage.getItem(key);
    return raw ? (JSON.parse(raw) as T) : fallback;
  } catch {
    return fallback;
  }
}

export default function Studio() {
  const [language, setLanguage] = useState<Language>("en");
  const [projects, setProjects] = useState<Project[]>([]);
  const [section, setSection] = useState<Section>("home");
  const [modalOpen, setModalOpen] = useState(false);
  const [mobileNavOpen, setMobileNavOpen] = useState(false);
  const [notice, setNotice] = useState("");
  const [title, setTitle] = useState("");
  const [prompt, setPrompt] = useState("");
  const [projectType, setProjectType] = useState<ProjectType>("Video");
  const [aiBusy, setAiBusy] = useState(false);
  const [voiceUrl, setVoiceUrl] = useState("");
  const t = copy[language];

  useEffect(() => {
    setProjects(readStored<Project[]>("bharat-ai-projects", []));
    const savedLanguage = window.localStorage.getItem("bharat-ai-language");
    if (savedLanguage === "hi" || savedLanguage === "en") {
      setLanguage(savedLanguage);
      document.documentElement.lang = savedLanguage;
    }
  }, []);

  useEffect(() => {
    return () => {
      if (voiceUrl) URL.revokeObjectURL(voiceUrl);
    };
  }, [voiceUrl]);

  const sectionTitle = useMemo(
    () => navItems.find((item) => item.key === section)?.key ?? "home",
    [section],
  );

  function changeLanguage(next: Language) {
    setLanguage(next);
    window.localStorage.setItem("bharat-ai-language", next);
    document.documentElement.lang = next;
  }

  function openProjectForm(type: ProjectType = "Video") {
    setProjectType(type);
    setTitle("");
    setPrompt("");
    setNotice("");
    setVoiceUrl("");
    setModalOpen(true);
  }

  async function improvePrompt() {
    if (prompt.trim().length < 8) {
      setNotice(t.required);
      return;
    }
    setAiBusy(true);
    setNotice("");
    try {
      const response = await fetch(`${apiBase}/creative/prompt-assist`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          prompt: prompt.trim(),
          creation_type: projectType.toLowerCase(),
          language,
        }),
      });
      const result = await response.json();
      if (!response.ok) throw new Error(result.detail ?? `Request failed (${response.status}).`);
      setPrompt(result.improved_prompt);
    } catch (error) {
      setNotice(error instanceof Error ? error.message : "AI request failed.");
    } finally {
      setAiBusy(false);
    }
  }

  async function generateVoicePreview() {
    if (!prompt.trim()) {
      setNotice(t.required);
      return;
    }
    setAiBusy(true);
    setNotice("");
    try {
      const response = await fetch(`${apiBase}/creative/voice`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ text: prompt.trim() }),
      });
      if (!response.ok) {
        const result = await response.json();
        throw new Error(result.detail ?? `Request failed (${response.status}).`);
      }
      const nextUrl = URL.createObjectURL(await response.blob());
      setVoiceUrl(nextUrl);
    } catch (error) {
      setNotice(error instanceof Error ? error.message : "Voice generation failed.");
    } finally {
      setAiBusy(false);
    }
  }

  function saveProject(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!title.trim() || !prompt.trim()) {
      setNotice(t.required);
      return;
    }

    const nextProjects = [
      {
        id: crypto.randomUUID(),
        title: title.trim(),
        type: projectType,
        prompt: prompt.trim(),
        createdAt: new Date().toISOString(),
      },
      ...projects,
    ];
    setProjects(nextProjects);
    window.localStorage.setItem("bharat-ai-projects", JSON.stringify(nextProjects));
    setModalOpen(false);
    setNotice(t.saved);
  }

  function selectSection(next: Section) {
    setSection(next);
    setMobileNavOpen(false);
  }

  const sectionLabel = t[sectionTitle];

  return (
    <main className="app-shell">
      <aside className={`sidebar ${mobileNavOpen ? "sidebar-open" : ""}`}>
        <a className="brand" href="#" onClick={() => selectSection("home")} aria-label="BHARAT AI home">
          <span className="brand-mark"><span /></span>
          <span className="brand-name">BHARAT<span> AI</span></span>
        </a>
        <div className="workspace-label">{t.workspace}</div>
        <nav className="side-nav" aria-label="Main navigation">
          {navItems.map(({ key, icon }) => (
            <button
              className={`nav-item ${section === key ? "active" : ""}`}
              key={key}
              onClick={() => selectSection(key)}
            >
              <span className="nav-icon" aria-hidden="true">{icon}</span>
              <span>{t[key]}</span>
              {key === "projects" && projects.length > 0 && <span className="nav-count">{projects.length}</span>}
            </button>
          ))}
        </nav>
        <div className="sidebar-bottom">
          <div className="usage-card">
            <div className="usage-icon">✦</div>
            <p className="usage-title">{t.usage}</p>
            <p className="usage-copy">{t.usageDetail}</p>
          </div>
          <div className="sidebar-foot">
            <span className="tricolor-dot"><i /><i /><i /></span>
            <span>MADE IN INDIA</span>
          </div>
        </div>
      </aside>

      <section className="main-panel">
        <header className="topbar">
          <button
            className="mobile-menu"
            aria-label={t.navToggle}
            aria-expanded={mobileNavOpen}
            onClick={() => setMobileNavOpen(!mobileNavOpen)}
          >☰</button>
          <div className="breadcrumbs"><span>Studio</span><b>/</b><strong>{sectionLabel}</strong></div>
          <div className="topbar-actions">
            <label className="language-picker">
              <span aria-hidden="true">◎</span>
              <span className="sr-only">{t.language}</span>
              <select value={language} onChange={(event) => changeLanguage(event.target.value as Language)}>
                <option value="en">EN</option>
                <option value="hi">हि</option>
              </select>
            </label>
            <div className="avatar" aria-label="Guest profile">G</div>
          </div>
        </header>

        <div className="content">
          {section === "home" && (
            <>
              <section className="hero">
                <div className="hero-content">
                  <div className="eyebrow"><span className="sparkle">✦</span> CREATE WITHOUT LIMITS</div>
                  <h1>{t.welcome}</h1>
                  <p>{t.intro}</p>
                  <button className="primary-button" onClick={() => openProjectForm()}>
                    <span>＋</span> {t.create}
                  </button>
                </div>
                <div className="hero-art" aria-hidden="true">
                  <div className="art-orbit orbit-one" />
                  <div className="art-orbit orbit-two" />
                  <div className="art-sun"><span>✦</span></div>
                  <div className="art-hill hill-back" />
                  <div className="art-hill hill-front" />
                  <div className="art-star star-one">✦</div>
                  <div className="art-star star-two">✧</div>
                  <div className="art-label">IDEAS<br />IN MOTION</div>
                </div>
              </section>

              <section className="creation-section">
                <div className="section-heading">
                  <div><h2>{t.demoTitle}</h2><p>{t.demoText}</p></div>
                </div>
                <div className="creation-grid">
                  {([
                    { type: "Video" as const, label: t.video, description: language === "hi" ? "अपने दृश्य को कहानी बनाएं" : "Bring your scenes to life", icon: "▶", tone: "peach" },
                    { type: "Music" as const, label: t.music, description: language === "hi" ? "अपने विचारों के लिए धुन बनाएं" : "Find a sound for your story", icon: "♫", tone: "lavender" },
                    { type: "Voice" as const, label: t.voice, description: language === "hi" ? "अपनी कहानी को आवाज़ दें" : "Give your story a voice", icon: "◖", tone: "mint" },
                  ]).map((item) => (
                    <button className="creation-card" key={item.type} onClick={() => openProjectForm(item.type)}>
                      <span className={`creation-icon ${item.tone}`}>{item.icon}</span>
                      <span className="creation-copy"><strong>{item.label}</strong><small>{item.description}</small></span>
                      <span className="card-arrow">↗</span>
                    </button>
                  ))}
                </div>
              </section>

              <ProjectsSection projects={projects} language={language} t={t} onCreate={() => openProjectForm()} />
            </>
          )}

          {section === "projects" && (
            <div className="subpage">
              <div className="subpage-heading">
                <div><div className="eyebrow">YOUR WORKSPACE</div><h1>{t.projects}</h1></div>
                <button className="primary-button compact" onClick={() => openProjectForm()}><span>＋</span> {t.newProject}</button>
              </div>
              <ProjectsSection projects={projects} language={language} t={t} onCreate={() => openProjectForm()} />
            </div>
          )}

          {section === "downloads" && (
            <InfoPage title={t.downloads} text={t.downloadsMessage} icon="↓" />
          )}
          {section === "settings" && (
            <InfoPage title={t.settings} text={t.settingsMessage} icon="⚙">
              <label className="settings-language">{t.language}
                <select value={language} onChange={(event) => changeLanguage(event.target.value as Language)}>
                  <option value="en">English</option>
                  <option value="hi">हिन्दी</option>
                </select>
              </label>
            </InfoPage>
          )}
          {notice && !modalOpen && <div className="toast" role="status">{notice}</div>}
          <footer className="page-footer"><span>BHARAT AI · MADE IN INDIA, CREATED FOR THE WORLD</span><span>01 / CREATIVE STUDIO</span></footer>
        </div>
      </section>

      {modalOpen && (
        <div className="modal-backdrop" onMouseDown={(event) => { if (event.target === event.currentTarget) setModalOpen(false); }}>
          <form className="project-modal" onSubmit={saveProject}>
            <div className="modal-top">
              <div className="modal-symbol">✦</div>
              <button type="button" className="close-button" aria-label="Close" onClick={() => setModalOpen(false)}>×</button>
            </div>
            <div className="eyebrow">YOUR NEXT CREATION</div>
            <h2>{t.modalTitle}</h2>
            <p className="modal-description">{t.usageDetail}</p>
            <label className="field-label">{t.type}
              <div className="type-options">
                {(["Video", "Music", "Voice"] as const).map((type) => (
                  <button
                    className={`type-option ${projectType === type ? "selected" : ""}`}
                    key={type}
                    type="button"
                    onClick={() => setProjectType(type)}
                  ><span>{typeIcons[type]}</span>{type === "Video" ? t.video : type === "Music" ? t.music : t.voice}</button>
                ))}
              </div>
            </label>
            <label className="field-label">{t.projectName}
              <input autoFocus value={title} onChange={(event) => setTitle(event.target.value)} placeholder={t.namePlaceholder} maxLength={70} />
            </label>
            <label className="field-label">{t.prompt}
              <textarea value={prompt} onChange={(event) => setPrompt(event.target.value)} placeholder={t.promptPlaceholder} rows={4} maxLength={500} />
              <span className="field-hint">{prompt.length}/500</span>
            </label>
            <div className="ai-actions">
              <button type="button" className="secondary-button" onClick={improvePrompt} disabled={aiBusy}>
                {aiBusy ? t.improveBusy : `✦ ${t.improvePrompt}`}
              </button>
              {projectType === "Voice" && (
                <button type="button" className="secondary-button" onClick={generateVoicePreview} disabled={aiBusy}>
                  {aiBusy ? t.speakBusy : `♫ ${t.speak}`}
                </button>
              )}
            </div>
            {voiceUrl && (
              <div className="voice-preview">
                <span>{t.generatedVoice}</span>
                <audio controls src={voiceUrl} />
              </div>
            )}
            <p className="ai-cost-note">{t.aiSetup}</p>
            {notice && <p className="form-error" role="alert">{notice}</p>}
            <div className="modal-actions">
              <button type="button" className="secondary-button" onClick={() => setModalOpen(false)}>{t.cancel}</button>
              <button type="submit" className="primary-button">{t.save} <span>→</span></button>
            </div>
            <div className="privacy-note"><span>◉</span> Drafts stay in this browser. AI requests go through your backend; keep the OpenAI API key out of frontend code.</div>
          </form>
        </div>
      )}
    </main>
  );
}

function ProjectsSection({
  projects,
  language,
  t,
  onCreate,
}: {
  projects: Project[];
  language: Language;
  t: (typeof copy)[Language];
  onCreate: () => void;
}) {
  return (
    <section className="projects-section">
      <div className="section-heading">
        <div><div className="eyebrow">YOUR CREATIVE ARCHIVE</div><h2>{t.recent}</h2></div>
        {projects.length > 0 && <span className="project-total">{projects.length.toString().padStart(2, "0")} PROJECTS</span>}
      </div>
      {projects.length === 0 ? (
        <div className="empty-state">
          <div className="empty-illustration"><span>✦</span><i>⌁</i><b>+</b></div>
          <h3>{t.empty}</h3>
          <p>{t.emptyHelp}</p>
          <button className="text-button" onClick={onCreate}>{t.createFirst} <span>→</span></button>
        </div>
      ) : (
        <div className="project-list">
          {projects.slice(0, 5).map((project) => (
            <article className="project-row" key={project.id}>
              <div className={`project-type-icon ${project.type.toLowerCase()}`}>{typeIcons[project.type]}</div>
              <div className="project-details">
                <strong>{project.title}</strong>
                <p>{project.prompt}</p>
              </div>
              <span className="local-badge">{t.localBadge}</span>
              <span className="draft-badge">{t.draft}</span>
              <time>{new Intl.DateTimeFormat(language === "hi" ? "hi-IN" : "en", { month: "short", day: "numeric" }).format(new Date(project.createdAt))}</time>
            </article>
          ))}
        </div>
      )}
    </section>
  );
}

function InfoPage({ title, text, icon, children }: { title: string; text: string; icon: string; children?: React.ReactNode }) {
  return (
    <div className="subpage">
      <div className="eyebrow">BHARAT AI STUDIO</div>
      <h1>{title}</h1>
      <div className="info-card">
        <span className="info-icon">{icon}</span>
        <p>{text}</p>
        {children}
      </div>
    </div>
  );
}
