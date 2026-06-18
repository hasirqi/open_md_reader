import DOMPurify from 'dompurify';
import hljs from 'highlight.js/lib/common';
import markdownIt from 'markdown-it';
import anchor from 'markdown-it-anchor';
import footnote from 'markdown-it-footnote';
import taskLists from 'markdown-it-task-lists';
import mermaid from 'mermaid';

const md = markdownIt({
  html: true,
  linkify: true,
  typographer: true,
  breaks: false,
  highlight(code, language) {
    const normalizedLanguage = normalizeLanguage(language);

    if (normalizedLanguage && hljs.getLanguage(normalizedLanguage)) {
      try {
        return hljs.highlight(code, {
          language: normalizedLanguage,
          ignoreIllegals: true,
        }).value;
      } catch (_) {
        return escapeHtml(code);
      }
    }

    return escapeHtml(code);
  },
})
  .use(anchor, {
    permalink: anchor.permalink.headerLink(),
    slugify: slugifyHeading,
  })
  .use(footnote)
  .use(taskLists, {
    enabled: false,
    label: true,
    labelAfter: true,
  });

const defaultFenceRenderer =
  md.renderer.rules.fence ||
  ((tokens, idx, options, _env, self) => self.renderToken(tokens, idx, options));

md.renderer.rules.fence = (tokens, idx, options, env, self) => {
  const token = tokens[idx];
  const language = token.info.trim().split(/\s+/)[0].toLowerCase();

  if (language === 'mermaid') {
    const source = token.content.trim();
    return `<figure class="diagram-card" data-diagram="mermaid">
      <figcaption>
        <span>Mermaid diagram</span>
        <div class="diagram-toolbar" aria-label="Diagram controls">
          <button type="button" data-diagram-action="zoom-out">-</button>
          <button type="button" data-diagram-action="zoom-reset">Fit</button>
          <button type="button" data-diagram-action="zoom-in">+</button>
          <button type="button" data-diagram-action="toggle-source">Source</button>
        </div>
      </figcaption>
      <div class="mermaid">${escapeHtml(source)}</div>
      <pre class="diagram-source"><code>${escapeHtml(source)}</code></pre>
    </figure>`;
  }

  const languageLabel = language ? `<div class="code-lang">${escapeHtml(language)}</div>` : '';

  if (!language && looksLikeTextDiagram(token.content)) {
    return `<figure class="text-diagram-card">
      <figcaption>Text diagram</figcaption>
      <pre><code>${escapeHtml(token.content.trimEnd())}</code></pre>
    </figure>`;
  }

  const rendered = defaultFenceRenderer(tokens, idx, options, env, self);
  return `<div class="code-card">${languageLabel}${rendered}</div>`;
};

function normalizeLanguage(language) {
  switch ((language || '').toLowerCase()) {
    case 'c#':
    case 'csharp':
      return 'cs';
    case 'py3':
      return 'python';
    case 'shell':
      return 'bash';
    case 'typescriptreact':
    case 'tsx':
      return 'typescript';
    default:
      return language;
  }
}

function slugifyHeading(value) {
  return value
    .trim()
    .toLowerCase()
    .replace(/[^\p{Letter}\p{Number}\s-]/gu, '')
    .replace(/\s+/g, '-');
}

function escapeHtml(value) {
  return value
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&#039;');
}

function looksLikeTextDiagram(value) {
  const lines = value
    .split(/\r?\n/)
    .map((line) => line.trimEnd())
    .filter(Boolean);

  if (lines.length < 4) {
    return false;
  }

  const diagramLineCount = lines.filter((line) =>
    /(\|.*\||[-_=]{3,}|<-+|-+>|[+|:]{2,})/.test(line),
  ).length;
  const labelLineCount = lines.filter((line) =>
    /(?:MAN|SUP|SWE|SYS|ASPICE|HV|DC|BUS|IGBT|PTC|MCU|trace|design|verify|requirement|issue)/i.test(
      line,
    ),
  ).length;

  return diagramLineCount >= 3 && diagramLineCount + labelLineCount >= lines.length * 0.35;
}

async function renderMarkdown(payload) {
  const app = document.getElementById('document-root');
  const title = document.getElementById('document-title');

  if (!app || !title) {
    return;
  }

  document.title = payload.fileName || 'OpenMD Reader';
  title.textContent = payload.fileName || 'Untitled Markdown';

  const rawHtml = md.render(payload.markdown || '');
  app.innerHTML = DOMPurify.sanitize(rawHtml, {
    USE_PROFILES: {
      html: true,
      svg: true,
      mathMl: true,
    },
    ADD_ATTR: ['target', 'rel', 'class', 'id', 'data-diagram', 'data-diagram-action'],
  });

  await renderMermaid();
  wireDiagramControls();
  wireExternalLinks();
}

