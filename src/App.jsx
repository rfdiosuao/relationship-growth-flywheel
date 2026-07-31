import { useRef, useState } from "react";
import {
  ArrowDown,
  ArrowRight,
  ArrowUpRight,
  BookOpenText,
  ChartLineUp,
  ChatCircleDots,
  Check,
  Circle,
  GithubLogo,
  GitBranch,
  List,
  LockKey,
  Notebook,
  ShieldCheck,
  Sparkle,
  Target,
  UsersThree,
  X,
} from "@phosphor-icons/react";

const REPO_URL = "https://github.com/rfdiosuao/relationship-growth-flywheel";
const TUTORIAL_URL = `${REPO_URL}/blob/main/wechat-growth-flywheel-tutorial/%E5%BE%AE%E4%BF%A1%E5%A2%9E%E9%95%BF%E9%A3%9E%E8%BD%AE%E4%BF%9D%E5%A7%86%E7%BA%A7%E6%95%99%E7%A8%8B.md`;
const STARTER_URL = `${REPO_URL}/tree/main/wechat-growth-flywheel-tutorial/starter-vault/%E5%BE%AE%E4%BF%A1%E5%A2%9E%E9%95%BF%E9%A3%9E%E8%BD%AE`;
const EXAMPLE_URL = `${REPO_URL}/tree/main/wechat-growth-flywheel-tutorial/example-vault/%E5%BE%AE%E4%BF%A1%E5%A2%9E%E9%95%BF%E9%A3%9E%E8%BD%AE%E7%A4%BA%E4%BE%8B`;
const ASSET_URL = [".", "assets"].join("/");
const LOGO_FILE = ["relationship", "growth", "flywheel", "logo.png"].join("-");

const signals = [
  { className: "signal--content", icon: UsersThree, title: "人物校准", note: "稳定 ID 与证据摘要" },
  { className: "signal--private", icon: ChatCircleDots, title: "需求与供给", note: "区分确认、待确认与未知" },
  { className: "signal--follow", icon: Target, title: "机会匹配", note: "保留风险与验证条件" },
  { className: "signal--data", icon: ChartLineUp, title: "行动复盘", note: "所有外部动作先批准" },
];

const stages = [
  {
    id: "01",
    name: "输入",
    kicker: "只读取本人有权处理的关系信号",
    copy: "通过本地只读桥接，在本人有权处理的范围内读取群聊、可见朋友圈和聊天记录，不公开原始内容，也不把数据带出本机。",
    points: ["群聊与聊天记录", "可见朋友圈信号", "本地只读处理"],
    icon: ChatCircleDots,
  },
  {
    id: "02",
    name: "校准",
    kicker: "把事实、转发、推测和未知分开",
    copy: "先处理身份歧义、来源归属和证据强度，再锁定人物 ID。证据不足时明确标记待确认，而不是补全想象。",
    points: ["稳定人物 ID", "证据范围记录", "置信度与未知项"],
    icon: ShieldCheck,
  },
  {
    id: "03",
    name: "结构化",
    kicker: "在 Obsidian 中形成可链接的关系知识库",
    copy: "把已校准信号整理成人物、需求、供给、机会和跟进记录，让每个判断都能回到来源与上下文。",
    points: ["人物与关系卡片", "需求与供给分库", "双向链接与证据摘要"],
    icon: Notebook,
  },
  {
    id: "04",
    name: "行动",
    kicker: "只生成等待本人确认的下一步",
    copy: "机会匹配会同时记录互补关系、验证条件和风险。任何联系、介绍、报价或撮合都默认停止在草稿阶段。",
    points: ["机会卡与风险检查", "user_approved: false", "external_action: none"],
    icon: Target,
  },
  {
    id: "05",
    name: "复盘",
    kicker: "用验证结果推动下一轮关系判断",
    copy: "每周检查新增信号、验证结果、失败原因与后续动作。真实失败不会被改写成零结果，未完成项继续保留。",
    points: ["本周行动收敛", "失败原因记录", "可验收的周复盘"],
    icon: GitBranch,
  },
];

