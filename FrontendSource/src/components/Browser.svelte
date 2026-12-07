<!-- A cassette: its name and what compression saves at the top, its files on the left, the chosen one on the right. -->
<script lang="ts">
  import type { CassetteInfo } from "../bridge/CassetteWindow"
  import { CassetteWindow } from "../bridge/CassetteWindow"
  import { bytes, count, saving } from "../lib/format"
  import CassetteArt from "./CassetteArt.svelte"
  import FileList from "./FileList.svelte"
  import Icon from "./Icon.svelte"
  import Preview from "./Preview.svelte"
  import SavingRing from "./SavingRing.svelte"

  let { cassette }: { cassette: CassetteInfo } = $props()

  let selected = $state<string | null>(null)
  const file = $derived(cassette.files.find(file => file.path === selected) ?? null)
  const compressed = $derived(cassette.files.filter(file => file.isCompressed).length)
  const saved = $derived(saving(cassette.length, cassette.storedLength + cassette.dictionaryLength))
</script>

<div class="browser">
  <header>
    <div class="identity">
      <div class="thumb"><CassetteArt width={56} /></div>
      <div class="names">
        <h1 title={cassette.name}>{cassette.name}</h1>
        <p title={cassette.location}><Icon name="folder" size={12} /> <span>{cassette.location}</span></p>
      </div>
    </div>
    <div class="tools">
      <button class="button" onclick={() => CassetteWindow.open()}><Icon name="open" /> Open…</button>
      <button class="button" onclick={() => CassetteWindow.create()}><Icon name="pack" /> Pack Folder…</button>
      <button class="button primary" onclick={() => CassetteWindow.extractAll()}>
        <Icon name="extract" /> Extract All…
      </button>
    </div>
  </header>

  <section class="stats">
    <div class="stat">
      <span class="label">Files</span>
      <span class="value">{count(cassette.files.length)}</span>
      <span class="note">{count(compressed)} compressed</span>
    </div>
    <div class="stat">
      <span class="label">Original</span>
      <span class="value">{bytes(cassette.length)}</span>
      <span class="note">as they were on disk</span>
    </div>
    <div class="stat">
      <span class="label">Cassette</span>
      <span class="value">{bytes(cassette.fileLength)}</span>
      <span class="note">with its table</span>
    </div>
    <div class="stat">
      <span class="label">Dictionary</span>
      <span class="value">{cassette.dictionaryLength ? bytes(cassette.dictionaryLength) : "None"}</span>
      <span class="note">{cassette.dictionaryLength ? "shared by every block" : "each file compressed on its own"}</span>
    </div>
    <div class="stat saved">
      <SavingRing percent={saved} />
      <div>
        <span class="label">Saved</span>
        <span class="value">{bytes(Math.max(0, cassette.length - cassette.storedLength - cassette.dictionaryLength))}</span>
        <span class="note">by LZ4, at level 12</span>
      </div>
    </div>
  </section>

  <div class="panes">
    <FileList files={cassette.files} bind:selected />
    <Preview {file} />
  </div>
</div>

<style>
  .browser {
    display: flex;
    flex-direction: column;
    height: 100%;
  }

  header {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 20px;
    padding: 16px 20px 12px;
  }

  .identity {
    display: flex;
    align-items: center;
    gap: 14px;
    min-width: 0;
  }

  .thumb {
    flex: none;
    transform: rotate(-6deg);
  }

  .names {
    min-width: 0;
  }

  h1 {
    margin: 0;
    font-size: 19px;
    font-weight: 700;
    letter-spacing: -0.01em;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }

  .names p {
    display: flex;
    align-items: center;
    gap: 5px;
    margin: 2px 0 0;
    color: var(--text-soft);
    font-size: 12px;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }

  .names p span {
    overflow: hidden;
    text-overflow: ellipsis;
  }

  .names p :global(svg) {
    flex: none;
  }

  .tools {
    display: flex;
    gap: 8px;
    flex: none;
  }

  .stats {
    display: grid;
    grid-template-columns: repeat(4, minmax(0, 1fr)) minmax(0, 1.3fr);
    gap: 10px;
    padding: 0 20px 14px;
  }

  .stat {
    display: flex;
    flex-direction: column;
    gap: 1px;
    padding: 11px 14px;
    border: 1px solid var(--line);
    border-radius: var(--radius);
    background: var(--surface);
    min-width: 0;
  }

  .stat.saved {
    flex-direction: row;
    align-items: center;
    gap: 12px;
    background: linear-gradient(135deg, var(--accent-soft), transparent 70%), var(--surface);
  }

  .stat.saved div {
    display: flex;
    flex-direction: column;
    gap: 1px;
  }

  .label {
    color: var(--text-faint);
    font-size: 10.5px;
    font-weight: 600;
    letter-spacing: 0.06em;
    text-transform: uppercase;
  }

  .value {
    font-size: 17px;
    font-weight: 650;
    font-variant-numeric: tabular-nums;
    white-space: nowrap;
  }

  .note {
    color: var(--text-soft);
    font-size: 11px;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }

  .panes {
    flex: 1;
    min-height: 0;
    display: grid;
    grid-template-columns: minmax(320px, 46%) 1fr;
    border-top: 1px solid var(--line);
  }
</style>