async function renderMermaid() {
  mermaid.initialize({
    startOnLoad: false,
    securityLevel: 'strict',
    theme: 'base',
    themeVariables: {
      fontFamily: 'Inter, "Segoe UI", "Yu Gothic UI", sans-serif',
      primaryColor: '#f4f0ff',
      primaryBorderColor: '#8f7edc',
      primaryTextColor: '#24242a',
      lineColor: '#4f5358',
      secondaryColor: '#fff8da',
      tertiaryColor: '#eef7ff',
      noteBkgColor: '#fff4cc',
      noteTextColor: '#24242a',
    },
    flowchart: {
      htmlLabels: false,
      curve: 'basis',
    },
  });

  try {
    await mermaid.run({
      querySelector: '.mermaid',
      suppressErrors: false,
    });
  } catch (error) {
    for (const card of document.querySelectorAll('.diagram-card')) {
      if (!card.querySelector('.mermaid svg')) {
        card.classList.add('diagram-error');
        const message = document.createElement('div');
        message.className = 'diagram-error-message';
        message.textContent = error?.message || 'Could not render this Mermaid diagram.';
        card.append(message);
      }
    }
  }
}

function wireDiagramControls() {
  document.querySelectorAll('.diagram-card').forEach((card) => {
    const svg = card.querySelector('.mermaid svg');
    const resetButton = card.querySelector('[data-diagram-action="zoom-reset"]');

    if (svg) {
      fitMermaidDiagram(card, svg, resetButton);
    }

    card.querySelectorAll('[data-diagram-action]').forEach((button) => {
      button.addEventListener('click', () => {
        const action = button.dataset.diagramAction;

        if (action === 'toggle-source') {
          card.classList.toggle('show-source');
          return;
        }

        if (!svg) {
          return;
        }

        const fitScale = Number.parseFloat(card.dataset.fitScale || '1');
        const currentScale = Number.parseFloat(card.dataset.scale || fitScale.toString());
        const nextScale = clampScale(
          action === 'zoom-in'
            ? currentScale + 0.08
            : action === 'zoom-out'
              ? currentScale - 0.08
              : fitScale,
          fitScale,
        );
        const baseWidth = readSvgBaseWidth(svg);

        card.dataset.scale = nextScale.toFixed(3);
        svg.style.width = `${Math.round(baseWidth * nextScale)}px`;

        if (resetButton) {
          resetButton.textContent =
            Math.abs(nextScale - fitScale) < 0.01 ? 'Fit' : `${Math.round(nextScale * 100)}%`;
        }
      });
    });
  });

  window.addEventListener('resize', fitAllMermaidDiagrams);
}

function fitAllMermaidDiagrams() {
  document.querySelectorAll('.diagram-card').forEach((card) => {
    const svg = card.querySelector('.mermaid svg');
    const resetButton = card.querySelector('[data-diagram-action="zoom-reset"]');

    if (svg) {
      fitMermaidDiagram(card, svg, resetButton);
    }
  });
}

function fitMermaidDiagram(card, svg, resetButton) {
  const baseWidth = readSvgBaseWidth(svg);
  const fitScale = readDiagramFitScale(card, baseWidth);
  card.dataset.fitScale = fitScale.toFixed(3);
  card.dataset.scale = fitScale.toFixed(3);
  svg.style.maxWidth = 'none';
  svg.style.width = `${Math.round(baseWidth * fitScale)}px`;

  if (resetButton) {
    resetButton.textContent = 'Fit';
  }
}

function readDiagramFitScale(card, baseWidth) {
  const canvas = card.querySelector('.mermaid');
  const availableWidth = Math.max((canvas?.clientWidth || card.clientWidth) - 48, 320);

  return Math.min(1, availableWidth / baseWidth);
}

function readSvgBaseWidth(svg) {
  const viewBox = svg.getAttribute('viewBox')?.split(/\s+/).map(Number);

  if (viewBox?.length === 4 && Number.isFinite(viewBox[2])) {
    return Math.max(viewBox[2], 720);
  }

  const width = Number.parseFloat(svg.getAttribute('width') || '');
  return Number.isFinite(width) ? Math.max(width, 720) : 1100;
}

function clampScale(value, fitScale) {
  return Math.min(Math.max(value, 0.35), fitScale);
}

function wireExternalLinks() {
  document.querySelectorAll('a[href]').forEach((link) => {
    link.setAttribute('rel', 'noreferrer noopener');
  });
}

window.renderOpenMdMarkdown = renderMarkdown;

if (window.__OPEN_MD_PAYLOAD__) {
  renderMarkdown(window.__OPEN_MD_PAYLOAD__);
}