const outputs = [
  {
    number: "01",
    title: "飞轮总控",
    copy: "汇总已验证人物、供需、机会、安全门和本周入口，一页掌握当前关系资产。",
    href: `${REPO_URL}/blob/main/wechat-growth-flywheel-tutorial/screenshots/00-%E6%9C%80%E7%BB%88%E6%80%BB%E6%8E%A7.png`,
  },
  {
    number: "02",
    title: "结构化关系库",
    copy: "人物、需求、供给和机会各自成库，并通过稳定 ID、证据摘要和双向链接保持可追溯。",
    href: EXAMPLE_URL,
  },
  {
    number: "03",
    title: "模板与验收脚本",
    copy: "从空白 Vault、总提示词到隐私检查和包完整性测试，仓库提供可复制的完整起点。",
    href: STARTER_URL,
  },
];

const faqs = [
  {
    q: "关系增长飞轮是什么？",
    a: "它是一套开源、本地优先的微信关系知识库工作流。你可以用一份总提示词，把本人有权处理的群聊、可见朋友圈和聊天记录中的人物、项目、需求、供给与机会整理进 Obsidian。",
  },
  {
    q: "它会自动联系、群发或撮合吗？",
    a: "不会。所有外部联系默认停在草稿与待批准阶段。仓库明确要求 user_approved: false 与 external_action: none，沉默不等于授权。",
  },
  {
    q: "真实聊天和联系人会上传到 GitHub 吗？",
    a: "不会。公开仓库只包含教程、空白模板、虚构示例和验收脚本。真实联系人、聊天原文、账号信息、密钥和本地路径都不应进入公开仓库。",
  },
  {
    q: "如何开始使用？",
    a: "先阅读完整教程和安装验收清单，再浏览完全虚构的示例 Vault。完成环境、只读输入、Vault 路径与隐私扫描验收后，复制空白模板并从 10 人最小版开始。",
  },
];

function Logo() {
  return (
    <a className="brand" href="#top" aria-label="关系增长飞轮首页">
      <img className="brand__mark" src={`${ASSET_URL}/${LOGO_FILE}`} width="32" height="32" alt="" />
      <span className="brand__latin">RG<span>FLOW</span></span>
      <span className="brand__cn">关系增长飞轮</span>
    </a>
  );
}

function Header({ menuOpen, setMenuOpen }) {
  const nav = [
    ["项目是什么", "#about"],
    ["工作流", "#workflow"],
    ["你会得到", "#outputs"],
    ["常见问题", "#faq"],
  ];

  return (
    <header className="site-header">
      <Logo />
      <nav className="desktop-nav" aria-label="主导航">
        {nav.map(([label, href]) => <a href={href} key={href}>{label}</a>)}
      </nav>
      <a className="header-cta" href={REPO_URL} target="_blank" rel="noreferrer">
        <GithubLogo weight="fill" /> 查看 GitHub <ArrowUpRight weight="bold" />
      </a>
      <button
        className="menu-toggle"
        type="button"
        aria-label={menuOpen ? "关闭菜单" : "打开菜单"}
        aria-expanded={menuOpen}
        onClick={() => setMenuOpen((open) => !open)}
      >
        {menuOpen ? <X /> : <List />}
      </button>
      {menuOpen && (
        <nav className="mobile-nav" aria-label="移动端主导航">
          {nav.map(([label, href]) => (
            <a href={href} key={href} onClick={() => setMenuOpen(false)}>{label}</a>
          ))}
          <a href={REPO_URL} target="_blank" rel="noreferrer" onClick={() => setMenuOpen(false)}>在 GitHub 查看项目</a>
        </nav>
      )}
    </header>
  );
}

function HeroSignal({ signal }) {
  const Icon = signal.icon;
  return (
    <div className={`hero-signal ${signal.className}`} aria-hidden="true">
      <span className="hero-signal__icon"><Icon weight="duotone" /></span>
      <span>
        <strong>{signal.title}</strong>
        <small>{signal.note}</small>
      </span>
    </div>
  );
}

