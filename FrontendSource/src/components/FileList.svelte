<!-- The files of the cassette, which can be filtered and sorted, and chosen with the mouse or the arrow keys. -->
<script lang="ts">
  import type { FileInfo } from "../bridge/CassetteWindow"
  import { badge, bytes, count, fileName, folder, kindOf, kinds, saving } from "../lib/format"
  import Icon from "./Icon.svelte"

  let { files, selected = $bindable() }: { files: readonly FileInfo[]; selected: string | null } = $props()

  type Order = "path" | "length" | "saving"

  let query = $state("")
  let order = $state<Order>("path")
  let descending = $state(false)
  let list = $state<HTMLElement>()

  const shown = $derived.by(() => {
    const words = query.toLowerCase().split(/\s+/).filter(Boolean)
    const matching = files.filter(file => {
      const text = `${file.path} ${file.mimeType}`.toLowerCase()
      return words.every(word => text.includes(word))
    })
    const key = (file: FileInfo) =>
      order === "length" ? file.length : order === "saving" ? saving(file.length, file.storedLength) : 0
    const sorted = order === "path" ? matching : [...matching].sort((a, b) => key(a) - key(b))
    return descending ? [...sorted].reverse() : sorted
  })

  /** Sorts by `next`, or turns the order around if it's already the one. */
  function sort(next: Order) {
    if (order === next) {
      descending = !descending
    } else {
      order = next
      descending = next !== "path"
    }
  }

  /** Moves the selection with the arrow keys, Home and End. */
  function move(event: KeyboardEvent) {
    if (shown.length === 0) return
    const index = shown.findIndex(file => file.path === selected)
    const target = {
      ArrowDown: Math.min(shown.length - 1, index + 1),
      ArrowUp: Math.max(0, index < 0 ? 0 : index - 1),
      Home: 0,
      End: shown.length - 1,
    }[event.key]
    if (target === undefined) return
    event.preventDefault()
    selected = shown[target].path
    queueMicrotask(() => list?.querySelector(".row.selected")?.scrollIntoView({ block: "nearest" }))
  }
</script>

