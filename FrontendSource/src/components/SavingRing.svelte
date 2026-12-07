<!-- A ring that fills with the part of the files that compression saved. -->
<script lang="ts">
  let { percent, size = 46 }: { percent: number; size?: number } = $props()

  const radius = 18
  const circumference = 2 * Math.PI * radius
  const dash = $derived((Math.min(100, Math.max(0, percent)) / 100) * circumference)
</script>

<svg width={size} height={size} viewBox="0 0 44 44" role="img" aria-label="{percent}% saved">
  <circle cx="22" cy="22" r={radius} class="track" />
  <circle cx="22" cy="22" r={radius} class="fill" stroke-dasharray="{dash} {circumference}" />
  <text x="22" y="22" dy="0.36em" text-anchor="middle">{percent}%</text>
</svg>

<style>
  svg {
    flex: none;
  }

  circle {
    fill: none;
    stroke-width: 5;
  }

  .track {
    stroke: var(--line-strong);
  }

  .fill {
    stroke: var(--accent);
    stroke-linecap: round;
    transform: rotate(-90deg);
    transform-origin: 22px 22px;
    transition: stroke-dasharray 0.8s cubic-bezier(0.2, 0.8, 0.2, 1);
  }

  text {
    fill: var(--text);
    font: 700 10.5px var(--font);
    font-variant-numeric: tabular-nums;
  }
</style>
