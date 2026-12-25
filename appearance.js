/*
 * 萌芽の资料库 · 主题配色与外观控制器 appearance.js
 * ---------------------------------------------------------------------------
 * 功能：
 *   1. 在首屏绘制前应用三套主题配色（霜地默认、霞绯、梨花白）与
 *      初始跟随系统 / 手动浅色或深色的外观，避免闪烁。
 *   2. 页脚主题操作组：浅色 / 深色切换开关、主题配色下拉选择与历史记录入口，支持键盘与读屏操作。
 *   3. 把选择保存到 localStorage，首页、友链页与版本记录页共享同一偏好。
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

    const modeToggle = dock.querySelector('[data-appearance-toggle]');
    const picker = document.querySelector('[data-theme-picker]');
    if (!modeToggle || !picker) return;
    const pickerToggle = picker.querySelector('[data-theme-picker-toggle]');
    const pickerMenu = picker.querySelector('[data-theme-picker-menu]');
    const pickerValue = picker.querySelector('[data-theme-picker-value]');
    const paletteInputs = Array.from(picker.querySelectorAll('input[name="theme-palette"]'));
    if (!pickerToggle || !pickerMenu || !pickerValue || paletteInputs.length === 0) return;

    let pickerOpen = false;

    function setPickerOpen(open, options = {}) {
      pickerOpen = Boolean(open);
      pickerMenu.hidden = !pickerOpen;
      pickerToggle.setAttribute('aria-expanded', String(pickerOpen));

      if (pickerOpen && options.focusOption) {
        const selected = paletteInputs.find((input) => input.checked) || paletteInputs[0];
        window.requestAnimationFrame(() => {
          if (pickerOpen) selected.focus({ preventScroll: true });
        });
      } else if (!pickerOpen && options.returnFocus) {
        pickerToggle.focus({ preventScroll: true });
      }
    }

    function syncControls() {
      paletteInputs.forEach((input) => {
        input.checked = input.value === state.palette;
      });

      const paletteName = PALETTES[state.palette].name;
      pickerValue.textContent = paletteName;
      pickerToggle.setAttribute('aria-label', `主题配色：${paletteName}`);

      const isDark = resolveMode(state.appearance) === 'dark';
      const currentLabel = isDark ? '深色' : '浅色';
      const nextLabel = isDark ? '浅色' : '深色';
      const systemNote = state.appearance === 'system' ? '（跟随系统）' : '';
      modeToggle.setAttribute('aria-checked', String(isDark));
      modeToggle.title = `当前：${currentLabel}${systemNote} · 点击切换为${nextLabel}`;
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

    // 切换开关只在浅色与深色之间切换；首次加载仍可跟随系统，手动切换后保存明确模式。
    modeToggle.addEventListener('click', () => {
      const nextAppearance = resolveMode(state.appearance) === 'dark' ? 'light' : 'dark';
      state = { ...state, appearance: nextAppearance };
      refreshWithTransition(true);
    });

    // 主题下拉：以原生单选框保存状态，保留方向键与读屏语义。
    pickerToggle.addEventListener('click', () => {
      setPickerOpen(!pickerOpen, { focusOption: !pickerOpen });
    });

    pickerToggle.addEventListener('keydown', (event) => {
      if (!pickerOpen && (event.key === 'ArrowDown' || event.key === 'ArrowUp')) {
        event.preventDefault();
        setPickerOpen(true, { focusOption: true });
      }
    });

    picker.addEventListener('change', (event) => {
      const input = event.target;
      if (!(input instanceof HTMLInputElement)) return;
      if (input.name !== 'theme-palette' || !owns(PALETTES, input.value)) return;
      if (state.palette === input.value) return;
      state = { ...state, palette: input.value };
      if (pickerOpen) setPickerOpen(false, { returnFocus: true });
      refreshWithTransition(true);
    });

    // 选中已检查的同一项时不会触发 change，点击菜单项后也统一收起。
    pickerMenu.addEventListener('click', (event) => {
      if (!(event.target instanceof Element) || !event.target.closest('.theme-option')) return;
      window.setTimeout(() => {
        if (pickerOpen) setPickerOpen(false, { returnFocus: true });
      }, 0);
    });

    document.addEventListener('keydown', (event) => {
      if (event.key !== 'Escape' || !pickerOpen) return;
      event.preventDefault();
      setPickerOpen(false, { returnFocus: true });
    });

    document.addEventListener('pointerdown', (event) => {
      if (pickerOpen && event.target instanceof Node && !picker.contains(event.target)) {
        setPickerOpen(false);
      }
    });

    document.addEventListener('focusin', (event) => {
      if (pickerOpen && event.target instanceof Node && !picker.contains(event.target)) {
        setPickerOpen(false);
      }
    });

    // 尚未手动切换时跟随系统；一旦选择浅色或深色，系统变化不再覆盖用户选择。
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

    // 先同步选中状态，再显示由脚本控制的主题下拉与浅深切换开关。
    refresh(false);
    picker.hidden = false;
    dock.hidden = false;
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', initAppearanceWidget, { once: true });
  } else {
    initAppearanceWidget();
  }
})();