<section>
  <div class="search">
    <Icon name="search" size={14} />
    <input
      type="search"
      placeholder="Filter by name or type"
      bind:value={query}
      onkeydown={event => {
        if (event.key === "ArrowDown") {
          move(event)
          list?.focus()
        }
      }}
    />
    <span class="tally">
      {shown.length === files.length ? `${count(files.length)} files` : `${count(shown.length)} of ${count(files.length)}`}
    </span>
  </div>

  <div class="columns">
    <button class:active={order === "path"} onclick={() => sort("path")}>
      Name {#if order === "path"}<span class="arrow" class:down={descending}>↑</span>{/if}
    </button>
    <button class="number" class:active={order === "length"} onclick={() => sort("length")}>
      Size {#if order === "length"}<span class="arrow" class:down={descending}>↑</span>{/if}
    </button>
    <button class="number" class:active={order === "saving"} onclick={() => sort("saving")}>
      Saved {#if order === "saving"}<span class="arrow" class:down={descending}>↑</span>{/if}
    </button>
  </div>

  <div class="rows" role="listbox" tabindex="0" aria-label="Files" bind:this={list} onkeydown={move}>
    {#each shown as file (file.path)}
      {@const kind = kindOf(file.mimeType)}
      {@const saved = saving(file.length, file.storedLength)}
      <button
        class="row"
        class:selected={file.path === selected}
        role="option"
        aria-selected={file.path === selected}
        tabindex="-1"
        onclick={() => (selected = file.path)}
      >
        <span class="badge" style="--hue: {kinds[kind].hue}">{badge(file.path, kind)}</span>
        <span class="name">
          <span class="file">{fileName(file.path)}</span>
          <span class="where">{folder(file.path) || "/"} · {file.mimeType}</span>
        </span>
        <span class="size">{bytes(file.length)}</span>
        <span class="ratio" title={file.isCompressed ? `${bytes(file.storedLength)} in the cassette` : "Stored as it is"}>
          {#if file.isCompressed}
            <span class="bar"><span style="width: {saved}%"></span></span>
            <span class="percent">{saved}%</span>
          {:else}
            <span class="stored">stored</span>
          {/if}
        </span>
      </button>
    {:else}
      <div class="empty">No file matches “{query}”.</div>
    {/each}
  </div>
</section>

<style>
  section {
    display: flex;
    flex-direction: column;
    min-height: 0;
    border-right: 1px solid var(--line);
    background: var(--surface);
  }

  .search {
    display: flex;
    align-items: center;
    gap: 8px;
    margin: 12px 12px 6px;
    padding: 0 10px;
    height: 32px;
    border: 1px solid var(--line-strong);
    border-radius: var(--radius-small);
    background: var(--bg);
    color: var(--text-faint);
  }

  .search:focus-within {
    box-shadow: var(--focus);
    border-color: transparent;
  }

  input {
    flex: 1;
    min-width: 0;
    border: 0;
    background: none;
    font: inherit;
    color: var(--text);
    outline: none;
  }

  .tally {
    font-size: 11.5px;
    white-space: nowrap;
  }

  .columns,
  .row {
    display: grid;
    grid-template-columns: 1fr 76px 104px;
    align-items: center;
    column-gap: 10px;
  }

  .columns {
    padding: 4px 16px 6px 54px;
    border-bottom: 1px solid var(--line);
  }

  .columns button {
    padding: 0;
    border: 0;
    background: none;
    color: var(--text-faint);
    font-size: 10.5px;
    font-weight: 600;
    letter-spacing: 0.06em;
    text-transform: uppercase;
    text-align: left;
  }

  .columns button.number {
    text-align: right;
  }

  .columns button.active {
    color: var(--accent-text);
  }

  .arrow {
    display: inline-block;
    transition: transform 0.15s;
  }

  .arrow.down {
    transform: rotate(180deg);
  }

  .rows {
    flex: 1;
    overflow-y: auto;
    padding: 6px;
    outline: none;
  }

  .row {
    grid-template-columns: 32px 1fr 76px 104px;
    width: 100%;
    padding: 6px 10px 6px 6px;
    border: 0;
    border-radius: var(--radius-small);
    background: none;
    text-align: left;
  }

  .row:hover {
    background: var(--bg);
  }

  .row.selected {
    background: var(--accent-soft);
  }

  .rows:focus .row.selected {
    background: var(--accent);
    color: white;
  }

  .rows:focus .row.selected .where,
  .rows:focus .row.selected .stored,
  .rows:focus .row.selected .percent {
    color: rgb(255 255 255 / 0.8);
  }

  .badge {
    display: grid;
    place-items: center;
    width: 32px;
    height: 32px;
    border-radius: 8px;
    background: hsl(var(--hue) 75% 55% / 0.16);
    color: hsl(var(--hue) 60% 40%);
    font: 700 9.5px var(--font);
    letter-spacing: 0.02em;
  }

  @media (prefers-color-scheme: dark) {
    .badge {
      color: hsl(var(--hue) 80% 70%);
    }
  }

  .name {
    display: flex;
    flex-direction: column;
    min-width: 0;
  }

  .file,
  .where {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }

  .file {
    font-weight: 550;
  }

  .where {
    color: var(--text-faint);
    font-size: 11px;
  }

  .size {
    text-align: right;
    font-variant-numeric: tabular-nums;
    white-space: nowrap;
  }

  .ratio {
    display: flex;
    align-items: center;
    justify-content: flex-end;
    gap: 7px;
  }

  .bar {
    flex: 1;
    height: 5px;
    border-radius: 3px;
    background: var(--line-strong);
    overflow: hidden;
  }

  .bar span {
    display: block;
    height: 100%;
    border-radius: 3px;
    background: linear-gradient(90deg, var(--amber), var(--accent));
  }

  .percent {
    width: 30px;
    text-align: right;
    color: var(--text-soft);
    font-size: 11.5px;
    font-variant-numeric: tabular-nums;
  }

  .stored {
    color: var(--text-faint);
    font-size: 11px;
    font-style: italic;
  }

  .empty {
    padding: 40px 20px;
    text-align: center;
    color: var(--text-faint);
  }
</style>
