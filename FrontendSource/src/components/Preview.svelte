<!-- The chosen file: what the table says of it, and its content, as text or as an image. -->
<script lang="ts">
  import type { FileInfo, Preview } from "../bridge/CassetteWindow"
  import { CassetteWindow } from "../bridge/CassetteWindow"
  import { badge, bytes, count, fileName, kindOf, kinds, saving } from "../lib/format"
  import CassetteArt from "./CassetteArt.svelte"
  import Icon from "./Icon.svelte"

  let { file }: { file: FileInfo | null } = $props()

  let preview = $state<Preview | null>(null)
  let failure = $state<string | null>(null)
  let loading = $state(false)
  let dimensions = $state("")

  // Asks Swift for the content each time another file is chosen, and drops answers that come too late.
  $effect(() => {
    const path = file?.path
    preview = null
    failure = null
    dimensions = ""
    if (!path) return
    let current = true
    const timer = setTimeout(() => current && (loading = true), 120)
    CassetteWindow.preview(path)
      .then(answer => current && (preview = answer))
      .catch(error => current && (failure = error instanceof Error ? error.message : String(error)))
      .finally(() => {
        clearTimeout(timer)
        if (current) loading = false
      })
    return () => {
      current = false
      clearTimeout(timer)
    }
  })

  const lines = $derived(preview?.text?.split("\n") ?? [])
  const gutter = $derived(lines.map((_, index) => index + 1).join("\n"))
  const kind = $derived(file ? kindOf(file.mimeType) : "other")
</script>

