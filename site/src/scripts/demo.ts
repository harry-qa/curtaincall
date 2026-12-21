// 첫 화면 시연: "폰으로 접속해 보기"를 누르면 앱과 같은 곡선·같은 시간으로 커튼이 닫히고
// 밝기 숫자가 0%로 내려간다. 다시 누르면 원래대로. 실제 화면 밝기는 건드리지 않는다.

const EDGE = [
  [0, 0], [100, 0], [97, 10], [93, 20], [87, 30], [80, 40], [71, 50],
  [60, 60], [48, 68], [56, 75], [64, 84], [70, 92], [75, 100], [0, 100],
];
const ORIGINAL = 68;
const CLOSE_MS = 920; // 앱: timingCurve(0.2, 0.78, 0.2, 1, duration: 0.92)
const DETECT_MS = 1200; // 앱은 1~3초 안에 접속을 확인한다

// cubic-bezier(0.2, 0.78, 0.2, 1)
function ease(t: number): number {
  const x1 = 0.2, y1 = 0.78, x2 = 0.2, y2 = 1;
  let u = t;
  for (let i = 0; i < 6; i++) {
    const x = 3 * (1 - u) ** 2 * u * x1 + 3 * (1 - u) * u ** 2 * x2 + u ** 3 - t;
    const dx = 3 * (1 - u) ** 2 * x1 + 6 * (1 - u) * u * (x2 - x1) + 3 * u ** 2 * (1 - x2);
    if (Math.abs(dx) < 1e-6) break;
    u = Math.min(1, Math.max(0, u - x / dx));
  }
  return 3 * (1 - u) ** 2 * u * y1 + 3 * (1 - u) * u ** 2 * y2 + u ** 3;
}

export function setupDemo(): void {
  const root = document.querySelector<HTMLElement>('[data-demo]');
  if (!root) return;
  const edge = root.querySelector<SVGPolygonElement>('[data-edge]')!;
  const left = root.querySelector<SVGGElement>('[data-drape="left"]')!;
  const right = root.querySelector<SVGGElement>('[data-drape="right"]')!;
  const brightness = root.querySelector<HTMLElement>('[data-brightness]')!;
  const title = root.querySelector<HTMLElement>('[data-title]')!;
  const detail = root.querySelector<HTMLElement>('[data-detail]')!;
  const timer = root.querySelector<HTMLElement>('[data-timer]')!;
  const button = root.querySelector<HTMLButtonElement>('[data-try]')!;
  const label = root.querySelector<HTMLElement>('[data-try-label]')!;
  const reduce = window.matchMedia('(prefers-reduced-motion: reduce)');

  let shut = 0;
  let level = ORIGINAL;
  let frame = 0;
  let clock = 0;
  let pending = 0;

  function draw(v: number): void {
    shut = v;
    edge.setAttribute('points', EDGE.map(([x, y], i) => {
      const nx = i === 0 || i === EDGE.length - 1 ? x : x + (100 - x) * v;
      return `${nx / 100},${y / 100}`;
    }).join(' '));
    const scale = 0.47 + 0.53 * v;
    left.setAttribute('transform', `scale(${scale} 1)`);
    right.setAttribute('transform', `translate(320 0) scale(${-scale} 1)`);
  }

  function setBrightness(v: number): void {
    level = v;
    const n = Math.round(v);
    brightness.textContent = `${n}%`;
  }

  function animate(to: number): void {
    cancelAnimationFrame(frame);
    const from = shut;
    const fromB = level;
    if (reduce.matches) {
      draw(to);
      setBrightness(to ? 0 : ORIGINAL);
      return;
    }
    const start = performance.now();
    const step = (now: number) => {
      const t = Math.min(1, (now - start) / CLOSE_MS);
      const k = ease(t);
      draw(from + (to - from) * k);
      // 밝기 숫자는 커튼보다 조금 빨리 끝까지 간다.
      const kb = ease(Math.min(1, t * 1.4));
      setBrightness(fromB + ((to ? 0 : ORIGINAL) - fromB) * kb);
      if (t < 1) frame = requestAnimationFrame(step);
    };
    frame = requestAnimationFrame(step);
  }

  function startClock(): void {
    const began = Date.now();
    timer.hidden = false;
    const tick = () => {
      const s = Math.floor((Date.now() - began) / 1000);
      const p = (n: number) => String(n).padStart(2, '0');
      timer.textContent = `${p(Math.floor(s / 3600))}:${p(Math.floor(s / 60) % 60)}:${p(s % 60)}`;
    };
    tick();
    clock = window.setInterval(tick, 1000);
  }

  function stopClock(): void {
    clearInterval(clock);
    timer.hidden = true;
    timer.textContent = '00:00:00';
  }

  function setState(state: 'watching' | 'detecting' | 'closed'): void {
    root!.dataset.state = state;
    if (state === 'watching') {
      title.textContent = '접속 대기 중';
      // 문장 덩어리(.ph) 단위로만 줄이 바뀌게 한다. 고정 문구라 innerHTML이어도 안전하다.
      detail.innerHTML = '<span class="ph">원격으로 들어오면</span> <span class="ph">커튼이 닫히고 밝기를 0%로 낮춥니다.</span>';
      label.textContent = '폰으로 접속해 보기';
      button.removeAttribute('aria-disabled');
    } else if (state === 'detecting') {
      title.textContent = '접속 확인 중';
      detail.textContent = '화면 공유 접속을 알아채는 중이에요.';
      // disabled로 끄면 키보드 포커스가 사라져서 aria-disabled로 막는다.
      label.textContent = '접속하는 중…';
      button.setAttribute('aria-disabled', 'true');
    } else {
      title.textContent = '원격 접속 중';
      detail.textContent = `접속이 끝나면 화면 밝기가 ${ORIGINAL}%로 돌아와요.`;
      label.textContent = '접속 끊기';
      button.removeAttribute('aria-disabled');
    }
  }

  draw(0);
  setBrightness(ORIGINAL);

  button.addEventListener('click', () => {
    if (root.dataset.state === 'watching') {
      setState('detecting');
      pending = window.setTimeout(() => {
        setState('closed');
        startClock();
        animate(1);
      }, reduce.matches ? 0 : DETECT_MS);
    } else if (root.dataset.state === 'closed') {
      clearTimeout(pending);
      stopClock();
      setState('watching');
      animate(0);
    }
  });
}