function Hero() {
  const orbitLabels = [
    ["orbit-label--content", "输入"],
    ["orbit-label--traffic", "校准"],
    ["orbit-label--nurture", "结构化"],
    ["orbit-label--convert", "行动"],
    ["orbit-label--repeat", "复盘"],
  ];

  return (
    <section className="hero" id="top">
      <div className="hero-orbit" aria-hidden="true">
        <img src={`${ASSET_URL}/flywheel-orbit.png`} alt="" width="1254" height="1254" fetchPriority="high" />
      </div>
      <div className="orbit-labels" aria-hidden="true">
        {orbitLabels.map(([className, label]) => (
          <span className={`orbit-label ${className}`} key={label}><Circle weight="fill" /> {label}</span>
        ))}
      </div>
      {signals.map((signal) => <HeroSignal signal={signal} key={signal.title} />)}
      <div className="hero__content">
        <p className="eyebrow"><span /> OPEN SOURCE · LOCAL FIRST · HUMAN APPROVAL</p>
        <h1>微信里刚加了很多人？<br />一键整理有价值的人与项目。</h1>
        <p className="hero__summary">从群聊、可见朋友圈和聊天记录中梳理关系信号，整理成人物、项目、需求与机会。<br className="desktop-break" />全程只在本地运行，原始聊天不上传，所有外部动作仍由你批准。</p>
        <div className="hero__actions">
          <a className="button button--primary" href={REPO_URL} target="_blank" rel="noreferrer">
            <GithubLogo weight="fill" /> 在 GitHub 查看项目 <ArrowUpRight weight="bold" />
          </a>
          <a className="button button--secondary" href={TUTORIAL_URL} target="_blank" rel="noreferrer">
            阅读完整教程 <ArrowRight weight="bold" />
          </a>
        </div>
        <div className="hero__proof" aria-label="项目原则">
          <span><Check weight="bold" /> 本地优先</span>
          <span><Check weight="bold" /> 证据可追溯</span>
          <span><Check weight="bold" /> 外部动作需人工批准</span>
        </div>
      </div>
      <div className="hero-trust" aria-label="项目资源概览">
        <div><GithubLogo weight="duotone" /><span><strong>MIT 开源仓库</strong><small>教程、模板与脚本公开可审计</small></span></div>
        <div><BookOpenText weight="duotone" /><span><strong>完整保姆级教程</strong><small>从安装验收到每周复盘</small></span></div>
        <div><UsersThree weight="duotone" /><span><strong>虚构示例 Vault</strong><small>无真实联系人，可安全浏览</small></span></div>
        <div><LockKey weight="duotone" /><span><strong>明确安全停止门</strong><small>权限与证据不足即暂停</small></span></div>
      </div>
      <a className="scroll-cue" href="#about">了解项目 <ArrowDown /></a>
    </section>
  );
}

function Method() {
  return (
    <section className="section method" id="about">
      <div className="section-heading">
        <p className="section-kicker">WHAT IT IS</p>
        <h2>不是自动销售工具，<br />而是一套关系证据工作流。</h2>
      </div>
      <div className="method-copy">
        <p>关系增长飞轮解决的是“短时间加了很多微信朋友，但有价值的人和项目散落在群聊、朋友圈与聊天记录里”的问题。它先校准事实与身份，再把人物、项目、需求、供给、机会和行动整理成可链接的本地知识库。</p>
        <p>系统不承诺收入，也不会自动群发、联系或撮合。它的价值是让每一个判断回到证据，让每一个外部动作都经过本人批准。</p>
      </div>
      <div className="method-metrics">
        <div><strong>5</strong><span>类核心关系对象</span></div>
        <div><strong>0</strong><span>个自动外部动作</span></div>
        <div><strong>1</strong><span>套本地证据链</span></div>
      </div>
    </section>
  );
}

