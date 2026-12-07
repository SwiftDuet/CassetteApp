<!-- The window: the cassette it shows, or the welcome if none, with the work in progress and the notices over it. -->
<script lang="ts">
  import ActivityOverlay from "./components/ActivityOverlay.svelte"
  import Browser from "./components/Browser.svelte"
  import Toasts from "./components/Toasts.svelte"
  import Welcome from "./components/Welcome.svelte"
  import { app } from "./lib/state.svelte"
</script>

{#if app.cassette}
  {#key `${app.cassette.location}/${app.cassette.name}`}
    <Browser cassette={app.cassette} />
  {/key}
{:else}
  <Welcome />
{/if}

{#if app.activity}
  <ActivityOverlay activity={app.activity} />
{/if}

<Toasts />