<section>
  {#if !file}
    <div class="placeholder">
      <CassetteArt width={150} title="NO FILE" />
      <h2>Choose a file</h2>
      <p>Its content appears here: text with its lines, images as they are.</p>
    </div>
  {:else}
    <header>
      <span class="badge" style="--hue: {kinds[kind].hue}">{badge(file.path, kind)}</span>
      <div class="title">
        <h2 title={file.path}>{fileName(file.path)}</h2>
        <p title={file.path}>{file.path}</p>
      </div>
      <button class="button" onclick={() => CassetteWindow.extract(file.path)}>
        <Icon name="extract" /> Extract…
      </button>
    </header>

    <dl>
      <div><dt>Type</dt><dd>{file.mimeType}</dd></div>
      <div><dt>Size</dt><dd>{bytes(file.length)}</dd></div>
      <div>
        <dt>In the cassette</dt>
        <dd>
          {bytes(file.storedLength)}
          {#if file.isCompressed}<span class="pill lz4">LZ4 · −{saving(file.length, file.storedLength)}%</span>
          {:else}<span class="pill">Stored</span>{/if}
        </dd>
      </div>
      <div><dt>CRC-32</dt><dd class="mono">{file.crc32}</dd></div>
      {#if dimensions}<div><dt>Dimensions</dt><dd>{dimensions}</dd></div>{/if}
    </dl>

    <div class="content">
      {#if failure}
        <div class="message failure">
          <Icon name="alert" size={28} />
          <h3>This file can't be shown</h3>
          <p>{failure}</p>
        </div>
      {:else if preview?.kind === "text"}
        {#if preview.isTruncated}
          <div class="truncated">
            Showing the first {count(lines.length)} lines. Extract the file to see all of it.
          </div>
        {/if}
        <div class="code">
          <pre class="gutter" aria-hidden="true">{gutter}</pre>
          <pre class="text">{preview.text}</pre>
        </div>
      {:else if preview?.kind === "image"}
        <div class="image">
          <img
            src="data:{file.mimeType};base64,{preview.image}"
            alt={file.path}
            onload={event => {
              const image = event.currentTarget as HTMLImageElement
              dimensions = `${image.naturalWidth} × ${image.naturalHeight} pixels`
            }}
          />
        </div>
      {:else if preview?.kind === "binary"}
        <div class="message">
          <Icon name="file" size={28} />
          <h3>No preview for {kinds[kind].label.toLowerCase()} files</h3>
          <p>Extract it to open it with another application.</p>
        </div>
      {:else if loading}
        <div class="message"><CassetteArt width={110} spinning title="READING" /></div>
      {/if}
    </div>
  {/if}
</section>

<style>
  section {
    display: flex;
    flex-direction: column;
    min-width: 0;
    min-height: 0;
    background: var(--bg);
  }

  .placeholder {
    flex: 1;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    text-align: center;
    gap: 4px;
    padding: 30px;
    opacity: 0.85;
  }

  .placeholder h2 {
    margin: 18px 0 0;
    font-size: 16px;
  }

  .placeholder p {
    margin: 0;
    color: var(--text-soft);
  }

  header {
    display: flex;
    align-items: center;
    gap: 12px;
    padding: 14px 18px 10px;
  }

  .badge {
    display: grid;
    place-items: center;
    flex: none;
    width: 38px;
    height: 38px;
    border-radius: 10px;
    background: hsl(var(--hue) 75% 55% / 0.16);
    color: hsl(var(--hue) 60% 40%);
    font: 700 10.5px var(--font);
  }

  @media (prefers-color-scheme: dark) {
    .badge {
      color: hsl(var(--hue) 80% 70%);
    }
  }

  .title {
    flex: 1;
    min-width: 0;
  }

  h2 {
    margin: 0;
    font-size: 15px;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }

  .title p {
    margin: 0;
    color: var(--text-faint);
    font-size: 11.5px;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }

  dl {
    display: flex;
    flex-wrap: wrap;
    gap: 6px 22px;
    margin: 0;
    padding: 0 18px 12px;
    border-bottom: 1px solid var(--line);
  }

  dl div {
    display: flex;
    flex-direction: column;
  }

  dt {
    color: var(--text-faint);
    font-size: 10.5px;
    font-weight: 600;
    letter-spacing: 0.06em;
    text-transform: uppercase;
  }

  dd {
    display: flex;
    align-items: center;
    gap: 6px;
    margin: 0;
    font-variant-numeric: tabular-nums;
    user-select: text;
    -webkit-user-select: text;
  }

  .mono {
    font-family: var(--mono);
    font-size: 12px;
  }

  .pill {
    padding: 0 7px;
    border-radius: 10px;
    background: var(--line);
    color: var(--text-soft);
    font-size: 10.5px;
    font-weight: 600;
    line-height: 17px;
  }

  .pill.lz4 {
    background: var(--accent-soft);
    color: var(--accent-text);
  }

  .content {
    flex: 1;
    min-height: 0;
    display: flex;
    flex-direction: column;
  }

  .truncated {
    padding: 7px 18px;
    background: rgb(242 169 59 / 0.15);
    color: var(--text-soft);
    font-size: 12px;
  }

  .code {
    flex: 1;
    display: flex;
    overflow: auto;
    background: var(--surface);
  }

  pre {
    margin: 0;
    padding: 12px 0;
    font: 12px/1.6 var(--mono);
    tab-size: 4;
  }

  .gutter {
    position: sticky;
    left: 0;
    flex: none;
    padding: 12px 10px 12px 16px;
    min-width: 48px;
    text-align: right;
    color: var(--text-faint);
    background: var(--surface);
    border-right: 1px solid var(--line);
  }

  .text {
    flex: 1;
    padding-left: 14px;
    padding-right: 18px;
    user-select: text;
    -webkit-user-select: text;
    cursor: text;
  }

  .image {
    flex: 1;
    display: grid;
    place-items: center;
    padding: 24px;
    overflow: auto;
    background-color: var(--surface);
    background-image:
      linear-gradient(45deg, var(--line) 25%, transparent 25%, transparent 75%, var(--line) 75%),
      linear-gradient(45deg, var(--line) 25%, transparent 25%, transparent 75%, var(--line) 75%);
    background-size: 20px 20px;
    background-position: 0 0, 10px 10px;
  }

  img {
    max-width: 100%;
    max-height: 100%;
    object-fit: contain;
    border-radius: 4px;
    box-shadow: var(--shadow);
  }

  .message {
    flex: 1;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    gap: 6px;
    padding: 30px;
    text-align: center;
    color: var(--text-faint);
  }

  .message h3 {
    margin: 6px 0 0;
    color: var(--text);
    font-size: 14px;
  }

  .message p {
    margin: 0;
    max-width: 340px;
    color: var(--text-soft);
  }

  .message.failure {
    color: var(--danger);
  }
</style>
