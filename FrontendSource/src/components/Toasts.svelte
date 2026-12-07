<!-- The notices from Swift, at the bottom of the window, which go away on their own or when clicked. -->
<script lang="ts">
  import { app } from "../lib/state.svelte"
  import Icon from "./Icon.svelte"
</script>

<div class="toasts" aria-live="polite">
  {#each app.toasts as toast (toast.id)}
    <button class="toast {toast.kind}" onclick={() => app.dismiss(toast.id)} title="Dismiss">
      <Icon name={toast.kind === "success" ? "check" : "alert"} size={18} />
      <span>{toast.message}</span>
    </button>
  {/each}
</div>

<style>
  .toasts {
    position: fixed;
    left: 50%;
    bottom: 18px;
    transform: translateX(-50%);
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 8px;
    width: min(560px, calc(100% - 40px));
    z-index: 20;
    pointer-events: none;
  }

  .toast {
    display: flex;
    align-items: center;
    gap: 10px;
    max-width: 100%;
    padding: 10px 14px;
    border: 1px solid var(--line);
    border-radius: 12px;
    background: var(--surface-raised);
    box-shadow: var(--shadow-lifted);
    text-align: left;
    pointer-events: auto;
    animation: enter 0.35s cubic-bezier(0.2, 0.9, 0.3, 1.2) both;
  }

  .toast span {
    overflow-wrap: anywhere;
  }

  .success :global(svg) {
    color: var(--teal);
    flex: none;
  }

  .failure :global(svg) {
    color: var(--danger);
    flex: none;
  }

  @keyframes enter {
    from {
      opacity: 0;
      transform: translateY(12px) scale(0.97);
    }
  }
</style>
