import { useState } from "react";
import {
  ArrowDown,
  ArrowRight,
  ArrowUpRight,
  ChartLineUp,
  ChatCircleDots,
  Check,
  Circle,
  CircleNotch,
  GitBranch,
  List,
  LockKey,
  MegaphoneSimple,
  Notebook,
  PaperPlaneTilt,
  Path,
  Sparkle,
  Target,
  UsersThree,
  X,
} from "@phosphor-icons/react";

const signals = [
  { className: "signal--content", icon: Notebook, title: "内容引擎", note: "持续生产与分发" },
  { className: "signal--private", icon: UsersThree, title: "私域承接", note: "把流量变成关系" },
  { className: "signal--follow", icon: ChatCircleDots, title: "自动跟进", note: "让每次触达有下文" },
  { className: "signal--data", icon: ChartLineUp, title: "数据复盘", note: "让增长有迹可循" },
];

const stages = [
  {
    id: "01",
    name: "内容",
    kicker: "先制造值得被转发的理由",
    copy: "围绕真实问题建立选题池、内容模板与发布节奏，让内容不再是一次性消耗。",
    points: ["选题与内容资产化", "多平台分发节奏", "从阅读到加微的路径"],
    icon: Notebook,
  },
  {
    id: "02",
    name: "引流",
    kicker: "让兴趣自然流向微信",
    copy: "给不同内容匹配清晰的加微理由、入口与欢迎承诺，减少用户从心动到行动的损耗。",
    points: ["多触点引流设计", "渠道与来源识别", "欢迎语即时兑现"],
    icon: MegaphoneSimple,
  },
  {
    id: "03",
    name: "承接",
    kicker: "把陌生流量变成可理解的人",
    copy: "用标签、分层与轻量互动识别意图，让每位新好友都进入适合自己的沟通路径。",
    points: ["用户标签与分层", "朋友圈内容编排", "关键行为信号记录"],
    icon: UsersThree,
  },
  {
    id: "04",
    name: "转化",
    kicker: "在正确的时点推进下一步",
    copy: "把案例、信任、产品说明和跟进动作编成可重复的节奏，让成交来自理解而非催促。",
    points: ["信任内容序列", "意向跟进 SOP", "咨询与成交复盘"],
    icon: Target,
  },
  {
    id: "05",
    name: "复购",
    kicker: "让一次成交成为下一轮起点",
    copy: "通过交付反馈、周期触达与口碑推荐持续积累关系价值，让老客户重新带来新增长。",
    points: ["交付反馈回流", "复购与唤醒节奏", "口碑与转介绍机制"],
    icon: GitBranch,
  },
];

const audiences = [
  {
    number: "01",
    title: "知识型创作者",
    copy: "把内容影响力沉淀为微信关系资产，建立从公开表达到账户营收的稳定路径。",
  },
  {
    number: "02",
    title: "专业服务团队",
    copy: "把顾问经验变成内容与跟进 SOP，缩短客户建立信任和做出决策的时间。",
  },
  {
    number: "03",
    title: "本地与社群生意",
    copy: "连接到店、社群、朋友圈和复购触达，让每次成交都积累下一次增长机会。",
  },
];

const faqs = [
  {
    q: "微信增长飞轮是一套软件，还是一项服务？",
    a: "它首先是一套增长方法与落地系统。我们会从现状诊断开始，帮你梳理内容、引流、承接、转化和复购，并把关键动作整理成团队可持续执行的流程。",
  },
  {
    q: "还没有大量粉丝，适合现在开始吗？",
    a: "适合。飞轮强调的是每一次触达是否能被承接和积累，而不是先追求巨大流量。越早建立闭环，后续的每一份内容投入越不容易浪费。",
  },
  {
    q: "会不会需要更换现有工具？",
    a: "通常不需要。我们优先基于你已经在用的公众号、视频号、企业微信或个人微信梳理流程，只在确实能减少重复劳动时引入新工具。",
  },
];

function Logo() {
  return (
    <a className="brand" href="#top" aria-label="WEFLOW 微信增长飞轮首页">
      <span className="brand__latin">WE<span>FLOW</span></span>
      <span className="brand__cn">微信增长飞轮</span>
    </a>
  );
}

function Header({ menuOpen, setMenuOpen }) {
  const nav = [
    ["方法", "#方法"],
    ["运行流程", "#流程"],
    ["适用场景", "#场景"],
    ["常见问题", "#问题"],
  ];

  return (
    <header className="site-header">
      <Logo />
      <nav className="desktop-nav" aria-label="主导航">
        {nav.map(([label, href]) => <a href={href} key={href}>{label}</a>)}
      </nav>
      <a className="header-cta" href="#诊断">预约诊断 <ArrowUpRight weight="bold" /></a>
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
          <a href="#诊断" onClick={() => setMenuOpen(false)}>预约增长诊断</a>
        </nav>
      )}
    </header>
  );
}