function FlowExplorer() {
  const [active, setActive] = useState(0);
  const tabRefs = useRef([]);
  const stage = stages[active];
  const Icon = stage.icon;
  const selectTab = (index) => {
    const next = (index + stages.length) % stages.length;
    setActive(next);
    tabRefs.current[next]?.focus();
  };
  const handleTabKeyDown = (event, index) => {
    if (event.key === "ArrowRight" || event.key === "ArrowDown") {
      event.preventDefault();
      selectTab(index + 1);
    } else if (event.key === "ArrowLeft" || event.key === "ArrowUp") {
      event.preventDefault();
      selectTab(index - 1);
    } else if (event.key === "Home") {
      event.preventDefault();
      selectTab(0);
    } else if (event.key === "End") {
      event.preventDefault();
      selectTab(stages.length - 1);
    }
  };

  return (
    <section className="section flow" id="workflow">
      <div className="section-heading section-heading--split">
        <div>
          <p className="section-kicker">HOW IT WORKS</p>
          <h2>从关系信号，<br />到可批准的行动。</h2>
        </div>
        <p>点击任一环节，了解关系增长飞轮如何处理证据、未知项和人工批准。</p>
      </div>
      <div className="flow-shell">
        <div className="flow-tabs" role="tablist" aria-label="关系增长飞轮工作流">
          {stages.map((item, index) => (
            <button
              type="button"
              role="tab"
              id={`workflow-tab-${item.id}`}
              aria-controls={`workflow-panel-${item.id}`}
              aria-selected={active === index}
              tabIndex={active === index ? 0 : -1}
              className={active === index ? "is-active" : ""}
              onClick={() => setActive(index)}
              onKeyDown={(event) => handleTabKeyDown(event, index)}
              ref={(element) => { tabRefs.current[index] = element; }}
              key={item.id}
            >
              <span>{item.id}</span>
              {item.name}
              <ArrowRight weight="bold" />
            </button>
          ))}
        </div>
        <div
          className="flow-detail"
          role="tabpanel"
          id={`workflow-panel-${stage.id}`}
          aria-labelledby={`workflow-tab-${stage.id}`}
          tabIndex="0"
          key={stage.id}
        >
          <div className="flow-detail__icon"><Icon weight="duotone" /></div>
          <p className="flow-detail__eyebrow">{stage.name} · {stage.id}</p>
          <h3>{stage.kicker}</h3>
          <p className="flow-detail__copy">{stage.copy}</p>
          <ul>
            {stage.points.map((point) => <li key={point}><Check weight="bold" /> {point}</li>)}
          </ul>
          <span className="flow-detail__next">下一环：{stages[(active + 1) % stages.length].name} <ArrowRight /></span>
        </div>
      </div>
    </section>
  );
}

function OperatingRecord() {
  const records = ["授权信号", "身份校准", "人物与供需", "机会验证", "人工批准", "周复盘"];
  return (
    <section className="record-section" aria-label="关系增长飞轮运行流程">
      <div className="record-header">
        <div><Sparkle weight="fill" /> 证据链运行记录</div>
        <span>LOCAL WORKFLOW</span>
      </div>
      <div className="record-track">
        {records.map((record, index) => (
          <div className="record-item" key={record}>
            <span>0{index + 1}</span>
            <strong>{record}</strong>
            <small>{index === records.length - 1 ? "进入下一轮校准" : "状态与证据已保留"}</small>
          </div>
        ))}
      </div>
    </section>
  );
}

function Outputs() {
  return (
    <section className="section audience" id="outputs">
      <div className="section-heading">
        <p className="section-kicker">WHAT YOU GET</p>
        <h2>仓库里已经准备好<br />可复制、可检查的起点。</h2>
      </div>
      <div className="audience-list">
        {outputs.map((item) => (
          <article key={item.number}>
            <span>{item.number}</span>
            <h3>{item.title}</h3>
            <p>{item.copy}</p>
            <a href={item.href} target="_blank" rel="noreferrer" aria-label={`在 GitHub 查看${item.title}`}>
              <ArrowUpRight weight="bold" />
            </a>
          </article>
        ))}
      </div>
    </section>
  );
}

