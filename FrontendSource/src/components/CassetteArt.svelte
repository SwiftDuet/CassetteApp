<!--
  A drawing of a cassette, whose reels turn while `spinning` is set, or while the pointer is over it when `playful` is.
-->
<script lang="ts">
  interface Props {
    /** The width, in pixels; the height follows. */
    width?: number
    /** Whether the reels turn. */
    spinning?: boolean
    /** Whether the reels turn while the pointer is over the drawing. */
    playful?: boolean
    /** The words on the label. */
    title?: string
  }

  let { width = 240, spinning = false, playful = false, title = "SIDE A" }: Props = $props()

  // The ids of the gradients and the clip, unique to this drawing, since a page may show several.
  const id = $props.id()

  // The teeth of a reel, every 60 degrees.
  const teeth = [0, 60, 120, 180, 240, 300]
</script>

<svg
  class:spinning
  class:playful
  {width}
  viewBox="0 0 240 152"
  role="img"
  aria-label="A cassette"
>
  <defs>
    <linearGradient id="shell-{id}" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="var(--shell)" />
      <stop offset="1" stop-color="var(--shell-edge)" />
    </linearGradient>
    <linearGradient id="gloss-{id}" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="white" stop-opacity="0.16" />
      <stop offset="0.5" stop-color="white" stop-opacity="0" />
    </linearGradient>
    <clipPath id="label-{id}">
      <rect x="18" y="14" width="204" height="84" rx="7" />
    </clipPath>
  </defs>

  <!-- The shell, with its screws. -->
  <rect x="3" y="3" width="234" height="146" rx="13" fill="url(#shell-{id})" />
  <rect x="3" y="3" width="234" height="146" rx="13" fill="url(#gloss-{id})" />
  {#each [[12, 12], [228, 12], [12, 140], [228, 140]] as [x, y]}
    <circle cx={x} cy={y} r="3.2" fill="var(--shell-edge)" />
    <path d="M{x - 1.8} {y}h3.6" stroke="var(--shell)" stroke-width="1" />
  {/each}

  <!-- The label: two bands of colour, a line to write on, and the side. -->
  <g clip-path="url(#label-{id})">
    <rect x="18" y="14" width="204" height="84" fill="var(--label)" />
    <rect x="18" y="72" width="204" height="9" fill="var(--accent)" />
    <rect x="18" y="81" width="204" height="9" fill="var(--amber)" />
    <path d="M30 30H210" stroke="var(--tape)" stroke-opacity="0.25" stroke-width="1" />
    <text x="30" y="26" font-family="var(--font)" font-size="9" font-weight="700" letter-spacing="1.5"
      fill="var(--tape)" fill-opacity="0.8">{title}</text>
    <text x="210" y="26" text-anchor="end" font-family="var(--mono)" font-size="8" fill="var(--tape)"
      fill-opacity="0.55">LZ4</text>
  </g>

  <!-- The window, with the tape between the reels. -->
  <rect x="56" y="40" width="128" height="40" rx="20" fill="var(--window)" />
  <path d="M88 60h64" stroke="var(--tape)" stroke-width="22" />
  {#each [88, 152] as x, index}
    <g class="reel" style="transform-origin: {x}px 60px; animation-delay: {index * -0.37}s">
      <circle cx={x} cy="60" r={index === 0 ? 17 : 13} fill="var(--tape)" />
      <circle cx={x} cy="60" r="9" fill="var(--label)" />
      <circle cx={x} cy="60" r="4.5" fill="var(--window)" />
      {#each teeth as angle}
        <rect x={x - 1.2} y="51.6" width="2.4" height="3.6" rx="0.6" fill="var(--window)"
          transform="rotate({angle} {x} 60)" />
      {/each}
    </g>
  {/each}

  <!-- The bottom, where the heads touch the tape. -->
  <path d="M58 149 L70 118 H170 L182 149 Z" fill="var(--shell-edge)" opacity="0.55" />
  {#each [94, 120, 146] as x}
    <circle cx={x} cy="134" r={x === 120 ? 5 : 3.5} fill="var(--window)" />
  {/each}
</svg>

<style>
  svg {
    display: block;
    height: auto;
    filter: drop-shadow(0 14px 22px rgb(30 15 5 / 0.25));
  }

  .reel {
    transform-box: view-box;
  }

  .spinning .reel,
  .playful:hover .reel {
    animation: turn 1.6s linear infinite;
  }

  @keyframes turn {
    to {
      transform: rotate(-360deg);
    }
  }

  @media (prefers-reduced-motion: reduce) {
    .spinning .reel,
    .playful:hover .reel {
      animation-duration: 6s;
    }
  }
</style>
