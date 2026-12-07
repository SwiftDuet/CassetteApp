<!-- What a window without a cassette shows: what the application does, and the two ways to start. -->
<script lang="ts">
  import { CassetteWindow } from "../bridge/CassetteWindow"
  import { shortcut } from "../lib/format"
  import { app } from "../lib/state.svelte"
  import CassetteArt from "./CassetteArt.svelte"
  import Icon from "./Icon.svelte"
</script>

<main>
  <div class="hero">
    <CassetteArt width={260} playful />
    <h1>Cassette</h1>
    <p>
      Graphical App to create, inspect and extract <tt>.cassette</tt> files.
    </p>
  </div>

  <div class="actions">
    <button class="card" onclick={() => CassetteWindow.open()}>
      <span class="icon open"><Icon name="open" size={22} /></span>
      <span class="text">
        <strong>Open a cassette</strong>
        <span>See its files, read them and extract them.</span>
      </span>
      <kbd>{shortcut("O")}</kbd>
    </button>
    <button class="card" onclick={() => CassetteWindow.create()}>
      <span class="icon pack"><Icon name="pack" size={22} /></span>
      <span class="text">
        <strong>Pack a folder</strong>
        <span>Compressed with LZ4, ready to embed with <code>#embed</code>.</span>
      </span>
      <kbd>{shortcut("N")}</kbd>
    </button>
  </div>

  {#if app.build}
    <footer>
      Right now, this window is
      {#if app.build.isHotReloadable}
        a page served by Vite's development server, which updates it as it's edited,
      {:else}
        a page served from a cassette, embedded in the application,
      {/if}
      in the <strong class="build">{app.build.isDebug ? "debug" : "release"}</strong> build.
    </footer>
  {/if}
</main>

<style>
  main {
    height: 100%;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    gap: 36px;
    padding: 40px;
    background:
      radial-gradient(circle at 50% 30%, var(--accent-soft), transparent 55%),
      var(--bg);
  }

  .hero {
    display: flex;
    flex-direction: column;
    align-items: center;
    text-align: center;
    animation: rise 0.6s cubic-bezier(0.2, 0.8, 0.2, 1) both;
  }

  h1 {
    margin: 22px 0 6px;
    font-size: 30px;
    font-weight: 700;
    letter-spacing: -0.02em;
  }

  p {
    margin: 0;
    max-width: 420px;
    color: var(--text-soft);
    font-size: 14px;
  }

  .actions {
    display: grid;
    grid-template-columns: repeat(2, minmax(0, 300px));
    gap: 14px;
    animation: rise 0.6s 0.08s cubic-bezier(0.2, 0.8, 0.2, 1) both;
  }

  .card {
    display: flex;
    align-items: flex-start;
    gap: 13px;
    padding: 16px;
    border: 1px solid var(--line);
    border-radius: var(--radius);
    background: var(--surface);
    box-shadow: var(--shadow);
    text-align: left;
    transition: transform 0.18s, box-shadow 0.18s, border-color 0.18s;
  }

  .card:hover {
    transform: translateY(-2px);
    box-shadow: var(--shadow-lifted);
    border-color: var(--line-strong);
  }

  .icon {
    display: grid;
    place-items: center;
    flex: none;
    width: 40px;
    height: 40px;
    border-radius: 10px;
  }

  .icon.open {
    background: var(--accent-soft);
    color: var(--accent-text);
  }

  .icon.pack {
    background: rgb(42 157 143 / 0.14);
    color: var(--teal);
  }

  .text {
    display: flex;
    flex-direction: column;
    gap: 3px;
    flex: 1;
  }

  strong {
    font-size: 14px;
  }

  .text span {
    color: var(--text-soft);
    font-size: 12px;
  }

  .build {
    color: var(--text-soft);
    font-size: inherit;
  }

  code {
    font: 11px var(--mono);
  }

  footer {
    max-width: 520px;
    text-align: center;
    color: var(--text-faint);
    font-size: 11.5px;
    animation: rise 0.6s 0.16s cubic-bezier(0.2, 0.8, 0.2, 1) both;
  }

  @keyframes rise {
    from {
      opacity: 0;
      transform: translateY(10px);
    }
  }
</style>
