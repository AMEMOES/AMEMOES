/*
 * 萌芽の资料库 · 主题配色与外观控制器 appearance.js
 * ---------------------------------------------------------------------------
 * 功能：
 *   1. 在首屏绘制前应用三套主题配色（霜地默认、霞绯、梨花白）与
 *      「跟随系统 / 浅色 / 深色」外观，避免闪烁。
 *   2. 绑定右下角主题与外观悬浮窗，支持关闭、Esc、点击外部收起与键盘操作。
 *   3. 把选择保存到 localStorage，首页与版本记录页共享同一偏好。
 *   4. 切换时优先使用 View Transitions 做整页交叉淡入淡出，渐变光晕仍由 CSS 缓慢流动。
 * 说明：只使用原生 DOM API，无第三方依赖。
 */
(() => {
  'use strict';

  const root = document.documentElement;
  const PALETTES = Object.freeze({
    shuangdi: { name: '霜地', isDefault: true },
    xiafei: { name: '霞绯' },
    lihua: { name: '梨花白' }
  });
  const APPEARANCES = Object.freeze({
    system: { label: '跟随系统' },
    light: { label: '浅色' },
    dark: { label: '深色' }
  });
  const DEFAULT_STATE = Object.freeze({ palette: 'shuangdi', appearance: 'system' });
  const STORAGE_KEYS = Object.freeze({
    palette: 'mengya.theme.palette',
    appearance: 'mengya.appearance'
  });
  const LEGACY_APPEARANCE_KEY = 'mengya.theme.appearance';
  const systemDark = window.matchMedia('(prefers-color-scheme: dark)');
  const reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)');
  let colorMeta = null;

  function owns(object, key) {
    return Object.prototype.hasOwnProperty.call(object, key);
  }

  function readState() {
    let palette = DEFAULT_STATE.palette;
    let appearance = DEFAULT_STATE.appearance;
    try {
      const savedPalette = window.localStorage.getItem(STORAGE_KEYS.palette);
      // 兼容此前主题面板保存过的外观选择；旧外观值仍为 system / light / dark。
      const savedAppearance = window.localStorage.getItem(STORAGE_KEYS.appearance) || window.localStorage.getItem(LEGACY_APPEARANCE_KEY);
      // 旧默认主题（萌芽绿）的内部编号是 mengya，升级后仍沿用为新的默认主题霜地。
      if (savedPalette === 'mengya') palette = 'shuangdi';
      else if (savedPalette && owns(PALETTES, savedPalette)) palette = savedPalette;
      if (savedAppearance && owns(APPEARANCES, savedAppearance)) appearance = savedAppearance;
    } catch (error) {
      // 本地存储不可用时使用默认主题与跟随系统。
    }
    return { palette, appearance };
  }

  function saveState(nextState) {
    try {
      window.localStorage.setItem(STORAGE_KEYS.palette, nextState.palette);
      window.localStorage.setItem(STORAGE_KEYS.appearance, nextState.appearance);
      window.localStorage.removeItem(LEGACY_APPEARANCE_KEY);
    } catch (error) {
      // 写入失败不影响当前会话中的即时切换。
    }
  }

  function resolveMode(appearance) {
    if (appearance === 'dark' || appearance === 'light') return appearance;
    return systemDark.matches ? 'dark' : 'light';
  }

  function prepareThemeColorMeta() {
    if (colorMeta) return;
    // 停用无脚本时按系统媒体查询生效的两个元标签，改由当前主题与外观统一接管。
    document.querySelectorAll('meta[name="theme-color"]').forEach((meta) => {
      meta.setAttribute('media', 'not all');
    });
    colorMeta = document.createElement('meta');
    colorMeta.setAttribute('name', 'theme-color');
    colorMeta.setAttribute('data-appearance-color', '');
    document.head.appendChild(colorMeta);
  }

  function syncThemeColor() {
    prepareThemeColorMeta();
    const pageColor = window.getComputedStyle(root).getPropertyValue('--page').trim();
    if (pageColor) colorMeta.setAttribute('content', pageColor);
  }

  let state = readState();

  function applyTheme() {
    const mode = resolveMode(state.appearance);
    root.dataset.palette = state.palette;
    root.dataset.appearance = state.appearance;
    root.dataset.mode = mode;
    syncThemeColor();
  }

  // 尽早应用，保证页面首屏即为已保存的主题配色与外观。
  applyTheme();

  function initAppearanceWidget() {
    const dock = document.querySelector('[data-appearance-dock]');
    if (!dock) return;

    const panel = dock.querySelector('[data-appearance-panel]');
    const toggle = dock.querySelector('[data-appearance-toggle]');
    const closeButton = dock.querySelector('[data-appearance-close]');
    const status = dock.querySelector('[data-appearance-status]');
    const paletteInputs = Array.from(dock.querySelectorAll('input[name="theme-palette"]'));
    const appearanceInputs = Array.from(dock.querySelectorAll('input[name="appearance-mode"]'));

    if (!panel || !toggle || !closeButton) return;

    function describeCurrent() {
      const palette = PALETTES[state.palette];
      const paletteLabel = palette.isDefault ? `${palette.name}（默认）` : palette.name;
      const appearance = APPEARANCES[state.appearance];
      const effectiveMode = resolveMode(state.appearance) === 'dark' ? '深色' : '浅色';
      const appearanceLabel = state.appearance === 'system' ? `${appearance.label}（${effectiveMode}）` : appearance.label;
      return { paletteLabel, appearance: appearance.label, appearanceLabel };
    }

    function syncControls() {
      paletteInputs.forEach((input) => {
        input.checked = input.value === state.palette;
      });
      appearanceInputs.forEach((input) => {
        input.checked = input.value === state.appearance;
      });

      const current = describeCurrent();
      if (status) status.textContent = `当前：${current.paletteLabel} · ${current.appearanceLabel}`;
      toggle.title = `主题设置：${current.paletteLabel} · ${current.appearanceLabel}`;
      toggle.setAttribute(
        'aria-label',
        panel.hidden
          ? `打开主题与外观设置，当前：${current.paletteLabel} · ${current.appearanceLabel}`
          : '收起主题与外观设置'
      );
    }

    function refresh(persist) {
      applyTheme();
      syncControls();
      if (persist) saveState(state);
    }

    // 支持时用 View Transitions 衔接新旧配色；减少动态效果或旧浏览器直接切换。
    function refreshWithTransition(persist) {
      const update = () => refresh(persist);
      if (typeof document.startViewTransition === 'function' && !reduceMotion.matches) {
        try {
          const transition = document.startViewTransition(update);
          // 过渡被新的切换打断或页面跳转时，浏览器会拒绝旧过渡的 Promise；
          // 这里吸收预期的拒绝，避免控制台出现未处理的 Promise 噪点。
          if (transition) {
            if (transition.ready && typeof transition.ready.catch === 'function') {
              transition.ready.catch(() => {});
            }
            if (transition.finished && typeof transition.finished.catch === 'function') {
              transition.finished.catch(() => {});
            }
          }
          return;
        } catch (error) {
          // 极少数环境会拒绝启动过渡，退回即时切换。
        }
      }
      update();
    }

    function setPanelOpen(open, restoreFocus) {
      panel.hidden = !open;
      toggle.setAttribute('aria-expanded', String(Boolean(open)));
      syncControls();

      if (open) {
        // 把焦点交给当前选中的主题单选框，Tab 即可继续访问外观选项。
        const selected = panel.querySelector('input[name="theme-palette"]:checked') || panel.querySelector('input[name="appearance-mode"]:checked') || closeButton;
        window.requestAnimationFrame(() => {
          if (!panel.hidden) selected.focus({ preventScroll: true });
        });
      } else if (restoreFocus) {
        toggle.focus({ preventScroll: true });
      }
    }

    toggle.addEventListener('click', () => {
      setPanelOpen(panel.hidden, false);
    });

    closeButton.addEventListener('click', () => {
      setPanelOpen(false, true);
    });

    panel.addEventListener('change', (event) => {
      const input = event.target;
      if (!(input instanceof HTMLInputElement)) return;

      if (input.name === 'theme-palette' && owns(PALETTES, input.value)) {
        if (state.palette === input.value) return;
        state = { ...state, palette: input.value };
        refreshWithTransition(true);
      } else if (input.name === 'appearance-mode' && owns(APPEARANCES, input.value)) {
        if (state.appearance === input.value) return;
        state = { ...state, appearance: input.value };
        refreshWithTransition(true);
      }
    });

    // Esc 收起并将焦点还给悬浮按钮；点击悬浮窗外部同样收起。
    document.addEventListener('keydown', (event) => {
      if (event.key === 'Escape' && !panel.hidden) {
        event.preventDefault();
        setPanelOpen(false, true);
      }
    });

    document.addEventListener('click', (event) => {
      if (!panel.hidden && !dock.contains(event.target)) {
        setPanelOpen(false, false);
      }
    });

    // 系统外观变化时，仅在“跟随系统”模式下实时刷新；手动浅 / 深色保持不变。
    function handleSystemChange() {
      if (state.appearance === 'system') refreshWithTransition(false);
    }
    if (typeof systemDark.addEventListener === 'function') {
      systemDark.addEventListener('change', handleSystemChange);
    } else if (typeof systemDark.addListener === 'function') {
      systemDark.addListener(handleSystemChange);
    }

    // 同一浏览器打开首页与版本记录页时，另一标签页的修改也会同步。
    window.addEventListener('storage', (event) => {
      if (event.key === null || event.key === STORAGE_KEYS.palette || event.key === STORAGE_KEYS.appearance || event.key === LEGACY_APPEARANCE_KEY) {
        state = readState();
        refreshWithTransition(false);
      }
    });

    // 先同步选中状态，再显示由脚本控制的悬浮按钮。
    refresh(false);
    dock.hidden = false;
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', initAppearanceWidget, { once: true });
  } else {
    initAppearanceWidget();
  }
})();