function HeroSignal({ signal }) {
  const Icon = signal.icon;
  return (
    <div className={`hero-signal ${signal.className}`}>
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
    ["orbit-label--content", "内容"],
    ["orbit-label--traffic", "引流"],
    ["orbit-label--nurture", "承接"],
    ["orbit-label--convert", "转化"],
    ["orbit-label--repeat", "复购"],
  ];

  return (
    <section className="hero" id="top">
      <div className="hero-orbit" aria-hidden="true">
        <img src="./assets/flywheel-orbit.png" alt="" />
      </div>
      <div className="orbit-labels" aria-hidden="true">
        {orbitLabels.map(([className, label]) => (
          <span className={`orbit-label ${className}`} key={label}><Circle weight="fill" /> {label}</span>
        ))}
      </div>
      {signals.map((signal) => <HeroSignal signal={signal} key={signal.title} />)}
      <div className="hero__content">
        <h1>让每一次内容，<br />都推动下一次增长</h1>
        <p className="eyebrow"><span /> 增长系统 · 现在开始运转</p>
        <p className="hero__summary">把内容、引流、承接、转化和复购，<br className="desktop-break" />连成一套会自我加速的微信增长系统。</p>
        <div className="hero__actions">
          <a className="button button--primary" href="#方法">查看增长蓝图 <ArrowRight weight="bold" /></a>
          <a className="button button--secondary" href="#诊断">预约增长诊断</a>
        </div>
        <div className="hero__proof" aria-label="核心价值">
          <span><Check weight="bold" /> 打通全链路</span>
          <span><Check weight="bold" /> 沉淀私域资产</span>
          <span><Check weight="bold" /> 数据驱动增长</span>
        </div>
      </div>
      <div className="hero-trust" aria-label="增长飞轮能力概览">
        <div><Path weight="duotone" /><span><strong>5 个增长环节</strong><small>从内容到复购完整闭环</small></span></div>
        <div><UsersThree weight="duotone" /><span><strong>关系持续沉淀</strong><small>每次触达都留下资产</small></span></div>
        <div><ChartLineUp weight="duotone" /><span><strong>全链路可复盘</strong><small>找到最值得推动的一环</small></span></div>
        <div><LockKey weight="duotone" /><span><strong>适配微信生态</strong><small>基于现有工具轻量落地</small></span></div>
      </div>
      <a className="scroll-cue" href="#方法">向下探索 <ArrowDown /></a>
    </section>
  );
}

function Method() {
  return (
    <section className="section method" id="方法">
      <div className="section-heading">
        <p className="section-kicker">WHY FLYWHEEL</p>
        <h2>不是做更多动作，<br />而是让每个动作接上下一环。</h2>
      </div>
      <div className="method-copy">
        <p>大多数增长卡住，不是因为没有流量，而是内容发完就结束、好友加完没人接、成交之后没有复购。</p>
        <p>增长飞轮把散落的动作重新接起来，让前一步产生的数据、信任和关系，成为下一步的燃料。</p>
      </div>
      <div className="method-metrics">
        <div><strong>5</strong><span>个环节连成闭环</span></div>
        <div><strong>1</strong><span>套可执行增长台账</span></div>
        <div><strong>∞</strong><span>每一轮都积累资产</span></div>
      </div>
    </section>
  );
}

