<!-- Work in progress, such as packing a folder, shown over the window with the reels turning. -->
<script lang="ts">
  import type { Activity } from "../bridge/CassetteWindow"
  import CassetteArt from "./CassetteArt.svelte"

  let { activity }: { activity: Activity } = $props()
</script>

<div class="overlay" role="status" aria-live="polite">
  <div class="panel">
    <CassetteArt width={170} spinning title="RECORDING" />
    <h2>{activity.title}</h2>
    <p>{activity.detail}</p>
    <div class="progress"><span></span></div>
  </div>
</div>

<style>
  .overlay {
    position: fixed;
    inset: 0;
    display: grid;
    place-items: center;
    background: rgb(20 12 6 / 0.28);
    backdrop-filter: blur(6px);
    -webkit-backdrop-filter: blur(6px);
    animation: fade 0.2s both;
    z-index: 10;
  }

  .panel {
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 4px;
    width: 340px;
    padding: 28px 28px 24px;
    border: 1px solid var(--line);
    border-radius: 18px;
    background: var(--surface);
    box-shadow: var(--shadow-lifted);
    text-align: center;
    animation: pop 0.3s cubic-bezier(0.2, 0.9, 0.3, 1.2) both;
  }

  h2 {
    margin: 18px 0 0;
    font-size: 15px;
  }

  p {
    margin: 0;
    color: var(--text-soft);
    font-size: 12px;
    overflow-wrap: anywhere;
  }

  .progress {
    position: relative;
    width: 100%;
    height: 4px;
    margin-top: 16px;
    border-radius: 2px;
    background: var(--line-strong);
    overflow: hidden;
  }

  .progress span {
    position: absolute;
    inset: 0 auto 0 0;
    width: 35%;
    border-radius: 2px;
    background: linear-gradient(90deg, var(--amber), var(--accent));
    animation: slide 1.2s ease-in-out infinite;
  }

  @keyframes fade {
    from {
      opacity: 0;
    }
  }

  @keyframes pop {
    from {
      opacity: 0;
      transform: scale(0.94);
    }
  }

  @keyframes slide {
    from {
      transform: translateX(-100%);
    }
    to {
      transform: translateX(290%);
    }
  }
</style>
