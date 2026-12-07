<!-- A line icon of 24 × 24, drawn with the text's colour. -->
<script lang="ts">
  type Name = "open" | "pack" | "extract" | "search" | "close" | "check" | "alert" | "folder" | "file" | "lock"
    | "sort"

  let { name, size = 16 }: { name: Name; size?: number } = $props()
</script>

<svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"
  stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
  {#if name === "open"}
    <path d="M3 7.5V18a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V9.5a2 2 0 0 0-2-2h-7l-2-2.5H5a2 2 0 0 0-2 2.5Z" />
    <path d="M12 16.5v-6M9.5 13 12 10.5 14.5 13" />
  {:else if name === "pack"}
    <rect x="3" y="5" width="18" height="14" rx="2.5" />
    <circle cx="8.5" cy="11" r="2" />
    <circle cx="15.5" cy="11" r="2" />
    <path d="M10.5 11h3M7 19l1.5-3h7L17 19" />
  {:else if name === "extract"}
    <path d="M12 3.5v11M7.5 10 12 14.5 16.5 10" />
    <path d="M4.5 15.5v2.5a2 2 0 0 0 2 2h11a2 2 0 0 0 2-2v-2.5" />
  {:else if name === "search"}
    <circle cx="10.5" cy="10.5" r="6" />
    <path d="m15 15 5 5" />
  {:else if name === "close"}
    <path d="M6 6l12 12M18 6 6 18" />
  {:else if name === "check"}
    <circle cx="12" cy="12" r="9" />
    <path d="m8 12.5 2.8 2.8L16.5 9.5" />
  {:else if name === "alert"}
    <circle cx="12" cy="12" r="9" />
    <path d="M12 7.5v5.5M12 16.5v.01" />
  {:else if name === "folder"}
    <path d="M3 7.5V18a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V9.5a2 2 0 0 0-2-2h-7l-2-2.5H5a2 2 0 0 0-2 2.5Z" />
  {:else if name === "file"}
    <path d="M14 3H7a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V8Z" />
    <path d="M14 3v5h5" />
  {:else if name === "lock"}
    <rect x="5" y="10.5" width="14" height="10" rx="2" />
    <path d="M8 10.5V7.5a4 4 0 0 1 8 0v3" />
  {:else if name === "sort"}
    <path d="m8 9 4-4 4 4M8 15l4 4 4-4" />
  {/if}
</svg>