function FlowExplorer() {
  const [active, setActive] = useState(0);
  const stage = stages[active];
  const Icon = stage.icon;

  return (
    <section className="section flow" id="流程">
      <div className="section-heading section-heading--split">
        <div>
          <p className="section-kicker">THE SYSTEM</p>
          <h2>一套系统，<br />接住每一步。</h2>
        </div>
        <p>点击任一环节，看看它如何给下一环提供燃料。</p>
      </div>
      <div className="flow-shell">
        <div className="flow-tabs" role="tablist" aria-label="增长飞轮环节">
          {stages.map((item, index) => (
            <button
              type="button"
              role="tab"
              aria-selected={active === index}
              className={active === index ? "is-active" : ""}
              onClick={() => setActive(index)}
              key={item.id}
            >
              <span>{item.id}</span>
              {item.name}
              <ArrowRight weight="bold" />
            </button>
          ))}
        </div>
        <div className="flow-detail" role="tabpanel" key={stage.id}>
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

function Audience() {
  return (
    <section className="section audience" id="场景">
      <div className="section-heading">
        <p className="section-kicker">BUILT FOR RELATIONSHIPS</p>
        <h2>适合每一门<br />依靠信任成交的生意。</h2>
      </div>
      <div className="audience-list">
        {audiences.map((item) => (
          <article key={item.number}>
            <span>{item.number}</span>
            <h3>{item.title}</h3>
            <p>{item.copy}</p>
            <ArrowUpRight weight="bold" />
          </article>
        ))}
      </div>
    </section>
  );
}

function OperatingRecord() {
  const records = ["内容发布", "好友进入", "标签识别", "自动跟进", "咨询成交", "复购回流"];
  return (
    <section className="record-section" aria-label="增长飞轮运行记录示例">
      <div className="record-header">
        <div><Sparkle weight="fill" /> 增长运行记录</div>
        <span>LIVE SYSTEM</span>
      </div>
      <div className="record-track">
        {records.map((record, index) => (
          <div className="record-item" key={record}>
            <span>0{index + 1}</span>
            <strong>{record}</strong>
            <small>{index === records.length - 1 ? "回到下一轮内容" : "信号已传递"}</small>
          </div>
        ))}
      </div>
    </section>
  );
}

function FAQ() {
  const [open, setOpen] = useState(0);
  return (
    <section className="section faq" id="问题">
      <div className="section-heading">
        <p className="section-kicker">QUESTIONS</p>
        <h2>开始之前，<br />你可能还想知道。</h2>
      </div>
      <div className="faq-list">
        {faqs.map((item, index) => (
          <article className={open === index ? "is-open" : ""} key={item.q}>
            <button type="button" aria-expanded={open === index} onClick={() => setOpen(open === index ? -1 : index)}>
              <span>0{index + 1}</span>
              {item.q}
              <span className="faq-toggle">{open === index ? "−" : "+"}</span>
            </button>
            {open === index && <p>{item.a}</p>}
          </article>
        ))}
      </div>
    </section>
  );
}

function Contact() {
  const [status, setStatus] = useState("idle");

  function submit(event) {
    event.preventDefault();
    setStatus("loading");
    window.setTimeout(() => setStatus("success"), 700);
  }

  return (
    <section className="contact" id="诊断">
      <div className="contact__copy">
        <p className="section-kicker">START THE LOOP</p>
        <h2>让你的增长飞轮，<br />从今天开始转动。</h2>
        <p>留下当前最想解决的增长问题，我们会用一张清晰的飞轮蓝图，帮你找到最值得先推动的一环。</p>
        <div className="contact__note"><LockKey weight="duotone" /> 仅用于本次诊断沟通，不会公开或转交你的信息。</div>
      </div>
      {status === "success" ? (
        <div className="success-panel" role="status">
          <span><Check weight="bold" /></span>
          <h3>已记录你的增长问题</h3>
          <p>这是官网演示提交状态。接入正式表单后，信息会进入你的业务工作流。</p>
          <button type="button" onClick={() => setStatus("idle")}>再提交一条</button>
        </div>
      ) : (
        <form className="contact-form" onSubmit={submit}>
          <label>
            <span>怎么称呼你？</span>
            <input required name="name" placeholder="你的名字 / 团队名" />
          </label>
          <label>
            <span>方便联系的微信</span>
            <input required name="wechat" placeholder="WeChat ID" />
          </label>
          <label className="contact-form__wide">
            <span>现在最想推动哪一环？</span>
            <select name="stage" defaultValue="">
              <option value="" disabled>选择一个增长环节</option>
              {stages.map((stage) => <option value={stage.name} key={stage.id}>{stage.name}</option>)}
            </select>
          </label>
          <label className="contact-form__wide">
            <span>简单说说当前卡点</span>
            <textarea required name="challenge" rows="4" placeholder="例如：内容有阅读，但很少有人主动加微信……" />
          </label>
          <button className="button button--primary contact-form__wide" type="submit" disabled={status === "loading"}>
            {status === "loading" ? <><CircleNotch className="spin" /> 正在生成诊断卡片</> : <>预约增长诊断 <PaperPlaneTilt weight="bold" /></>}
          </button>
        </form>
      )}
    </section>
  );
}

function Footer() {
  return (
    <footer className="site-footer">
      <Logo />
      <p>让内容、关系和数据持续推动下一次增长。</p>
      <div>
        <a href="#方法">增长方法</a>
        <a href="#流程">运行流程</a>
        <a href="https://github.com/rfdiosuao/relationship-growth-flywheel" target="_blank" rel="noreferrer">GitHub <ArrowUpRight /></a>
      </div>
      <small>© 2026 WEFLOW · 微信增长飞轮</small>
    </footer>
  );
}

export function App() {
  const [menuOpen, setMenuOpen] = useState(false);
  return (
    <>
      <Header menuOpen={menuOpen} setMenuOpen={setMenuOpen} />
      <main>
        <Hero />
        <Method />
        <FlowExplorer />
        <OperatingRecord />
        <Audience />
        <FAQ />
        <Contact />
      </main>
      <Footer />
    </>
  );
}