function FAQ() {
  const [open, setOpen] = useState(0);
  return (
    <section className="section faq" id="faq">
      <div className="section-heading">
        <p className="section-kicker">QUESTIONS</p>
        <h2>开始之前，<br />先把边界说清楚。</h2>
      </div>
      <div className="faq-list">
        {faqs.map((item, index) => (
          <article className={open === index ? "is-open" : ""} key={item.q}>
            <button
              type="button"
              id={`faq-button-${index}`}
              aria-controls={`faq-panel-${index}`}
              aria-expanded={open === index}
              onClick={() => setOpen(open === index ? -1 : index)}
            >
              <span>0{index + 1}</span>
              {item.q}
              <span className="faq-toggle">{open === index ? "−" : "+"}</span>
            </button>
            {open === index && <p id={`faq-panel-${index}`} role="region" aria-labelledby={`faq-button-${index}`}>{item.a}</p>}
          </article>
        ))}
      </div>
    </section>
  );
}

function RepositoryCTA() {
  return (
    <section className="contact" id="github">
      <div className="contact__copy">
        <p className="section-kicker">OPEN THE REPOSITORY</p>
        <h2>教程、模板、示例和脚本，<br />都在 GitHub。</h2>
        <p>官网只做一件事：帮你快速判断这个项目是否适合自己。真正的安装说明、版本基线、空白模板、虚构示例和安全验收都以仓库为准。</p>
        <div className="contact__note"><ShieldCheck weight="duotone" /> 公开仓库不应包含任何真实联系人、聊天原文、账号信息或密钥。</div>
      </div>
      <div className="repo-panel">
        <div className="repo-panel__head">
          <span><GithubLogo weight="fill" /></span>
          <div>
            <small>PUBLIC REPOSITORY</small>
            <strong>rfdiosuao / relationship-growth-flywheel</strong>
          </div>
        </div>
        <p>基于 Codex、CipherTalk 与 Obsidian 的本地关系知识库工作流。</p>
        <div className="repo-panel__meta" aria-label="仓库信息">
          <span>MIT License</span>
          <span>Windows 10/11</span>
          <span>Local First</span>
          <span>Human Approval</span>
        </div>
        <div className="repo-panel__actions">
          <a className="button button--primary" href={REPO_URL} target="_blank" rel="noreferrer">
            <GithubLogo weight="fill" /> 打开 GitHub 仓库 <ArrowUpRight weight="bold" />
          </a>
          <a className="button button--secondary" href={TUTORIAL_URL} target="_blank" rel="noreferrer">
            <BookOpenText weight="duotone" /> 阅读完整教程
          </a>
        </div>
        <p className="repo-panel__note">如果项目对你有帮助，欢迎在 GitHub 点一个 Star。</p>
      </div>
    </section>
  );
}

function Footer() {
  return (
    <footer className="site-footer">
      <Logo />
      <p>把散落在聊天里的关系信号，整理成可验证的下一步。</p>
      <div>
        <a href="#about">项目介绍</a>
        <a href={TUTORIAL_URL} target="_blank" rel="noreferrer">完整教程</a>
        <a href={REPO_URL} target="_blank" rel="noreferrer">GitHub <ArrowUpRight /></a>
      </div>
      <small>© 2026 RELATIONSHIP GROWTH FLYWHEEL · 最后更新：<time dateTime="2026-07-26">2026-07-26</time></small>
    </footer>
  );
}

export function App() {
  const [menuOpen, setMenuOpen] = useState(false);
  return (
    <>
      <a className="skip-link" href="#main-content">跳到主要内容</a>
      <Header menuOpen={menuOpen} setMenuOpen={setMenuOpen} />
      <main id="main-content">
        <Hero />
        <Method />
        <FlowExplorer />
        <OperatingRecord />
        <Outputs />
        <FAQ />
        <RepositoryCTA />
      </main>
      <Footer />
    </>
  );
}
