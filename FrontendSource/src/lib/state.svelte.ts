import { CassetteWindow, type Activity, type BuildInfo, type CassetteInfo, type Notice } from "../bridge/CassetteWindow"

/** A notice on screen, until it's dismissed or it times out. */
export interface Toast extends Notice {
  readonly id: number
}

/** What the window tells the page, kept up to date, and the notices on screen. */
class AppState {
  cassette = $state<CassetteInfo | null>(null)
  activity = $state<Activity | null>(null)
  build = $state<BuildInfo | null>(null)
  toasts = $state<Toast[]>([])
  private lastID = 0

  constructor() {
    CassetteWindow.listen("cassette", value => (this.cassette = value))
    CassetteWindow.listen("activity", value => (this.activity = value))
    CassetteWindow.listen("build", value => (this.build = value))
    CassetteWindow.listen("notice", value => value && this.show(value))
  }

  /** Shows `notice` for a few seconds: longer for a failure, which takes longer to read. */
  show(notice: Notice) {
    const id = ++this.lastID
    this.toasts.push({ ...notice, id })
    setTimeout(() => this.dismiss(id), notice.kind === "failure" ? 9000 : 5000)
  }

  dismiss(id: number) {
    this.toasts = this.toasts.filter(toast => toast.id !== id)
  }
}

export const app = new AppState()
